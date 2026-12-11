"""Bounded stock Ducati IQ extraction, preserving unknown units and fields.

The stock qccamcore8992.sys serializer names the AWB response LUT fields.
This is a provenance-preserving research artifact, not Android chromatix or
a completed conversion. No guessed gains or automatic image corrections.
"""
import hashlib
import json
import pathlib
import struct

root = pathlib.Path(__file__).resolve().parent
source = root.parent/'local-resources/extracted/windows-camera-dsp/dcc'
out = root/'front-stock-iq'
out.mkdir(mode=0o700,exist_ok=True)
results = []
for name in ['0A214000.dcc','0A214001.dcc']:
    data = (source/name).read_bytes()
    assert struct.unpack_from('>II',data)==(31,len(data))
    count = struct.unpack_from('<I',data,52)[0]
    pos = 56+6*count
    blocks = []
    for i in range(count):
        kind,size = struct.unpack_from('>HI',data,56+6*i)
        assert pos+size<=len(data)-4
        if kind==6:
            blocks.append((pos,data[pos:pos+size]))
        pos += size
    assert pos==len(data)-4 and len(blocks)==1
    absolute,hw = blocks[0]
    assert hw[0]==0 and int.from_bytes(hw[1:3],'little')==len(hw)
    children = {}
    pos = 4
    while pos<len(hw):
        kind,size,version = struct.unpack_from('<BHB',hw,pos)
        assert size>=4 and pos+size<=len(hw) and kind not in children
        raw = hw[pos:pos+size]
        children[kind] = dict(offset=absolute+pos,size=size,version=version,
                              sha256=hashlib.sha256(raw).hexdigest())
        (out/(name[:-4]+f'-hw-{kind:02x}.bin')).write_bytes(raw)
        pos += size
    assert pos==len(hw) and len(children)==hw[3]
    awb = children[4]
    raw = data[awb['offset']:awb['offset']+awb['size']]
    assert awb['version']==0
    n = raw[4]
    assert n==28 and 5+n*6<=len(raw)
    lut = [struct.unpack_from('<3H',raw,5+i*6) for i in range(n)]
    assert all(lut[i][2]<lut[i+1][2] for i in range(n-1))
    assert lut[0][2]==1887 and lut[-1][2]==25000
    awb['iChrResponseLutSize'] = n
    awb['iChrResponseLut'] = [dict(response_a=a,response_b=b,cct_kelvin=cct)
                              for a,b,cct in lut]
    awb['response_units'] = 'Not yet established from stock consumer; do not assume Q8 or invert into gains.'
    awb['field_name_evidence'] = 'qccamcore8992.sys 0x45d254 serializer: iVersion, iChrResponseLutSize, iChrResponseLut (3 entries per sample, 16-bit array).'
    cc = children[2]
    raw = data[cc['offset']:cc['offset']+cc['size']]
    n = raw[4]
    assert n==6 and cc['version']==0
    tags = list(raw[5:5+n])
    matrices = [struct.unpack_from('<9i',raw,5+n+36*i) for i in range(n)]
    sums = [[sum(m[j:j+3]) for j in [0,3,6]] for m in matrices]
    assert all(abs(v-65536)<=2 for row in sums for v in row)
    cc['leading_matrix_tags'] = tags
    cc['leading_matrices_q16_16'] = [list(m) for m in matrices]
    cc['row_sums'] = sums
    cc['layout_limit'] = 'Leading 6 matrices only; tag meanings, channel direction and remaining CC fields not converted.'
    results.append(dict(source=str(source/name),source_sha256=hashlib.sha256(data).hexdigest(),
                        hw_block_offset=absolute,hw_block_bytes=len(hw),
                        hw_block_sha256=hashlib.sha256(hw).hexdigest(),children=children))
assert results[0]['children'][4]['iChrResponseLut']==results[1]['children'][4]['iChrResponseLut']
(out/'inventory.json').write_text(json.dumps(dict(
    status='STOCK_DATA_EXTRACTED_NOT_ANDROID_IQ_CONVERSION',sources=results,
    response_luts_equal_across_revisions=True,
    driver_sha256=hashlib.sha256((root.parent/'local-resources/extracted/windows-camera-audio/qccamcore8992.sys').read_bytes()).hexdigest()),indent=2)+'\n')
print('PASS: 18 bounded HW IQ subblocks per revision; 28 original response points and 6 normalized matrices each')
