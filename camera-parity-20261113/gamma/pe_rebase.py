"""Relocate ARM Thumb PE images without modifying source files or code logic."""
import struct

def _thumb_immediate(data,offset):
    a,b=struct.unpack_from('<HH',data,offset)
    return ((a&15)<<12)|((a&0x400)<<1)|((b&0x7000)>>4)|(b&255)

def _write_thumb_immediate(data,offset,value):
    a,b=struct.unpack_from('<HH',data,offset)
    a=(a&~0x40f)|((value>>12)&15)|((value&0x800)>>1)
    b=(b&~0x70ff)|((value&0x700)<<4)|(value&255)
    struct.pack_into('<HH',data,offset,a,b)

def rebase_arm_pe(pe,base):
    if pe.FILE_HEADER.Machine!=0x1c4 or base&4095:
        raise ValueError('ARM Thumb image and aligned base required')
    data=bytearray(pe.get_memory_mapped_image());delta=base-pe.OPTIONAL_HEADER.ImageBase
    if not delta:return bytes(data)
    for block in pe.DIRECTORY_ENTRY_BASERELOC:
        for entry in block.entries:
            p=entry.rva
            if entry.type==0:continue
            if p<0 or p+8>len(data):raise ValueError('relocation outside image')
            if entry.type==3:
                value=struct.unpack_from('<I',data,p)[0]
                struct.pack_into('<I',data,p,(value+delta)&0xffffffff)
            elif entry.type==7:
                lo,hi=struct.unpack_from('<II',data,p)
                a,b,c,d=struct.unpack_from('<4H',data,p)
                if a&0xfbf0!=0xf240 or c&0xfbf0!=0xf2c0 or (b&0xf00)!=(d&0xf00):
                    raise ValueError('not a matching MOVW/MOVT relocation')
                value=_thumb_immediate(data,p)|(_thumb_immediate(data,p+4)<<16)
                value=(value+delta)&0xffffffff
                _write_thumb_immediate(data,p,value&0xffff)
                _write_thumb_immediate(data,p+4,value>>16)
            else:raise ValueError('unsupported ARM relocation '+str(entry.type))
    return bytes(data)
