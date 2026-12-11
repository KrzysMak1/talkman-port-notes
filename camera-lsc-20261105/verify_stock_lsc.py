"""Verify and export the actual stock owner LSC meshes, without installing them."""
from pathlib import Path
import hashlib, json, math, struct
P=Path(__file__).resolve().parent;ROOT=P.parents[1]
base=json.loads((P/'original-lsc-conversion-0x0.json').read_text())
for version in ['0xffffffff','0x20002']:
    other=json.loads((P/('original-lsc-conversion-'+version+'.json')).read_text())
    assert [(n['address'],n['bytes'],n['sha256']) for n in base['nodes']] == [
        (n['address'],n['bytes'],n['sha256']) for n in other['nodes']]

def memory(metadata):
    nodes={int(n['address'],16):n for n in metadata['nodes']}
    def read(address):
        node=nodes[address];data=(P/node['file']).read_bytes()
        assert len(data)==node['bytes']
        assert hashlib.sha256(data).hexdigest()==node['sha256']
        return data
    return read

read=memory(base);root=read(int(base['object'],16))
source=json.loads((ROOT/'work/windows-rear-camera-20261030/parser-port/complete-parameters-0006.json').read_text())
component=next(c for c in source['components'] if c['object_offset']=='0xd0')
fields={f['name']:f for f in component['fields']}
dcc=fields['iLSCLUTS']['values']
def tables(read, pointer, count):
    output=[]
    for address in struct.unpack('<'+'I'*count,read(pointer)):
        raw=read(address);w,h=struct.unpack_from('<HH',raw)
        channels=[]
        for offset in [0x14,0x18,0x1c,0x20]:
            values=struct.unpack('<'+str(w*h)+'f',read(struct.unpack_from('<I',raw,offset)[0]))
            assert all(math.isfinite(x) and x>0 for x in values)
            channels.append(dict(original_struct_offset=hex(offset),
                                 minimum=min(values),maximum=max(values),values=values))
        output.append(dict(width=w,height=h,original_illuminant_id=struct.unpack_from('<I',raw,4)[0],
                           original_CCT=struct.unpack_from('<i',raw,16)[0],channels=channels))
    return output
raw_tables=tables(read,struct.unpack_from('<I',root,0x20)[0],8)
owner_tables=tables(read,struct.unpack_from('<I',root,0x10)[0],8)
matches=[]
for row in raw_tables:
    planes=[]
    for channel in row['channels']:
        v=channel['values']
        match=[(i,c) for i in range(8) for c in range(4)
               if all(v[k]==dcc[i*1200+k*4+c] for k in range(300))]
        assert len(match)==1,match
        planes.append(match[0])
    assert [v[1] for v in planes]==[1,0,3,2]
    assert len(set(v[0] for v in planes))==1
    matches.append(dict(illuminant=row['original_illuminant_id'],source_dcc_table=planes[0][0],
                        source_interleaved_channel_order=[v[1] for v in planes]))
assert all((r['width'],r['height'])==(20,15) for r in owner_tables)
assert any(a['channels'][0]['values']!=b['channels'][0]['values'] for a,b in zip(raw_tables,owner_tables))

generator=json.loads((P/'stock-generator-construction.json').read_text())
gr=memory(generator);core=gr(int(generator['core'],16))
mesh_set=gr(struct.unpack_from('<I',core,0xdc)[0])
assert mesh_set[0]==8
meshes=tables(gr,struct.unpack_from('<I',mesh_set,0xc)[0],8)
assert all((r['width'],r['height'])==(17,13) for r in meshes)
for name,rows in [('owner-base-20x15',owner_tables),('owner-base-17x13',meshes)]:
    data=b''.join(struct.pack('<'+str(len(c['values']))+'f',*c['values'])
                  for row in rows for c in row['channels'])
    file=P/(name+'.f32le');file.write_bytes(data)
    (P/(name+'.json')).write_text(json.dumps(dict(
        original_converter='0x49cc30',original_generator='0x4d4d94',
        source_NVM_sha256=base['source_NVM_sha256'],
        reference_pixels=generator['stock_reference_pixels'],
        tables=rows,payload_sha256=hashlib.sha256(data).hexdigest(),
        payload_order='table, original struct channel offset, row-major sample; little-endian float32',
        adaptive_RI_strength_not_applied=True,live_crop_not_validated=True,
        installed_to_phone=False),indent=2)+'\n')
proof=dict(status='PASS',original_converter_accepted_real_NVM=True,
           unknown_version_fields_all_105_allocations_byte_identical=True,
           original_DCC_all_9600_values_matched=True,source_channel_mapping=matches,
           owner_normalized_tables=8,owner_base_grid=[20,15],
           original_generator_output_tables=8,original_generator_grid=[17,13],
           original_generator_reference_pixels=generator['stock_reference_pixels'],
           installed_to_phone=False,full_Windows_LSC_parity=False,
           remaining=['verify live Android crop versus stock reference 5344x3744',
                      'verify Android ISP44 binary table ABI and physical channel names',
                      'preserve stock dynamic CCT/response selection and RI strength',
                      'original front LSC requires unknown per-unit front NVM'])
(P/'verified-stock-lsc.json').write_text(json.dumps(proof,indent=2)+'\n')
print('PASS stock LSC: 9600 source samples, all 105 allocations invariant, eight real owner 20x15 -> 17x13 base meshes')
