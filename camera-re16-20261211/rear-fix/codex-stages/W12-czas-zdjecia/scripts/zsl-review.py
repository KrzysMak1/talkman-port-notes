from pathlib import Path
p=Path(__file__).resolve().parents[1]/'build/opencamera/app/src/main/java/net/sourceforge/opencamera/cameracontroller/CameraController2.java'
s=p.read_text()
assert s.count('zslNext = Long.MAX_VALUE;')==2
s=s.replace('zslNext = Long.MAX_VALUE;', 'zslNext = System.nanoTime() + 500_000_000L; // NIE 1:1 z Windows, retry backoff')
s=s.replace('        long timestamp;\n        Image image;', '        long timestamp;\n        boolean lost;\n        Image image;').replace('s == captureSession && zslNext == Long.MAX_VALUE','s == captureSession && lost').replace('                    zslDiscardNs = timestamp;', '                    lost = true;\n                    if (timestamp != 0) zslDiscardNs = timestamp;')
s=s.replace('((!lumia_order_fnf || (zslStandard && zslNext == Long.MAX_VALUE)) && lumia_fnf_ts == -1)', '(!lumia_order_fnf && lumia_fnf_ts == -1)')
s=s.replace('            }, 10000);','            }, 10000); // NIE 1:1 z Windows, limit rezerwacji ZSL')
s=s.replace('                this.capture_results.add(capture_result);','''                this.capture_results.add(capture_result);
                // NIE 1:1 z Windows. Expire this specific still on the UI thread.
                if (zslStandard) new android.os.Handler(android.os.Looper.getMainLooper()).postDelayed(() -> {
                    synchronized (background_camera_lock) {
                        if (!capture_results.remove(capture_result)) return;
                        Log.w(TAG, "RE16_ZSL_APP reason=orphan-result");
                    }
                    processImage();
                }, 1500);''')
s=s.replace('                        images.remove().close();\n                        Log.w(TAG, "RE16_ZSL_APP reason=unmatched-raw");','''                        // A newer still may already be buffered behind an orphan.
                        if (expected != null && images.element().getTimestamp() > expected) return;
                        images.remove().close();
                        Log.w(TAG, "RE16_ZSL_APP reason=unmatched-raw");''')
p.write_text(s)
