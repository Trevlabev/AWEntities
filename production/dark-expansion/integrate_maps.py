"""Build exact, compatible chapter registries; no authority outside State.gd."""
from pathlib import Path
import json
from level_design import *
root=Path(__file__).resolve().parents[2]
p=root/'data/reference.json';d=json.loads(p.read_text())
p2=root/'data/world-art-direction.json';profiles=json.loads(p2.read_text())
base=d['maps']['dark_street']['tiles'][7*34+6]
records={
 "underpass-june":("JUNE","The wet rails aren't where she remembers them. She points to an independent work lamp."),
 "underpass-lamp":("MANUAL SERVICE LAMP","A separate battery powers the lamp. The platform boards are visible only in a narrow pool of independent light."),
 "underpass-switch":("SHADOWED WALKWAY","The switch can align the near and far thresholds without powering the railway. A manual lamp on the west deck is an independent alternative."),
 "underpass-chalk":("JUNE'S CHALK MARK","Fresh chalk on the far wall. Not the repeated street marking: this one is on the other side of the walkway."),
 "signal-june":("JUNE","She watches the white exit light rather than the amber departure repeater."),
 "signal-speaker-circuit":("ANNOUNCEMENT FEED","Amber relay, labelled ANNOUNCE. Its red cable feeds the platform horn. It does not connect to the white exit lamp."),
 "signal-exit-circuit":("EXIT LIGHT / INDEPENDENT FEED","White emergency lamp. A separate battery and breaker keep it lit. The speaker relay is not in this circuit."),
 "signal-patchboard":("TEST INDEPENDENT CIRCUITS","The two independent feeds meet at labelled test terminals, not in a shared switch."),
 "signal-dispatch-record":("FALSE DEPARTURE RECORD","11:17. The same passenger name repeats without a departure acknowledgement.")
}
for id,z in MAPS.items():
 w,h=z['size'];cells=z['walk']
 assert all(0<=x<w and 0<=y<h for x,y in cells)
 occupied=set()
 for item in z['points']+z['doors']:
  q=item['x'],item['y'];assert q in cells,(id,q);assert q not in occupied,(id,q);occupied.add(q)
 m={'name':z['name'],'theme':'anomaly','objective':'Illuminate a stable route.' if id=='dark_underpass' else 'Trace the separate announcement and exit feeds.','width':w,'height':h,'tiles':[base]*(w*h),'walk':[(x,y) in cells for y in range(h) for x in range(w)],'doors':z['doors'],'points':z['points'],'obstacles':[]}
 d['maps'][id]=m
 underpass=id=='dark_underpass'
 profiles[id]={'label':'','ink':'#d4ad76','tint':'#78909b' if underpass else '#817f64','walls':[],'dressing':[['expedition-brick-shop',2,6,92],['street-lantern',15,6,48],['expedition-railcar',31,17,125],['expedition-station-bench',2,20,72]] if underpass else [['expedition-station-bench',2,7,65],['street-lantern',13,5,48],['street-lantern',20,5,48],['expedition-station-bench',30,12,70]],'zones':[],'lights':[[11,18],[7,8],[14,14],[27,7]] if underpass else [[7,8],[25,8],[15,10],[15,20]],'atmosphere':'mist' if underpass else 'dust','battle':'dark','floor':'dark-underpass' if underpass else 'dark-signal-house'}
 for item in z['points']:
  title,desc=records[item['id']]
  d['environmentStories'][item['id']]={'title':title,'text':desc,'asset':item['asset'],'map':id}
for mapid,items in EXISTING.items():
 m=d['maps'][mapid]
 for item in items:
  assert m['walk'][item['y']*m['width']+item['x']]
  old=[q for q in m['doors'] if q['to']!=item['to']]
  assert not any(q['x']==item['x'] and q['y']==item['y'] for q in old+m['points'])
  m['doors']=old+[item]
# Validate every new native portal and arrival separately from presentation.
for id in [*MAPS,*EXISTING]:
 for q in d['maps'][id]['doors']:
  dest=d['maps'][q['to']]
  assert dest['walk'][q['ty']*dest['width']+q['tx']],(id,q)
  assert not any(x['x']==q['tx'] and x['y']==q['ty'] for x in dest['points']+dest['doors']),(id,q)
d['environmentStories']['dark-june-platform']={'title':'JUNE’S CHOICE','text':'June chooses to go home, not to board the train.','asset':'map-june','map':'dark_platform'}
p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n');p2.write_text(json.dumps(profiles,indent=2,ensure_ascii=False)+'\n')
print('Validated exact Dark Place layout, all portals, point registry, map count:',len(d['maps']))
