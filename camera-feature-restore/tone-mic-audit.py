#!/usr/bin/env python3
"""Physical quiet speaker-to-mic test, with exact mixer restoration.

The reference WAV is only played by the physical speaker. It is never mixed
into the recorded file. Recordings remain private local diagnostic artifacts.
"""
import array
import json
import math
import pathlib
import shlex
import subprocess
import time
import wave

root = pathlib.Path(__file__).resolve().parent
out = root / 'audio-hardware-audit' / 'physical-tone'
out.mkdir(mode=0o700)
adb = ['adb', '-s', '<SERIAL>']
mix = '/data/local/tmp/talkman-tinymix'
events, levels = [], []

def shell(args, timeout=20):
    result = subprocess.run(adb + ['shell', shlex.join(args)],
                            capture_output=True, timeout=timeout)
    events.append(dict(args=args, rc=result.returncode,
                       output=(result.stdout + result.stderr).decode(errors='replace')))
    result.check_returncode()
    return result.stdout.decode().strip()

def level(samples):
    mean = sum(samples) / len(samples)
    rms = math.sqrt(sum((v-mean)**2 for v in samples) / len(samples))
    # A Hann-windowed physical1000Hz projection, plus an unrelated1300Hz bin.
    powers = {}
    for frequency in (1000, 1300):
        re = im = weights = 0.0
        for n, value in enumerate(samples):
            weight = 0.5 - 0.5 * math.cos(2*math.pi*n/(len(samples)-1))
            angle = 2*math.pi*frequency*n/48000
            re += (value-mean)*weight*math.cos(angle)
            im += (value-mean)*weight*math.sin(angle)
            weights += weight
        powers[str(frequency)] = 2*math.hypot(re, im)/weights
    return dict(rms_ac=rms, min=min(samples), max=max(samples),
                dbfs_ac=20*math.log10(max(rms, 1e-12)/32768),
                projected_peak_amplitude=powers)

with wave.open(str(out / 'reference-speaker-only.wav'), 'wb') as stream:
    stream.setnchannels(2)
    stream.setsampwidth(2)
    stream.setframerate(48000)
    samples = array.array('h')
    for n in range(96000):
        # -36dBFS, short click-free ramp, conservative verified TAS gain18.
        ramp = min(1.0, n/2400, (95999-n)/2400)
        value = round(519*ramp*math.sin(2*math.pi*1000*n/48000))
        samples.extend((value, value))
    stream.writeframes(samples.tobytes())
subprocess.run(adb + ['push', str(out/'reference-speaker-only.wav'),
                     '/data/local/tmp/talkman-reference-tone.wav'], check=True, capture_output=True)
subprocess.run(adb + ['push', str(root.parent/'android/out/target/product/talkman/system/bin/tinyplay'),
                     '/data/local/tmp/talkman-tinyplay'], check=True, capture_output=True)
shell(['chmod', '755', '/data/local/tmp/talkman-tinyplay'])
shell(['am', 'force-stop', 'org.lineageos.talkmancameraprobe'])

for source, dec in [('ADC1', 6), ('ADC2', 5), ('ADC3', 4), ('ADC4', 3), ('DMIC1', 7), ('DMIC3', 10)]:
    items = [
        ('SLIM_0_TX Channels', 'One'), ('SLIM TX7 MUX', 'DEC'+str(dec)),
        ('DEC'+str(dec)+' MUX', source), ('DEC'+str(dec)+' Volume', '84'),
        ('AIF1_CAP Mixer SLIM TX7', '1'), ('MultiMedia1 Mixer SLIM_0_TX', '1'),
        ('TAS2552 Input Channel Mux', 'Mono'), ('TAS2552 Volume', '18'),
        ('TAS2552 Mute', '0'), ('QUAT_MI2S_RX Audio Mixer MultiMedia1', '1'),
    ]
    if source.startswith('ADC'):
        items.insert(3, (source+' Volume', '19'))
    before = {name:shell([mix, '-v', name]) for name, value in items}
    (out/(source+'-before.json')).write_text(json.dumps(before, indent=2))
    capture = None
    try:
        for name, value in items:
            shell([mix, name, value])
        remote = '/data/local/tmp/talkman-physical-'+source+'.wav'
        args = ['/data/local/tmp/talkman-tinycap', remote, '-D', '0', '-d', '0',
                '-c', '1', '-r', '48000', '-b', '16', '-T', '4']
        capture = subprocess.Popen(adb + ['shell', shlex.join(args)],
                                   stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        time.sleep(0.8)
        shell(['/data/local/tmp/talkman-tinyplay', '/data/local/tmp/talkman-reference-tone.wav',
               '-D', '0', '-d', '0'])
        output, _ = capture.communicate(timeout=10)
        (out/(source+'-capture.txt')).write_bytes(output)
        if capture.returncode:
            raise RuntimeError('Hardware capture failed: '+source)
        local = out/(source+'.wav')
        subprocess.run(adb + ['pull', remote, str(local)], check=True, capture_output=True)
        with wave.open(str(local), 'rb') as stream:
            assert stream.getframerate()==48000 and stream.getsampwidth()==2
            recorded = array.array('h', stream.readframes(stream.getnframes()))
        row = dict(source=source, frames=len(recorded),
                   before=level(recorded[16800:31200]),
                   during=level(recorded[48000:120000]),
                   after=level(recorded[153600:177600]))
        levels.append(row)
        print(json.dumps(row), flush=True)
    finally:
        if capture is not None and capture.poll() is None:
            capture.terminate()
            capture.wait(timeout=5)
        for name, value in reversed(list(before.items())):
            shell([mix, name, {'On':'1', 'Off':'0'}.get(value, value)])
        (out/'events.json').write_text(json.dumps(events, indent=2))
        (out/'levels.json').write_text(json.dumps(levels, indent=2))
print('PASS: all explicitly changed mixer values restored')
