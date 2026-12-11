"""Read-only MainOS system DLL extraction, including authenticated WOF streams.

No mounting, Data/Users traversal or writes to the original image. Unknown
reparse/compression formats are rejected. Saved PEs require ARM and checksum.
"""
from pathlib import Path
import ctypes,struct,sys,json,hashlib
P=Path(__file__).resolve().parent;R=P.parents[2]
sys.path[:0]=[str(R/'work/local-resources/pythonlib'),str(R/'work/windows-rear-camera-20261030/pythonlib')]
from dissect.ntfs import NTFS
from dissect.util.stream import RangeStream
import pefile

def decompress_wof(data,size,algorithm):
 # Original FILE_PROVIDER_INFO v1 algorithms0=XPRESS4K,1=LZX,2=XPRESS8K,3=XPRESS16K.
 if algorithm not in [0,1,2,3]or size<=0 or size>64*1024*1024:raise ValueError('unsupported WOF bounds')
 chunk={0:4096,1:32768,2:8192,3:16384}[algorithm];count=(size+chunk-1)//chunk;table=(count-1)*4
 if table>len(data):raise ValueError('truncated chunk table')
 offsets=(0,)+struct.unpack('<'+'I'*(count-1),data[:table])+(len(data)-table,)
 if any(a>b or b>len(data)-table for a,b in zip(offsets,offsets[1:])):raise ValueError('invalid chunk offsets')
 lib=ctypes.CDLL('libwim.so.15');h=ctypes.c_void_p()
 lib.wimlib_create_decompressor.argtypes=[ctypes.c_int,ctypes.c_size_t,ctypes.POINTER(ctypes.c_void_p)];lib.wimlib_create_decompressor.restype=ctypes.c_int
 lib.wimlib_decompress.argtypes=[ctypes.c_void_p,ctypes.c_size_t,ctypes.c_void_p,ctypes.c_size_t,ctypes.c_void_p];lib.wimlib_decompress.restype=ctypes.c_int
 lib.wimlib_free_decompressor.argtypes=[ctypes.c_void_p]
 if lib.wimlib_create_decompressor(2 if algorithm==1 else 1,chunk,ctypes.byref(h)):raise ValueError('cannot create decompressor')
 result=[]
 try:
  for i in range(count):
   b=data[table+offsets[i]:table+offsets[i+1]];n=min(chunk,size-i*chunk)
   if len(b)==n:raw=b
   else:
    source=ctypes.create_string_buffer(b);dest=ctypes.create_string_buffer(n)
    if lib.wimlib_decompress(source,len(b),dest,n,h):raise ValueError(f'failed chunk{i}')
    raw=dest.raw
   result.append(raw)
 finally:lib.wimlib_free_decompressor(h)
 return b''.join(result)

def read_system(fs,path):
 if not path.startswith('Windows/System32/')or '..'in path.split('/')or not path.lower().endswith('.dll'):raise ValueError('system DLLs only')
 record=fs.mft.get(path);size=record.size();names=[a.name for a in record.attributes[128]]
 if 'WofCompressedData'in names:
  rp=record.open(attr_type=192).read()
  tag,length,reserved,version,provider,provider_version,algorithm=struct.unpack('<IHHIIII',rp)
  if tag!=0x80000017 or length!=16 or reserved!=0 or(version,provider,provider_version)!=(1,2,1):raise ValueError('unknown WOF reparse')
  compressed=record.open('WofCompressedData').read();data=decompress_wof(compressed,size,algorithm)
  info=dict(compression='WOF',algorithm=algorithm,compressed_bytes=len(compressed),stream_sha256=hashlib.sha256(compressed).hexdigest())
 else:data=record.open().read();info=dict(compression='none')
 if len(data)!=size or data[:2]!=b'MZ':raise ValueError('not a full PE')
 pe=pefile.PE(data=data)
 if pe.FILE_HEADER.Machine!=0x1c4 or pe.OPTIONAL_HEADER.CheckSum!=pe.generate_checksum():raise ValueError('ARM PE checksum validation failed')
 return data,dict(path=path,bytes=size,sha256=hashlib.sha256(data).hexdigest(),machine=hex(pe.FILE_HEADER.Machine),checksum=hex(pe.OPTIONAL_HEADER.CheckSum),**info)

if __name__=='__main__':
 rows=[]
 with (R/'work/windows-restore-20261030/original-Windows-RM1104-full.img').open('rb')as f:
  fs=NTFS(RangeStream(f,176160768,2941255680))
  for name in sys.argv[1:]:
   if '/'in name or '\\'in name:raise ValueError('basename required')
   data,row=read_system(fs,'Windows/System32/'+name);dest=P/'windows-user-pipeline'/name
   if dest.exists()and dest.read_bytes()!=data:raise ValueError('refuse to overwrite different file')
   dest.write_bytes(data);rows.append(row);print('VERIFIED_ORIGINAL_SYSTEM_DLL',name,len(data),row['compression'])
 (P/'windows-user-pipeline/system-runtime-extraction.json').write_text(json.dumps(dict(source_read_only=True,files=rows),indent=2)+'\n')
