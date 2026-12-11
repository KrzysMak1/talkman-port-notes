"""Only the observed ASCII %d DCC field-name formatting contract.

This is not a general CRT implementation. Unsupported formats, overflow and
invalid capacity abort the private decoder. No image/math values are formatted.
"""
def format_dcc_key(pattern,next_argument,capacity):
 if not 1<=capacity<=65536:raise BufferError('private formatter capacity')
 if any(c<32 or c>126 for c in pattern):raise ValueError('non-ASCII DCC key')
 parts=[];i=0
 while i<len(pattern):
  c=pattern[i];i+=1
  if c!=37:parts.append(bytes([c]));continue
  if i==len(pattern):raise ValueError('incomplete DCC key format')
  spec=pattern[i];i+=1
  if spec==37:parts.append(b'%')
  elif spec==100:
   value=next_argument()&0xffffffff
   if value&0x80000000:value-=0x100000000
   parts.append(str(value).encode('ascii'))
  else:raise ValueError('unsupported DCC key format '+chr(spec))
 result=b''.join(parts)
 if len(result)>=capacity:raise BufferError('DCC key output exceeds capacity')
 return result
