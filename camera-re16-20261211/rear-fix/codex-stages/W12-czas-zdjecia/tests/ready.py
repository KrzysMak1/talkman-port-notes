"""Simulate delayed UI, cancellation and session selection from the APK source."""
from pathlib import Path
import tempfile,subprocess
w=Path(__file__).resolve().parents[1]
src=w/'build/opencamera/app/src/main/java/net/sourceforge/opencamera'
cc=(src/'cameracontroller/CameraController2.java').read_text()
preview=(src/'preview/Preview.java').read_text()
def snippet(s,a,b):
    i=s.index(a)
    return s[i:s.index(b,i)]
code='''public class Ready {
    static class LumiaWindowsArc {
        static String trace="";
        static boolean timing(){return true;}
        static void mark(String m){trace+=m+" ";}
        static boolean fnfActive,richCaptureActive;
        static boolean hdrSelector(){return false;}
        static boolean lowLightFusion(){return false;}
    }
    boolean app_is_paused,available;
    Object camera_controller=new Object();
    Runnable pending;
    int phase,PHASE_NORMAL,preview_started_state,PREVIEW_STARTED=1;
    Ready applicationInterface=this,reset_continuous_focus_handler=this;
    boolean canTakeNewPhoto(){return available;}
    void postDelayed(Runnable r,int ms){assert ms==40;pending=r;}
''' + snippet(preview,'    private int shotGeneration;', '    private final Handler reset_continuous_focus_handler') + '''
    boolean onceAdvertised=true,jpegOnlyStandard=true,want_raw=true,previewIsVideoMode,zslStandard,want_jpeg_r,has_iso,onceSession;
    String cameraIdS="0",flash_value="flash_off";
    int picture_width=4992,picture_height=3744,current_zoom_value,zoom_value_1x,q=95;
    Ready camera_settings=this;
    Object raw_size=this;
    enum SessionType {SESSIONTYPE_NORMAL}
    enum BurstType {BURSTTYPE_NONE}
    SessionType sessionType=SessionType.SESSIONTYPE_NORMAL;
    BurstType burst_type=BurstType.BURSTTYPE_NONE;
    int getJpegQuality(){return q;}
    boolean once(){
''' + snippet(cc,'        onceSession = onceAdvertised', '        if (onceSession) Log.i') + '''
        return onceSession;
    }
    void test(){
        checkShotReady(0,750);
        available=true; pending.run();
        preview_started_state=1; pending.run();
        assert LumiaWindowsArc.trace.equals("shutter_busy shutter_ready ");
        shotGeneration++;pending.run();assert LumiaWindowsArc.trace.equals("shutter_busy shutter_ready ");
        assert once();
        q=94;assert !once();q=95;
        jpegOnlyStandard=false;assert !once();jpegOnlyStandard=true;
        zslStandard=true;assert !once();zslStandard=false;
        cameraIdS="1";assert !once();cameraIdS="0";
        LumiaWindowsArc.fnfActive=true;assert !once();LumiaWindowsArc.fnfActive=false;
        current_zoom_value=1;assert !once();current_zoom_value=0;
        flash_value="flash_auto";assert !once();flash_value="flash_off";
        onceAdvertised=false;assert !once();
        System.out.println("PASS delayed shutter_ready, cancellation, HAL session opt-in and 8 exclusions");
    }
    public static void main(String[] args){new Ready().test();}
}'''
jdk=Path('$PROJECT/narzedzia/jdk17/bin')
with tempfile.TemporaryDirectory() as td:
    p=Path(td)/'Ready.java';p.write_text(code)
    subprocess.run([jdk/'javac','-d',td,p],check=True)
    subprocess.run([jdk/'java','-ea','-cp',td,'Ready'],check=True)
