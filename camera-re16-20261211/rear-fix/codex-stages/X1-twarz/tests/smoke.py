import sys, time, pathlib, struct
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from elfrun import Daemon, W
front = int(sys.argv[1]); binary = sys.argv[2]; n = int(sys.argv[3])
data = (W / f'camera-original-aec-actuation-20261108/requests-{front}.bin').read_bytes()
replies = []
def script():
    yield ('connect', 0)
    for i in range(n):
        r = yield ('send', 0, data[i*128760:(i+1)*128760])
        replies.append(r) if r is not None else None
    r = yield ('close', 0)
def gen():
    yield ('connect', 0)
    for i in range(n):
        r = yield ('send', 0, data[i*128760:(i+1)*128760])
        replies.append(r)
    yield ('close', 0)
t = time.time()
d = Daemon(binary, front)
d.run(gen())
native = (W / f'camera-original-aec-actuation-20261108/replies-{front}.bin').read_bytes()
print('time', time.time() - t, 'replies', len(replies), [len(r) for r in replies[:3]], 'native', len(native), len(data)//128760)
for tag, m in d.logs[:6]: print(tag, m[:200])
print([replies[i][32:276] == native[i*280+32:i*280+276] for i in range(len(replies))])
for i in range(len(replies)):
    a, b = replies[i], native[i*280:(i+1)*280]
    print(i, struct.unpack_from('<8I', a, 0)[:8], [j for j in range(280) if a[j] != b[j]][:40])
