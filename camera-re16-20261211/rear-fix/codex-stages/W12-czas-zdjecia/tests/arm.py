"""Feed original qccamisp ISP routine and compiled Java history identical timestamps."""
from pathlib import Path
import tempfile,sys,subprocess
w=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(w.parents[1]/'neon-tuning/N5-worker-zsl/tests'))
from test_zsl_unicorn_and_pixels import run_unicorn_zsl
base=2**32-200000
cases=[]
for gap in [0,1,100000,400000,1000000,2000000]:
    for offset in [-1000,0,gap//2,gap,gap+1000]:
        for lag in [0,50,100,200,500]:
            t=base+offset
            answer=run_unicorn_zsl([base,base+gap],t)
            cases.append(f'{base*100} {(base+gap)*100} {(t+lag*10000)*100+99} {lag} {answer+1}')
jdk=Path('$PROJECT/narzedzia/jdk17/bin')
with tempfile.TemporaryDirectory() as td:
    path=Path(td)/'Oracle.java'
    path.write_text('''package net.sourceforge.opencamera.cameracontroller;
public class Oracle {
  public static void main(String[] args) {
    java.util.Scanner sc=new java.util.Scanner(System.in);
    int count=0;
    while(sc.hasNext()){
      long a=sc.nextLong(), b=sc.nextLong(), press=sc.nextLong();
      int lag=sc.nextInt(), ref=sc.nextInt();
      var h=new ZslHistory<AutoCloseable,Integer>(3);
      h.add(()->{},1,a,a,1);
      h.add(()->{},2,b,b,2);
      assert h.take(press,lag).frame==ref : count;
      count++;
    }
    assert count==150;
    System.out.println("PASS "+count+"/150 Java vs qccamisp 0x40cb70, duplicates, ties, crossing 2^32, lag 0..500");
  }
}''')
    subprocess.run([jdk/'javac','-d',td,path,w/'build/opencamera/app/src/main/java/net/sourceforge/opencamera/cameracontroller/ZslHistory.java'],check=True)
    subprocess.run([jdk/'java','-ea','-cp',td,'net.sourceforge.opencamera.cameracontroller.Oracle'],text=True,input='\n'.join(cases),check=True)
