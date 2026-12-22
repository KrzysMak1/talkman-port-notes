from pathlib import Path
w=Path(__file__).resolve().parents[1]
src=Path('build/opencamera/app/src/main/java/net/sourceforge/opencamera')
def edit(name,changes):
    p=src/(name+'.java')
    s=(w.parent/'W11-luki-dalej'/p).read_text()
    for a,b,*count in changes:
        assert s.count(a)==(count or [1])[0], (a,s.count(a))
        s=s.replace(a,b)
    (w/p).write_text(s)
edit('LumiaWindowsArc',[
('    private static long serial;', '''    private static long serial;
    // v6 height, populated off the UI thread by the signed client's existing query.
    private static volatile int timingFlags;
    static boolean backgroundEnabled() { return (timingFlags & 8)!=0; }
    public static boolean fastShot() { return (timingFlags & 2)!=0; }
    public static boolean timing() { return (timingFlags & 1)!=0; }
    public static void mark(String stage) {
        if (timing()) Log.i(TAG, "RE16_SHOT_TIME stage="+stage+" us="+System.nanoTime()/1000);
    }
    static boolean tagged(byte[] data) { return jpegs.containsKey(data); }
    static void discard(byte[] data) {
        synchronized(lock) {
            Long id=jpegs.remove(data);
            if (id!=null) { close(packets.remove(id)); close(noFlash.remove(id)); }
        }
    }
    static int backgroundLimit() {
        if (!backgroundEnabled()) return 0;
        int bits=queryWindowsFeatures();
        return (bits >>> 12) & 3;
    }
    private static FileDescriptor rawFile(String name) throws Exception {
        if ((timingFlags & 4)!=0) {
            try { return Os.memfd_create(name, 3); } // CLOEXEC | ALLOW_SEALING
            catch (android.system.ErrnoException ignored) {}
        }
        return Os.memfd_create(name, 1);
    }'''),
('            int features = queryWindowsFeatures();','            int features = queryWindowsFeatures();\n            timingFlags = (features >>> 8) & 15;',2),
('((r.getInt(20) & ARC_V6_WIDTH_MASK) << 1);','((r.getInt(20) & ARC_V6_WIDTH_MASK) << 1)\n                    | ((r.getInt(24) & 63) << 8);'),
('Os.memfd_create("lumia-arc-raw", 1 /* MFD_CLOEXEC */)','rawFile("lumia-arc-raw")'),
('Os.memfd_create("lumia-arc-raw169", 1)','rawFile("lumia-arc-raw169")'),
('            Log.i(TAG, "ARC_APPLIED capture=', '            mark("jpeg_arc");\n            Log.i(TAG, "ARC_APPLIED capture='),
('    public static byte[] process(Context context, byte[] jpeg)', '''    private static final Object renderLock = new Object();
    public static byte[] process(Context context, byte[] jpeg) {
        synchronized (renderLock) { return renderOne(context,jpeg); }
    }
    private static byte[] renderOne(Context context, byte[] jpeg)''')])
edit('lumiaui/WinSettingsActivity',[
('        String zsl = net.', '''        panel.toggle("Szybkie zdjęcie", "Pomiń ponowne ostrzenie przy stabilnym AF i AE bez lampy",
                WinSettingsView.CONTROL_GAP, prefs.getBoolean("lumia_fastshot", false),
                on(), off(), (button, enabled) -> prefs.edit().putBoolean("lumia_fastshot", enabled).apply());
        String zsl = net.''')])
edit('cameracontroller/CameraController2',[
('    // W10. Keep the framework', '''    // A single, recent result, never AF and AE from different frames.
    private volatile long fastFocusedNs;
    static boolean stableForStill(Integer af, Integer ae, Integer mode, Integer flash, Integer aeMode) {
        return af != null && ae != null && mode != null && flash != null && aeMode != null
                && mode == CaptureResult.CONTROL_AF_MODE_CONTINUOUS_PICTURE
                && flash == CaptureResult.FLASH_MODE_OFF && aeMode == CaptureResult.CONTROL_AE_MODE_ON
                && (af == CaptureResult.CONTROL_AF_STATE_PASSIVE_FOCUSED || af == CaptureResult.CONTROL_AF_STATE_FOCUSED_LOCKED)
                && (ae == CaptureResult.CONTROL_AE_STATE_CONVERGED || ae == CaptureResult.CONTROL_AE_STATE_LOCKED);
    }

    public boolean skipStableAf() {
        long age = System.nanoTime()-fastFocusedNs;
        return age >= 0 && age <= 250000000L && fastFocusedNs != 0
                && "talkman".equals(Build.DEVICE) && "0".equals(cameraIdS)
                && !previewIsVideoMode && sessionType == SessionType.SESSIONTYPE_NORMAL
                && state == STATE_NORMAL && !camera_settings.has_iso && !fake_precapture_torch_performed
                && burst_type == BurstType.BURSTTYPE_NONE && !lumia_auto_hdr_capture
                && "flash_off".equals(camera_settings.flash_value)
                && (LumiaWindowsArc.fastShot() || android.preference.PreferenceManager
                    .getDefaultSharedPreferences(context).getBoolean("lumia_fastshot", false));
    }

    // W10. Keep the framework'''),
('            last_process_frame_number = result.getFrameNumber();','''            last_process_frame_number = result.getFrameNumber();
            fastFocusedNs = stableForStill(result.get(CaptureResult.CONTROL_AF_STATE),
                    result.get(CaptureResult.CONTROL_AE_STATE), result.get(CaptureResult.CONTROL_AF_MODE),
                    request.get(CaptureRequest.FLASH_MODE), request.get(CaptureRequest.CONTROL_AE_MODE))
                    && Integer.valueOf(CaptureRequest.CONTROL_CAPTURE_INTENT_PREVIEW).equals(
                        request.get(CaptureRequest.CONTROL_CAPTURE_INTENT)) ? System.nanoTime() : 0;'''),
('        if( call_takePictureAfterPrecapture ) {','''        LumiaWindowsArc.mark(call_takePictureAfterPrecapture ? "ae_decision_skip" :
                call_runFakePrecapture ? "ae_decision_fake" : "ae_decision_run");
        if( call_takePictureAfterPrecapture ) {'''),
('net.sourceforge.opencamera.LumiaLivingImage.markShutter();\n                                    captureSession.capture(capture', 'net.sourceforge.opencamera.LumiaLivingImage.markShutter();\n                                    LumiaWindowsArc.mark("request");\n                                    captureSession.capture(capture'),
('net.sourceforge.opencamera.LumiaLivingImage.markShutter();\n                            captureSession.capture(capture','net.sourceforge.opencamera.LumiaLivingImage.markShutter();\n                            LumiaWindowsArc.mark("request");\n                            captureSession.capture(capture')])
edit('preview/Preview',[
('        final long pressNs = System.nanoTime();','        final long pressNs = System.nanoTime();\n        LumiaWindowsArc.mark("press");'),
('        if( autofocus_in_continuous_mode ) {\n            if( MyDebug.LOG )\n                Log.d(TAG, "continuous mode where user touched to focus");','''        boolean fast = !is_video && !continuous_fast_burst && !autofocus_in_continuous_mode
                && focus_success != FOCUS_WAITING && camera_controller instanceof CameraController2
                && camera_controller.focusIsContinuous() && ((CameraController2)camera_controller).skipStableAf()
                && applicationInterface instanceof net.sourceforge.opencamera.MyApplicationInterface
                && ((net.sourceforge.opencamera.MyApplicationInterface)applicationInterface).getPhotoMode()
                    == net.sourceforge.opencamera.MyApplicationInterface.PhotoMode.Standard;
        LumiaWindowsArc.mark(fast ? "af_decision_skip" : "af_decision_normal");
        if (fast) {
            takePhotoWhenFocused(false);
        }
        else if( autofocus_in_continuous_mode ) {
            if( MyDebug.LOG )
                Log.d(TAG, "continuous mode where user touched to focus");'''),
('                if (current_date != null && camera_controller instanceof CameraController2','''                if (LumiaWindowsArc.timing() && phase == PHASE_NORMAL && !is_video
                        && !applicationInterface.getPausePreviewPref())
                    LumiaWindowsArc.mark(applicationInterface.canTakeNewPhoto() ? "shutter_ready" : "shutter_busy");
                if (current_date != null && camera_controller instanceof CameraController2'''),
('            public void onPictureTaken(byte[] data) {','            public void onPictureTaken(byte[] data) {\n                LumiaWindowsArc.mark("jpeg_native");'),
('            public void onRawPictureTaken(RawImage raw_image) {','            public void onRawPictureTaken(RawImage raw_image) {\n                LumiaWindowsArc.mark("raw_app");')])
edit('ImageSaver',[
('    private boolean saveSingleImageNow(', (w/'scripts/background.java.inc').read_text()+'    private boolean saveSingleImageNow('),
('        data = LumiaWindowsArc.process(main_activity, data);','''        final boolean background = LumiaWindowsArc.backgroundEnabled() && LumiaWindowsArc.tagged(data)
                && lumia_nar==null && lumia_living==null && bitmap==null && !request.image_capture_intent
                && request.process_type==Request.ProcessType.NORMAL && request.jpeg_images.size()==1
                && request.image_format==Request.ImageFormat.STD && !request.do_auto_stabilise && !request.mirror
                && request.remove_device_exif==Request.RemoveDeviceExif.OFF
                && !"preference_stamp_yes".equals(request.preference_stamp) && request.preference_textstamp.isEmpty()
                && MainActivity.useScopedStorage() && !main_activity.getStorageUtils().isUsingSAF()
                && main_activity.getApplicationInterface().getRawPref()==net.sourceforge.opencamera.preview.ApplicationInterface.RawPref.RAWPREF_JPEG_ONLY
                && claimSlot(LumiaWindowsArc.backgroundLimit());
        final byte[] pendingArc = background ? data : null;
        Uri published = null;
        try {
        data = background ? data.clone() : LumiaWindowsArc.process(main_activity, data);'''),
('        if (success && (picFile != null || saveUri != null)\n','''        if (success && (picFile!=null || saveUri!=null)) {
            LumiaWindowsArc.mark("file_ready");
            if (background && use_media_store) published=saveUri;
        }
        if (success && (picFile != null || saveUri != null)
'''),
('            Log.d(TAG, "Save single image performance: total time: " + (System.currentTimeMillis() - time_s));\n        }\n        return success;', '''            Log.d(TAG, "Save single image performance: total time: " + (System.currentTimeMillis() - time_s));
        }
        return success;
        } finally {
            if (background) finishPhoto(published,request,pendingArc);
        }''')])
edit('MyApplicationInterface',[
('        if( photo_mode == PhotoMode.FastBurst || photo_mode == PhotoMode.Panorama ) {\n            // only allow one fast burst','''        if (photo_mode==PhotoMode.Standard && !main_activity.getPreview().isVideo()
                && ImageSaver.arcQueueFull(n_images_to_save)) return false;
        if( photo_mode == PhotoMode.FastBurst || photo_mode == PhotoMode.Panorama ) {
            // only allow one fast burst''')])
def update(name,old,new):
    p=w/src/(name+'.java')
    s=p.read_text()
    assert s.count(old)==1,(name,old)
    p.write_text(s.replace(old,new))
update('LumiaWindowsArc','r.getInt(24) & 63','r.getInt(24) & 127')
update('cameracontroller/CameraController2','    private boolean want_raw;', '''    private boolean want_raw;
    private volatile boolean onceAdvertised, onceSession;
    private boolean jpegOnlyStandard;
    public void setJpegOnlyStandard(boolean standard) { jpegOnlyStandard=standard; }
    public boolean singleHalJpeg() { return onceSession; }''')
update('cameracontroller/CameraController2','                    windowsFlashSchedule = (features & 1) != 0;', '''                    onceAdvertised = (features & (1<<14))!=0;
                    windowsFlashSchedule = (features & 1) != 0;''')
update('cameracontroller/CameraController2','        if( want_raw && raw_size != null && !previewIsVideoMode  ) {','''        // Latch for the life of this ImageReader. Never drop an explicit DNG.
        onceSession = onceAdvertised && jpegOnlyStandard && want_raw && raw_size!=null && !previewIsVideoMode
                && "0".equals(cameraIdS) && !zslStandard && !want_jpeg_r
                && sessionType==SessionType.SESSIONTYPE_NORMAL && burst_type==BurstType.BURSTTYPE_NONE
                && !LumiaWindowsArc.richCaptureActive && !LumiaWindowsArc.fnfActive
                && !LumiaWindowsArc.hdrSelector() && !LumiaWindowsArc.lowLightFusion()
                && picture_width==4992 && picture_height==3744 && getJpegQuality()==95
                && "flash_off".equals(camera_settings.flash_value) && !camera_settings.has_iso
                && current_zoom_value==zoom_value_1x;
        if (onceSession) Log.i(TAG,"RE16_JPEG_ONCE session=hal");
        if( want_raw && raw_size != null && !previewIsVideoMode && !onceSession ) {''')
update('preview/Preview','            controller.configureZsl(controller.zslOptIn() && !is_video && !is_extension && supports_raw','            boolean jpegOnlyStandard = !is_video && !is_extension && supports_raw')
update('preview/Preview','                    && applicationInterface.getRawPref() == ApplicationInterface.RawPref.RAWPREF_JPEG_ONLY);','''                    && applicationInterface.getRawPref() == ApplicationInterface.RawPref.RAWPREF_JPEG_ONLY;
            controller.setJpegOnlyStandard(jpegOnlyStandard);
            controller.configureZsl(controller.zslOptIn() && jpegOnlyStandard);''')
update('MyApplicationInterface','        if( lumiaArcWantsRaw() && n_capture_images == 1 && getPhotoMode() == PhotoMode.Standard )','''        CameraController current = main_activity.getPreview().getCameraController();
        if( lumiaArcWantsRaw() && n_capture_images == 1 && getPhotoMode() == PhotoMode.Standard
                && !(current instanceof CameraController2 && ((CameraController2)current).singleHalJpeg()) )''')
