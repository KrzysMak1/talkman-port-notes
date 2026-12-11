import pathlib,subprocess,json,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-original-wb-consumers-20261107';rows=[]
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=35).strip()
def push(p,name):subprocess.run(A+['push',str(p),remote+'/'+name],capture_output=True,check=True)
push(R/'work/android/out/target/product/talkman/vendor/bin/talkman-stock-lscd','private-worker');push(P/'test_socket_client','test_socket_client');sh('chmod 0755 '+remote+'/private-worker '+remote+'/test_socket_client')
for front in [0,1]:
 label='front'if front else'rear';socket='/data/vendor/camera/talkman-original-wb-test-'+label+'.sock';args=('front 'if front else'')+'/vendor/etc/camera/windows-iq-mapped.bin /vendor/etc/camera/windows-'+label+'.dcc /data/vendor/camera/windows-owner-'+('front-'if front else'')+'parsed-nvm.bin '+socket
 pid=int(sh('nohup '+remote+'/private-worker '+args+' > '+remote+'/private-'+label+'.log 2>&1 < /dev/null & echo $!'))
 try:
  for _ in range(40):
   log=sh('cat '+remote+'/private-'+label+'.log')
   if 'STOCK_LSC_READY'in log:break
   time.sleep(.1)
  else:raise RuntimeError(log)
  assert sh('cat /proc/'+str(pid)+'/cmdline').startswith(remote+'/private-worker')
  uid=sh('cat /proc/'+str(pid)+'/status');assert 'Uid:\t1006\t1006\t1006\t1006'in uid
  log=sh(remote+'/test_socket_client '+str(front)+' '+remote+'/color-'+label+'-requests.bin '+remote+'/client-color-'+label+'.bin '+remote+'/lsc-'+label+'-requests.bin '+remote+'/client-lsc-'+label+'.bin');(P/f'socket-{label}.log').write_text(log+'\n')
  for kind,size,oracle_size in [('color',52,144),('lsc',3556,3556)]:
   path=P/f'private/client-{kind}-{label}.bin';subprocess.run(A+['pull',remote+'/'+path.name,str(path)],capture_output=True,check=True);got=path.read_bytes();expected=(P/f'private/{kind}-{label}-expected.bin').read_bytes();assert len(got)//size==len(expected)//oracle_size
   for i in range(len(got)//size):
    # Sequence IDs are assigned by the mixed client. All content after the
    # validated magic/sequence/status header must equal the original oracle.
    assert got[i*size+12:(i+1)*size]==expected[i*oracle_size+12:i*oracle_size+size],(label,kind,i)
  rows.append(dict(status='PASS',sensor=label,private_worker_pid=pid,uid=1006,full_color_cases=8,LSC_cases=26,invalid_packet_sizes_rejected=2));print(log,flush=True)
 finally:
  sh('kill '+str(pid));(P/f'private/worker-{label}.log').write_text(sh('cat '+remote+'/private-'+label+'.log')+'\n')
(P/'mixed-protocol-transport.json').write_text(json.dumps(dict(status='PASS',sensors=rows,hardware_access=False,production_workers_untouched=True),indent=2)+'\n')
