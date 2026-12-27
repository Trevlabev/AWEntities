"""Append three original playable rooms to the existing native reference.
Idempotent; no replacement of authored maps, entity data, or main story flags."""
import json
from pathlib import Path
root=Path(__file__).resolve().parents[1]
ref=root/'data/reference.json'; art=root/'data/world-art-direction.json'
d=json.loads(ref.read_text()); profiles=json.loads(art.read_text())
W,H=20,12
rooms=[
 ("guest04",6,6,3,"Room 04","A traveler left a postcard. Inspect it, then return to the wing.",
  "#d4a479","#a57344","guest04",
  [(3,3,2,2,"motel-bed"),(6,3,1,1,"decor-lamp"),(13,3,4,1,"motel-desk"),(3,10,3,1,"sofa"),(16,8,2,1,"bookshelf"),(10,3,1,2,"bookshelf")],
  [(12,5,"story-guest-four-card","Unsent postcard","guest-postcard","The postcard is addressed to a sister. On the reverse, Inez has written: 'The radio said my sister’s name. She died seven years ago. I know that voice is not hers. If anyone asks, I went somewhere quiet.'"),
   (5,7,"story-guest-four-case","Packed case","motel-suitcase","A weekend suitcase sits ready to leave. The bus ticket is still folded inside its outer pocket. She did not plan to vanish.")],
  [["",3,5,6,4],["WRITING DESK",12,3,6,4]],[[2,1],[16,1]],[[5,4],[14,4],[10,9]]),
 ("guest08",13,13,3,"Room 08","A maintenance worker left a recording. Investigate the equipment.",
  "#9fb8bf","#657e88","guest08",
  [(14,3,2,2,"motel-bed"),(3,3,3,1,"motel-desk"),(7,3,2,1,"electrical-bank"),(3,10,3,1,"sofa"),(17,7,1,2,"bookshelf"),(11,3,1,2,"bookshelf")],
  [(5,5,"story-guest-eight-tape","Test recording","guest-tape","Cal’s tape: 'I cut the power at 02:14. It answered me at 02:15 with a recording of what I was going to say next. I’m going to the clerk. Please keep the radio off.'"),
   (14,8,"story-guest-eight-screen","Screen with no signal","motel-television","The screen is black and the power cable has been coiled around its stand. A maintenance sticker records the same repair six times. Someone has circled the last entry.")],
  [["TEST STATION",3,3,7,4],["",13,5,5,4]],[[3,1],[16,1]],[[5,5],[15,4],[11,8]]),
 ("guest12",17,17,3,"Room 12","A folded bird and a note remain. Learn what the guests chose.",
  "#d6c49c","#aa9971","guest12",
  [(3,3,2,2,"motel-bed"),(7,3,1,1,"decor-lamp"),(13,3,4,1,"motel-desk"),(16,9,2,1,"bookshelf"),(3,10,2,1,"sofa"),(10,3,1,2,"bookshelf")],
  [(13,6,"story-guest-twelve-bird","Folded bird","guest-bird","Noor has folded a paper bird out of the motel’s checkout instructions. Beneath it: 'Inez, Cal, me. We chose the unnumbered room together. Do not call our names over a speaker. If you find us, ask before telling anyone.'"),
   (5,8,"story-guest-twelve-meal","Unfinished breakfast","motel-tray","The spoon has dried in a cup of tea. There are three sugar packets, lined up beside a note: save two for the others.")],
  [["",3,5,6,4],["",12,5,6,4]],[[2,1],[17,1]],[[6,4],[13,6],[10,9]])
]
hall=d["maps"]["hall"]
profiles["hall"]["label"]=""
profiles["hall"]["floor"]="guest-hall"
profiles["hall"]["zones"]=[["",*z[1:]] if z[0]=="SERVICE ACCESS" else z for z in profiles["hall"]["zones"]]
hall["doors"]=[door for door in hall["doors"] if door["to"] not in {r[0] for r in rooms}]
for name,cx,rx,ry,title,objective,ink,tint,mat,obs,pts,zones,dress,lights in rooms:
 assert hall["walk"][2*W+cx] and hall["walk"][ry*W+rx]
 assert not any(p["x"]==cx and p["y"]==2 for p in hall["points"])
 hall["doors"].append({"x":cx,"y":2,"to":name,"tx":10,"ty":8})
 walk=[1<=x<W-1 and 2<=y<H-1 for y in range(H) for x in range(W)]
 obstacles=[]
 for x,y,w,h,asset in obs:
  obstacles.append(dict(x=x,y=y,w=w,h=h,asset=asset))
  for yy in range(y,y+h):
   for xx in range(x,x+w):walk[yy*W+xx]=False
 points=[]
 for x,y,id,title_point,asset,text in pts:
  assert walk[y*W+x] and (x,y) not in [(10,9),(10,10)]
  points.append(dict(id=id,x=x,y=y,label=title_point.upper(),kind="story",asset=asset))
  d['environmentStories'][id]=dict(id=id,map=name,x=x,y=y,title=title_point,asset=asset,text=text)
 d["maps"][name]=dict(name="Twelve Pines / "+title,theme="motel",objective=objective,doors=[dict(x=10,y=10,to="hall",tx=rx,ty=ry)],points=points,width=W,height=H,tiles=[f"tile-wood-{(x+y*3)%4}" for y in range(H) for x in range(W)],walk=walk,obstacles=obstacles)
 profiles[name]=dict(label=title.upper(),ink=ink,tint=tint,walls=["wall-motel","wall-window","wall-motel","wall-column","wall-motel","wall-motel","wall-window","wall-column"],dressing=[["decor-plant",dress[0][0],dress[0][1],28],["decor-lamp",dress[1][0],dress[1][1],33]],zones=zones,lights=lights,atmosphere="dust",battle="",floor=mat)
ref.write_text(json.dumps(d,ensure_ascii=False,separators=(",",":"))+"\n")
art.write_text(json.dumps(profiles,ensure_ascii=False,indent=2)+"\n")
print("Authored 3 rooms, 3 new bidirectional entries, 6 inspectable original stories")
