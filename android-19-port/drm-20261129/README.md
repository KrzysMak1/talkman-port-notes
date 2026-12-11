# WvCheck

Diagnostyka DRM na Androidzie 12L uruchamiana z konta `shell`, bez APK.

```sh
./build.sh
adb push out/wvcheck.dex /data/local/tmp/
adb shell CLASSPATH=/data/local/tmp/wvcheck.dex app_process /system/bin WvCheck
```

Każdy krok ma limit 15 s. Po przekroczeniu limitu program wypisuje `result=TIMEOUT`, kontynuuje sprawdzanie i kończy się z kodem `2`.
