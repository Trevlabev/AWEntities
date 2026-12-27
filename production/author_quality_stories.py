"""Add optional environmental observations to native canonical data (idempotent)."""
from pathlib import Path
from collections import deque
import json
root=Path(__file__).resolve().parents[1];p=root/'data/reference.json';d=json.loads(p.read_text())
# All observations are short, concrete and optional; none is a main-case clue.
rows=[
('reception','misdirected-mail',2,4,'MISDIRECTED MAIL','mail-shelf','A sorting slot is labeled with a department that was dissolved in 1978. The envelopes inside are stamped tomorrow. Someone has carefully crossed out every return address.'),
('orientation','empty-queue',16,7,'EMPTY QUEUE','stanchion','The velvet queue rope has been hooked around an empty space, as if a person is already standing there. The sign beside it reads: permit the preceding applicant to finish.'),
('lab','inspection-lamp',17,7,'INSPECTION LAMP','lamp','A field lamp casts two shadows from the same screw. One points toward the light. A technician has marked the angle rather than trying to correct it.'),
('operations','retired-records',16,8,'RETIRED RECORDS','archive-cart','The top box reads INCIDENT CLOSED. A thick repair ledger below it is filled with the same maintenance request, each from a different operator. The newest request is unsigned.'),
('road','false-distance',26,8,'COUNTY SIGN','survey-sign','A weathered marker carries a triangle instead of a destination. The dirt behind it shows freshly displaced gravel, although there are no tire tracks leading away.'),
('motel','unused-luggage',4,7,'UNUSED LUGGAGE RACK','luggage-rack','The blanket is folded with one corner turned inward. A room attendant has tucked a paper tag underneath: do not replace until the guest remembers leaving.'),
('hall','cold-radiator',2,7,'COLD RADIATOR','radiator','The radiator is cold, but the paint around one valve is blistered from heat. Its little adjusting wheel turns in place without ever reaching its limit.'),
('thirteen','guest-lockbox',18,5,'GUEST LOCKBOX','lockbox','Inside the dark window, a receipt lies under glass. It is marked paid in full, yet no currency is listed. A small sketch in the margin depicts a closed door from the inside.'),
('clearing','abandoned-survey',22,7,'SURVEY CACHE','survey-cache','A survey case contains three field flags in the same faded red. Each bears a different date. The instrument beside it is aimed at a tree that no longer stands.'),
('office','lost-property',16,7,'LOST PROPERTY','wastebasket','Discarded room keys lie among carbon copies of a guest ledger. The keys have been numbered in pencil; several numbers were erased so often they have worn through the paper.'),
('service','transformer-tag',3,8,'TRANSFORMER TAG','transformer','The transformer hum stops whenever you listen directly. Its inspection tag records the correct voltage, then a second reading in units of distance. Neither has been signed off.'),
('relay','carrier-memo',16,8,'CARRIER MEMO','mail-shelf','A memo requests a reply to an outgoing message that never received a sender. The operator has left a space under the signature line, as though someone might still arrive to fill it.'),
('reservoir','flooded-equipment',10,9,'FLOODED EQUIPMENT','survey-cache','A sealed equipment case carries water stains on the inside of its lid. The inventory lists a pressure gauge that is not present. A handwritten note says: missing, not removed.'),
('archive','retention-box',16,8,'RETENTION BOX','archive-cart','Three boxes are labeled with the same file number. Their seals are different colors. The bottom one is stamped RETAIN EVEN IF THE EVENT IS DISPROVEN.'),
('annex','unclaimed-object',3,7,'UNCLAIMED OBJECT','lockbox','The lockbox has no keyhole on the outside. In its inspection window there is a paper silhouette of a hand, pressed flat against the glass from a direction that should be impossible.')
]
# Remove only our own prior authoring entries on rerun, never existing content.
for k in list(d['environmentStories']):
 if k.startswith('story-quality-'):del d['environmentStories'][k]
for m in d['maps'].values():m['points']=[q for q in m['points'] if not q['id'].startswith('story-quality-')]
base={k:[dict(q) for q in m['points']] for k,m in d['maps'].items()}
entries={k:set() for k in d['maps']}
entries[d['initial']['map']].add((d['initial']['x'],d['initial']['y']))
for m in d['maps'].values():
 for q in m['doors']:entries[q['to']].add((q['tx'],q['ty']))
def reaches(m,points,spawn,target,adjacent):
 w,h=m['width'],m['height'];blocked={(q['x'],q['y']) for q in points};doors={(q['x'],q['y']) for q in m['doors']}
 queue=deque([spawn]);seen={spawn}
 while queue:
  x,y=queue.popleft()
  if ((abs(x-target[0])+abs(y-target[1])==1) if adjacent else (x,y)==target):return True
  for a,b in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
   if 0<=a<w and 0<=b<h and m['walk'][b*w+a] and (a,b) not in blocked and ((a,b) not in doors or (a,b)==target) and (a,b) not in seen:
    seen.add((a,b));queue.append((a,b))
 return False
for map_id,key,x,y,label,asset,text in rows:
 m=d['maps'][map_id];ident='story-quality-'+key;pos=(x,y)
 assert m['walk'][y*m['width']+x] and pos not in entries[map_id] and all(pos!=(q['x'],q['y']) for q in m['points']+m['doors']),(map_id,pos)
 asset='decor-'+asset
 m['points'].append(dict(id=ident,x=x,y=y,label=label,kind='story',asset=asset))
 d['environmentStories'][ident]=dict(id=ident,map=map_id,x=x,y=y,title=label.title(),asset=asset,text=text)
for id,m in d['maps'].items():
 for spawn in entries[id]:
  for point in base[id]+m['doors']:
   target=(point['x'],point['y']);adjacent=point in base[id]
   if reaches(m,base[id],spawn,target,adjacent):
    assert reaches(m,m['points'],spawn,target,adjacent),(id,spawn,point['id'] if adjacent else point['to'])
  for q in m['points']:
   if q['id'].startswith('story-quality-'):
    assert reaches(m,m['points'],spawn,(q['x'],q['y']),True),(id,spawn,q['id'])
p.write_text(json.dumps(d,ensure_ascii=False,separators=(',',':'))+'\n')
print(f"{len(rows)} new optional story points; all existing reachable point/door routes preserved from every canonical entry; all new inspection points accessible.")
