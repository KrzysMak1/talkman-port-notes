"""Exercise production N6 HAL without a listening socket. Keep sendmsg, ancillary FDs and reply."""
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text()
s=s.replace('static struct sockaddr_un gFakeSvcAddr;', 'static int pairfd[4][2], idx;')
a=s.index('            return __real_connect')
b=s.index('\n    }',a)
s=s[:a]+'''            return dup2(pairfd[idx++][0],fd)<0 ? -1 : 0;'''+s[b:]
s=s.replace('int lfd = *(int *)arg;', '(void)arg;').replace('iter < 2','iter < 4').replace('accept(lfd, nullptr, nullptr)','pairfd[iter][1]')
a=s.index('    char sockPath')
b=s.index('    pthread_t svcTid;',a)
s=s[:a]+'''    for(auto &p:pairfd) assert(socketpair(AF_UNIX,SOCK_SEQPACKET,0,p)==0);
'''+s[b:]
s=s.replace('fakeServiceThread, &lfd','fakeServiceThread, nullptr').replace('    close(lfd);','    for(auto &p:pairfd) close(p[0]);').replace('    unlink(sockPath);','')
s=s.replace('    pthread_join', '''    talkmanArcDropAll();
    talkmanZslStoreRaw(1, 200, rawNs2, rawBuf.data(), rawBuf.size(), w, h, stride);
    talkmanZslRecordMeta(1, 200, rawNs2, etNs, 20000000LL, 200, false, true);
    talkmanZslRegisterCapture(ci);
    usedZsl=false;
    t2.exifFlashMode=0x18;
    assert(talkmanArcApply(1,999,10000000LL,100,rawNs2+100000000LL,true,t2)==0);
    assert(usedZsl && !hasFlashExif && gCapturedV2.exif_flash_mode==0x10u);
    talkmanArcDropAll();
    win1to1Prop=0;
    zslProp=0;
    std::vector<uint8_t> rear(6680*3744,0x24);
    TalkmanArcTarget zoom{};
    zoom.width=640; zoom.height=480; zoom.yStride=zoom.uvStride=640;
    zoom.uvOffset=640*480;
    zoom.base=dstBuf.data();
    zoom.rearZoom=2;
    gNext=0;
    // An overlapping front timestamp must never supply a rear JPEG.
    talkmanArcStoreRaw(1,201,rawNs2,rawBuf.data(),rawBuf.size(),w,h,stride);
    talkmanArcStoreRaw(0,202,rawNs2,rear.data(),rear.size(),5344,3744,6680);
    assert(talkmanArcApply(0,202,etNs,200,rawNs2,true,zoom)==0);
    assert(dstBuf[0]==0 && dstBuf[zoom.uvOffset]==0);
    pthread_join''')
s=s.replace('send(c, &r, sizeof(r), MSG_NOSIGNAL)', 'write(c, &r, sizeof(r))')
s=s.replace('uint32_t w = 2592, h = 1944;', 'uint32_t w = iter==3 ? 5344:2592, h = iter==3 ? 3744:1944;')
s=s.replace('struct talkman_arc_reply r{};', """if (iter==3) {
            assert(q.camera==0);
            std::vector<uint8_t> pixels(nv12Bytes);
            for(unsigned y=936;y<2808;++y) memset(&pixels[y*w+1424],77,2496);
            for(unsigned y=468;y<1404;++y) memset(&pixels[(h+y)*w+1424],99,2496);
            assert(pwrite(fds[1],pixels.data(),pixels.size(),0)==(ssize_t)pixels.size());
        }
        struct talkman_arc_reply r{};""")
s=s.replace('rawNs2,true,zoom','rawNs2,false,zoom').replace('dstBuf[0]==0 && dstBuf[zoom.uvOffset]==0', 'dstBuf[0]==77 && dstBuf[zoom.uvOffset-1]==77 && dstBuf[zoom.uvOffset]==99')
print(s)
