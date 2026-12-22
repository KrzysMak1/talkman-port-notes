"""Extend W6's socketpair case with real LowRes bytes. No listening socket."""
import sys
s=sys.stdin.read()
def sub(before,after):
    global s
    assert s.count(before)==1, before
    s=s.replace(before,after)
sub('CMSG_SPACE(2 * sizeof(int))','CMSG_SPACE(3 * sizeof(int))')
sub('int fds[2] = {-1, -1};','int fds[3] = {-1, -1, -1};')
sub('memcpy(fds, CMSG_DATA(cm), sizeof(fds));','memcpy(fds, CMSG_DATA(cm), cm->cmsg_len-CMSG_LEN(0));')
sub('uint32_t w = iter==3 ? 5344:2592, h = iter==3 ? 3744:1944;', '''
        if(iter==3){
            assert(q.version==4 && fds[2]>=0);
            uint32_t z[4]={};
            assert(pread(fds[2],z,16,0)==16);
            assert(z[0]==0x40000000 && z[1]==640 && z[2]==480 && !z[3]);
            close(fds[2]);
        } else assert(q.version==1 && fds[2]<0);
        uint32_t w=iter==3?640:2592,h=iter==3?480:1944;''')
a=s.index('            std::vector<uint8_t> pixels')
b=s.index('        struct talkman_arc_reply r{};',a)
s=s[:a]+'''            assert(pwrite(fds[1],reference,sizeof(reference),0)==sizeof(reference));
        }
'''+s[b:]
sub('static void *fakeServiceThread','static unsigned char reference[640*480*3/2];\nstatic void *fakeServiceThread')
sub('    pthread_t svcTid;', '''    FILE *f=fopen(getenv("LOWRES"),"rb");
    assert(f && fread(reference,1,sizeof(reference),f)==sizeof(reference));
    fclose(f);
    pthread_t svcTid;''')
sub('    assert(dstBuf[0]==77 && dstBuf[zoom.uvOffset-1]==77 && dstBuf[zoom.uvOffset]==99);','''    assert(!memcmp(reference,dstBuf.data(),sizeof(reference)));
    puts("PASS HAL v4 2x 640x480, SCM_RIGHTS, LowRes NV12 bit-exact");''')
sub('    zoom.rearZoom=2;','''    zoom.rearZoom=2;
    workerProp=0;
    scalerProp=1;
    zoom.nv21=false;
    assert(useWindowsScaler(zoom,false));
    workerProp=1; assert(!useWindowsScaler(zoom,false)); workerProp=0;
    assert(!useWindowsScaler(zoom,true));
    scalerProp=0; assert(!useWindowsScaler(zoom,false)); scalerProp=1;
    uint8_t src[]={1,2,3,4,5,6,7,8,9,10,11,12}, dst[21]={};
    TalkmanArcTarget pad{}; pad.base=dst; pad.width=4; pad.height=2; pad.nv21=true;
    pad.yOffset=1; pad.uvOffset=15; pad.yStride=pad.uvStride=6;
    copyScaled(src,pad);
    assert(!memcmp(dst+1,src,4) && !memcmp(dst+7,src+4,4));
    assert(!dst[5] && !dst[14] && dst[15]==10 && dst[16]==9 && dst[17]==12 && dst[18]==11 && !dst[19]);''')
sub('pairfd[4][2]', 'pairfd[7][2]')
sub('iter < 4;', 'iter < 7;')
s=s.replace('iter==3','iter>=3')
sub('        r.height = h;', '''        r.height = h;
        if(iter==4) ++r.version;
        if(iter==5) assert(ftruncate(fds[1],nv12Bytes-1)==0);
        if(iter==6) ++r.width;''')
sub('    pthread_join(svcTid, nullptr);','''    for(unsigned frame=203;frame<=205;++frame) {
        memset(dstBuf.data(),0xa5,sizeof(reference));
        talkmanArcStoreRaw(0,frame,rawNs2,rear.data(),rear.size(),5344,3744,6680);
        assert(talkmanArcApply(0,frame,etNs,200,rawNs2,false,zoom)==-EIO);
        for(size_t i=0;i<sizeof(reference);++i) assert(dstBuf[i]==0xa5);
    }
    puts("PASS bad version, truncated output and wrong width leave target intact");
    pthread_join(svcTid, nullptr);''')
print(s)
