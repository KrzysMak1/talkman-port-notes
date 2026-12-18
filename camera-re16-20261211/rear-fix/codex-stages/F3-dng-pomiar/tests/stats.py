from pathlib import Path
import statistics,re,sys
logs=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1]/'logs'
print('### Seria końcowa E9a\n\nmeasure.sh 10 rc=0. Każde uruchomienie w świeżym procesie. Mediana / p90 w ms, p90 jako 9. obserwacja po sortowaniu.\n')
data=[]
for scene in ('FA','A'):
    hashes=set()
    rows=[]
    for i in range(1,11):
        text=(logs/f'{scene}{i}.log').read_text()
        assert 'worker rc 0' in text and 'compiles=30 links=22' in text and 'direct=1' in text
        hashes.add(re.search(r'NV12 (\w+)',text)[1])
        values=dict((k,int(v)/1000) for k,v in re.findall(r'(\w+)_us=(\d+)',text) if k!='exposure')
        assert len(values)==12 and min(values.values())>0
        rows.append(values)
    assert len(hashes)==1
    print(f'{scene} 10/10 rc=0, NV12 SHA-256 `{hashes.pop()}`.\n')
    data.append(rows)
print('| Etap | FA | A |\n|---|---:|---:|')
for k in data[0][0]:
    def stat(rows):
        v=sorted(r[k] for r in rows)
        return f'{statistics.median(v):.3f} / {v[8]:.3f}'.replace('.',',')
    print('|',k,'|',stat(data[0]),'|',stat(data[1]),'|')
