from pathlib import Path
src=Path(__file__).resolve().parents[1]/'build/opencamera/app/src/main/java/net/sourceforge/opencamera'
p=src/'preview/Preview.java'
s=p.read_text()
a=s.index('    private final Handler reset_continuous_focus_handler')
s=s[:a]+'''    private int shotGeneration;

    private void checkShotReady(int generation, int remaining) {
        if (!LumiaWindowsArc.timing() || generation != shotGeneration || app_is_paused
                || camera_controller == null || phase != PHASE_NORMAL) return;
        if (preview_started_state == PREVIEW_STARTED && applicationInterface.canTakeNewPhoto()) {
            LumiaWindowsArc.mark("shutter_ready");
        } else if (remaining > 0) {
            if (remaining == 750) LumiaWindowsArc.mark("shutter_busy");
            reset_continuous_focus_handler.postDelayed(() -> checkShotReady(generation, remaining-1), 40);
        } else LumiaWindowsArc.mark("shutter_timeout");
    }

'''+s[a:]
s=s.replace('        LumiaWindowsArc.mark("press");','        ++shotGeneration;\n        LumiaWindowsArc.mark("press");').replace('LumiaWindowsArc.mark(applicationInterface.canTakeNewPhoto() ? "shutter_ready" : "shutter_busy");','checkShotReady(shotGeneration,750);')
p.write_text(s)
p=src/'ImageSaver.java'
s=p.read_text().replace('''        java.security.MessageDigest md=java.security.MessageDigest.getInstance("SHA-256");
        try (InputStream in=new java.io.FileInputStream(file)) {''','''        return digest(new java.io.FileInputStream(file));
    }

    private static byte[] digest(InputStream source) throws Exception {
        try (InputStream in=source) {
            java.security.MessageDigest md=java.security.MessageDigest.getInstance("SHA-256");''')
s=s.replace('    private void finishPhoto(Uri uri, Request request, byte[] original) {','''    private void arcJobFinished() {
        arcJobs.decrementAndGet();
        main_activity.runOnUiThread(() -> {
            if (main_activity.isDestroyed()) return;
            main_activity.imageQueueChanged();
            if (arcJobs.get()==0 && getNImagesToSave()==0) main_activity.savingImage(false);
        });
    }

    private void finishPhoto(Uri uri, Request request, byte[] original, byte[] snapshot) {''')
s=s.replace('            if (uri==null) return;','            if (uri==null || snapshot==null) return;').replace('            final byte[] snapshot=digest(file);','            LumiaWindowsArc.mark("background_start");')
s=s.replace('                    arcJobs.decrementAndGet();','                    arcJobFinished();').replace('                arcJobs.decrementAndGet();','                arcJobFinished();')
s=s.replace('        Uri published = null;', '        Uri published = null;\n        byte[] pendingDigest=null;')
a=s.index('                            contentValues.put(MediaStore.Images.Media.IS_PENDING, 0);')
s=s[:a]+'''                            if (background) {
                                // Snapshot the exact, EXIF-complete native bytes before other apps can edit them.
                                try {
                                    pendingDigest=digest(main_activity.getContentResolver().openInputStream(saveUri));
                                } catch (Exception | OutOfMemoryError e) {
                                    Log.w(TAG,"ARC unavailable, publishing native image",e);
                                }
                            }
'''+s[a:]
s=s.replace('                        applicationInterface.updateThumbnail(thumbnail_f, false);','                        applicationInterface.updateThumbnail(thumbnail_f, false);\n                        if (background) LumiaWindowsArc.mark("thumbnail_native");',1)
s=s.replace('if (background) finishPhoto(published,request,pendingArc);','if (background) finishPhoto(published,request,pendingArc,pendingDigest);')
a=s.index('        main_activity.savingImage(false);',s.index('        Uri published = null;'))
s=s[:a]+s[a:].replace('        main_activity.savingImage(false);','        if (!background) main_activity.savingImage(false);',1)
s=s.replace('        final boolean background = LumiaWindowsArc.backgroundEnabled() && LumiaWindowsArc.tagged(data)','''        final boolean background = LumiaWindowsArc.backgroundEnabled() && LumiaWindowsArc.tagged(data)
                && !LumiaWindowsArc.richCaptureActive && !LumiaWindowsArc.fnfActive
                && !LumiaLivingImage.wanted''')
p.write_text(s)
