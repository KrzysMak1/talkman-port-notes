#!/usr/bin/env python3
"""W12 review 3: ARC_SCALER_RETRY must not reuse a sealed packet FD. Compiles the
real cropPacket/retryPacket/writeFully with a small in-memory android.system.Os."""
import subprocess, sys, tempfile
from pathlib import Path
w = Path(__file__).resolve().parents[1]
s = (w / 'build/opencamera/app/src/main/java/net/sourceforge/opencamera/LumiaWindowsArc.java').read_text()

def method(start):
    a = s.index(start)
    return s[a:s.index('\n    }\n', a) + 7]

assert 'retry = retryPacket(src);\n                status = call(retry, out);' in s
assert 'if (retry != null) close(retry);' in s
code = '''import java.nio.*;
import java.util.*;
public class T {
 static class FileDescriptor { byte[] data = new byte[0]; boolean sealed; }
 static class Os {
  static int pread(FileDescriptor f, byte[] b, int off, int n, long at) {
   n = (int) Math.min(n, f.data.length - at); if (n <= 0) return 0;
   System.arraycopy(f.data, (int) at, b, off, n); return n;
  }
  static int pwrite(FileDescriptor f, byte[] b, int off, int n, long at) {
   if (f.sealed) throw new IllegalStateException("EPERM sealed");
   System.arraycopy(b, off, f.data, (int) at, n); return n;
  }
  static void ftruncate(FileDescriptor f, long n) {
   if (f.sealed) throw new IllegalStateException("EPERM sealed");
   f.data = Arrays.copyOf(f.data, (int) n);
  }
 }
 static class Packet {
  FileDescriptor fd; int bytes, camera, width, height, orientation, zslFrame;
  boolean flashFired; float zoom; float[] lensShading;
 }
 static FileDescriptor rawFile(String name) { return new FileDescriptor(); }
''' + method('    private static void writeFully(') + method('    private static Packet cropPacket(') + method('    private static Packet retryPacket(') + '''
 public static void main(String[] args) throws Exception {
  Packet p = new Packet();
  p.width = 8; p.height = 130; p.bytes = 56 + 16 * 130; p.camera = 0; p.orientation = 90; p.zoom = 2f;
  p.zslFrame = 7; p.lensShading = new float[]{1f, 2f}; p.flashFired = true;
  p.fd = new FileDescriptor(); p.fd.data = new byte[p.bytes];
  for (int i = 0; i < p.bytes; i++) p.fd.data[i] = (byte) (i * 13);
  ByteBuffer h = ByteBuffer.wrap(p.fd.data).order(ByteOrder.LITTLE_ENDIAN);
  h.putInt(12, p.height).putInt(36, 16 * p.height);
  p.fd.sealed = true;
  Packet c = retryPacket(p);
  if (c.fd == p.fd || c.fd.sealed) throw new AssertionError("reused sealed fd");
  if (c.bytes != p.bytes || !Arrays.equals(c.fd.data, p.fd.data)) throw new AssertionError("content");
  if (c.width != 8 || c.height != 130 || c.camera != 0 || c.orientation != 90 || c.zoom != 2f
      || !c.flashFired || c.zslFrame != 7 || c.lensShading != p.lensShading) throw new AssertionError("fields");
  Os.pwrite(c.fd, new byte[]{1}, 0, 1, 0);
  System.out.println("PASS scaler retry uses an unsealed copy with the same content and fields");
 }
}
'''
jdk = Path('$PROJECT/narzedzia/jdk17/bin')
with tempfile.TemporaryDirectory() as td:
    t = Path(td)
    (t / 'T.java').write_text(code)
    subprocess.run([jdk / 'javac', '-d', t, t / 'T.java'], check=True)
    subprocess.run([jdk / 'java', '-cp', t, 'T'], check=True)
