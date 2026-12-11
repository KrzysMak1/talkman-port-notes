from pathlib import Path
import difflib
base=Path('work/android/packages/apps/TalkmanCameraProbe')
a=(base/'src/org/lineageos/talkmancameraprobe/ProbeActivity.java').read_text()
s=a.replace('import android.widget.TextView;','import android.widget.TextView;\n\nimport org.json.JSONObject;')
s=s.replace('    private int videoQuality = CamcorderProfile.QUALITY_1080P;','    private int videoQuality = CamcorderProfile.QUALITY_1080P;\n    private int videoFps = 30;\n    private String captureFormat = "jpeg";\n    private String captureParameters = "";\n    private String captureRawSize = "";')
s=s.replace('''                else throw new IllegalArgumentException("video_profile must be 720p,1080p,2160p");
                Log.i''','''                else throw new IllegalArgumentException("video_profile must be 720p,1080p,2160p");
                videoFps = (int)number(request, "video_fps", 30);
                if (videoFps != 30 && videoFps != 120) {
                    throw new IllegalArgumentException("video_fps must be 30 or 120");
                }
                if (videoFps == 120) {
                    if (!"720p".equals(videoProfileName) || recordAudio) {
                        throw new IllegalArgumentException("120fps requires video_profile=720p and explicit record_audio=false");
                    }
                    videoQuality = CamcorderProfile.QUALITY_HIGH_SPEED_720P;
                }
                Log.i''')
s=s.replace('''                        + " audio=" + recordAudio + " extras=" + request.getExtras());''','''                        + " audio=" + recordAudio + " video_fps=" + videoFps
                        + " extras=" + request.getExtras());''')
s=s.replace('''        p.setRecordingHint(false);''', '''        p.setRecordingHint(false);
        p.set("video-hfr", "off");
        p.set("video-hsr", "off");''')
s=s.replace('''        p.setPictureFormat(ImageFormat.JPEG);
        p.setJpegQuality(90);''','''        String format = text(settings, "picture_format", "jpeg");
        if (!"jpeg".equals(format) && (!format.startsWith("bayer-")
                || !containsCsv(p.get("picture-format-values"), format))) {
            throw new IllegalArgumentException("Unsupported declared Bayer format: " + format);
        }
        p.set("picture-format", format);
        p.setJpegQuality(90);''')
s=s.replace('''        logParameters("CAPTURE_" + id, camera.getParameters());
        Log.i''','''        Camera.Parameters capture = camera.getParameters();
        captureFormat = capture.get("picture-format");
        captureParameters = capture.flatten();
        captureRawSize = capture.get("raw-size");
        logParameters("CAPTURE_" + id, capture);
        Log.i''')
s=s.replace('''                    (data, source) -> Log.i(TAG, "RAW id=" + id + " bytes="
                            + (data == null ? -1 : data.length) + elapsed()),''','''                    (data, source) -> onRawCallback(id, data),''')
s=s.replace('''                    (data, source) -> onJpeg(id, data));''','''                    (data, source) -> {
                        if ("jpeg".equals(captureFormat)) onJpeg(id, data);
                        else onRawCompressedCallback(id, data);
                    });''')
s=s.replace('''                    Log.e(TAG, "JPEG_TIMEOUT id=" + id + elapsed());
                    show("Brak odpowiedzi JPEG po 20 s. Możesz wznowić podgląd.");''','''                    Log.e(TAG, "CAPTURE_TIMEOUT id=" + id + " format=" + captureFormat + elapsed());
                    show("Brak końcowego callbacka po 20 s. Możesz wznowić podgląd.");''')
anchor='''    private void startRecording(String reason) {'''
addition='''    private static boolean containsCsv(String values, String target) {
        if (values == null) return false;
        for (String value : values.split(",")) if (target.equals(value.trim())) return true;
        return false;
    }

    private void onRawCallback(int id, byte[] data) {
        Log.i(TAG, "RAW_CALLBACK id=" + id + " bytes=" + (data == null ? -1 : data.length)
                + " requested_format=" + captureFormat + elapsed());
        // The ordinary JPEG path may also send a raw/postview callback. Do not label it
        // a sensor RAW unless a declared Bayer picture format was explicitly requested.
        if (id == captureId && camera != null && captureFormat.startsWith("bayer-")
                && data != null && data.length > 0) saveRaw(id, "raw_callback", data);
    }

    private void onRawCompressedCallback(int id, byte[] data) {
        Log.i(TAG, "RAW_COMPRESSED_CALLBACK id=" + id + " bytes="
                + (data == null ? -1 : data.length) + elapsed());
        if (id != captureId || camera == null) {
            Log.w(TAG, "STALE_RAW_COMPRESSED ignored id=" + id);
            return;
        }
        if (data != null && data.length > 0) saveRaw(id, "compressed_callback", data);
        else Log.e(TAG, "RAW_COMPRESSED_EMPTY id=" + id);
        capturing = false;
        try { startPreview(); }
        catch (RuntimeException e) { Log.e(TAG, "RAW_PREVIEW_RESTART failed", e); }
    }

    private void saveRaw(int id, String callback, byte[] data) {
        try {
            File directory = new File(outputDirectory(Environment.DIRECTORY_PICTURES), "Raw");
            if (!directory.isDirectory() && !directory.mkdirs()) {
                throw new IllegalStateException("Raw directory unavailable");
            }
            File file = new File(directory, "probe-" + stamp() + "-" + id + "-" + callback + ".raw");
            try (FileOutputStream stream = new FileOutputStream(file)) {
                stream.write(data);
                stream.getFD().sync();
            }
            JSONObject metadata = new JSONObject();
            metadata.put("capture_id", id);
            metadata.put("callback", callback);
            metadata.put("picture_format_accepted", captureFormat);
            metadata.put("raw_size_reported_by_hal", captureRawSize);
            metadata.put("bytes", file.length());
            metadata.put("sha256", sha256(file));
            metadata.put("capture_elapsed_ms", SystemClock.elapsedRealtime() - captureStarted);
            metadata.put("camera_parameters", captureParameters);
            metadata.put("validation", "raw_callback_bytes_only; stride, CFA, active crop and calibration require independent verification; not DNG");
            File sidecar = new File(file.getAbsolutePath() + ".json");
            try (FileOutputStream stream = new FileOutputStream(sidecar)) {
                stream.write(metadata.toString(2).getBytes("UTF-8"));
                stream.getFD().sync();
            }
            Log.i(TAG, "RAW_SAVED id=" + id + " callback=" + callback + " path=" + file
                    + " bytes=" + file.length() + " raw_size=" + captureRawSize
                    + " format=" + captureFormat + " sha256=" + metadata.getString("sha256")
                    + " metadata=" + sidecar + " validation=raw_bytes_only_not_dng");
            show("Zapisano surowe dane " + captureFormat + " (nie DNG)\\n" + file);
        } catch (Exception e) {
            Log.e(TAG, "RAW_SAVE failed id=" + id + " callback=" + callback, e);
        }
    }

'''
assert s.count(anchor)==1
s=s.replace(anchor,addition+anchor)
s=s.replace('''            if (profile.fileFormat != MediaRecorder.OutputFormat.MPEG_4) {''','''            if (videoFps == 120 && (profile.videoFrameRate != 120
                    || profile.videoFrameWidth != 1280 || profile.videoFrameHeight != 720)) {
                throw new IllegalArgumentException("Advertised high speed profile is not 1280x720@120");
            }
            if (profile.fileFormat != MediaRecorder.OutputFormat.MPEG_4) {''')
s=s.replace('''            Camera.Parameters p = camera.getParameters();
            p.setRecordingHint(true);''','''            Camera.Parameters p = camera.getParameters();
            if (videoFps == 120 && (!containsCsv(p.get("video-hfr-values"), "120")
                    || !containsCsv(p.get("hfr-size-values"), "1280x720"))) {
                throw new IllegalArgumentException("HAL does not advertise 1280x720@120");
            }
            p.setRecordingHint(true);''')
s=s.replace('''            p.set("video-hfr", "off");
            p.set("video-hsr", "off");
            Camera.Size preview = chooseSize(p.getSupportedPreviewSizes(), 1920, 1080, 1280, 720);''','''            p.set("video-hfr", videoFps == 120 ? "120" : "off");
            p.set("video-hsr", "off");
            Camera.Size preview = videoFps == 120
                    ? exactSize(p.getSupportedPreviewSizes(), 1280, 720)
                    : chooseSize(p.getSupportedPreviewSizes(), 1920, 1080, 1280, 720);''')
s=s.replace('''            logParameters("VIDEO_ACCEPTED_" + id, camera.getParameters());
            camera.setPreviewDisplay(holder);''','''            Camera.Parameters acceptedVideo = camera.getParameters();
            logParameters("VIDEO_ACCEPTED_" + id, acceptedVideo);
            if (videoFps == 120 && !"120".equals(acceptedVideo.get("video-hfr"))) {
                throw new IllegalStateException("HAL did not accept video-hfr=120");
            }
            camera.setPreviewDisplay(holder);''')
s=s.replace('''            Camera.CameraInfo info = new Camera.CameraInfo();
            Camera.getCameraInfo(0, info);
            recorder.setOrientationHint''','''            if (videoFps == 120) {
                // Request actual sensor acquisition and encoder output at the SAME rate.
                // This does not implement slow-motion playback or rewrite timestamps.
                recorder.setCaptureRate(120.0);
                recorder.setVideoFrameRate(120);
                Log.i(TAG, "HFR_REQUEST id=" + id + " capture_rate=120 output_fps=120"
                        + " audio=false validation=requires_independent_frame_count_and_timestamps");
            }
            Camera.CameraInfo info = new Camera.CameraInfo();
            Camera.getCameraInfo(0, info);
            recorder.setOrientationHint''')
s=s.replace('import android.graphics.ImageFormat;\n','')
assert s!=a
r=(base/'README.md').read_text()
r2=r+'''

## Oddzielny etap: Bayer RAW i rzeczywiste 720p120

Extra `picture_format` ma domyślną wartość `jpeg`. Można jawnie podać wyłącznie deklarowany przez HAL `bayer-*`, np.`bayer-mipi-10rggb`. Przykład jest żądaniem formatu, **nie potwierdzeniem rzeczywistego CFA tej matrycy**. Sprawdź deklarację i układ sensora przed interpretacją kolorów.

```sh
adb shell am start -n org.lineageos.talkmancameraprobe/.ProbeActivity --ez auto_capture true --es picture_format bayer-mipi-10rggb --es zsl off
```

Dla Bayer oba callbacki mogą dostarczyć ten sam bufor: RAW callback oraz COMPRESSED callback (mimo nazwy nie musi zawierać JPEG). Każdy niepusty zostaje osobno zapisany do Pictures/Raw jako `.raw` z JSON zawierającym callback, zaakceptowany format, `raw-size`, parametry, liczbę bajtów i SHA. JPEG-owy RAW callback bez jawnego żądania Bayer jest tylko logowany. Zapis **nie tworzy DNG**, nie zgaduje stride/CFA/aktywnego cropu/black level/color matrix. Podgląd wraca po końcowym callbacku compressed; jeśli przyjdzie tylko pierwszy, pozostaje czytelny timeout diagnostyczny.

Extra `video_fps=120` jest dopuszczone wyłącznie z `video_profile=720p` i jawnym `record_audio=false`. Wymagane są: reklamowany przez HAL tryb120 i rozmiar1280×720, rzeczywisty CamcorderProfile QUALITY_HIGH_SPEED_720P dokładnie1280×720@120 i przyjęcie `video-hfr=120`. Nie ma fallbacku do30fps. Capture-rate i encoder outputFPS są oba120; aplikacja nie zmienia nagrania30fps w pozorne120fps i nie obiecuje skuteczności na podstawie samej konfiguracji. Zapis jest realtime120fps, do późniejszej oceny/zwolnienia, bez sztucznej zmiany długości filmu.

```sh
adb shell am start -n org.lineageos.talkmancameraprobe/.ProbeActivity --ez auto_record true --es video_profile 720p --ei video_fps 120 --ez record_audio false --el record_duration_ms 5000
```

Po nagraniu operator musi porównać czas rzeczywistej rejestracji z PTS i liczbą **różnych** klatek. Samo120fps w ffprobe lub VIDEO_SAVED nie wystarcza. Ten etap nie gwarantuje implementacji Windowsowego edytora slow-motion ani obsługi audio w120fps.
'''
root=Path('work/camera-feature-restore')
(root/'probe-hfr-raw-variant.java').write_text(s)
patch=''.join(difflib.unified_diff(a.splitlines(True),s.splitlines(True),fromfile='a/src/org/lineageos/talkmancameraprobe/ProbeActivity.java',tofile='b/src/org/lineageos/talkmancameraprobe/ProbeActivity.java'))
patch+=''.join(difflib.unified_diff(r.splitlines(True),r2.splitlines(True),fromfile='a/README.md',tofile='b/README.md'))
(root/'probe-hfr-raw.patch').write_text(patch)
print('Offline patch written; app sources untouched.')
