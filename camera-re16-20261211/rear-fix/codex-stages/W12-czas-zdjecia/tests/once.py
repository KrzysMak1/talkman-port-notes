"""Exercise the HAL's unscaled v1 path with real FDs, not the scaled v4 guard."""
import sys
s=sys.stdin.read()
s=s.replace('pairfd[7][2]','pairfd[12][2]').replace('iter < 7;','iter < 12;')
s=s.replace('if(iter>=3){','if(iter>=3 && iter<7){').replace('size_t nv12Bytes =','if(iter>=7){w=5344;h=3744;}\n        size_t nv12Bytes =')
s=s.replace('        if(iter==6) ++r.width;','''        if(iter==6) ++r.width;
        if(iter>=7){
            assert(fcntl(fds[0],F_ADD_SEALS,F_SEAL_WRITE|F_SEAL_GROW|F_SEAL_SHRINK)==0);
            if(iter==7) ++r.version;
            if(iter==8) assert(!ftruncate(fds[1],nv12Bytes-1));
            if(iter==9) ++r.width;
            if(iter==10) r.status=22;
        }''')
s=s.replace('    pthread_join(svcTid, nullptr);','''    workerProp=win1to1Prop=1;
    zoom.width=zoom.yStride=zoom.uvStride=4992;zoom.height=3744;zoom.rearZoom=1;
    zoom.uvOffset=zoom.width*zoom.height;
    std::vector<uint8_t> native(zoom.uvOffset*3/2,0xa5);
    zoom.base=native.data();
    for(unsigned frame=206;frame<=210;++frame) {
        talkmanArcStoreRaw(0,frame,rawNs2,rear.data(),rear.size(),5344,3744,6680);
        const int rc=talkmanArcApply(0,frame,etNs,200,rawNs2,true,zoom);
        if(frame<210){
            assert(rc<0);
            for(auto c:native)assert(c==0xa5);
        } else {
            assert(!rc && native[0]==reference[176] && native.back()==0);
        }
    }
    puts("PASS rear v1 sealable HAL RAW, native 4992x3744 intact for bad version/short file/width/status, replaced on success");
    pthread_join(svcTid, nullptr);''')
print(s)
