"""Prepare a loop candidate from the founder's existing original recording."""
import sys, json
from pathlib import Path
root=Path(__file__).resolve().parents[2];sys.path.insert(0,str(root/'production/audio'))
from prepare_wave3_direct import prepare
p=Path(sys.argv[1]);output=root/'assets/music/alder_basin.ogg'
row=prepare(p,output,-18)
row.update(id='AWE-OST-ALDER-01',key='alder_basin',title='Beyond Stillwater',status='RUNTIME_PREPARED_PLAYBACK_TEST_PENDING',asset=output.name,credit='RESONANCE — GreenKappa Labs',distribution='Founder-supplied original music, authorized integration',scope='Alder Basin regional exploration')
row['source']['driveFileId']='1F2yB-odiKvioLa2T4WsYn3T3sDsbuWN8'
assert row['loop']['signalContinuityVerified'], row['loop']
p=root/'data/soundtrack-manifest.json';old=json.loads(p.read_text());old=[r for r in old if r.get('key')!='alder_basin']
for r in old:
 if r.get('key')=='ordinary_returned':r['status']='NATIVE_PLAYBACK_VERIFIED';r['auditionStatus']='Native finite cue playback tested in 0.115; human musical audition pending.'
p.write_text(json.dumps(old+[row],indent=2,ensure_ascii=False)+'\n');print(json.dumps(row,indent=2))
