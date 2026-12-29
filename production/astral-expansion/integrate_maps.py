from pathlib import Path
import json
from level_design import *
root=Path(__file__).resolve().parents[2]
p=root/'data/reference.json';d=json.loads(p.read_text())
p2=root/'data/world-art-direction.json';profiles=json.loads(p2.read_text())
for id,z in MAPS.items():
 w,h=z['size'];cells=z['walk']
 assert all(0<=x<w and 0<=y<h for x,y in cells)
 occupied=set()
 for item in z['points']+z['doors']:
  q=item['x'],item['y'];assert q in cells,(id,q)
  assert q not in occupied,(id,q);occupied.add(q)
 for k,x,y,extent in z['void']:assert (x,y) not in cells,(id,x,y)
 m={'name':z['name'],'theme':'anomaly','objective':z['title'],'width':w,'height':h,'tiles':['tile-archive-'+str((x*3+y*7)%4) for y in range(h) for x in range(w)],'walk':[(x,y) in cells for y in range(h) for x in range(w)],'doors':z['doors'],'points':z['points'],'obstacles':[]}
 d['maps'][id]=m
 profiles[id]={'label':'','ink':z['ink'],'tint':'#c9bd93','walls':[],'dressing':[],'zones':{'astral_archive':[['ORIGINAL DEPARTURE',4,11,9,5],['SUBSTITUTED DESTINATION',22,11,9,5]],'astral_gallery':[['NEAR OBSERVATION',5,18,8,4],['FAR OBSERVATION',6,6,8,4]],'astral_tribunal':[['ORIGIN',5,11,6,5],['DESTINATION',27,11,6,5]]}[id],'lights':[[x,y] for x,y in z['pools']],'atmosphere':'astral','battle':'astral','floor':z['floor'],'astral_void':z['void']}
for mapid,item in [('astral',CROSSING_DOOR),('astral_vault',HEART_DOOR)]:
 m=d['maps'][mapid];assert m['walk'][item['y']*m['width']+item['x']]
 m['doors']=[q for q in m['doors'] if q['to']!=item['to']]+[item]
for id,(mapid,title,desc) in RECORDS.items():
 pointdata=next(p for p in MAPS[mapid]['points'] if p['id']==id)
 d['environmentStories'][id]={'title':title,'text':desc,'asset':pointdata['asset'],'map':mapid}
p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n')
p2.write_text(json.dumps(profiles,indent=2,ensure_ascii=False)+'\n')
# validate every native route (including reverse) and stable spawn
for mapid in [*MAPS,'astral','astral_vault']:
 m=d['maps'][mapid]
 for q in m['doors']:
  dest=d['maps'][q['to']]
  assert dest['walk'][q['ty']*dest['width']+q['tx']],(mapid,q)
  assert not any(x['x']==q['tx'] and x['y']==q['ty'] for x in dest['points']+dest['doors']),(mapid,q)
print('Validated exact map/arrival/portal registries and props:',len(d['maps']))
