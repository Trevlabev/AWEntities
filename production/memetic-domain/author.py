"""Native LOCUS II reconstruction. Authored map masks, original modular VOX art,
and map-size material plates; no flattened arena backdrop. 0.143 legacy
relay_gorge coordinates are preserved. No save-writing authority here."""
from pathlib import Path
import json, random, math
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance, ImageOps
from collections import deque
R=Path(__file__).resolve().parents[2]
D=R/'data'; A=R/'assets/world/dressing'
ref=json.loads((D/'reference.json').read_text())
profiles=json.loads((D/'world-art-direction.json').read_text())
maps=ref['maps']
# entry/exits are individually authored along the local field route. Shape
# rects denote genuinely traversable slabs or land; other tiles are backdrop.
rows=[
('relay_approach','Listening Gorge / Approach',32,22,[(1,9,8,4),(7,7,8,8),(14,5,5,10),(18,4,9,7),(26,7,5,4)],(1,10),(30,9),
 'approach','forest',
 [(3,3,4,4,'fir'),(13,1,4,3,'forest-basalt-outcrop'),(22,12,4,4,'fir'),(2,15,6,4,'fir'),(27,1,3,4,'forest-basalt-outcrop')]),
('relay_woods','Listening Woods',34,24,[(1,10,9,4),(8,4,7,12),(14,3,10,5),(20,7,7,11),(26,15,7,4)],(1,11),(32,16),
 'woods','forest',
 [(2,2,6,5,'fir'),(2,16,7,5,'fir'),(15,10,4,6,'fir'),(26,2,4,6,'fir'),(28,20,4,3,'fir')]),
('relay_studio','Relay 06 / Broadcast Studio',27,19,[(1,8,7,4),(6,3,9,13),(14,5,9,9),(22,8,4,4)],(1,9),(25,9),
 'studio','relay',
 [(3,3,3,3,'server-bank'),(16,2,3,3,'vox-receiver-rack'),(16,14,3,3,'vox-reel-recorder'),(22,3,3,4,'station-speaker-active')]),
('relay_archive','The Memetic Interior / Archive of Unspoken Things',34,25,[(1,11,7,4),(7,4,5,17),(11,4,10,4),(11,17,10,4),(20,4,5,17),(24,10,9,5),(14,10,6,5)],(1,12),(32,12),
 'archive','memetic',
 [(12,8,7,2,'archive-shelf'),(12,15,7,2,'archive-shelf'),(2,3,4,4,'vox-fold-dormant'),(27,4,4,4,'vox-fold-open'),(27,17,4,4,'vox-fold-dormant')]),
('relay_chamber','The Memetic Interior / Listening Chamber',31,23,[(1,10,8,4),(8,5,7,13),(14,7,4,9),(17,4,7,14),(23,9,7,5)],(1,11),(29,11),
 'chamber','memetic',
 [(2,3,4,4,'vox-fold-dormant'),(4,15,4,4,'vox-fold-dormant'),(14,1,5,3,'vox-fold-open'),(14,18,5,4,'vox-fold-open'),(25,3,4,4,'vox-fold-dormant')]),
('relay_assembly','The Memetic Interior / The Assembly',36,26,[(1,11,7,4),(7,6,4,14),(11,4,15,4),(11,18,15,4),(25,6,4,14),(28,11,7,4),(15,10,7,6),(11,11,4,4),(22,11,4,4)],(1,12),(34,12),
 'assembly','memetic',
 [(3,4,4,4,'vox-fold-open'),(3,18,4,4,'vox-fold-dormant'),(29,4,4,4,'vox-fold-open'),(29,18,4,4,'vox-fold-dormant'),(16,1,4,3,'vox-fold-open')]),
('relay06_threshold','The Memetic Interior / Relay 06',29,20,[(1,8,7,4),(7,4,7,12),(13,8,4,4),(16,4,7,12),(22,8,6,4)],(1,9),(27,9),
 'threshold','memetic',
 [(3,2,4,4,'vox-receiver-rack'),(9,1,4,3,'vox-copper-terminal'),(17,1,4,3,'vox-fold-dormant'),(21,15,4,3,'vox-fold-open'),(2,14,4,4,'vox-fold-open')]),
('relay_interior','The Memetic Interior / Resonant Span',35,26,[(1,11,8,4),(8,5,7,16),(15,11,5,4),(20,5,7,16),(26,11,8,4)],(1,12),(33,12),
 'interior','memetic',
 [(3,4,4,5,'vox-fold-open'),(4,17,4,5,'vox-fold-dormant'),(16,3,3,5,'vox-fold-open'),(16,17,3,5,'vox-fold-dormant'),(28,3,4,5,'vox-fold-open'),(28,18,4,5,'vox-fold-dormant')]),
]
# Each actual route has visible physical witnesses, a correct causal inference
# and a concrete environmental transformation. The two observations precede
# a validated choice; unrelated player rewards and canonical boss remain intact.
story=[
 ('approach','The Two Mileposts','Read the original marker and its double.','The old enamel plate reads: RELAY 06 — TWO MILES. The mileage agrees with Theo’s map.','The second plate has the same rust scratches. Its distance reads ZERO. No post was moved into this verge.','The distance on the copied plate is false; the original station is still ahead.','The station has been physically moved to the roadside.','The copied address has detached from the ordinary route. Follow the known road, not the new number.','The second sign lifts out of the first and remains beside the road.','RHEA','rhea','That’s the same rust. It copied the sign, not the distance. We’re still going to the station; I’m not letting a sign decide where we are.','decor-survey-sign','decor-survey-sign','decor-survey-sign'),
 ('woods','The Grove That Replies','Trace what the trees repeat against the recorded source.','Lena’s recording contains a steady three-part call. The final breath falls after the last syllable.','The stones in the grove repeat the third syllable before the second. There is no speaker beyond the roots.','The grove is reorganizing a known phrase.','There must be a person waiting in the trees.','Use the original recording to separate the echo from an unseen speaker.','Three stone folds turn towards the call in sequence. The path no longer answers itself.','VALE / COMMS','vale','Oh! That’s articulation, not just an echo. The last syllable is taking the place of the second, and if we can hold the original sequence steady—right. Keep moving on the marked path. Let the voices answer each other.','vox-reel-recorder','vox-fold-dormant','vox-microphone'),
 ('studio','The Reply Before the Speaker','Test a neutral phrase against an independent transcript.','The reel is motionless with its mains lead on the table. Its spool cannot receive the county signal.','The paper transcript reads: “The lamp is on.” The lamp is still dark. A blank line follows.','Read a different neutral sentence; compare the actual transcript.','Repeat the printed sentence exactly to prove the prediction.','Disagree with the predicted phrase to measure whether it is conditional.','The chair slides to an empty microphone; the reel turns, and the wall behind it opens onto a second room.','VALE / COMMS','vale','Oh! It has put our sentence into the past tense before we’ve spoken. We could compare the written record to a recording of a deliberately different sentence—wait. It’s opening a room. Rhea, take the recruit away from the microphone.','vox-reel-recorder','broadcast-isolator','vox-microphone'),
 ('archive','Archive of Unspoken Things','Compare two incompatible endings to the same recorded warning.','Tape A: “The crossing failed. I stayed on the bridge.” Its date and source match the first recording.','Tape B: “The crossing held. I waited on the ridge.” Same voice, timestamp and location. Different action.','Retain both readings; the outcome changes with the decision.','Discard the tape that contradicts the incident report.','Two incompatible records describe outcomes conditioned on the speaker’s choice. Keep both originals.','Tapes lift out of their slots, turn independently, and form two visibly separate sequences.','LENA ORTIZ / COMMS','lena','Keep both. Someone could have lived through either of those accounts. This is exactly why I don’t hand one recording to somebody who wants a clean answer.','vox-reel-recorder','vox-receiver-rack','archive-shelf'),
 ('chamber','The Chamber of Separate Breath','Compare the visual indicators instead of trusting the same repeating voice.','The receiver on the left answers at its own interval. It leads the signal by one breath.','The right receiver begins late and ends early. Their meters are separate, even when the recording sounds like one voice.','Allow the receivers to remain independent.','Synchronize both receivers to the dominant voice.','Independent intervals reveal the actual relationship. Unison hides the discrepancy.','Two folded stone walls move apart, exposing the previously obscured bridge.','VALE / COMMS','vale','Yes! Those meters disagree and neither one is broken. We can preserve the separation, measure the interval, and—hang on, they’re moving physically apart. Please wait until the bridge stops changing.','vox-receiver-rack','vox-receiver-rack','vox-fold-dormant'),
 ('assembly','An Audience Without a Speaker','Examine distinct responses before choosing whether to join the chorus.','A chair faces the center from a different angle. A voice says: “I was not there.”','The other seats answer “WE WERE THERE” simultaneously. The original voice is still audible underneath.','Preserve the dissenting testimony.','Confirm the loudest collective answer.','Collective agreement is not independent evidence. Keep the dissenter audible.','The empty seats draw into a circle; one turns outwards, leaving an opening in the chorus.','RHEA','rhea','That one said no. It keeps saying no, every time the others talk over it. We’re leaving it room to speak.','awe-platform-bench','vox-microphone','vox-receiver-rack'),
 ('threshold','Relay 06 / Independent Channel','Verify the transmitter is disconnected and choose a separate measurement.','The copper feed stops at an open circuit. It carries no current into the relay.','A battery-powered monitor still receives a fragment of the warning. Its signal does not come through the relay’s copper feed.','Keep the independent monitor and leave the original feed open.','Reconnect the municipal feed to strengthen the signal.','Amplifying the original would reinforce the phenomenon. A separate channel lets us test it.','The copper terminal separates from its duplicate; the gate opens through the red stone.','MERCER / COMMS','officer','Leave the municipal feed open. If the thing wants us to reconnect it, that’s one more reason not to. You’ve got an independent line and a clear way out.','vox-copper-terminal','vox-receiver-rack','vox-copper-terminal'),
 ('interior','The Resonant Span','Look for the path that remains when a recorded prediction is contradicted.','The left membrane tightens when the receiver announces a route that you have not taken.','The right membrane slackens when the second receiver records a different response. A platform is emerging underneath.','Choose the unpredicted route through the opening.','Follow the route spoken by the dominant voice.','The route exists because the imposed prediction is not fulfilled. Cross the stable opening.','The slate membranes unfold, the passage solidifies and the source voice falls silent for one breath.','VALE / COMMS','vale','It made a prediction and you broke it. The geometry changed. It wasn’t a message about the future at all—it was trying to make one. I’m right here. Stay with your partner.','vox-fold-dormant','vox-fold-open','vox-fold-dormant')
]
spec=[]
for i,row in enumerate(rows):
 k,name,w,h,rects,entry,exit,stage,theme,obs=row
 sk,title,objective,ta,tb,correct,wrong,feedback,settled,speaker,role,dialogue,asset_a,asset_b,asset_t=story[i];assert stage==sk
 walk=[False]*(w*h)
 for x,y,ww,hh in rects:
  for yy in range(y,y+hh):
   for xx in range(x,x+ww):walk[yy*w+xx]=True
 for x,y,ww,hh,_ in obs:
  for yy in range(y,y+hh):
   for xx in range(x,x+ww):
    if 0<=xx<w and 0<=yy<h:walk[yy*w+xx]=False
 # Three distinct accessible anchors chosen from explicit room positions.
 anchors=[(6,10),(16,9),(23,8)] if i==0 else [(10,6),(22,8),(28,16)] if i==1 else [(8,6),(14,10),(21,9)] if i==2 else [(9,7),(18,19),(27,12)] if i==3 else [(11,6),(20,15),(25,11)] if i==4 else [(13,5),(25,19),(19,13)] if i==5 else [(9,6),(19,13),(23,9)] if i==6 else [(10,7),(13,17),(13,12)]
 assert all(walk[y*w+x] for x,y in anchors+[entry,exit]),(k,anchors)
 seen={entry};q=deque([entry])
 while q:
  x,y=q.popleft()
  for xx,yy in [(x+1,y),(x-1,y),(x,y+1),(x,y-1)]:
   if 0<=xx<w and 0<=yy<h and walk[yy*w+xx] and (xx,yy) not in seen:seen.add((xx,yy));q.append((xx,yy))
 assert all(a in seen for a in anchors+[exit]),(k,len(seen))
 pre='switchback_village' if i==0 else rows[i-1][0]; nxt='relay_gorge' if i==len(rows)-1 else rows[i+1][0]
 pre_dest=(33,12) if i==0 else (rows[i-1][6][0]-1,rows[i-1][6][1]);nxt_dest=(2,12) if i==len(rows)-1 else (rows[i+1][5][0]+1,rows[i+1][5][1])
 pointids=[f'chapter2-voice-{stage}-{v}' for v in ['a','b','test']]
 labels=[title.upper()+' / SOURCE A',title.upper()+' / SOURCE B','TEST / '+title.upper()]
 points=[dict(id=pid,x=a[0],y=a[1],kind='story',asset=asset,label=label,width=42 if j==2 else 33,height=42 if j==2 else 30) for j,(pid,a,asset,label) in enumerate(zip(pointids,anchors,[asset_a,asset_b,asset_t],labels))]
 doors=[dict(x=entry[0],y=entry[1],to=pre,tx=pre_dest[0],ty=pre_dest[1],label='RETURN / '+('SWITCHBACK' if i==0 else rows[i-1][1].split('/')[-1].strip().upper()),created_with='locus-ii'),dict(x=exit[0],y=exit[1],to=nxt,tx=nxt_dest[0],ty=nxt_dest[1],label='ONWARD / '+('SIGNAL LOCUS' if i==len(rows)-1 else rows[i+1][1].split('/')[-1].strip().upper()),created_with='locus-ii',gate='memetic_commit_'+stage)]
 tiles=[('tile-gravel-' if theme=='forest' else 'tile-archive-')+str((x*7+y*17)%4) if walk[y*w+x] else ('tile-pine-' if theme=='forest' else 'tile-steel-')+str((x+y)%4) for y in range(h) for x in range(w)]
 maps[k]=dict(name=name,theme=theme,objective=objective,width=w,height=h,tiles=tiles,walk=walk,obstacles=[dict(x=x,y=y,w=ww,h=hh,asset=asset) for x,y,ww,hh,asset in obs],points=points,doors=doors)
 profiles[k]=dict(label=title.upper(),ink='#9ea69e' if theme=='forest' else '#e4a18e',tint='#8a8677' if theme=='forest' else '#987374',walls=[],dressing=[],zones=[],lights=[list(anchors[0]),list(anchors[2])],atmosphere='mist' if theme=='forest' else 'quiet',battle='resonant-interior',floor='memetic-'+stage)
 receipts=[f'memetic_{stage}_a',f'memetic_{stage}_b',f'memetic_commit_{stage}']
 for rid,b in zip(receipts,[ta,tb,settled]):ref['environmentStories'][rid]={'id':rid,'title':title,'text':b,'map':k}
 spec.append(dict(id=stage,map=k,title=title,objective=objective,points=pointids,receipts=receipts,readings=[ta,tb],correct=correct,wrong=wrong,feedback=feedback,settled=settled,speaker=speaker,role=role,dialogue=dialogue,next=nxt,appearance=theme))
maps['relay_interior']['memetic_bridge_cells']=[[x,y] for y in range(11,15) for x in range(15,20)]
# Former direct link becomes an earned emergency shortcut; old records in the
# original boss map can return without forced replay. Old coordinates persist.
v=maps['switchback_village'];orig=next(d for d in v['doors'] if d['to'] in ['relay_gorge','relay_approach'])
orig.update(to='relay_approach',tx=2,ty=10,label='LISTENING GORGE / APPROACH',created_with='locus-ii')
# Real separate final interior, not the outdoor forest. Keep existing exact walk
# mask, points and collision positions for legitimate prior saves.
m=maps['relay_gorge'];m['name']='The Memetic Interior / Signal Locus';m['theme']='memetic';m['memetic_locus']=True
m['tiles']=[('tile-archive-' if ok else 'tile-steel-')+str(i%4) for i,ok in enumerate(m['walk'])]
for ob in m['obstacles']:
 if ob['asset']=='fir':ob['asset']='vox-fold-open'
m['doors'][0].update(to='relay_interior',tx=32,ty=12,label='RESONANT SPAN',created_with='locus-ii')
# preserve safe return from original legacy location as actual emergency crossing
for x,y in [(1,13),(2,13)]:
 m['walk'][y*m['width']+x]=True
if not any(d['x']==1 and d['y']==13 for d in m['doors']):m['doors'].append(dict(x=1,y=13,to='switchback_village',tx=33,ty=12,label='EMERGENCY RETURN / VILLAGE',created_with='locus-ii'))
profiles['relay_gorge']['floor']='memetic-locus';profiles['relay_gorge']['label']='SIGNAL LOCUS';profiles['relay_gorge']['ink']='#e4a18e';profiles['relay_gorge']['tint']='#987374';profiles['relay_gorge']['atmosphere']='quiet';profiles['relay_gorge']['dressing']=[]
(D/'reference.json').write_text(json.dumps(ref,indent=2,ensure_ascii=False)+'\n')
(D/'world-art-direction.json').write_text(json.dumps(profiles,indent=2,ensure_ascii=False)+'\n')
(D/'memetic-domain.json').write_text(json.dumps(dict(schema=1,source='LOCUS II maps/manifestations and VOX DOMINION, 0.143+0.144 local baseline',stages=spec),indent=2,ensure_ascii=False)+'\n')
# Material plates are authored from canonical painted surfaces and actual VOX
# rock artwork, calibrated to exactly match native traversal mask pixels.
# The region palette is slate/iron/red living seam, never ordinary green grass.
base=Image.open(A/'floor-archival.webp').convert('RGB')
outdoor=Image.open(A/'outdoor-relay_gorge.webp').convert('RGB')
outdoor_crop=outdoor.crop((int(outdoor.width*.38),int(outdoor.height*.40),int(outdoor.width*.69),int(outdoor.height*.67)))
texture=ImageEnhance.Color(base).enhance(.68)
wood=Image.open(A/'floor-dark-signal-house.webp').convert('RGB')
wood=wood.crop((wood.width//3,wood.height//3,wood.width*2//3,wood.height*2//3))
fold=Image.open(A/'vox-fold-surface.png').convert('RGBA')
S=48
for i,k in enumerate([r[0] for r in rows]+['relay_gorge']):
 m=maps[k];p=profiles[k];w,h=m['width'],m['height'];W,H=w*S,h*S;walk=m['walk'];r=random.Random(3102+i)
 outside=m['theme']=='forest';inside=m['theme']=='memetic'
 tex=outdoor_crop if outside else wood if m['theme']=='relay' else texture
 tx=tex.resize((max(160,tex.width//2),max(160,tex.height//2)))
 canvas=Image.new('RGB',(W,H))
 for y in range(0,H,tx.height):
  for x in range(0,W,tx.width):
   t=tx.transpose(Image.Transpose.FLIP_LEFT_RIGHT) if (x//tx.width+y//tx.height)%2 else tx
   canvas.paste(t,(x,y))
 mask=Image.new('L',(W,H));md=ImageDraw.Draw(mask)
 for y in range(h):
  for x in range(w):
   if walk[y*w+x]:md.rectangle((x*S,y*S,(x+1)*S-1,(y+1)*S-1),fill=255)
 if inside:
  # Dark mineral void with organic red resonance. The player paths are clear
  # raised physical floors with source texture, not tile grids cycling colors.
  void=ImageEnhance.Brightness(canvas).enhance(.24)
  void=Image.blend(void,Image.new('RGB',(W,H),(26,10,20)),.37)
  surf=Image.blend(ImageEnhance.Brightness(canvas).enhance(1.42),Image.new('RGB',(W,H),(74,56,65)),.22)
  merged=Image.composite(surf,void,mask)
  # Raised contact edges on traversable slab, with restrained lit seam.
  layer=Image.new('RGBA',(W,H));d=ImageDraw.Draw(layer)
  for y in range(h):
   for x in range(w):
    if not walk[y*w+x]:continue
    X,Y=x*S,y*S
    if x==0 or not walk[y*w+x-1]:d.line((X+1,Y,X+1,Y+S),fill=(126,68,68,210),width=3);d.line((X+5,Y,X+5,Y+S),fill=(19,12,22,200),width=3)
    if x==w-1 or not walk[y*w+x+1]:d.line((X+S-2,Y,X+S-2,Y+S),fill=(103,56,59,210),width=3)
    if y==0 or not walk[(y-1)*w+x]:d.line((X,Y+1,X+S,Y+1),fill=(116,78,77,215),width=3)
    if y==h-1 or not walk[(y+1)*w+x]:d.line((X,Y+S-2,X+S,Y+S-2),fill=(185,76,72,200),width=4)
    if (x+2*y+i)%7==0 and x>0 and y>0 and x<w-1 and y<h-1:
     if walk[y*w+x-1] and walk[y*w+x+1]:d.line((X+2,Y+S//2,X+S-2,Y+S//2),fill=(100,55,56,115),width=2)
  canvas=Image.alpha_composite(merged.convert('RGBA'),layer)
  # Real original folded surfaces across the void, at non-walkable anchors.
  for yy in range(2,h-2,3):
   for xx in range(2,w-2,4):
    if any(walk[(yy+dy)*w+xx+dx] for dx,dy in [(0,0),(-1,0),(1,0),(0,-1),(0,1)]):continue
    im=fold.copy();im.thumbnail((r.randint(95,165),r.randint(75,120)))
    alpha=im.getchannel('A').point(lambda t:int(t*.63));im.putalpha(alpha)
    canvas.alpha_composite(im,(xx*S-im.width//2,yy*S-im.height//2))
  canvas=canvas.convert('RGB')
 else:
  base_dark=ImageEnhance.Brightness(canvas).enhance(.56 if outside else .4)
  surf=ImageEnhance.Brightness(canvas).enhance(1.15 if outside else 1.08)
  canvas=Image.composite(surf,base_dark,mask.filter(ImageFilter.GaussianBlur(4)))
 canvas.save(A/('floor-'+p['floor']+'.webp'),quality=86,method=6)
print('New maps:',len(rows),'actual source route rectangles, three interactive points per map. Legacy boss coords preserved.')
