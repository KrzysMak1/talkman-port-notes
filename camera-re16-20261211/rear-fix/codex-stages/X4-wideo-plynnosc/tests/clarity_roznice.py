import sys,collections
a=open(sys.argv[1],'rb').read();b=open(sys.argv[2],'rb').read();o=0
for w,h in((1920,1080),(1280,720),(1440,1080),(640,480)):
  for cam in(0,1):
    for n in('szum','gradient','tekstura','kolor'):
      A=a[o:o+w*h];B=b[o:o+w*h];o+=w*h
      c=collections.Counter(map(lambda p,q:abs(p-q),A,B));m=max(c)
      where=[(i%w,i//w,A[i],B[i]) for i in range(w*h) if abs(A[i]-B[i])>1][:3] if m>1 else []
      print(w,h,'kam',cam,n,'max',m,'rozne %.4f%%'%(100*(1-c[0]/(w*h))),'>1:',sum(v for k,v in c.items() if k>1),where)
