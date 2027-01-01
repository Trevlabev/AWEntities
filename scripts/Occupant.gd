extends RefCounted
## Unique chapter climax; unlike a specimen this manifestation cannot be
## owned or inserted into the fixed 151-species registry. State is sole owner.
const ID="unique-occupant"
const KIND="occupant"
const PHASE_NAMES=["SHELTER","EXTENSION","VACANCY"]
const FLOOR_PERCENT=[66,33,0]
const HP=114
const LEVEL=14
const MOVES={
 "Borrowed Address":{"type":"Threshold","kind":"physical","power":10,"pp":18,"accuracy":100},
 "Room Without Walls":{"type":"Altered","kind":"special","power":12,"pp":18,"accuracy":100},
 "No Fixed Abode":{"type":"Threshold","kind":"special","power":15,"pp":18,"accuracy":100}
}
static func definition()->Dictionary:
 return {"id":ID,"name":"The Occupant","index":0,"family":"","stage":0,"affinities":["Threshold","Altered"],"concept":"An impossible home seeking an address","protocol":"Narrative","hint":"A unique local manifestation. Verify the stable boundary, then separate its incompatible rooms. Ordinary anchors cannot bind it.","atk":13,"def":14,"sp":14,"res":14,"spd":9}
static func unit()->Dictionary:
 return {"id":ID,"level":LEVEL,"hp":HP,"maxHp":HP,"xp":0,"moves":MOVES.keys(),"pp":{"Borrowed Address":18,"Room Without Walls":18,"No Fixed Abode":18}}
static func fresh()->Dictionary:return {"credit":0,"open_until":0}
static func whole(v)->bool:return (v is int or v is float) and v==int(v)
static func valid(b:Dictionary)->bool:
 if b.get("kind")!=KIND:return b.get("enemy",{}).get("id")!=ID and not b.has("occupant")
 if not b.get("enemy") is Dictionary or b.enemy.get("id")!=ID or b.get("trainer",false) or not b.get("alder_guardian",false):return false
 if not b.get("occupant") is Dictionary or b.occupant.size()!=2:return false
 var r=b.occupant
 if not whole(r.get("credit")) or int(r.credit)<0 or int(r.credit)>9999:return false
 if not whole(r.get("open_until")) or int(r.open_until)<0 or int(r.open_until)>int(b.get("turn",0))+3:return false
 if int(b.get("phase_cap",0))!=3 or int(b.get("phase",0)) not in [1,2,3]:return false
 var u=b.enemy
 if int(u.get("level",0))!=LEVEL or int(u.get("maxHp",0))!=HP or not whole(u.get("hp")) or int(u.hp)<=0 or int(u.hp)>HP:return false
 if u.moves!=MOVES.keys() or not u.pp is Dictionary or u.pp.size()!=MOVES.size():return false
 for n in MOVES:
  if not whole(u.pp.get(n)) or int(u.pp[n])<0 or int(u.pp[n])>int(MOVES[n].pp):return false
 var phase=int(b.phase)
 return int(u.hp)>floor_hp(phase) and (phase==1 or int(u.hp)<=floor_hp(phase-1))
static func floor_hp(phase:int)->int:return ceili(float(HP)*float(FLOOR_PERCENT[clampi(phase-1,0,2)])/100.0)
static func limit_hit(r:Dictionary,hp:int,damage:int,phase:int,player_damage:bool)->Dictionary:
 var total=maxi(0,damage)
 if player_damage and total>0:total+=int(r.credit);r.credit=0
 var floor=floor_hp(phase);var next=maxi(floor,hp-total);var crossed=phase<3 and next==floor
 if crossed:r.credit=mini(9999,int(r.credit)+maxi(0,total-(hp-floor)))
 return {"hp":next,"shift":crossed}
static func exposed(b:Dictionary)->bool:return int(b.occupant.open_until)>int(b.turn)
static func damage_factor(b:Dictionary)->float:
 if int(b.phase)==1 and int(b.turn)%3==0:return .72
 if int(b.phase)==3:return 1.4 if exposed(b) else .8
 return 1.0
static func intent(b:Dictionary)->Dictionary:
 var phase=int(b.phase);var turn=int(b.turn)
 var n=["Borrowed Address","Room Without Walls","No Fixed Abode"][phase-1]
 if int(b.enemy.pp.get(n,0))<=0:
  for candidate in MOVES:
   if int(b.enemy.pp.get(candidate,0))>0:n=candidate;break
  if int(b.enemy.pp.get(n,0))<=0:n="Strain"
 if phase==1:
  if turn%3==0:return {"kind":"ward","move":"","counter":"Scan Field","caption":"SHELTER SEALED · Scan the foundation"}
  return {"kind":"attack","move":n,"caption":"UNFOLDING SHELTER · "+n.to_upper()}
 if phase==2:
  if b.charging:return {"kind":"surge","move":n,"caption":"ROOM COLLAPSE · Guard or Disrupt"}
  if turn%3==0 and int(b.status.suppression)==0:return {"kind":"charge","move":"","caption":"EXTENSION · An impossible room assembles"}
  return {"kind":"attack","move":n,"caption":"EXTENSION · "+n.to_upper()}
 if exposed(b):return {"kind":"attack","move":n,"caption":"CORE EXPOSED · Attack now"}
 if turn%3==0:return {"kind":"reframe","move":"","counter":"Scan Field","caption":"VACANCY · Scan the actual interior"}
 return {"kind":"attack","move":n,"caption":"NO FIXED ABODE · Scan Field exposes the heart"}
