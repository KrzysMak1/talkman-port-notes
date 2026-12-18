"""Compile the app patch and run its existing tests with the cached SDK and dependencies."""
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

here = Path(__file__).resolve().parent
work = here.parents[2]
repo = work / "publish-prep/repos/talkman_camera_app"
kit = work / "lumia-camera-app"
jdk = Path(os.environ["JAVA_HOME"]) / "bin"
cache = kit / "gradle-home/caches"
sdk = kit / "sdk/platforms/android-36"
gradle = next((kit / "gradle-home/wrapper/dists/gradle-8.13-bin").glob("*/gradle-8.13/lib"))
baseline = kit / "opencamera/app/build/offline-9647"
jars = [sdk / "android.jar", baseline / "library-r.jar", *sorted((sdk / "optional").glob("*.jar"))]
jars += list({p.parents[1].name: p for p in sorted(
    cache.glob("8.13/transforms/*/transformed/*/jars/classes.jar"))}.values())
for dependency in (
    "org.jetbrains.kotlin/kotlin-stdlib/1.9.0",
    "androidx.annotation/annotation-jvm/1.8.1",
    "androidx.collection/collection/1.1.0",
    "androidx.lifecycle/lifecycle-common/2.6.2",
    "androidx.concurrent/concurrent-futures/1.1.0",
    "com.google.guava/listenablefuture/1.0",
):
    jars.append(next((cache / "modules-2/files-2.1" / dependency).glob("*/*.jar")))

with tempfile.TemporaryDirectory(prefix="talkman-scene-check-") as directory:
    staged = Path(directory)
    app = staged / "app"
    shutil.copytree(repo / "app/src", app / "src")
    with (here / "talkman_camera_app-scene-fixes.patch").open("rb") as patch:
        subprocess.run(["patch", "-p1"], stdin=patch, cwd=staged, check=True)
    classes = staged / "classes"
    sources = sorted((app / "src/main/java").rglob("*.java"))
    sources += sorted((baseline / "generated").rglob("*.java"))
    argsfile = staged / "sources.args"
    argsfile.write_text("\n".join(f'"{p}"' for p in sources))
    compile_cp = os.pathsep.join(map(str, jars))
    subprocess.run([jdk / "javac", "-encoding", "UTF-8", "-cp", compile_cp,
                    "-d", classes, "@" + str(argsfile)], check=True)
    print("PASS javac: all app sources", flush=True)

    test_cp = os.pathsep.join(map(str, [classes, gradle / "junit-4.13.2.jar",
                                      gradle / "hamcrest-core-1.3.jar", *jars]))
    test_root = app / "src/test/java"
    tests = sorted(test_root.rglob("*.java"))
    subprocess.run([jdk / "javac", "-encoding", "UTF-8", "-cp", test_cp,
                    "-d", classes, *tests], check=True)

    focus = "net.sourceforge.opencamera.LumiaFocusMetricTest"
    subprocess.run([jdk / "java", "-ea", "-cp", test_cp, focus], cwd=app, check=True)
    names = [".".join(p.relative_to(test_root).with_suffix("").parts) for p in tests]
    subprocess.run([jdk / "java", "-cp", test_cp, "org.junit.runner.JUnitCore",
                    *(name for name in names if name != focus)], cwd=app, check=True)
