extends RefCounted
# Native State.gd owns the encounter; this policy operates only on its nested
# committed battle record. Morrowcall is not an owned/registered species.
const ID="unique-morrowcall"
const Occupant=preload("res://scripts/Occupant.gd")
static func unique(id:String)->bool:return id in [ID,Occupant.ID]
const PHASE_NAMES=["THE SOLOIST","THE ENSEMBLE","THE CONSENSUS"]
const FLOOR_PERCENT=[65,30,0]
const AFFINITIES=["Memetic","Temporal"]
static func fresh()->Dictionary:
 return {"history":[],"last_affinity":"","credit":0,"repeats":0}
static func valid(r)->bool:
 if not r is Dictionary or r.size()!=4:return false
 if not r.get("history") is Array or r.history.size()>3:return false
 for action in r.history:
  if not action is String or not (action.begins_with("move:") or action in ["switch","item"]):return false
 if not r.get("last_affinity") is String:return false
 for k in ["credit","repeats"]:
  var n=r.get(k)
  if not (n is int or n is float) or n!=int(n) or n<0:return false
 return r.repeats<=2 and r.credit<=9999
# Never inspect an uncommitted action. The legal forecast set is built by State
# from current equipped moves, resources, conscious partners and items.
static func predict(r:Dictionary,legal:Array)->String:
 if legal.is_empty():return ""
 var winner="";var best=0
 for i in range(r.history.size()-1,-1,-1):
  var token=str(r.history[i])
  if not legal.has(token):continue
  var n=r.history.count(token)
  if n>best:winner=token;best=n
 return str(legal[0]) if winner.is_empty() else winner
static func commit(r:Dictionary,token:String,affinity:String,phase:int,predicted:String,voluntary:bool)->Dictionary:
 var answer={"repeat_multiplier":1.0,"fulfilled":false,"exposure":1.0}
 if not voluntary or not (token.begins_with("move:") or token in ["switch","item"]):return answer
 if phase==1 and not affinity.is_empty():
  if r.last_affinity==affinity and int(r.repeats)<2:
   r.repeats=int(r.repeats)+1;answer.repeat_multiplier=.65
  elif r.last_affinity!=affinity:r.repeats=0
 if not affinity.is_empty():r.last_affinity=affinity
 if phase==3 and not predicted.is_empty():
  answer.fulfilled=token==predicted
  if not answer.fulfilled:answer.exposure=1.5
 r.history.append(token)
 if r.history.size()>3:r.history.pop_front()
 return answer
# Thresholds leave at least one committed response window in each phase.
# Credit is only applied to the next damaging player action, never status ticks.
static func limit_hit(r:Dictionary,hp:int,max_hp:int,damage:int,phase:int,player_damage:bool)->Dictionary:
 var floor_hp=ceili(float(max_hp)*float(FLOOR_PERCENT[clampi(phase-1,0,2)])/100.0)
 var total=maxi(0,damage)
 if player_damage and damage>0:
  total+=int(r.credit);r.credit=0
 var next_hp=maxi(floor_hp,hp-total)
 var crossed=phase<3 and next_hp==floor_hp
 if crossed:r.credit=mini(9999,int(r.credit)+maxi(0,total-(hp-floor_hp)))
 return {"hp":next_hp,"shift":crossed,"damage":hp-next_hp}
static func shift(r:Dictionary)->void:
 r.last_affinity="";r.repeats=0
# The runtime profile is not a roster entry and cannot be owned, researched
# as a specimen or included in the 151-specimen registry.
static func definition(data:Dictionary,id:String)->Dictionary:
 if id==Occupant.ID:return Occupant.definition()
 if id!=ID:return data.entities[id]
 return {"id":ID,"name":"Morrowcall","index":0,"family":"","stage":0,"affinities":AFFINITIES.duplicate(),"concept":"Conditional future warnings","protocol":"Narrative","hint":"A unique manifestation. Alter the predicted response; ordinary anchors cannot bind it.","atk":15,"def":21,"sp":23,"res":19,"spd":16}
const MOVES={"First Utterance":{"type":"Memetic","kind":"special","power":15,"pp":16,"accuracy":100},"Counterpoint":{"type":"Temporal","kind":"special","power":14,"pp":16,"accuracy":100},"As Foretold":{"type":"Memetic","kind":"special","power":22,"pp":16,"accuracy":100}}
static func unit()->Dictionary:
 return {"id":ID,"level":17,"hp":144,"maxHp":144,"xp":0,"moves":MOVES.keys(),"pp":{"First Utterance":16,"Counterpoint":16,"As Foretold":16}}
static func encounter_valid(b:Dictionary)->bool:
 if b.get("kind")!="morrowcall":return b.get("enemy",{}).get("id")!=ID and not b.has("morrowcall")
 if not b.get("enemy") is Dictionary or b.enemy.get("id")!=ID or b.get("trainer",false) or not valid(b.get("morrowcall")):return false
 if int(b.get("phase_cap",0))!=3 or int(b.get("phase",0)) not in [1,2,3]:return false
 var u=b.enemy
 if int(u.get("maxHp",0))!=144 or int(u.get("level",0))!=17 or not (u.get("hp") is int or u.get("hp") is float) or u.hp!=int(u.hp) or u.hp<=0 or u.hp>144:return false
 if u.moves!=MOVES.keys() or not u.pp is Dictionary or u.pp.size()!=3:return false
 for n in MOVES:
  var pp=u.pp.get(n)
  if not (pp is int or pp is float) or pp!=int(pp) or pp<0 or pp>16:return false
 var stage=int(b.phase)
 return int(u.hp)>ceili(144.0*float(FLOOR_PERCENT[stage-1])/100.0) and (stage==1 or int(u.hp)<=ceili(144.0*float(FLOOR_PERCENT[stage-2])/100.0))
