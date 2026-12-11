"""Fit Clark to separate Icaros still Sharpen and WinCore CPP proxy targets.

Each candidate is passed to the original Clark command generator. Pixel
comparisons use synthetic fixtures and the explicitly modelled CPP arithmetic.
"""
import argparse
import json
import struct
import sys

import numpy as np

from filters import (Asf, Wnr, asf_apply, asf_features, attenuate, edge_metrics,
                     icaros_cpu_model, icaros_gpu, make_edge, noise_metrics, wavelet, wnr_apply)
from icaros_stages import Detail, sharpen_fields
from replay_registers import Arm, Clark, GAINS, KNOTS, OUT, WinCore, digest, kernel_dcc

ASF, WNR = 0x13f4, 0x6fc0
ASF_STRIDE, WNR_STRIDE = 0x9b0, 0xe0
ASF_PROP, WNR_PROP = ("persist.camera.talkman." + name for name in ("winasf", "winwnr"))
ROLES = {"still": "snapshot", "vf": "video", "fullres_vf": "fullres_vf"}


def load(profile, mode, directory, wnr_mode=None):
    elf = directory / f"libchromatix_mot_imx230_cpp_{profile}.so"
    arm = Arm(elf, [(ASF_PROP, str(mode)), (WNR_PROP, str(mode if wnr_mode is None else wnr_mode))])
    addr = arm.call(arm.symbol("load_chromatix"))
    return bytes(arm.u.mem_read(addr, 0x884c))


def triggers(data, address, stride):
    for i, g in enumerate(KNOTS):
        struct.pack_into("<2f", data, address + i * stride, g, KNOTS[min(i+1, 5)])


def f32(data, offset, count):
    return np.frombuffer(data, dtype="<f4", count=count, offset=offset)


def put_asf(data, base, i, config):
    donor, gain, axis, limit = config
    offset = ASF + i*ASF_STRIDE
    start = ASF + donor*ASF_STRIDE
    data[offset+0x54:offset+0x11c] = base[start+0x54:start+0x11c]
    strength = f32(base, start+0x470, 64) * np.float32(gain/100)
    soft = f32(base, start+0x570, 64)
    k = np.arange(64) * axis
    lo = (k // 100).clip(max=63)
    hi = np.minimum(lo+1, 63)
    stretched = soft[lo] + (soft[hi]-soft[lo]) * ((k % 100).astype(np.float32)/100)
    data[offset+0x470:offset+0x570] = strength.tobytes()
    data[offset+0x570:offset+0x670] = stretched.tobytes()
    struct.pack_into("<ii", data, offset+0x98c, limit, -limit)


def put_wnr(data, base, i, config):
    profile, blend = config
    offset = WNR + i*WNR_STRIDE
    noise = f32(base, WNR+0x20, 4) * np.array(profile, dtype=np.float32)/100
    data[offset+0x20:offset+0x30] = noise.tobytes()
    data[offset+0xb0:offset+0xc0] = (np.array(blend, dtype="<f4")/16).tobytes()


def set_tables(base, asf, wnr):
    data = bytearray(base)
    triggers(data, ASF, ASF_STRIDE)
    triggers(data, WNR, WNR_STRIDE)
    for i, (a, w) in enumerate(zip(asf, wnr, strict=True)):
        put_asf(data, base, i, a)
        put_wnr(data, base, i, w)
    return bytes(data)


def scenes(holdout=False):
    settings = ((6, 48, 1.2, .35), (4.5, 120, .82, -.3), (6.5, 188, 1.35, .14)) if holdout else (
        (5, 68, 1.15, 0), (6, 150, 1.0, .25), (4, 200, .86, -.24))
    edges = [make_edge(angle, contrast, blur, phase, horizontal, n=64)
             for angle, contrast, blur, phase in settings for horizontal in (False, True)]
    noise = np.random.default_rng(20261204 + holdout).normal(0, 1, (3, 80, 80)).astype(np.float32)
    return edges, noise


def halo_and_edge(image, original):
    low, high = float(original.min()), float(original.max())
    local = original[8:-8, 8:-8]
    excursion = np.maximum(image[8:-8, 8:-8]-high, low-image[8:-8, 8:-8])
    halo = float(np.count_nonzero(excursion > .005*(high-low)) / local.shape[0])
    return np.r_[edge_metrics(image), halo]


def edge_loss(pred, ref):
    return np.mean(((pred-ref)/np.array([.03, 1.8, 1.8, 1.4]))**2)


def fit_asf(clark, base, edges, targets, gain):
    row = KNOTS.index(gain)
    data = bytearray(base)
    triggers(data, ASF, ASF_STRIDE)
    refs = np.array([halo_and_edge(y, x) for x, y in zip(edges, targets, strict=True)])
    ranked = []
    cache = {}
    for donor in (0, 2, 4, 5):
        for axis in (45, 70, 100, 145, 210, 300):
            for strength in (20, 35, 50, 70, 90, 110, 135, 165):
                config = (donor, strength, axis, 52)
                put_asf(data, base, row, config)
                a = Asf.clark(clark.command(bytes(data), gain)[-1])
                if donor not in cache:
                    cache[donor] = [asf_features(x, a.kernels) for x in edges]
                outputs = [asf_apply(x, a, features) for x, features in zip(edges, cache[donor], strict=True)]
                pixel = np.mean([np.mean((y-z)**2) for y, z in zip(outputs, targets, strict=True)])
                ranked.append((pixel, config, outputs))
    # Screen by pixel RMSE, then rank finalists by MTF50, both lobes, and halo area.
    best = None
    for pixel, config, ys in sorted(ranked, key=lambda x: x[0])[:48]:
        pred = np.array([halo_and_edge(y, x) for x, y in zip(edges, ys, strict=True)])
        loss = edge_loss(pred, refs) + pixel/64
        if best is None or loss < best[0]:
            best = loss, config
    return best[1]


def noise_inputs(noise, gain):
    # Calibrated only to the fixture. The input standard deviation is explicit.
    return [128 + noise*(s*np.sqrt(gain)) for s in (1.7, 3.2)]


def noise_response(y, x):
    def radial_energy(image):
        roi = image[12:-12, 12:-12]
        power = np.abs(np.fft.rfft2(roi - roi.mean()))**2
        r = np.hypot(np.fft.fftfreq(roi.shape[0])[:, None], np.fft.rfftfreq(roi.shape[1]))
        return np.array([power[(r > lo) & (r <= hi)].sum() for lo, hi in ((0, .125), (.125, .25), (.25, .71))])
    return np.r_[noise_metrics(y, x), np.sqrt(radial_energy(y)/radial_energy(x))]


def fit_wnr(clark, base, noise, gain, win):
    row = KNOTS.index(gain)
    data = bytearray(base)
    triggers(data, WNR, WNR_STRIDE)
    examples = [wavelet(x[0]) for x in noise_inputs(noise, gain)]
    scales, blends = [100]*4, [3]*4
    for band in range(4):
        details = [bands[band, 12:-12, 12:-12] for bands, _ in examples]
        refs = [attenuate(x, win.scale[0, band], win.threshold[0, band], win.residual[0, band]) for x in details]
        best = (float("inf"), 100, 3)
        for profile in (40, 55, 75, 100, 135, 185, 250, 350, 475, 600):
            for blend in range(16):
                scales[band], blends[band] = profile, blend
                put_wnr(data, base, row, (scales, blends))
                w = Wnr.clark(clark.command(bytes(data), gain)[-1])
                coeff = w.scale[0, band], w.threshold[0, band], w.residual[0, band]
                loss = np.mean([np.mean((y-attenuate(x, *coeff))**2)/np.mean(x*x)
                                for x, y in zip(details, refs, strict=True)])
                best = min(best, (loss, profile, blend))
        _, scales[band], blends[band] = best
    return scales, blends


def fixture(win, detail, edges, gain):
    win_gain = min(gain, 8)
    # WinCore input is the fixture sensor AG*DG. Icaros still folds ISP DG into
    # its single Sharpen DG input to reproduce the archived S1 tuning values.
    row, raw, packet = win.asf(win_gain)
    _, nr = win.wnr(win_gain)
    a, w = Asf.win(raw, packet), Wnr.win(nr)
    params, white, bm3d = detail.parameters(gain)
    params = sharpen_fields(params)
    gpu = detail.gpu_config(*params)
    cpu = []
    count = 0
    gpu_delta = 0.
    for x in edges:
        exact, fixed = detail.cpu_sharpen(x, params)
        assert exact.tobytes() == icaros_cpu_model(x, fixed).tobytes(), (gain, params)
        count += exact.size*2
        cpu.append(exact)
        gpu_delta = max(gpu_delta, float(np.max(np.abs(exact-icaros_gpu(x, gpu)))))
    assert wnr_output_roles_match(win, win_gain, nr)
    checks = dict(win_gain=win_gain, win_asf_row=row, win_asf_sha256=digest(packet),
                  win_wnr_sha256=digest(nr), cpu_u16_bytes=count, gpu_cpu_max_delta_code=gpu_delta,
                  white_noise_dcc=white, bm3d_config_sha256=digest(bm3d))
    return {"vf": [asf_apply(x, a) for x in edges], "still": cpu}, w, checks


def wnr_output_roles_match(win, gain, packet):
    return all(win.wnr(gain, output)[-1] == packet for output in (2, 3))


def evaluate(clark, source, gain, edges, noise, targets, ref_w):
    hw, _, frame, packet = clark.command(source, gain)
    a, w = Asf.clark(packet), Wnr.clark(packet)
    edge_pred = np.array([halo_and_edge(asf_apply(x, a), x) for x in edges])
    edge_ref = np.array([halo_and_edge(y, x) for y, x in zip(targets, edges, strict=True)])
    noise_pred, noise_ref = [], []
    for field in noise_inputs(noise, gain):
        pred, ref = [], []
        for ch, x in enumerate(field):
            bands, low = wavelet(x)
            pred.append(noise_response(wnr_apply(bands, low, w, ch), x))
            ref.append(noise_response(wnr_apply(bands, low, ref_w, ch), x))
        noise_pred.append(pred)
        noise_ref.append(ref)
    delta = edge_pred-edge_ref
    ndelta = np.array(noise_pred)-np.array(noise_ref)
    return dict(hw_sha256=digest(hw), frame_sha256=digest(frame), packet_sha256=digest(packet),
                edge_reference=edge_ref.tolist(), edge_measured=edge_pred.tolist(),
                edge_mae=np.abs(delta).mean(axis=0).tolist(), edge_bias=delta.mean(axis=0).tolist(),
                noise_reference=np.array(noise_ref).tolist(), noise_measured=np.array(noise_pred).tolist(),
                noise_mae_by_channel=np.abs(ndelta).mean(axis=0).tolist())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stage", choices=("fit", "evaluate"))
    args = parser.parse_args()
    clark, detail = Clark(), Detail()
    core, checks_dcc = kernel_dcc()
    win = WinCore(core)
    edges, noise = scenes(holdout=args.stage == "evaluate")
    originals = {role: load(profile, 0, OUT/"build/v20") for role, profile in ROLES.items()}
    fit_path = OUT/"evidence/fit.json"
    if args.stage == "fit":
        assert originals["fullres_vf"] == originals["still"]
        fit = {role: {"asf": [], "wnr": []} for role in ROLES}
        for g in KNOTS:
            targets, w, _ = fixture(win, detail, edges, g)
            for role, base in originals.items():
                target = targets["still" if role == "still" else "vf"]
                fit[role]["asf"].append(fit_asf(clark, base, edges, target, g))
                wnr = (fit["still"]["wnr"][-1] if role == "fullres_vf" else
                       fit_wnr(clark, base, noise, g, w))
                fit[role]["wnr"].append(wnr)
            print("fit", g*50, flush=True, file=sys.stderr)
            fit_path.write_text(json.dumps(fit, indent=2)+"\n")
        return
    fit = json.loads(fit_path.read_text())
    rows = {"dcc_asf_bytes": checks_dcc["bytes_equal"], "iso": {}}
    for g in GAINS:
        targets, ref_w, checks = fixture(win, detail, edges, g)
        methods = {}
        for role, profile in ROLES.items():
            base = originals[role]
            target = targets["still" if role == "still" else "vf"]
            methods[role] = {}
            for mode in (0, 1, 2):
                source = load(profile, mode, OUT/"build")
                if mode == 2:
                    expected = set_tables(base, **fit[role])
                    assert source == expected, (role, sum(a!=b for a,b in zip(source, expected)))
                methods[role][mode] = evaluate(clark, source, g, edges, noise, target, ref_w)
        rows["iso"][g*50] = dict(replay=checks, methods=methods)
        (OUT/"evidence/residuals.json").write_text(json.dumps(rows, indent=2)+"\n")
        print("evaluate", g*50, flush=True, file=sys.stderr)


if __name__ == "__main__":
    main()
