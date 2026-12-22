from pathlib import Path
w=Path(__file__).resolve().parents[1]
a=w.parents[3]/'android-19/device/msft/talkman/camera'
h=a/'QCamera2/HAL3'
j=w/'build/opencamera/app/src/main/java/net/sourceforge/opencamera'
def edit(p,old,new):
    s=p.read_text()
    assert s.count(old)==1,(p,old)
    p.write_text(s.replace(old,new))
edit(a/'windows_arc/talkman_icarosd.c','    if(prop_on("persist.vendor.camera.talkman.re16.arcbackground")){','''    // Only the HAL-internal, non-native, full RAW session can defer JPEG.
    char native[PROP_VALUE_MAX]={0}, history_mode[PROP_VALUE_MAX]={0};
    __system_property_get("persist.vendor.camera.talkman.re16.nativemodes",native);
    __system_property_get("persist.vendor.camera.talkman.re16.zsl",history_mode);
    if(prop_on("persist.vendor.camera.talkman.re16.arcjpegonce") &&
       prop_on(ARC_HWJPEG_PROP) && prop_on(ARC_WIN1TO1_PROP) && use_analyzer() &&
       prop_on("persist.camera.talkman.windowsarc") && prop_on("persist.camera.talkman.fullraw") &&
       prop_on("persist.camera.talkman.windowsgeometry") &&
       !prop_on("persist.camera.talkman.nativemodes") && (!native[0] || !strcmp(native,"0")) &&
       (!history_mode[0] || !strcmp(history_mode,"0"))) r.height|=64;
    if(prop_on("persist.vendor.camera.talkman.re16.arcbackground")){
     r.height&=~64u;''')
p=h/'QCamera3Channel.cpp'
s=p.read_text()
i=s.index('    char shot[PROPERTY_VALUE_MAX];')
edit(p,'    QCamera3Stream *rawStream = getStreamByIndex(0);',s[i:s.index('    /* Move this back',i)]+'    QCamera3Stream *rawStream = getStreamByIndex(0);')
p=h/'talkman_arc_hal.cpp'
edit(p,'    int fd = (int)syscall(__NR_memfd_create, name, 1u /* MFD_CLOEXEC */);','''    const bool sealable = !strcmp(name,"talkman-arc-raw") &&
        property_get_int32("persist.vendor.camera.talkman.re16.rawfd",0)==1;
    int fd = (int)syscall(__NR_memfd_create, name, sealable ? 3u : 1u);
    if (fd < 0 && sealable) fd = (int)syscall(__NR_memfd_create, name, 1u);''')
edit(p,'    const uint8_t *sy = src, *suv = src + (size_t)sw * sh;', '''    const uint8_t *sy = src, *suv = src + (size_t)sw * sh;
    // Match the E8 input window byte-for-byte, including the last row.
    if (sw==5344 && sh==3744 && rw==4992 && rh==3744 && rx==176 && !ry &&
        t.width==rw && t.height==rh &&
        property_get_int32("persist.vendor.camera.talkman.re16.arcjpegonce",0)==1) {
        for (uint32_t y=0;y<rh;++y)
            memcpy(t.base+t.yOffset+(size_t)y*t.yStride, sy+(size_t)y*sw+rx, rw);
        for (uint32_t y=0;y<rh/2;++y) {
            uint8_t *row=t.base+t.uvOffset+(size_t)y*t.uvStride;
            const uint8_t *uv=suv+(size_t)y*sw+rx;
            if (!t.nv21) memcpy(row,uv,rw);
            else for (uint32_t x=0;x<rw;++x) row[x]=uv[x^1u];
        }
        return;
    }''')
edit(p,'            (scaled && (r.version != TALKMAN_ARC_VERSION || fstat(out, &st) ||','''            ((scaled || property_get_int32("persist.vendor.camera.talkman.re16.arcjpegonce",0)==1)
                        && (r.version != TALKMAN_ARC_VERSION || fstat(out, &st) ||''')
