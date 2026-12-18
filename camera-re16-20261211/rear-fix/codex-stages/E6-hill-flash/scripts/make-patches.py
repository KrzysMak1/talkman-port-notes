#!/usr/bin/env python3
"""Regenerates patches/*.patch (orig/ -> tree). Run from the E6 directory."""
import subprocess
A="$WORK/android-19"
K="kernel/mmo/msm8994"; D="device/msft/talkman"
FL=K+"/drivers/media/platform/msm/camera_v2/sensor/flash"
kernel_edit=[K+"/arch/arm64/boot/Makefile",FL+"/Makefile"]
kernel_new=[FL+"/hill.c",FL+"/msm_flash_hill.c",FL+"/msm_flash_hill.h",K+"/drivers/media/platform/msm/camera_v2/msm_flash_sync.h",
 K+"/arch/arm64/boot/dts/mmo/compat/make-talkman-hill-dtb.sh",K+"/arch/arm64/boot/dts/mmo/compat/make-talkman-hill-dtb.py",K+"/Documentation/arm64/talkman-credits.txt"]
vendor_edit=[D+"/BoardConfig.mk",D+"/camera/QCamera2/util/QCameraTorch.cpp",D+"/camera/sensors/imx230_long_exposure/Android.mk",D+"/camera/sensors/imx230_long_exposure/imx230_longexp_wrapper.c",D+"/rootdir/etc/ueventd.talkman.rc"]
vendor_new=[D+"/camera/sensors/hill_flash/Android.mk",D+"/camera/sensors/hill_flash/hill_flash.c"]
def d(edit,new):
    out=""
    for f in edit:
        out+=subprocess.run(["diff","-u","--label","a/android-19/"+f,"--label","b/android-19/"+f,"orig/"+f,A+"/"+f],capture_output=True,text=True).stdout
    for f in new:
        out+=subprocess.run(["diff","-u","--label","/dev/null","--label","b/android-19/"+f,"/dev/null",A+"/"+f],capture_output=True,text=True).stdout
    return out
h1=open("patches/01-kernel-dt-hill-variant.patch").read().split("--- ",1)[0]
h2=open("patches/02-vendor-hill-variant.patch").read().split("--- ",1)[0]
open("patches/01-kernel-dt-hill-variant.patch","w").write(h1+d(kernel_edit,kernel_new))
open("patches/02-vendor-hill-variant.patch","w").write(h2+d(vendor_edit,vendor_new))
