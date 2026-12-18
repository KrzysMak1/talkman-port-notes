"""Repack the archived uncompressed DNG for the captures without .packet."""
import numpy as np
import struct
def dng_pixels(path):
    data=path.read_bytes()
    assert data[:4]==b'II*\0'
    off,=struct.unpack_from('<I',data,4)
    cnt,=struct.unpack_from('<H',data,off)
    fields={k:(typ,n,v) for k,typ,n,v in struct.iter_unpack('<HHII',data[off+2:off+2+cnt*12])}
    w,h=fields[256][2],fields[257][2]
    assert fields[259][2]==1 and fields[278][2]==1 and fields[258][2]==16
    offsets=np.frombuffer(data,'<u4',h,fields[273][2])
    lengths=np.frombuffer(data,'<u4',h,fields[279][2])
    assert (lengths==w*2).all() and (np.diff(offsets)==w*2).all()
    return data[int(offsets[0]):int(offsets[0])+w*h*2]
def other(scene,files,env,work, vendor,series):
    if series=='A':
        p=scene/'A-wszystko'
        w,h,bayer,et,iso,ts,ag=5344,3744,2,32048,109,264006013412,558
        source=p/'IMG_20261217_183618.dng'
        files[b'dcc']=(vendor/'windows-rear.dcc').read_bytes()
        files[b'nvm']=(work/'camera-resume-20261104/nvm/original-parsed-nvm.bin').read_bytes()
        files[b'factory']=(vendor/'windows-factory-rear.bin').read_bytes()
        files[b'lsc']=(p/'arc-dump-rear-lsc.f32').read_bytes()
        env.update({b'TALKMAN_SENSOR_TEMP':b'42',b'TALKMAN_ARC_WIN_3A':b'1',b'TALKMAN_ARC_LSC_FD':b'11'})
    else:
        p=scene/'FB-przod-bez-nowych'
        w,h,bayer,et,iso,ag=2592,1944,1,21263,200,1024
        ts=int((p/'logcat.txt').read_text().split('RE16_ARC_META camera=1')[-1].split('raw_ns=')[1].split()[0])
        source=p/'IMG_20261217_185822.dng'
    pixels=dng_pixels(source)
    assert len(pixels)==w*h*2
    files[b'packet']=struct.pack('<10IQ2I',0x5741524c,2,w,h,w*2,10,bayer,et,iso,len(pixels),ts,ag,256)+pixels
def grid(kurre):
    planes=[]
    for ch in ('Gr','R','B','Gb'):
        key=b'\x16\x18\x0d\0\0Gain'+ch.encode()+b'\0'
        pos=kurre.index(key)+len(key)
        assert struct.unpack_from('<I',kurre,pos)[0]==825
        planes.append(np.frombuffer(kurre,'<f4',825,pos+52).reshape(25,33))
    return np.stack(planes,axis=-1)

def gain_map(path):
    """Android OpcodeList2, four GainMaps in Camera2 channel order."""
    b=path.read_bytes()
    ifd,=struct.unpack_from('<I',b,4)
    cnt,=struct.unpack_from('<H',b,ifd)
    tags={k:(typ,n,v) for k,typ,n,v in struct.iter_unpack('<HHII',b[ifd+2:ifd+2+cnt*12])}
    typ,length,pos=tags[51009]
    assert (typ,length)==(7,3908) and struct.unpack_from('>I',b,pos)[0]==4
    planes=[]
    for i in range(4):
        p=pos+4+i*976
        assert struct.unpack_from('>4I',b,p)==(9,0x1030000,1,960)
        top,left,h,w,plane,n,dy,dx,ny,nx=struct.unpack_from('>10I',b,p+16)
        assert (plane,n,dy,dx,ny,nx)==(0,1,2,2,13,17)
        if w==2592:assert (top,left)==[(0,1),(0,0),(1,1),(1,0)][i]
        planes.append(np.frombuffer(b,'>f4',221,p+92))
    return np.stack(planes,axis=-1).astype('<f4')
