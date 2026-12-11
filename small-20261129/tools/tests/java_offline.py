#!/usr/bin/env python3
"""Kompiluje Javę z kopii projektu i uruchamia lokalny zestaw JUnit."""
import os
import subprocess
import shutil
import sys
from tempfile import TemporaryDirectory
from pathlib import Path

out_root = Path(__file__).resolve().parents[1]
root = out_root.parents[1] / 'lumia-camera-app'
it = root / 'opencamera/app/build/intermediates'

def run(check_dir):
    checkout = check_dir / 'app-src'
    app = checkout / 'app'
    src = root / 'opencamera/app/src'
    for source_set in ('main', 'test'):
        shutil.copytree(src / source_set, app / 'src' / source_set, ignore=shutil.ignore_patterns('res'))
    patch = out_root / 'patches/aparat-focus-indicator.patch'
    subprocess.run(['patch', '-p1', '--batch', '-i', patch], cwd=checkout, check=True)
    repo_build = check_dir / 'build-local'
    os.environ['JAVA_TOOL_OPTIONS'] = f'-Duser.home={repo_build}/home -Djava.io.tmpdir={repo_build}/tmp'
    os.environ['TMPDIR'] = str(repo_build / 'tmp')
    (repo_build / 'tmp').mkdir(parents=True, exist_ok=True)
    cache = root / 'gradle-home/caches'
    tr = cache / '8.13/transforms'
    mods = cache / 'modules-2/files-2.1'
    jdk = Path('$PROJECT/narzedzia/jdk17/bin')
    plat = root / 'sdk/platforms/android-36'


    def one(d, pat):
        x = list(Path(d).glob(pat))
        assert len(x) == 1, (d, pat, x)
        return x[0]


    def art(g, n, v):
        return one(mods / g / n / v, f'*/{n}-{v}.jar')


    aars = {j.parents[1].name: j for j in sorted(tr.glob('*/transformed/*/jars/classes.jar'))}
    deps = [plat / 'android.jar', *sorted((plat / 'optional').glob('*.jar')), *aars.values(),
            art('org.jetbrains.kotlin', 'kotlin-stdlib', '1.9.0'), art('androidx.annotation', 'annotation-jvm', '1.8.1'),
            art('androidx.collection', 'collection', '1.1.0'), art('androidx.lifecycle', 'lifecycle-common', '2.6.2'),
            art('androidx.concurrent', 'concurrent-futures', '1.1.0'), art('com.google.guava', 'listenablefuture', '1.0')]
    classes = repo_build / 'javac-classes'
    classes.mkdir(exist_ok=True)
    rjar = it / 'compile_and_runtime_not_namespaced_r_class_jar/release/processReleaseResources/R.jar'
    glib = one(root / 'gradle-home/wrapper/dists/gradle-8.13-bin', '*/gradle-8.13/lib')
    cp = os.pathsep.join(map(str, [classes, rjar, glib / 'junit-4.13.2.jar', glib / 'hamcrest-core-1.3.jar', *deps]))
    sources = sorted((app / 'src/main/java').rglob('*.java'))
    subprocess.run([jdk / 'javac', '-encoding', 'UTF-8', '-source', '17', '-target', '17',
                    '-cp', cp, '-d', classes, *sources], cwd=app, check=True)
    out = repo_build / 'offline-unit-tests'
    out.mkdir(exist_ok=True)
    troot = app / 'src/test/java'
    tests = sorted(troot.rglob('*.java'))
    subprocess.run([jdk / 'javac', '-encoding', 'UTF-8', '-cp', cp, '-d', out, *tests], cwd=app, check=True)
    names = ['.'.join(t.relative_to(troot).with_suffix('').parts) for t in tests]
    focus = 'net.sourceforge.opencamera.LumiaFocusMetricTest'
    rcp = str(out) + os.pathsep + cp
    java = [jdk / 'java', '-Duser.language=en', '-Duser.country=US', '-cp', rcp]
    r1 = subprocess.run(java + ['org.junit.runner.JUnitCore', *[n for n in names if n != focus]], cwd=app)
    r2 = subprocess.run(java + [focus], cwd=app)
    return r1.returncode or r2.returncode


if __name__ == '__main__':
    with TemporaryDirectory(prefix='java-', dir=out_root / 'checks') as directory:
        sys.exit(run(Path(directory)))
