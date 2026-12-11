#!/usr/bin/env python3
"""Replace only the Talkman DTB in a pinned working Android boot image."""
import argparse,hashlib,json,pathlib,struct,zlib
ap=argparse.ArgumentParser();ap.add_argument('--base',required=True);ap.add_argument('--dtb',required=True);ap.add_argument('--out',required=True);a=ap.parse_args()
raw=pathlib.Path(a.base).read_bytes();dtb=pathlib.Path(a.dtb).read_bytes();assert raw[:8]==b'ANDROID!' and dtb[:4]==b'\xd0\x0d\xfe\xed'
assert struct.unpack_from('>I',dtb,4)[0]==len(dtb)
page=struct.unpack_from('<I',raw,36)[0];ks=struct.unpack_from('<I',raw,8)[0];rs=struct.unpack_from('<I',raw,16)[0];ss=struct.unpack_from('<I',raw,24)[0];assert page==4096 and ss==0 and struct.unpack_from('<I',raw,40)[0]==0
align=lambda n:((n+page-1)//page)*page
kernel=raw[page:page+ks];ramdisk=raw[page+align(ks):page+align(ks)+rs]
d=zlib.decompressobj(16+zlib.MAX_WBITS);plain=d.decompress(kernel);assert d.eof
old_dtbs=d.unused_data;code=kernel[:len(kernel)-len(old_dtbs)];assert old_dtbs[:4]==b'\xd0\x0d\xfe\xed'
first_size=struct.unpack_from('>I',old_dtbs,4)[0];secondary=old_dtbs[first_size:];assert secondary[:4]==b'\xd0\x0d\xfe\xed' and struct.unpack_from('>I',secondary,4)[0]==len(secondary)
def android_id(k):
 h=hashlib.sha1()
 # This tree's mkbootimg also hashes the legacy dt section's zero length.
 for blob in [k,ramdisk,b'',b'']:h.update(blob);h.update(struct.pack('<I',len(blob)))
 return h.digest()+bytes(12)
assert raw[576:608]==android_id(kernel)
newkernel=code+dtb+secondary;header=bytearray(raw[:page]);struct.pack_into('<I',header,8,len(newkernel));header[576:608]=android_id(newkernel)
new=bytes(header)+newkernel+bytes((-len(newkernel))%page)+ramdisk+bytes((-len(ramdisk))%page)
assert new[48:576]==raw[48:576] and len(new)<35651584
out=pathlib.Path(a.out);out.parent.mkdir(parents=True,exist_ok=True);out.write_bytes(new)
sha=lambda x:hashlib.sha256(x).hexdigest()
r={'base':a.base,'base_sha256':sha(raw),'candidate':a.out,'sha256':sha(new),'size':len(new),'kernel_code_unchanged':True,'kernel_gzip_sha256':sha(code),'ramdisk_unchanged':True,'cmdline_unchanged':True,'secondary_dtb_unchanged':True,'old_talkman_dtb_sha256':sha(old_dtbs[:first_size]),'new_talkman_dtb_sha256':sha(dtb)}
out.with_suffix('.json').write_text(json.dumps(r,indent=2));print(json.dumps(r,indent=2))
