"""One real N5b --batch, alternating packets and matching LSC vs cold F1b."""
import hashlib
from pathlib import Path
import re
import sys
import tempfile

stage = Path(__file__).resolve().parent
sys.path.insert(0, str(stage.parents[1] / 'neon-tuning/N5-worker-zsl/tests'))
import test_persistent_worker_emu as emu
from fixtures import other, gain_map, dng_pixels


class Series(emu.PersistentEmuWorker):
    def call(self, n, a, b, c, d):
        if n == 'fopen' and self.string(a) in self.batch_args:
            self.files[b'lsc'] = self.files[b'grid-' + self.string(a)]
        return super().call(n, a, b, c, d)


def run(front):
    elf = emu.camera / 'rom/talkman-icaros-worker'
    digest = hashlib.sha256(elf.read_bytes()).hexdigest()
    print('ELF', digest)
    assert digest == '24a467b1ff5edcf9419242319f1aa87a34398c276e4ebb6cb1e6839a4e2abd1a'
    env = {b'TALKMAN_VCOMP_THREADS': b'1', b'TALKMAN_ARC_INPUTS': b'1',
           b'TALKMAN_ISP_DG_Q8': b'256', b'TALKMAN_D3D11_TRACE': b'0',
           b'TALKMAN_ARC_WIN_3A': b'1', b'TALKMAN_ARC_LSC_FD': b'11'}
    files = {b'icaros': (emu.vendor / 'windows-icaros-mapped.bin').read_bytes(),
             b'crt': (emu.vendor / 'windows-crt-mapped.bin').read_bytes()}
    if front:
        names = [b'FA', b'FB', b'FA']
        files.update({b'dcc': (emu.vendor / 'windows-front.dcc').read_bytes(),
                      b'nvm': (emu.work / 'camera-lsc-20261105/private/front-owner-parsed-nvm.bin').read_bytes(),
                      b'factory': (emu.vendor / 'windows-factory-front.bin').read_bytes()})
        fa = emu.scene / 'FA-przod-wszystko'
        files[b'FA'] = (fa / 'arc-dump-front.packet').read_bytes()
        other(emu.scene, files, env, emu.work, emu.vendor, 'FB')
        files[b'FB'] = files.pop(b'packet')
        for key, dng in [(b'FA', fa / 'IMG_20261217_185646.dng'),
                         (b'FB', emu.scene / 'FB-przod-bez-nowych/IMG_20261217_185822.dng')]:
            assert dng_pixels(dng) == files[key][56:]
            files[b'grid-' + key] = gain_map(dng).tobytes()
        assert files[b'FA'][56:] != files[b'FB'][56:]
    else:
        names = [b'A', b'A']
        other(emu.scene, files, env, emu.work, emu.vendor, 'A')
        files[b'A'] = files.pop(b'packet')
        files[b'grid-A'] = files.pop(b'lsc')
    with tempfile.TemporaryDirectory() as td:
        out = Path(td)
        worker = Series(elf, out, files, env, names)
        assert worker.run() == 0
        def rows(prefix):
            return [dict(re.findall(r'(\w+)=(\d+)', line)) for line in worker.logs
                    if line.startswith(prefix + ' ')]
        ready = rows('RE16_ARC_WORKER_READY')[0]
        jobs = rows('BATCH_JOB')
        assert len(jobs) == len(names) and int(ready['compiles']) == 30
        print('init_us_with_pe_calib', sum(int(ready[k]) for k in ('pe_us', 'calib_us', 'init_us')))
        for i, (name, job) in enumerate(zip(names, jobs), 1):
            ref = emu.f1b / (name.decode() + ('-fixed' if front else ''))
            nv = (out / f'job{i}/frame0-output0.bin').read_bytes()
            assert nv == (ref / 'frame0-output0.bin').read_bytes(), (name, i)
            assert int(job['index']) == i and int(job['status']) == int(job['compiles']) == 0
            assert int(job['links']) == (22 if i == 1 else 0)
            print('PASS NV12', i, name.decode(), hashlib.sha256(nv).hexdigest(),
                  'grid', hashlib.sha256(files[b'grid-' + name]).hexdigest()[:16])
        assert int(jobs[-1]['live_bytes']) <= int(jobs[0]['live_bytes']) + 4096
        assert int(rows('PERSISTENT_WORKER_BATCH_DONE')[0]['live_bytes_at_exit']) <= 4096


if __name__ == '__main__':
    assert sys.argv[1:] in (['front'], ['rear'])
    run(sys.argv[1] == 'front')
