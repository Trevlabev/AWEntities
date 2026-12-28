from pathlib import Path
import json,collections
root=Path(__file__).resolve().parents[1];p=root/'data/reference.json';d=json.loads(p.read_text());maps=d['maps']
assert 'listening_gorge' not in maps
def pt(id,x,y,asset,label,kind='terminal'):
 return dict(id=id,x=x,y=y,asset=asset,label=label,kind=kind,created_with='last-call')
def map_base(name,theme,w,h,kind,goal):
 return {'name':name,'theme':theme,'width':w,'height':h,'objective':goal,'tiles':[f'tile-{kind}-{(x+y)%4}' for y in range(h) for x in range(w)],'walk':[0<x<w-1 and 0<y<h-1 for y in range(h) for x in range(w)],'obstacles':[],'points':[],'doors':[]}
def block(m,x,y,w,h,asset,kind):
 m['obstacles'].append(dict(x=x,y=y,w=w,h=h,asset=asset))
 for yy in range(y,y+h):
  for xx in range(x,x+w):m['walk'][yy*m['width']+xx]=False;m['tiles'][yy*m['width']+xx]=f'tile-{kind}-{(xx+yy)%4}'
def door(x,y,to,tx,ty,label,gate=None):
 r=dict(x=x,y=y,to=to,tx=tx,ty=ty,label=label,created_with='last-call')
 if gate:r['gate']=gate
 return r
# The gorge is a moonlit watershed bisected by a flooded trench. Real branching
# crossings and the northern listening house are visible from both approaches.
g=map_base('Stillwater / Listening Gorge','forest',30,23,'pine','Find the severed line and the watch log.')
for x,y,w,h in [(1,1,5,3),(8,1,4,2),(17,1,6,3),(26,1,3,5),(1,6,4,3),(5,4,3,2),(11,4,3,3),(17,5,3,2),(24,6,3,2),(1,12,4,5),(5,16,2,3),(11,13,4,3),(17,14,3,4),(25,13,4,4),(1,20,5,2),(16,20,5,2),(25,20,4,2)]:
 block(g,x,y,w,h,'fir','pine')
for y in range(9,12):
 for x in range(1,29):g['walk'][y*30+x]=False;g['tiles'][y*30+x]=f'tile-water-{(x+y)%4}'
g['points']=[pt('lastcall-wire',4,18,'forest-cable-reel','SEVERED LINE','story'),pt('lastcall-log',24,19,'routework-survey','WATCH LOG','story'),pt('lastcall-ground',7,12,'decor-transformer','GROUND THE LINE'),pt('lastcall-echo',20,12,'routework-receiver','FOLLOW THE ECHO'),pt('wild-lastcall-38',13,19,'AWE-038-front','INTERFERENCE','wild')]
g['points'][-1]['entity']='AWE-038'
g['doors']=[door(10,21,'relay',17,4,'RELAY 06'),door(14,4,'listening_vault',13,13,'LISTENING HOUSE','lastCallAccess')]
# A circular receiver chamber: crossing catwalks around the actual resonant core.
v=map_base('Stillwater / Listening House','relay',27,16,'steel','Examine the original tape and receiver.')
for x,y,w,h,asset in [(2,2,4,2,'shelf'),(20,2,4,2,'shelf'),(2,6,3,3,'lab-bench'),(22,6,3,3,'lab-bench'),(9,5,3,3,'map-console'),(15,5,3,3,'map-console'),(10,9,2,2,'map-console'),(15,9,2,2,'map-console')]:
 block(v,x,y,w,h,asset,'steel')
v['points']=[pt('lastcall-memory',5,4,'chapter-cassette-recorder','LENA’S ORIGINAL TAPE','story'),pt('lastcall-console',21,4,'routework-receiver','RECEIVER FEEDBACK','story'),pt('lastcall-carrier',13,5,'AWE-039-front','THE RETURNED VOICE','wild'),pt('lastcall-record',13,8,'chapter-carrier-radio','SILENT TRANSMITTER','story')]
v['points'][2]['entity']='AWE-039';v['doors']=[door(13,14,'listening_gorge',14,5,'GORGE')]
for y in range(1,4):
 for x in range(12,17):g['walk'][y*g['width']+x]=False
maps['listening_gorge']=g;maps['listening_vault']=v
maps['relay']['points'].append(pt('lastcall-merrin',8,4,'map-merrin','MERRIN / LISTENING HOUSE','npc'))
maps['relay']['doors'].append(door(18,4,'listening_gorge',10,20,'LISTENING GORGE','lastCallAccepted'))
# Story facts are independent observations, validated by state (not arbitrary page flags).
for id,mapid,title,text,asset in [
 ('lastcall-wire','listening_gorge','The severed line','The cable ends in open air, but the same outgoing voice is heard on the disconnected receiver.','forest-cable-reel'),
 ('lastcall-log','listening_gorge','The watch log','Lena’s handwriting says the watcher should wait for an answer, not repeat her words.','routework-survey'),
 ('lastcall-memory','listening_vault','The original tape','Lena’s final recorded request was to let the station go quiet if nobody could answer.','chapter-cassette-recorder'),
 ('lastcall-console','listening_vault','Feedback path','The receiver samples a voice, emits a pulse, then falls quiet. The voice is maintained by feedback.','routework-receiver')]:
 a=next(q for q in maps[mapid]['points'] if q['id']==id)
 d['environmentStories'][id]={'id':id,'map':mapid,'x':a['x'],'y':a['y'],'title':title,'text':text,'asset':asset}
p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
prof=root/'data/world-art-direction.json';pr=json.loads(prof.read_text())
pr['listening_gorge']={'label':'LISTENING GORGE','ink':'#a4c2bf','tint':'#8193a6','walls':[],'dressing':[],'zones':[],'lights':[[5,18],[8,12],[21,12],[14,2]],'atmosphere':'mist','battle':'','floor':''}
pr['listening_vault']={'label':'LISTENING HOUSE','ink':'#a6b6a7','tint':'#8d9fb2','walls':[],'dressing':[],'zones':[],'lights':[[5,4],[21,4],[13,5]],'atmosphere':'','battle':'lastcall','floor':'listening-vault'}
prof.write_text(json.dumps(pr,ensure_ascii=False,indent=2)+'\n')
for m in [g,v]:
 for q in m['points']+m['doors']:assert m['walk'][q['y']*m['width']+q['x']],q
print('authored',len(maps),'maps')
