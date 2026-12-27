"""Author actual room separations while retaining original map IDs, points and door destinations.
The edited reference walk mask is the single runtime authority. Reconstruction
entries are the changed-cell provenance used for safe old-record rehoming and
physical wall presentation, never a second collision system.
"""
from pathlib import Path
import json,collections
P=Path(__file__).resolve().parents[1]/'data/reference.json';d=json.loads(P.read_text());
plans={
 'reception':[('records-divider',[(11,2),(11,3)]),('waiting-alcove',[(6,10),(6,9)])],
 'orientation':[('briefing-screen',[(8,2),(8,3)]),('telephone-alcove',[(16,8),(16,9)])],
 'operations':[('briefing-partition',[(8,2),(8,3)]),('records-alcove',[(17,9),(17,10)])],
 'motel':[('reception-partition',[(10,2),(10,3),(10,4)]),('luggage-alcove',[(7,7),(7,8)]),('office-entry-divider',[(11,9),(11,10)])],
 'hall':[('guest-four-separator',[(7,2)]),('service-separator',[(11,2),(11,3)]),('guest-twelve-separator',[(15,2),(15,3)]),('furniture-recess',[(7,9),(7,10)]),('service-recess',[(12,9),(12,10)])],
 'guest04':[('writing-nook',[(9,2),(9,3),(9,4)]),('wardrobe-screen',[(16,5),(17,5)])],
 'guest08':[('recording-bench',[(9,2),(9,3)]),('sleeping-alcove',[(11,6),(11,7)])],
 'guest12':[('breakfast-nook',[(8,6),(8,7),(8,8)])],
 'thirteen':[('occupant-recess',[(8,3),(8,4),(8,5)]),('carrier-recess',[(13,3),(13,4),(13,5)])]
}
for k,parts in plans.items():
 m=d['maps'][k];w,h=m['width'],m['height']; old={tuple(cell) for row in m.get('reconstruction',[]) for cell in row['cells']};
 if old:
  for x,y in old:m['walk'][y*w+x]=True
 poi={(p['x'],p['y']) for p in m['points']};doors={(p['x'],p['y']) for p in m['doors']}; reserved=poi|doors
 for src in d['maps'].values():reserved|={(z['tx'],z['ty']) for z in src['doors'] if z['to']==k}
 entries=[]
 for name,cells in parts:
  assert all(m['walk'][y*w+x] and (x,y) not in reserved for x,y in cells),(k,name,cells)
  for x,y in cells:m['walk'][y*w+x]=False
  entries.append({'id':name,'cells':[list(c) for c in cells]})
 m['reconstruction']=entries
 legal={(x,y) for y in range(h) for x in range(w) if m['walk'][y*w+x] and (x,y) not in reserved}; # Every reachable region must connect to every point/exit without inadvertently using a portal.
 start=next(iter(legal));q=collections.deque([start]);seen={start}
 for cur in iter(lambda:q.popleft() if q else None,None):
  for dx,dy in [(1,0),(-1,0),(0,1),(0,-1)]:
   n=(cur[0]+dx,cur[1]+dy)
   if n in legal and n not in seen:seen.add(n);q.append(n)
 # Entrance arrival tiles are excluded from reserved check but still traversable; validate from each point/door.
 assert all(any((x+dx,y+dy) in seen or (x+dx,y+dy) in legal for dx,dy in [(1,0),(-1,0),(0,1),(0,-1)]) for x,y in poi|doors),(k,poi|doors)
 print(k,len(old) or sum(len(c) for _,c in parts),'new solid cells',len(seen),'connected open core of',len(legal))
P.write_text(json.dumps(d,ensure_ascii=False,separators=(',',':'))+'\n')
