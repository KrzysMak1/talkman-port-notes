#!/usr/bin/env python3
"""Compile the two changed translation units against existing Android outputs."""
from pathlib import Path
import shlex
import subprocess
import sys

delivery = Path(__file__).resolve().parents[1]
android = delivery.parents[1] / "android-19"
out = android / "out/soong"
work = delivery / "compile"
work.mkdir(exist_ok=True)
intermediates = out / ".intermediates"

telephony = "frameworks/opt/telephony"
java_source = f"{telephony}/src/java/com/android/internal/telephony/RIL.java"
telephony_classes = intermediates / telephony / "telephony-common/android_common/javac/telephony-common.jar"
shim = "device/msft/talkman/libshims/libaudioclient"
cpp = f"{shim}/libaudioclient_shim.cpp"
ninja = android / "prebuilts/build-tools/linux-x86/bin/ninja"
shim_intermediate = intermediates / shim / "libaudioclient_shim"
object_file = next(shim_intermediate.rglob("libaudioclient_shim.o"))
old_link = next(shim_intermediate.rglob("libaudioclient_shim.so.rsp"))

def run(args):
    subprocess.run(args, cwd=android, check=True)

def ninja_command(target):
    raw = subprocess.check_output(
        [ninja, "-f", "out/combined-lineage_talkman.ninja", "-t", "commands", target.relative_to(android)],
        cwd=android, text=True)
    return raw.splitlines()[-1]

def java_compile():
    boot = cp = None
    with (out / "build.ninja").open() as f:
        for line in f:
            if "javac/telephony-common.jar: g.java.javac" in line:
                break
        for line in f:
            if line.startswith("    bootClasspath = "):
                boot = line.partition(" = ")[2].strip()
            if line.startswith("    classpath = "):
                cp = line.partition(" = ")[2].strip().removeprefix("-classpath ")
                break
    assert boot and cp
    run([android / "prebuilts/jdk/jdk11/linux-x86/bin/javac", *shlex.split(boot),
         "-source", "9", "-target", "9", "-XDstringConcat=inline", "-proc:none", "-classpath",
         f"{cp}:{telephony_classes}", "-d", work / "java", delivery / "src/android-19" / java_source])
    print("PASS javac RIL.java")

def native_compile():
    args = shlex.split(ninja_command(object_file))
    if args[0].startswith("PWD="):
        args.pop(0)
    assert cpp in args and "-o" in args
    args[args.index(cpp)] = str(delivery / "src/android-19" / cpp)
    obj = work / "libaudioclient_shim.o"
    args[args.index("-o") + 1] = str(obj)
    if "-MF" in args:
        args[args.index("-MF") + 1] = str(obj) + ".d"
    for path in [
        android / "system/libbase/include",
        android / "system/libhidl/base/include",
        android / "system/libfmq/base",
        android / "system/libhidl/transport/include",
        android / "system/logging/liblog/include",
        android / "frameworks/av/media/libmediahelper/include",
        *[p for p in (intermediates / "hardware/interfaces").glob(
            "**/*_genc++_headers/gen") if any(part in ("audio", "hidl")
                                               for part in p.relative_to(intermediates).parts)],
        *list((intermediates / "system/libhidl").glob("**/*_genc++_headers/gen")),
    ]:
        args.extend(("-I", str(path)))
    run(args)
    print("PASS clang++ aarch64 libaudioclient_shim.cpp")

    # Use the original linker rule with the freshly compiled object and the added
    # dependencies, taking published binaries from the existing product only.
    link_target = old_link.with_suffix("")
    link = shlex.split(ninja_command(link_target))
    # The ninja rule spells the rsp path relative to the Android tree.
    assert "@" + str(old_link.relative_to(android)) in link
    rsp = work / "link.rsp"
    rsp.write_text(str(obj) + "\n")
    link[link.index("@" + str(old_link.relative_to(android)))] = "@" + str(rsp)
    so = work / "libaudioclient_shim.so"
    link[link.index("-o") + 1] = str(so)
    product_lib = android / "out/target/product/talkman/system/lib64"
    for lib in ("android.hardware.audio@6.0", "libbase", "libhidlbase",
                "liblog", "libmedia_helper", "libutils"):
        link.append(str(product_lib / f"{lib}.so"))
    run(link)
    print("PASS lld aarch64 libaudioclient_shim.so")

if sys.argv[1] == "java":
    java_compile()
else:
    native_compile()
