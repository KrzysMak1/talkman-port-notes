"""Use real Java methods. Stub Android I/O at the provider, scan and rename boundary."""
from pathlib import Path
import tempfile,subprocess
w=Path(__file__).resolve().parents[1]
j=w/'build/opencamera/app/src/main/java/net/sourceforge/opencamera'
cc=(j/'cameracontroller/CameraController2.java').read_text()
s=(j/'ImageSaver.java').read_text()
def block(text,x,y):
    i=text.index(x)
    return text[i:text.index(y,i)]
src='''package net.sourceforge.opencamera;
import java.io.*;
import java.util.*;
import java.nio.file.*;
public class Test {
 static class CaptureResult {
  static int CONTROL_AF_MODE_CONTINUOUS_PICTURE=4,FLASH_MODE_OFF=0,CONTROL_AE_MODE_ON=1,
   CONTROL_AF_STATE_PASSIVE_FOCUSED=2,CONTROL_AF_STATE_FOCUSED_LOCKED=4,
   CONTROL_AE_STATE_CONVERGED=2,CONTROL_AE_STATE_LOCKED=3;
 }
'''+block(cc,'    static boolean stableForStill','    public boolean skipStableAf')+'''
 static class Uri {}
 static class Request {}
 static class Log {static void w(String a,String b){}}
 static String TAG="test";
 static class LumiaWindowsArc {
  static int limit=2;
  static boolean backgroundEnabled(){return true;}
  static int backgroundLimit(){return limit;}
  static void mark(String m){}
  static byte[] process(Context c, byte[] input) {return c.fail?input:c.result.clone();}
 }
 static class Context {
  boolean fail,renameFail;
  File file;
  byte[] result;
  Context getContentResolver(){return this;}
  void notifyChange(Uri uri,Object o){}
 }
 static class ExifHandler {
  static void updateExif(Context c,Request r,File f,Uri u) throws IOException {
   if(c.renameFail) throw new IOException("EXIF");
  }
 }
 static class MediaScannerConnection {static void scanFile(Context c,String[] paths,String[] mime,Object callback){}}
 static File publishedFile(Context c,Uri uri){return c.file;}
 static class Os {
  static boolean deny;
  static void rename(String from,String to) throws IOException {
   if(deny) throw new IOException("rename");
   Files.move(Path.of(from),Path.of(to),StandardCopyOption.ATOMIC_MOVE,StandardCopyOption.REPLACE_EXISTING);
  }
 }
'''+block(s,'    private static final java.util.concurrent.atomic.AtomicInteger arcJobs','    private static File publishedFile')+block(s,'    private static byte[] digest','    private void arcJobFinished').replace('android.content.','').replace('android.media.','').replace('android.system.','')+'''
 public static void main(String[] args)throws Exception {
   int yes=0,total=0;
   for(int a=-1;a<=6;a++) for(int e=-1;e<=5;e++) for(int m=0;m<6;m++)for(int l=0;l<3;l++)for(int x=0;x<5;x++){
    boolean ok=stableForStill(a<0?null:a,e<0?null:e,m,l,x);
    assert ok==((a==2||a==4)&&(e==2||e==3)&&m==4&&l==0&&x==1);
    total++; if(ok)yes++;
   }
   assert yes==4 && !stableForStill(2,2,null,0,1)&&!stableForStill(2,2,4,null,1)&&!stableForStill(2,2,4,0,null);
   System.out.println("PASS AF/AE "+yes+"/"+total+" plus missing values");
   assert !claimSlot(0)&&claimSlot(1)&&!claimSlot(1)&&claimSlot(2)&&!claimSlot(2)&&!claimSlot(9);
   assert arcQueueFull(0);
   arcJobs.set(0);
   Context c=new Context(); c.file=new File(args[0],"test.jpg");Path output=c.file.toPath();
   byte[] original=Files.readAllBytes(Path.of(args[1]));c.result=Files.readAllBytes(Path.of(args[2]));
   byte[] want=LumiaExifIso.apply(c.result.clone());
   for(int mode=0;mode<7;mode++){
    Files.write(output,original);
    byte[] snap=digest(c.file);
    c.fail=mode==1; c.renameFail=mode==2; Os.deny=mode==3; LumiaWindowsArc.limit=mode==4?0:1;
    if(mode==5)Files.write(output,new byte[]{9});
    if(mode==6)Files.delete(output);
    try {replacePhoto(c,new Uri(),new Request(),original,c.file,snap);assert mode==0||mode==1||mode==4;}
    catch(IOException ex){assert mode==2||mode==3||mode==5||mode==6;}
    if(mode==6)assert !Files.exists(output);
    else assert Arrays.equals(Files.readAllBytes(output),mode==0?want:mode==5?new byte[]{9}:original);
    assert c.file.getParentFile().listFiles((dir,n)->n.startsWith(".arc-")).length==0;
   }
   System.out.println("PASS bounded jobs, atomic JPEG/ISO "+want.length+" bytes, ARC error, EXIF error, denied rename, RAM, edit, deletion");
 }
}'''
jdk=Path('$PROJECT/narzedzia/jdk17/bin')
with tempfile.TemporaryDirectory() as td:
    t=Path(td);f=t/'Test.java';f.write_text(src)
    subprocess.run([jdk/'javac','-d',t,f,j/'LumiaExifIso.java'],check=True)
    subprocess.run([jdk/'java','-ea','-cp',t,'net.sourceforge.opencamera.Test',t,w.parents[2]/'phone/Y2-worker1.jpg',w.parents[2]/'phone/Y2-worker2.jpg'],check=True)
