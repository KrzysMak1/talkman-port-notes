import pathlib,struct,json,hashlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];rows=[]
def elf(p):
 b=p.read_bytes();e=struct.unpack_from('<16sHHIIIIIHHHHHH',b);assert e[0][:5]==b'\x7fELF\x01';headers=[struct.unpack_from('<10I',b,e[6]+i*e[11])for i in range(e[12])];st=headers[e[13]];strings=b[st[4]:st[4]+st[5]]
 return b,{strings[s[0]:].split(b'\0',1)[0].decode():s for s in headers}
for name in ['talkman-stock-afd','talkman-stock-awbd']:
 old=R/'outputs/camera-wb-presets-20261107/live/vendor/bin'/name;new=R/'work/android/out/target/product/talkman/vendor/bin'/name;a,sa=elf(old);b,sb=elf(new);assert set(sa)==set(sb);compared=[]
 for key,s in sa.items():
  if not s[2]&2 or key=='.note.gnu.build-id':continue
  t=sb[key];assert s==t,(name,key,'layout changed');assert s[1]==8 or a[s[4]:s[4]+s[5]]==b[t[4]:t[4]+t[5]],(name,key,'runtime content changed');compared.append(key)
 masked_a=bytearray(a);masked_b=bytearray(b)
 for section in ['.note.gnu.build-id','.gnu_debugdata']:
  x,y=sa[section],sb[section];assert x==y
  masked_a[x[4]:x[4]+x[5]]=bytes(x[5]);masked_b[y[4]:y[4]+y[5]]=bytes(y[5])
 assert masked_a==masked_b,(name,'difference outside build-ID/debug data')
 rows.append(dict(file='bin/'+name,status='PASS',old_sha256=hashlib.sha256(a).hexdigest(),new_sha256=hashlib.sha256(b).hexdigest(),identical_allocated_sections=compared,differences='Build ID and compressed debug information only; executable runtime content and layout unchanged.'))
 print('PASS identical loaded executable/data/relocation sections',name)
(P/'worker-runtime-identity.json').write_text(json.dumps(dict(status='PASS',workers=rows),indent=2)+'\n')
