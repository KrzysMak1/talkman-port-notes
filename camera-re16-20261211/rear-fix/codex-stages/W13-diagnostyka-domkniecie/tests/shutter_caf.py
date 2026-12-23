#!/usr/bin/env python3
"""Shutter during a CAF scan: the real Preview.takePhoto (and the W13 helpers)
compiled against a fake camera controller. The fake reproduces the two
properties of CameraController2 that matter: a continuous-mode autoFocus()
fires on the next non-scanning result, and the pending callback is cleared
after it returns.  --source orig runs the unchanged W12 Preview (must FAIL)."""
import re, subprocess, sys, tempfile
from pathlib import Path
w = Path(__file__).resolve().parents[1]
base = w / ('orig/app/src' if '--source' in sys.argv and sys.argv[sys.argv.index('--source') + 1] == 'orig'
            else 'build/opencamera/app/src')
s = (base / 'main/java/net/sourceforge/opencamera/preview/Preview.java').read_text()

def method(start):
    a = s.index(start)
    return s[a:s.index('\n    }\n', a) + 7]

body = method('    private void takePhoto(boolean skip_autofocus')
extra = ''
if 'private boolean lumiaAssureFocus(' in s:
    a = s.index('    // W13 assure-focus begin')
    extra = s[a:s.index('    // W13 assure-focus end', a)]

stubs = {
'net/sourceforge/opencamera/LumiaWindowsArc.java': '''package net.sourceforge.opencamera;
public class LumiaWindowsArc { public static boolean cafWait; public static boolean cafWait(){return cafWait;} public static void mark(String s){} }''',
'net/sourceforge/opencamera/LumiaControls.java': '''package net.sourceforge.opencamera;
public class LumiaControls { public static boolean rearStillAutoMode(int id){return false;} }''',
'net/sourceforge/opencamera/MyApplicationInterface.java': '''package net.sourceforge.opencamera;
public class MyApplicationInterface { public enum PhotoMode{Standard,HDR} public PhotoMode mode=PhotoMode.Standard; public boolean latency=true;
 public PhotoMode getPhotoMode(){return mode;} public boolean optimiseFocusForLatency(){return latency;} public void cameraInOperation(boolean a,boolean b){} }''',
'net/sourceforge/opencamera/cameracontroller/CameraController.java': '''package net.sourceforge.opencamera.cameracontroller;
public abstract class CameraController { public interface AutoFocusCallback { void onAutoFocus(boolean success); }
 public abstract boolean focusIsContinuous(); public abstract void autoFocus(AutoFocusCallback cb, boolean hint);
 public void setCaptureFollowAutofocusHint(boolean b){} public int getCameraId(){return 0;} public String getFlashValue(){return "";}
 public abstract void setFocusValue(String v); public void cancelAutoFocus(){} }''',
'net/sourceforge/opencamera/cameracontroller/CameraController1.java': '''package net.sourceforge.opencamera.cameracontroller;
public abstract class CameraController1 extends CameraController {}''',
'net/sourceforge/opencamera/cameracontroller/CameraController2.java': '''package net.sourceforge.opencamera.cameracontroller;
import java.util.*;
public class CameraController2 extends CameraController {
 public static final int LUMIA_FOCUS_FOCUSED=0,LUMIA_FOCUS_SEARCHING=1,LUMIA_FOCUS_FAILED=2;
 public int state=LUMIA_FOCUS_FOCUSED; public String focus="focus_mode_continuous_picture"; public AutoFocusCallback cb; public long timeout;
 public final List<String> log=new ArrayList<>();
 public boolean focusIsContinuous(){return focus.startsWith("focus_mode_continuous");}
 public boolean skipStableAf(){return false;}
 public int lumiaFocusState(){return state;}
 public void setFocusValue(String v){focus=v;log.add(v);}
 public void cancelAutoFocus(){cb=null;log.add("cancel");}
 public void autoFocus(AutoFocusCallback c,boolean hint){cb=c;timeout=1000;log.add(focusIsContinuous()?"caf-wait":"sweep");}
 public void lumiaAutoFocus(AutoFocusCallback c,long ms){autoFocus(c,true);timeout=ms;}
 /** The next capture result ends the pending AF, like handleStateChange. */
 public void finish(boolean success){AutoFocusCallback c=cb;if(c!=null){c.onAutoFocus(success);cb=null;}}
}''',
'net/sourceforge/opencamera/preview/Preview.java': '''package net.sourceforge.opencamera.preview;
import java.util.*;
import java.util.concurrent.atomic.AtomicBoolean;
import net.sourceforge.opencamera.LumiaWindowsArc;
import net.sourceforge.opencamera.MyApplicationInterface;
import net.sourceforge.opencamera.cameracontroller.*;
public class Preview {
 static class MyDebug { static final boolean LOG=false; }
 static class Log { static void d(String a,String b){} static void e(String a,String b){} static void i(String a,String b){} }
 static class SystemClock { static long now; static long uptimeMillis(){return now;} }
 static final class Handler {
  static final class Item{Runnable r;long at;Item(Runnable r,long at){this.r=r;this.at=at;}}
  final List<Item> q=new ArrayList<>();
  boolean post(Runnable r){return postDelayed(r,0);}
  boolean postDelayed(Runnable r,long d){q.add(new Item(r,SystemClock.now+d));return true;}
  void removeCallbacks(Runnable r){q.removeIf(i->i.r==r);}
  void advance(long ms){long end=SystemClock.now+ms;while(true){Item best=null;for(Item i:q)if(i.at<=end&&(best==null||i.at<best.at))best=i;
    if(best==null)break;q.remove(best);SystemClock.now=Math.max(SystemClock.now,best.at);best.r.run();}SystemClock.now=end;}
 }
 static final int PREVIEW_IS_STARTING=1,FOCUS_WAITING=0,FOCUS_DONE=3,PHASE_NORMAL=0,PHASE_TAKING_PHOTO=2;
 final String TAG="t"; final Handler reset_continuous_focus_handler=new Handler();
 CameraController camera_controller; MyApplicationInterface applicationInterface=new MyApplicationInterface();
 int preview_started_state,focus_success=FOCUS_DONE,phase=PHASE_TAKING_PHOTO,count_cameraAutoFocus,captures;
 long last_take_photo_time; boolean is_video,autofocus_in_continuous_mode,take_photo_after_autofocus,using_android_l=true,autoSupported=true;
 String getCurrentFocusValue(){return "focus_mode_continuous_picture";}
 boolean supportedFocusValue(String v){return autoSupported;}
 boolean recentlyFocused(){return false;} void ensureFlashCorrect(){} void prepareAutoFocusPhoto(){} void showToast(Object a,String b,boolean c){}
 void takePhotoWhenFocused(boolean burst){captures++;phase=PHASE_NORMAL;}
''' + body + extra + '''
 static Preview make(int state,boolean prop){LumiaWindowsArc.cafWait=prop;SystemClock.now=1000;Preview p=new Preview();CameraController2 c=new CameraController2();c.state=state;p.camera_controller=c;return p;}
 static void check(boolean ok,String what){if(!ok)throw new AssertionError(what);}
 public static void main(String[] args){
  final int F=0,S=1,X=2;
  /* the bug: shutter while CAF is scanning */
  Preview p=make(S,true);CameraController2 c=(CameraController2)p.camera_controller;p.takePhoto(false,false);
  check(p.captures==0,"still fired while CAF is scanning");
  check(c.log.equals(List.of("caf-wait"))&&c.timeout==2000,"waits for CAF with its limit: "+c.log+" "+c.timeout);
  c.finish(true);p.reset_continuous_focus_handler.advance(1);check(p.captures==1,"captures after CAF focused");
  p.reset_continuous_focus_handler.advance(10000);check(p.captures==1&&!c.log.contains("cancel"),"watchdog removed");
  /* CAF fails: single sweep, like SweepFocusAsync */
  p=make(S,true);c=(CameraController2)p.camera_controller;p.takePhoto(false,false);
  p.reset_continuous_focus_handler.advance(1100);c.finish(false);
  p.reset_continuous_focus_handler.advance(1);
  check(p.captures==0&&c.focus.equals("focus_mode_auto")&&c.cb!=null&&p.autofocus_in_continuous_mode,"sweep pending: "+c.log);
  check(c.timeout==5000-1100,"sweep limited by the remaining budget "+c.timeout);
  c.finish(false);p.reset_continuous_focus_handler.advance(1);check(p.captures==1,"captures after the sweep even if it failed");
  /* already failed: sweep at once */
  p=make(X,true);c=(CameraController2)p.camera_controller;p.takePhoto(false,false);p.reset_continuous_focus_handler.advance(1);
  check(p.captures==0&&c.log.equals(List.of("focus_mode_auto","sweep")),"immediate sweep "+c.log);
  /* nothing ever answers: exactly one still at 5 s, late callback ignored */
  p=make(S,true);c=(CameraController2)p.camera_controller;p.takePhoto(false,false);CameraController.AutoFocusCallback late=c.cb;
  p.reset_continuous_focus_handler.advance(4999);check(p.captures==0,"not before 5 s");
  p.reset_continuous_focus_handler.advance(1);check(p.captures==1&&c.log.contains("cancel"),"5 s cap");
  late.onAutoFocus(true);p.reset_continuous_focus_handler.advance(10000);check(p.captures==1,"no second still");
  /* camera closed or operation abandoned while waiting: no still */
  p=make(S,true);c=(CameraController2)p.camera_controller;p.takePhoto(false,false);p.phase=PHASE_NORMAL;c.finish(true);
  p.reset_continuous_focus_handler.advance(10000);check(p.captures==0,"abandoned");
  p=make(S,true);p.takePhoto(false,false);p.camera_controller=new CameraController2();p.reset_continuous_focus_handler.advance(10000);check(p.captures==0,"camera changed");
  /* focused: immediately; option off: W12 behaviour; HDR and no auto mode unchanged */
  p=make(F,true);p.takePhoto(false,false);check(p.captures==1,"focused shoots at once");
  for(int st:new int[]{F,S,X}){p=make(st,false);p.takePhoto(false,false);check(p.captures==1&&((CameraController2)p.camera_controller).log.isEmpty(),"off "+st);}
  p=make(S,true);p.applicationInterface.mode=MyApplicationInterface.PhotoMode.HDR;p.takePhoto(false,false);check(p.captures==1,"HDR unchanged");
  p=make(S,true);p.autoSupported=false;p.takePhoto(false,false);check(p.captures==1,"no auto mode");
  p=make(S,true);p.takePhoto(true,false);check(p.captures==1,"skip_autofocus unchanged");
  p=make(S,true);p.takePhoto(false,true);check(p.captures==1,"fast burst unchanged");
  System.out.println("PASS shutter during CAF: wait, sweep, 5 s cap, single still, option off unchanged");
 }
}'''}
cc = (base / 'main/java/net/sourceforge/opencamera/cameracontroller/CameraController2.java').read_text()
if 'static int lumiaFocusStateOf(' in cc:
    a = cc.index('    static int lumiaFocusStateOf(')
    stubs['net/sourceforge/opencamera/cameracontroller/Mapping.java'] = '''package net.sourceforge.opencamera.cameracontroller;
public class Mapping {
 static class CaptureResult { static final int CONTROL_AF_STATE_PASSIVE_SCAN=1,CONTROL_AF_STATE_PASSIVE_FOCUSED=2,
   CONTROL_AF_STATE_ACTIVE_SCAN=3,CONTROL_AF_STATE_FOCUSED_LOCKED=4; }
 static final int LUMIA_FOCUS_FOCUSED=0,LUMIA_FOCUS_SEARCHING=1,LUMIA_FOCUS_FAILED=2;
''' + cc[a:cc.index('\n    }\n', a) + 7] + ''' public static void main(String[] x){
  int[] want={2,1,0,1,0,2,2};
  for(int i=0;i<want.length;i++)if(lumiaFocusStateOf(i)!=want[i])throw new AssertionError("af "+i);
  if(lumiaFocusStateOf(null)!=0)throw new AssertionError("null");
  System.out.println("PASS Camera2 AF state mapping");
 }
}'''
jdk = Path('$PROJECT/narzedzia/jdk17/bin')
with tempfile.TemporaryDirectory() as td:
    t = Path(td)
    for name, code in stubs.items():
        (t / 'src' / name).parent.mkdir(parents=True, exist_ok=True)
        (t / 'src' / name).write_text(code)
    subprocess.run([jdk / 'javac', '-d', t / 'out', *sorted((t / 'src').rglob('*.java'))], check=True)
    rc = subprocess.run([jdk / 'java', '-cp', t / 'out', 'net.sourceforge.opencamera.preview.Preview']).returncode
    if not rc and (t / 'out/net/sourceforge/opencamera/cameracontroller/Mapping.class').exists():
        rc = subprocess.run([jdk / 'java', '-cp', t / 'out', 'net.sourceforge.opencamera.cameracontroller.Mapping']).returncode
    sys.exit(rc)
