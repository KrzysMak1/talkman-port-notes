"""Pixel-stage array models. CPP spatial arithmetic is an explicit hypothesis."""
from dataclasses import dataclass
import math
import sys

import numpy as np
from replay_registers import WORK, unpack

sys.path.insert(0, str(WORK / "camera-re7-20261203/abkit"))
from ab_kit import slanted_edge


def round_signed(values):
    return np.copysign(np.floor(np.abs(values) + 0.5), values)


def shift(image, dy, dx):
    y = np.clip(np.arange(image.shape[0]) + dy, 0, image.shape[0] - 1)
    x = np.clip(np.arange(image.shape[1]) + dx, 0, image.shape[1] - 1)
    return image[y[:, None], x]


def window_sum(image, radius):
    vertical = sum((shift(image, dy, 0) for dy in range(-radius, radius+1)))
    return sum((shift(vertical, 0, dx) for dx in range(-radius, radius+1)))


def soft_threshold(value, threshold):
    return value - np.clip(value, -threshold, threshold)


def icaros_gpu(luma, constants):
    """Scalar texture math for H 5c17… and V 7174… on float Lab-L.

    One texel per dx/dy, clamp-to-edge and a floating intermediate target.
    No claim about DXBC vs GLSL FMA or render-target precision on Adreno.
    """
    x = np.asarray(luma, dtype=np.float32) / np.float32(255)
    sum3 = window_sum(x, 1) - x
    sum5 = (window_sum(x, 2) - x) * np.float32(0.333333343)
    t = np.float32(constants["KThreshold"])
    y = (
        soft_threshold(8*x-sum3, t)*np.float32(constants["KPower3x3"]) +
        soft_threshold(8*x-sum5, t)*np.float32(constants["KPower5x5"]) +
        soft_threshold(sum3-sum5, t)*np.float32(constants["KPower5o3"])
    )
    return 255 * np.clip(x + np.clip(y, -constants["KMaxDiff"], constants["KMaxDiff"]), 0, 1)


def icaros_gpu_white_noise(luma, constants):
    """Float texture model of 727f1f8a6f40e11f, with one-texel coordinates."""
    x = np.asarray(luma, dtype=np.float32) / np.float32(255)
    center = np.zeros_like(x)
    neighbors = np.zeros_like(x)
    threshold = np.float32(constants["KThreshold"])
    for dy, dx in ((1, 0), (0, 1), (1, 1), (1, -1)):
        contrast = abs(x - shift(x, 2*dy, 2*dx)) + abs(x - shift(x, -2*dy, -2*dx))
        w = np.maximum(threshold - contrast, np.float32(1/65535))
        center += w
        neighbors += w * (shift(x, dy, dx) + shift(x, -dy, -dx))
    multiplier = np.float32(constants["KWeiMul"])
    weight = center * multiplier
    center = (np.maximum(weight - np.float32(constants["KThreshold2"]), 0) *
              np.float32(constants["KCenterWei"]) + weight * multiplier)
    return 255 * np.clip((neighbors + center*x) / (weight + center), 0, 1)


def icaros_cpu_model(luma, fixed, bits=12):
    """Integer translation of CPU Sharpen for the tested unsigned input range."""
    w3, w5, wx = unpack(fixed, "3h", 0)
    limit, nlimit, threshold, nthreshold, middle, high = unpack(fixed, "6h", 8)
    reciprocal, = unpack(fixed, "I", 24)
    assert (nlimit, nthreshold, middle, high, reciprocal) == (-limit, -threshold, 8, (1 << bits)-1, 0x5555)
    x = np.rint(np.clip(luma, 0, 255) * high / 255).astype(np.int32)
    padded = np.pad(x, ((2, 2), (0, 0)), mode="reflect")
    # Same horizontal halo as the original wrapper. The vertical sums are
    # already available when the wrapper extends them by reflection.
    rows3 = padded[1:-3] + padded[2:-2] + padded[3:-1]
    rows5 = sum(padded[i:i+x.shape[0]] for i in range(5))
    a = np.pad(rows3, ((0, 0), (1, 1)), mode="reflect")
    b = np.pad(rows5, ((0, 0), (2, 2)), mode="reflect")
    width = x.shape[1]
    sum3 = sum(a[:, i:i+width] for i in range(3)) - x
    sum5 = ((sum(b[:, i:i+width] for i in range(5)) - x) * reciprocal + 32768) >> 16
    value = (w3 * soft_threshold(8*x-sum3, threshold) +
             w5 * soft_threshold(8*x-sum5, threshold) +
             wx * soft_threshold(sum3-sum5, threshold) + 8192) >> 14
    y = np.clip(x + np.clip(value, -limit, limit), 0, high)
    return y.astype(np.float32) * (255 / high)


def signed(values, bits):
    half = 1 << (bits - 1)
    return (np.asarray(values, dtype=np.int32) & (half*2 - 1) ^ half) - half


@dataclass
class Asf:
    kernels: np.ndarray
    gain: np.ndarray
    soft: np.ndarray
    lower: int
    upper: int

    @classmethod
    def win(cls, raw, packet):
        kernels = np.array([unpack(raw, "25h", o) for o in (0x44, 0x76, 0xa8, 0xda)])
        for kernel, offset in zip(kernels, (0x2c, 0x5e, 0x90, 0xc2), strict=True):
            encoded = np.array(unpack(packet, "25H", offset))
            assert np.all(encoded & 0x3ff == kernel & 0x3ff)
        return cls(kernels, np.frombuffer(packet[0x348:0x448], "u1"),
                   np.frombuffer(packet[0x248:0x348], "u1"), *unpack(packet, "2h", 0x12))

    @classmethod
    def clark(cls, packet):
        groups = [signed(unpack(packet, "25H", i), 12) for i in (0x650, 0x684, 0x6b8, 0x6ec)]
        clip, = unpack(packet, "I", 0x63c)
        lower, upper = signed((clip, clip >> 9), 9)
        return cls(np.array(groups), np.frombuffer(packet[0x22c:0x32c], "u1"),
                   np.frombuffer(packet[0x12c:0x22c], "u1"), lower, upper)


def full_kernel(values, derivative=False):
    """Expand a quadrant, reflecting from its last row and column.

    Use opposite signs across the derivative axis of the classifier. For all
    kernels subtract DC from the center. Native CPP direction, symmetry and
    coefficient binary point must be validated on a buffer from the device.
    """
    quadrant = np.asarray(values, dtype=np.float32).reshape(5, 5)
    full = np.concatenate((quadrant, quadrant[:, -2::-1]), axis=1)
    bottom = full[-2::-1] * (-1 if derivative else 1)
    full = np.concatenate((full, bottom))
    full[4, 4] -= full.sum()
    return full / 1024


def correlate(image, coefficients):
    total = np.zeros_like(image, dtype=np.float32)
    for y, x in zip(*np.nonzero(coefficients)):
        total += coefficients[y, x] * shift(image, y-4, x-4)
    return total


def asf_features(image, kernels):
    # Evaluate the two filter groups and their transposes. Weight by a
    # normalized local response to the first group in each pair.
    responses = []
    detail = []
    for classifier, sharpener in zip(kernels[:2], kernels[2:], strict=True):
        a, b = full_kernel(classifier, True), full_kernel(sharpener)
        for ac, bc in ((a, b), (a.T, b.T)):
            responses.append(np.abs(correlate(image, ac)))
            detail.append(correlate(image, bc))
    responses = np.asarray(responses)
    peak = np.rint(responses.max(axis=0)).astype(int).clip(0, 255)
    weighted = (np.asarray(detail)*responses).sum(axis=0) / np.maximum(responses.sum(axis=0), 1e-6)
    return peak, weighted


def asf_apply(image, config, features=None):
    idx, detail = asf_features(image, config.kernels) if features is None else features
    correction = detail * (config.gain[idx] / 32.) * (1. - config.soft[idx] / 255.)
    limited = np.clip(round_signed(correction), config.lower, config.upper)
    return np.clip(image + limited, 0, 255)


@dataclass
class Wnr:
    scale: np.ndarray
    threshold: np.ndarray
    residual: np.ndarray

    @classmethod
    def win(cls, packet):
        return cls(np.array(unpack(packet, "12I", 4)).reshape(3, 4)/1024,
                   np.array(unpack(packet, "15H", 0x34)).reshape(3, 5)[:, :4]/16,
                   np.frombuffer(packet[0x52:0x61], "u1").reshape(3, 5)[:, :4]/16)

    @classmethod
    def clark(cls, packet):
        scale = np.array([unpack(packet, "4I", 0x558+c*0x54) for c in range(3)])
        packed = np.array([unpack(packet, "4I", 0x568+c*0x54) for c in range(3)])
        return cls(scale/1024, ((packed >> 8) & 4095)/16, (packed & 31)/16)


def wavelet(image):
    """Four stationary bands from [1 2 1]/4 with symmetric taps."""
    low = image
    bands = []
    for step in (1, 2, 4, 8):
        x = (shift(low, 0, -step) + 2*low + shift(low, 0, step)) / 4
        smooth = (shift(x, -step, 0) + 2*x + shift(x, step, 0)) / 4
        bands.append(low - smooth)
        low = smooth
    return np.asarray(bands), low


def attenuate(detail, softness, threshold, weight):
    bilateral = np.exp(-0.5 * (softness * detail)**2)
    return detail - np.clip(detail, -threshold, threshold) * (1. - weight) * bilateral


def wnr_apply(bands, low, config, channel):
    weights = (v[channel, :, None, None] for v in (config.scale, config.threshold, config.residual))
    return np.clip(low + attenuate(bands, *weights).sum(axis=0), 0, 255)


def make_edge(degrees, contrast, blur, phase=0., horizontal=False, n=96):
    r, c = np.mgrid[:n, :n]
    slope = math.tan(math.radians(degrees))
    d = (c - (n-1)/2 - slope*(r-(n-1)/2) - phase) / math.hypot(1, slope)
    # Gaussian optical step (pre-ISP) without a SciPy dependency.
    erf = np.vectorize(math.erf, otypes=[float])
    edge = (128 + contrast/2 * erf(d / (np.sqrt(2) * blur))).astype(np.float32)
    return edge.T.copy() if horizontal else edge


def edge_metrics(image):
    context = image[8:-8, 8:-8]
    m = slanted_edge(context / 255)
    return np.array([m["MTF50_cykl_px"] if m["MTF50_cykl_px"] is not None else .5, m["overshoot_pct"], m["undershoot_pct"]])


def noise_metrics(image, original):
    y = image[12:-12, 12:-12]
    x = original[12:-12, 12:-12]
    return np.std(y) / np.std(x)
