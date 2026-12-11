"""Compare actual ALSA sample alignment; restore every changed mixer control."""
import array
import json
import math
import pathlib
import shlex
import subprocess
import time
import wave

out = pathlib.Path(__file__).resolve().parent / 'audio-hardware-audit/format-alignment'
out.mkdir(mode=0o700)
adb = ['adb', '-s', '<SERIAL>']
mix = '/data/local/tmp/talkman-tinymix'
events = []

def shell(args):
    r = subprocess.run(adb + ['shell', shlex.join(args)], capture_output=True, timeout=20)
    events.append(dict(args=args, rc=r.returncode, output=(r.stdout+r.stderr).decode(errors='replace')))
    r.check_returncode()
    return r.stdout.decode().strip()

items = [('SLIM_0_TX Channels','One'), ('SLIM_0_TX Format','S16_LE'),
         ('SLIM TX7 MUX','DEC10'), ('DEC10 MUX','DMIC3'), ('DEC10 Volume','84'),
         ('AIF1_CAP Mixer SLIM TX7','1'), ('MultiMedia1 Mixer SLIM_0_TX','1'),
         ('TAS2552 Input Channel Mux','Mono'), ('TAS2552 Volume','18'),
         ('TAS2552 Mute','0'), ('QUAT_MI2S_RX Audio Mixer MultiMedia1','1')]
shell(['am','force-stop','org.lineageos.talkmancameraprobe'])
before = {name:shell([mix,'-v',name]) for name,value in items}
(out/'before.json').write_text(json.dumps(before,indent=2))
rows = []
capture = None
try:
    for name,value in items:
        shell([mix,name,value])
    for bits,backend,gain in [(16,'S16_LE',84),(24,'S16_LE',84),
                              (16,'S24_LE',84),(24,'S24_LE',84),
                              (16,'S16_LE',104)]:
        tag = f'fe{bits}-be{backend}-gain{gain}'
        shell([mix,'SLIM_0_TX Format',backend])
        shell([mix,'DEC10 Volume',str(gain)])
        remote = '/data/local/tmp/talkman-'+tag+'.wav'
        capture = subprocess.Popen(adb+['shell',shlex.join([
            '/data/local/tmp/talkman-tinycap',remote,'-D','0','-d','0',
            '-c','1','-r','48000','-b',str(bits),'-T','4'])],
            stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        time.sleep(.8)
        shell(['/data/local/tmp/talkman-tinyplay','/data/local/tmp/talkman-reference-tone.wav','-D','0','-d','0'])
        log,_ = capture.communicate(timeout=10)
        (out/(tag+'.txt')).write_bytes(log)
        if capture.returncode:
            raise RuntimeError('Capture failed: '+tag)
        local = out/(tag+'.wav')
        subprocess.run(adb+['pull',remote,str(local)],capture_output=True,check=True)
        with wave.open(str(local),'rb') as stream:
            width = stream.getsampwidth()
            data = array.array('h' if width==2 else 'i', stream.readframes(stream.getnframes()))
        sample = data[48000:120000]
        mean = sum(sample)/len(sample)
        rms = math.sqrt(sum((x-mean)**2 for x in sample)/len(sample))
        real=imag=weights=0
        for i,x in enumerate(sample):
            w = .5-.5*math.cos(2*math.pi*i/(len(sample)-1))
            real += (x-mean)*w*math.cos(2*math.pi*1000*i/48000)
            imag += (x-mean)*w*math.sin(2*math.pi*1000*i/48000)
            weights += w
        row = dict(tag=tag,bytes_per_sample=width,frames=len(data),
                   min=min(sample),max=max(sample),rms_ac=rms,
                   tone_peak=2*math.hypot(real,imag)/weights,
                   low8_zero_fraction=sum((x&255)==0 for x in sample)/len(sample))
        rows.append(row)
        print(json.dumps(row),flush=True)
finally:
    if capture is not None and capture.poll() is None:
        capture.terminate();capture.wait(timeout=5)
    for name,value in reversed(list(before.items())):
        shell([mix,name,{'On':'1','Off':'0'}.get(value,value)])
    restored = {name:shell([mix,'-v',name]) for name in before}
    (out/'events.json').write_text(json.dumps(events,indent=2))
    (out/'levels.json').write_text(json.dumps(rows,indent=2))
    (out/'restoration.json').write_text(json.dumps(dict(before=before,after=restored,pass_=before==restored),indent=2))
    assert before==restored
print('PASS: all changed mixer values restored')
