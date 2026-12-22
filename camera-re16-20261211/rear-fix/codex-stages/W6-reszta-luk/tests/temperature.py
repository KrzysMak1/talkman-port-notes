"""Inject an IPC sample at connect and check the actual v2 worker packet."""
from pathlib import Path
w=Path(__file__).resolve().parents[1]
s=(w.parent/'F11-n5-poprawki/tests/manager.c').read_text()
s=s.replace('static int prop_on', '''static int late, connected, samples;
static int prop_on''').replace('    return !strcmp(k,ARC_WORKER_PROP)', '''    if (!strcmp(k,"persist.vendor.camera.talkman.re16.tempconnect")) return late;
    if (!strcmp(k,"persist.vendor.camera.talkman.re16.arcwin1to1") || !strcmp(k,TALKMAN_TEMP_PROP)) return 1;
    return !strcmp(k,ARC_WORKER_PROP)''')
s=s.replace('assert(client>=0','connected=1; assert(client>=0')
s=s.replace('#define connect fake_connect','''static enum talkman_temp_status snapshot(struct talkman_temp_record *r) {
    ++samples;
    *r=(struct talkman_temp_record){.count=1,.next=1,
        .samples={{.time_us=now_us(),.start_us=1,.generation=1,.celsius=connected?44:23}}};
    return TEMP_OK;
}
#define talkman_temp_snapshot snapshot
#define connect fake_connect''')
s=s.replace('int fd=memfd_create','connected=0;samples=0; int fd=memfd_create').replace('uint32_t elapsed=0;', '''uint64_t raw=(now_us()-10)*1000;
    assert(pwrite(fd,&raw,8,40)==8 && ftruncate(fd,56)==0);
    uint32_t elapsed=0;''')
s=s.replace('struct arc_worker_job job;', 'struct arc_worker_job_v2 job;').replace('job.sequence','job.base.sequence').replace('job.flags','job.base.flags')
s=s.replace('close(fd);close(pair','assert(samples==1 && job.base.sensor_temp==(late?44:23));close(fd);close(pair')
s=s.replace('ipc(1,0);','ipc(1,0);late=1;ipc(1,0);').replace('send(pair[1],&rep,sizeof(rep),0)','write(pair[1],&rep,sizeof(rep))')
s=s.replace('run_persistent_analyzer(0,fd,fd','run_persistent_analyzer(0,fd,out')
s=s.replace('int rc=run_persistent_analyzer', 'int out=memfd_create("out",MFD_CLOEXEC); assert(out>=0); int rc=run_persistent_analyzer').replace('close(fd);close(pair','close(out);close(fd);close(pair')
print(s)
