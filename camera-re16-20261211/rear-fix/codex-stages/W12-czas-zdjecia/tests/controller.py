"""Compile the W10 controller methods with deterministic stand-ins for Camera2 callbacks."""
from pathlib import Path
import tempfile,subprocess
w=Path(__file__).resolve().parents[1]
j=w/'build/opencamera/app/src/main/java/net/sourceforge/opencamera'
src=(j/'cameracontroller/CameraController2.java').read_text()
arc=(j/'LumiaWindowsArc.java').read_text()
exif=(j/'LumiaArcJpeg.java').read_text()
def extract(s,start,stop):
    i=s.index(start)
    return s[i:s.index(stop,i)]
code='''package net.sourceforge.opencamera.cameracontroller;
import java.util.*;
import java.lang.reflect.Field;
public class Probe {
  static int held;
  static class CameraCharacteristics {
    static final int SENSOR_INFO_TIMESTAMP_SOURCE=0;
    Integer source;
    Integer get(int k){return source;}
  }
  CameraCharacteristics characteristics=new CameraCharacteristics();
  static class Clock {static long elapsedRealtimeNanos(){return System.nanoTime()<PHONE>L;}}
  Queue<CaptureResult> capture_results=new LinkedList<>();
  Queue<Image> images=new LinkedList<>();
  void processImage(){if(!images.isEmpty()&&!capture_results.isEmpty())consume();}
  void enqueue(CaptureResult capture_result){
''' +extract(src,'                this.capture_results.add(capture_result);','                if( !images.isEmpty() )')+'''
  }
  boolean lumia_fnf_pending,lumia_order_fnf;
  Image lumia_fnf_image;
  long lumia_fnf_ts=-1;
  Object lumia_fnf_lock=new Object();
  void lumiaFnfDeliver(){}
''' +extract(src,'    private boolean lumiaFnfTakeImage','    private final CameraCaptureSession.CaptureCallback lumiaFnfCallback')+'''
  void consume(){
    CaptureResult capture_result;Image image;
'''+extract(src,'                // A failed sample','                if( MyDebug.LOG ) {')+'''
    assert image.getTimestamp()==capture_result.get(CaptureResult.SENSOR_TIMESTAMP);
    image.close();
  }
  static class Image implements AutoCloseable {
    long ns;
    Image(long n){ns=n;held++;}
    public void close(){assert ns!=0;ns=0;held--;}
    long getTimestamp(){return ns;}
  }
  static class CameraMetadata {
    static final int SENSOR_INFO_TIMESTAMP_SOURCE_REALTIME=1,FLASH_STATE_FIRED=3,FLASH_STATE_PARTIAL=4,CONTROL_MODE_OFF=0,CONTROL_AF_MODE_OFF=0,
      CONTROL_AWB_MODE_OFF=0,CONTROL_AE_MODE_ON=1,FLASH_MODE_OFF=0;
  }
  static class CaptureRequest {
    static class Key<T> {}
    static final Key<Integer> FLASH_MODE=new Key<>(),CONTROL_AE_MODE=new Key<>(),CONTROL_MODE=new Key<>(),JPEG_ORIENTATION=new Key<>();
    static final Key<Boolean> CONTROL_ENABLE_ZSL=new Key<>(),CONTROL_AE_LOCK=new Key<>();
    Object tag=new Object();
    Object getTag(){return tag;}
    Map<Key<?>,Object> m=new HashMap<>();
    @SuppressWarnings("unchecked") <T> T get(Key<T> k){return (T)m.get(k);}
    CaptureRequest(){
      m.put(FLASH_MODE,0);m.put(CONTROL_MODE,1);m.put(CONTROL_AE_MODE,1);m.put(CONTROL_ENABLE_ZSL,true);
    }
  }
  static class CaptureResult {
    static class Key<T> {}
    static final Key<Integer> FLASH_STATE=new Key<>(),SENSOR_SENSITIVITY=new Key<>(),CONTROL_AE_EXPOSURE_COMPENSATION=new Key<>(),CONTROL_AWB_MODE=new Key<>();
    static final Key<Long> SENSOR_EXPOSURE_TIME=new Key<>(),SENSOR_TIMESTAMP=new Key<>();
    static final int CONTROL_AWB_MODE_AUTO=1;
    CaptureRequest req=new CaptureRequest();
    CaptureRequest getRequest(){return req;}
    Map<Key<?>,Object> m=new HashMap<>();
    @SuppressWarnings("unchecked") <T> T get(Key<T> k){return (T)m.get(k);}
  }
  class TotalCaptureResult extends CaptureResult {
    TotalCaptureResult(int frame,long t,int flash){
      m.put(zslState,new int[]{frame,0,1});
      m.put(SENSOR_TIMESTAMP,t);m.put(FLASH_STATE,flash);
      m.put(SENSOR_EXPOSURE_TIME,frame*1000000L);m.put(SENSOR_SENSITIVITY,100+frame);
      m.put(CONTROL_AE_EXPOSURE_COMPENSATION,2);m.put(CONTROL_AWB_MODE,1);
    }
  }
  static class CameraCaptureSession {
    static abstract class CaptureCallback {
      public abstract void onCaptureStarted(CameraCaptureSession s,CaptureRequest r,long ns,long number);
      public abstract void onCaptureCompleted(CameraCaptureSession s,CaptureRequest r,TotalCaptureResult meta);
      public abstract void onCaptureFailed(CameraCaptureSession s,CaptureRequest r,CaptureFailure failure);
    }
  }
  static class CaptureFailure {}
  class RawImage {CaptureResult captureResult; String cameraId="0";}
  static class Log {static void i(String k,String s){} static void w(String k,String s){}}
  static class Handler {
    Runnable delayed; void post(Runnable r){r.run();}
    void removeCallbacks(Runnable r){}
    void postDelayed(Runnable r,long ms){delayed=r;}
  }
  static final String TAG="test";
  static class CameraSettings {
    boolean has_iso,has_af_mode,ae_lock,has_control_zoom_ratio;
    float control_zoom_ratio;
    int af_mode=1, white_balance=1;
    String flash_value="flash_off";
  }
  CameraSettings camera_settings=new CameraSettings();
  Object background_camera_lock=new Object(), picture_cb;
  enum BurstType {BURSTTYPE_NONE}
  BurstType burst_type=BurstType.BURSTTYPE_NONE;
  String cameraIdS="0";
  boolean app_is_paused,lumiaViewfinderPaused,lumia_auto_hdr_capture,previewIsVideoMode,fake_precapture_torch_performed;
  int current_zoom_value,zoom_value_1x;
  Handler handler=new Handler();
  boolean zslOptIn(){return true;}
  CameraCaptureSession captureSession=new CameraCaptureSession();
''' + extract(src,'    private CaptureRequest.Key<Long> zslTrigger;','    public boolean zslOptIn')+extract(src,'    private String zslVeto()', '    // One preview + RAW')+extract(src,'    private class ZslSample','    private class OnRawImageAvailableListener')+'''
  static class ExifInterface {
    final Map<String,String> m=new HashMap<>();
    void setAttribute(String k,String v){m.put(k,v);}
    String getAttribute(String k){return m.get(k);}
    static final int ORIENTATION_ROTATE_90=6,ORIENTATION_ROTATE_180=3,ORIENTATION_ROTATE_270=8,ORIENTATION_NORMAL=1;
''' + ''.join('    public static final String '+tag+'="'+tag+'";\n' for tag in sorted(set(__import__('re').findall(r'ExifInterface\.(TAG_\w+)',arc+exif))))+'''
  }
  static class LumiaWindowsArc {
    static class Packet {boolean failed,flashFired;long exposureNs,zslWallMs,zslDeltaNs;int sensitivity,orientation,exifFlash,zslFrame;Integer zslWb,zslEv;float zoom=1f;}
    static final Object lock=new Object();static long serial=1;
    static float aeStepSixths=1;
    static Map<Long,Packet> packets=new HashMap<>();
    static void close(Packet p){}
    static Packet makePacket(Image image,CaptureResult result,String id,long s){
      Packet p=new Packet();p.exposureNs=result.get(CaptureResult.SENSOR_EXPOSURE_TIME);
      p.sensitivity=result.get(CaptureResult.SENSOR_SENSITIVITY);return p;
    }
''' + extract(arc,'    public static boolean offerZsl(', '    /** RAW frames of a bracketed')+extract(arc,'    private static void zslExif','    /** All EXIF tags')+extract(exif,'    static void copyTags','    /** The pinned')+'''
  }
  void sample(long t,int frame,boolean first,int flash,long offset){
    ZslSample x=zslPending=new ZslSample();
    TotalCaptureResult result=new TotalCaptureResult(frame,t,flash);
    if(first){x.image=new Image(t+offset);x.finish();}
    x.onCaptureStarted(captureSession,result.req,t,frame);
    x.onCaptureCompleted(captureSession,result.req,result);
    if(!first){x.image=new Image(t+offset);x.finish();}
    assert zslPending==null;
  }
  void check() throws Exception {
    zslState=new CaptureResult.Key<>();zslTrigger=new CaptureRequest.Key<>();
    zslStandard=true;zslLag=0;zslHistory=new ZslHistory<>(3);
    long t=System.nanoTime();
    sample(t,1,true,3,0);sample(t,2,false,4,0);sample(t,3,true,0,1);
    assert held==0;
    for(int f=0;f<6;f++){
      sample(t,10,true,0,0); sample(t+10000000,11,false,0,0);
      assert held==2;
      zslPress(t+12000000);
      assert held==1 && zslSelected.frame==11;
      RawImage live=new RawImage();
      live.captureResult=new TotalCaptureResult(57,t+3000000000L,f==1?3:0);
      CaptureRequest r=live.captureResult.req;
      r.m.put(zslTrigger,f==2?1L:zslTime); r.m.put(CaptureRequest.JPEG_ORIENTATION,90);
      zslStillTag=f==3?new Object():r.tag;
      if(f==4)r.m.put(CaptureRequest.CONTROL_ENABLE_ZSL,false);
      if(f==5)handler.delayed.run();
      assert offerZsl(live)==(f==0);
      assert held==0;
    }
    var p=LumiaWindowsArc.packets.get(1L);
    assert p.zslFrame==11 && p.orientation==90 && p.exposureNs==11000000 && p.sensitivity==111;
    ExifInterface src=new ExifInterface(),dst=new ExifInterface();
    src.setAttribute("TAG_FLASH","25");src.setAttribute("TAG_PHOTOGRAPHIC_SENSITIVITY","157");
    LumiaWindowsArc.zslExif(src,p);
    LumiaWindowsArc.copyTags(src,dst,p.orientation,p.exifFlash,p.exposureNs,p.sensitivity);
    assert "16".equals(dst.m.get("TAG_FLASH")) && "111".equals(dst.m.get("TAG_PHOTOGRAPHIC_SENSITIVITY"));
    assert "0.011".equals(dst.m.get("TAG_EXPOSURE_TIME")) && "2/6".equals(dst.m.get("TAG_EXPOSURE_BIAS_VALUE"));
    assert "0".equals(dst.m.get("TAG_WHITE_BALANCE")) && dst.m.get("TAG_DATETIME_ORIGINAL")!=null;
    sample(t,12,true,0,0);zslPress(0);assert zslSelected!=null;
    ZslSample x=zslPending=new ZslSample();x.image=new Image(t+10000);x.finish();assert held==1;
    resetZsl();assert held==0;
    x=zslPending=new ZslSample();x.timestamp=t;x.run();
    assert zslDiscardNs==t && zslNext!=Long.MAX_VALUE : "sample stalled";
    lumia_fnf_pending=lumia_order_fnf=true;
    assert lumiaFnfTakeImage(new Image(t+2)) : "early FnF lost";
    lumia_fnf_image.close();lumia_fnf_image=null;lumia_fnf_pending=false;
    enqueue(new TotalCaptureResult(54,t+3,0));
    Runnable lost=handler.delayed;
    images.add(new Image(t+4));consume();
    enqueue(new TotalCaptureResult(55,t+4,0));lost.run();
    assert capture_results.isEmpty() && images.isEmpty() && held==0 : "orphan";
    handler.delayed.run();
    enqueue(new TotalCaptureResult(56,t+5,0));handler.delayed.run();
    assert capture_results.isEmpty();
    System.out.println("PASS missing RAW expiry, following RAW preserved, early ordered FnF, ZSL retry");
    x=zslPending=new ZslSample();x.run();assert zslDiscardNs==t;
    capture_results.add(new TotalCaptureResult(57,t+1,0));
    images.add(new Image(t));consume();assert held==0 && capture_results.size()==1;
    images.add(new Image(t+1));consume();assert held==0 && capture_results.isEmpty();
    characteristics.source=1;
    long boot=Clock.elapsedRealtimeNanos();
    sample(boot,13,false,0,0);zslPress(System.nanoTime());assert zslSelected.frame==13;
    RawImage live=new RawImage();live.captureResult=new TotalCaptureResult(58,boot+20,0);
    live.captureResult.req.m.put(zslTrigger,zslTime);zslStillTag=live.captureResult.req.tag;
    assert offerZsl(live) && held==0;
    assert Math.abs(LumiaWindowsArc.packets.get(1L).zslWallMs-System.currentTimeMillis())<1000;
    System.out.println("PASS missing onCaptureStarted, unmatched before still, REALTIME +1h");
    System.out.println("PASS callbacks image-first/result-first, flash, timestamp, tag, veto, expiry, capture-clock, timeout, RAW 11 vs still 57 -> EXIF 11, held="+held);
  }
  public static void main(String[] args)throws Exception{new Probe().check();}
}'''
jdk=Path('$PROJECT/narzedzia/jdk17/bin')
with tempfile.TemporaryDirectory() as td:
    path=Path(td)/'Probe.java'
    path.write_text(code.replace('new android.os.Handler(android.os.Looper.getMainLooper())','handler').replace('android.os.SystemClock.', 'Clock.'))
    subprocess.run([jdk/'javac','-d',td,path,j/'cameracontroller/ZslHistory.java'],check=True)
    subprocess.run([jdk/'java','-ea','-cp',td,'net.sourceforge.opencamera.cameracontroller.Probe'],check=True)
