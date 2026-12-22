"""Extend F11 supervisor test, keep real protocol and process teardown."""
import sys
from pathlib import Path
p=Path(sys.argv[1])
s=p.read_text().replace('static int prop_on','static int warm;\nstatic int prop_on').replace('    return !strcmp(k,ARC_WORKER_PROP)', '    if (!strcmp(k,ARC_PREWARM_PROP)) return warm;\n    return !strcmp(k,ARC_WORKER_PROP)')
s=s.replace('#define connect fake_connect','#define send(fd,p,n,flags) write(fd,p,n)\n#define connect fake_connect').replace('#undef connect','#undef send\n#undef connect')
s=s.replace('    assert(!mkdir("thermal",', '''    int pair[2];
    assert(!socketpair(AF_UNIX,SOCK_SEQPACKET|SOCK_NONBLOCK,0,pair));
    client=pair[0];
    int ready[2];
    assert(!pipe(ready));
    pid_t pid=fork(); assert(pid>=0);
    if(!pid){
        signal(SIGTERM,SIG_DFL);
        assert(write(ready[1],"r",1)==1);
        for(;;) pause();
    }
    char r;
    assert(read(ready[0],&r,1)==1);
    close(ready[0]); close(ready[1]);
    g_wmgr.pid=pid; g_wmgr.camera=0;
    strcpy(g_wmgr.sock_path,"test.sock");
    beat.event=ARC_LIFECYCLE_HEARTBEAT;
    warm=1;
    wmgr_on_lifecycle(&beat,getpid(),geteuid()); // no OPEN
    warm=0; g_wmgr.camera_lease_ms[0]=1;
    wmgr_on_lifecycle(&beat,getpid(),geteuid());
    struct arc_worker_job req;
    assert(read(pair[1],&req,sizeof req)<0 && errno==EAGAIN);
    warm=1;
    wmgr_on_lifecycle(&beat,getpid(),geteuid());
    assert(read(pair[1],&req,sizeof req)==sizeof req);
    assert(arc_worker_job_valid(&req) && req.flags==ARC_WFLAG_PREWARM && !req.camera);
    wmgr_on_lifecycle(&beat,getpid(),geteuid());
    assert(read(pair[1],&req,sizeof req)<0 && errno==EAGAIN);
    beat.event=ARC_LIFECYCLE_CLOSE;
    wmgr_on_lifecycle(&beat,getpid(),geteuid());
    assert(read(pair[1],&req,sizeof req)==sizeof req && req.flags==ARC_WFLAG_SHUTDOWN);
    wmgr_stop("test",1);
    assert(kill(pid,0)==-1 && errno==ESRCH);
    assert(!g_wmgr.camera_lease_ms[0] && g_wmgr.pid<0 && !g_wmgr.sock_path[0]);
    close(pair[0]);close(pair[1]);client=-1;warm=0;
    puts("PASS no hint without OPEN/prop, one preview hint per PID, CLOSE reaped child");
    assert(!mkdir("thermal",''')
p.write_text(s)
