"""Founder-provided RESONANCE realm tracks. Source WAVs remain in authorized
Drive archive; exact hashes documented. Use established native loop mastering."""
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import sys,json
from prepare_wave3_direct import prepare
root=Path(__file__).resolve().parents[2]
records=[
 ("astral_coordinates","Coordinates of Absence","1EtYLCvXhm0X1TL0wKM17yJmTHkQQ64-O",-18),
 ("astral_angles","The Space Between Angles","1kLc5b3L8JanlyB2-iCW3VHQYJZPra-Km",-18),
 ("dark_last_street","The Last Street","1lFwyOIoPBpQO2eV2QjklvhJB3M-9zs0Y",-18),
 ("dark_repeat","We Have Been Here Before","1RE5NVqWb9aZDcBgq6tn4pziCKB_U6eMD",-18),
 ("dark_lost_property","Lost Property","1odkbRrR-rYZLnxrFB8FWhnsVKFKtdHZv",-19),
 ("dark_platform_three","Platform Three","19WtioHApAILhmMhWvYci7R54F0aRnfkx",-17)]
def run(record):
 key,title,drive_id,target=record
 p=Path(sys.argv[1])/(title+'.wav');output=root/'assets/music'/(key+'.ogg')
 row=prepare(p,output,target)
 row.update(id='AWE-OST-REALM-'+key,key=key,title=title,status='RUNTIME_CANDIDATE',asset=output.name,credit='RESONANCE — GreenKappa Labs',distribution='Founder-supplied original audio authorized for integration',placement=key)
 row['source']['driveFileId']=drive_id
 print(key,row['runtimeLUFS'],row['loop']['signalContinuityVerified'],flush=True)
 return row
if __name__=='__main__':
 with ProcessPoolExecutor(max_workers=3) as pool: rows=list(pool.map(run,records))
 # Keep rejected derivatives out of runtime until the objective seam gate passes.
 audit=Path(sys.argv[1])/'realm-track-audit.json'
 audit.write_text(json.dumps(rows,indent=2)+'\n')
 rejected=[r for r in rows if not r['loop']['signalContinuityVerified']]
 for r in rejected:
  (root/'assets/music'/r['asset']).replace(Path(sys.argv[1])/('rejected-'+r['asset']))
 rows=[r for r in rows if r['loop']['signalContinuityVerified']]
 assert rows
 p=root/'data/soundtrack-manifest.json';old=json.loads(p.read_text());keys={r['key'] for r in rows};p.write_text(json.dumps([r for r in old if r.get('key') not in keys]+rows,indent=2,ensure_ascii=False)+'\n')
