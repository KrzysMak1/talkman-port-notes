#!/usr/bin/env python3
"""List the configuration items of a Qualcomm MCFG MBN (read-only, host only).

  python3 -I mbn_items.py FILE.mbn [--ims] [--json OUT.json]

Layout decoded from the Lumia 950 MBNs (MPSS.BO.2.5): ELF; the LOAD segment starts with
"MCFG" (u16 format version, u16 config type, u32 item count, ...), followed by items:
  u32 item_length (whole item), u8 type, u8 attributes, u16 reserved, then TLVs
  (u16 tag, u16 length, value).  type 1 = NV item (first TLV/bytes carry the NV id),
  type 2 = EFS file (tag 1 = NUL-terminated path, tag 2 = file data).
The last item is the MCFG_TRL trailer. Unknown types are listed raw. Nothing is written.
"""
import argparse
import json
import struct
import sys


def load_segment(data):
    if data[:4] != b'\x7fELF':
        sys.exit('not an ELF MBN')
    phoff, = struct.unpack_from('<I', data, 0x1c)
    phnum, = struct.unpack_from('<H', data, 0x2c)
    for i in range(phnum):
        p_type, off, _, _, filesz = struct.unpack_from('<5I', data, phoff + 32 * i)
        if p_type == 1:  # PT_LOAD
            return data[off:off + filesz]
    sys.exit('no LOAD segment')


def items(seg):
    if seg[:4] != b'MCFG':
        sys.exit('LOAD segment does not start with MCFG')
    version, cfg_type, count = struct.unpack_from('<HHI', seg, 4)
    # 16-byte header, then a version record: u16 id (0x1383), u16 len, value
    ver_id, ver_len = struct.unpack_from('<HH', seg, 16)
    mcfg_version = int.from_bytes(seg[20:20 + ver_len], 'little')
    pos = 20 + ver_len
    out = []
    while pos + 8 <= len(seg):
        length, typ, attrib, _ = struct.unpack_from('<IBBH', seg, pos)
        if length < 8 or pos + length > len(seg):
            break
        body = seg[pos + 8:pos + length]
        item = dict(offset=pos, length=length, type=typ, attrib=attrib)
        if typ == 2:
            tlv, p = {}, 0
            while p + 4 <= len(body):
                tag, ln = struct.unpack_from('<HH', body, p)
                tlv[tag] = body[p + 4:p + 4 + ln]
                p += 4 + ln
            item['path'] = tlv.get(1, b'').rstrip(b'\0').decode('ascii', 'replace')
            item['data'] = tlv.get(2, b'').hex()
        elif typ == 1 and len(body) >= 4:
            nv_id, size = struct.unpack_from('<HH', body, 0)
            item['nv_id'] = nv_id
            item['data'] = body[4:4 + size].hex()
        else:
            item['raw'] = body.hex()
            if b'MCFG_TRL' in body:
                item['trailer'] = True
        out.append(item)
        pos += length
    return dict(version=version, config_type=cfg_type, declared_items=count,
                mcfg_version='0x%08x' % mcfg_version, items=out)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('mbn')
    ap.add_argument('--ims', action='store_true', help='only IMS / voice-domain related items')
    ap.add_argument('--json')
    a = ap.parse_args()
    info = items(load_segment(open(a.mbn, 'rb').read()))
    rows = info['items']
    if a.ims:
        keys = ('/ims/', 'imshandover', 'voice_domain', 'sms_domain', 'ims_', 'volte')
        rows = [r for r in rows if any(k in r.get('path', '') for k in keys)]
    print('MCFG version %d type %d, %d items declared, %d parsed' %
          (info['version'], info['config_type'], info['declared_items'], len(info['items'])))
    for r in rows:
        label = r.get('path') or ('NV %s' % r.get('nv_id')) if r['type'] in (1, 2) else 'type %d' % r['type']
        data = r.get('data', r.get('raw', ''))
        print('%-60s %4dB %s' % (label, len(data) // 2, data[:48]))
    if a.json:
        json.dump(dict(info, items=rows), open(a.json, 'w'), indent=1)


if __name__ == '__main__':
    main()
