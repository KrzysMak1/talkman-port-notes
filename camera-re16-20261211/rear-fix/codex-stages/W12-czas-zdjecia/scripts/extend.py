from pathlib import Path
w=Path(__file__).resolve().parents[1]
s=(w.parent/'W9-czas-analyzer/tests/profile_arc.py').read_text()
s=s.replace("mode = sys.argv[1]",'''mode = sys.argv[1]
cache=stage/'build'/('gl-test-'+sys.argv[3] if len(sys.argv)>3 else 'gl-test')
cache.mkdir(exist_ok=True)
binary=n5.camera/'rom/talkman-icaros-worker'
def dest(name):
    assert name.startswith(b'/data/vendor/camera/arc-gl-')
    return cache/Path(name.decode()).name
''').replace('        self.job = 0','''        self.job = 0
        self.gl.sigs.update(glProgramBinary=['i','i','p*','i'],glGetProgramBinary=['i','i','p*','p*','p*'],glProgramParameteri=['i','i','i'])
        self.restored=0
        self.inflight=0
        self.overlap=0''').replace("        if mode.endswith('daemon'):\n            if n=='poll':",'''        if n=='glGetString': return self.store(self.gl.gl.glGetString(a))
        if n=='glProgramBinary': self.restored+=1
        if n=='open' and self.string(a)==b'/proc/self/exe':
            self.status_fds[103]=binary.open('rb')
            return 103
        if n=='open' and self.string(a).startswith(b'/data/vendor/camera/'):
            fn=dest(self.string(a))
            if not (b&1) and not fn.exists(): return -1
            self.status_fds[104]=fn.open('wb' if b&1 else 'rb')
            return 104
        if n=='write' and a==104:return self.status_fds[a].write(self.memory[b:b+c])
        if n=='unlink':
            dest(self.string(a)).unlink(missing_ok=True)
            return 0
        if n=='rename':
            dest(self.string(a)).replace(dest(self.string(b)))
            return 0
        if n=='close' and a in (103,104):
            self.status_fds.pop(a).close()
            return 0
        if mode.endswith('daemon'):
            if n=='poll':''').replace('            self.draws.append','''            if self.inflight: self.overlap+=1
            self.draws.append''').replace("        elif n=='glReadPixels': self.reads.append((a,b,c,d))","""        elif n=='glReadPixels':
            self.reads.append((a,b,c,d))
            self.inflight+=1
        elif n=='glMapBufferRange': self.inflight-=1""")
s=s.replace('if warm: env',"""if 'w12' in mode:
    for name in ('arcpbo','shottime','rawfd','arccache'): env[('W12_'+name).encode()]=b'1'
if warm: env""").replace('    assert w.links==({0:22} if warm else {1:22}),w.links',"""    print('restored',w.restored,'draws between read and map',w.overlap)
    assert w.inflight==0
    if 'w12' in mode:
        assert w.restored==int(sys.argv[4])
        assert sum(w.links.values())==22-w.restored
        assert w.count['glFlush']>=47
        assert any('borrowed=1' in x for x in w.logs)
    else: assert w.links==({0:22} if warm else {1:22}),w.links""")
(w/'tests/profile_arc.py').write_text(s)
