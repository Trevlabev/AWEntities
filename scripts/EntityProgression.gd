extends RefCounted
# Pure progression calculations. State owns all durable unit mutations.
const MAX_LEVEL=20
const XP_STEP=14
# Existing phenomenon-specific encounter techniques are also the learnable
# identities of bound partners. Starter family thresholds remain separate.
const SIGNATURES={"AWE-001":"Shared Signal","AWE-002":"Feedback Loop","AWE-003":"Feedback Loop","AWE-004":"Pattern Lock","AWE-005":"Resonant Lattice","AWE-006":"Resonant Lattice","AWE-007":"Aperture","AWE-008":"Impossible Angle","AWE-009":"Impossible Angle","AWE-010":"Chromatic Sweep","AWE-016":"Whiteout","AWE-085":"Prism Ray","AWE-093":"Night Shelter","AWE-013":"Hyphal Touch","AWE-022":"Hinge Lock","AWE-028":"Umbra Bite","AWE-037":"Dead Air","AWE-061":"Object Shift","AWE-063":"Dead Air","AWE-064":"Dead Air","AWE-109":"Aperture","AWE-110":"Impossible Angle","AWE-125":"Quiet Ruin","AWE-129":"Doorway Slip"}
const FAMILIES={
	"FAM-001":{"first":"Shared Signal","second":"Feedback Loop","growth":{"atk":1,"def":1,"sp":3,"res":1,"spd":2},"forms":["AWE-001","AWE-002","AWE-003"]},
	"FAM-002":{"first":"Pattern Lock","second":"Resonant Lattice","growth":{"atk":1,"def":2,"sp":1,"res":3,"spd":1},"forms":["AWE-004","AWE-005","AWE-006"]},
	"FAM-003":{"first":"Aperture","second":"Impossible Angle","growth":{"atk":2,"def":1,"sp":2,"res":2,"spd":1},"forms":["AWE-007","AWE-008","AWE-009"]}
}
static func signature(data:Dictionary,id:String)->String:
	var name=str(SIGNATURES.get(id,""))
	return name if data.moves.has(name) else ""
static func family(data:Dictionary,id:String)->Dictionary:
	return FAMILIES.get(data.entities[id].family,{})
static func stats(data:Dictionary,unit:Dictionary,calibration=false)->Dictionary:
	var e=data.entities[unit.id];var profile=family(data,unit.id)
	var delta=0 if calibration else maxi(0,int(unit.level)-5)
	var out={}
	for k in ["atk","def","sp","res","spd"]:
		var rate=int(profile.get("growth",{}).get(k,1))
		out[k]=int(e[k])+delta*rate
	out.hp=int(unit.maxHp)
	return out
static func unlocked(data:Dictionary,unit:Dictionary)->Array:
	var e=data.entities[unit.id];var f=family(data,unit.id);var out=[]
	if f.is_empty():
		var name=signature(data,str(unit.id))
		if not name.is_empty():out.append(name)
		return out
	if int(unit.level)>=6:out.append(f.first)
	if int(unit.level)>=8 and int(e.stage)>=1:out.append(f.second)
	return out
static func reconcile(data:Dictionary,unit:Dictionary)->Array:
	var added=[]
	for name in unlocked(data,unit):
		if not unit.moves.has(name):unit.moves.append(name);added.append(name)
	return added
static func award(data:Dictionary,unit:Dictionary,experience:int)->Dictionary:
	var p=unit.duplicate(true);var before=int(p.level);p.xp+=maxi(0,experience)
	while p.xp>=XP_STEP and int(p.level)<MAX_LEVEL:
		p.xp-=XP_STEP;p.level+=1;p.maxHp+=2;p.hp=mini(int(p.maxHp),int(p.hp)+2)
	if p.level>=MAX_LEVEL:p.xp=mini(int(p.xp),XP_STEP-1)
	var added=reconcile(data,p)
	return {"unit":p,"level_before":before,"level_after":int(p.level),"learned":added}
static func manifestation(data:Dictionary,unit:Dictionary)->Dictionary:
	var e=data.entities[unit.id];var f=family(data,unit.id)
	if f.is_empty() or int(e.stage)>=2:return {"ready":false,"next":"","minimum":0}
	var stage=int(e.stage);var target=f.forms[stage+1];var minimum=8 if stage==0 else 14
	return {"ready":int(unit.level)>=minimum and int(unit.hp)>0,"next":target,"minimum":minimum}
static func manifested(data:Dictionary,unit:Dictionary)->Dictionary:
	var d=manifestation(data,unit)
	if not d.ready:return {}
	var out=unit.duplicate(true);var gain=int(data.entities[d.next].hp)-int(data.entities[unit.id].hp)
	out.id=d.next;out.maxHp=int(unit.maxHp)+gain;out.hp=clampi(int(unit.hp)+gain,1,int(out.maxHp))
	var learned=reconcile(data,out)
	return {"unit":out,"learned":learned,"from":unit.id,"to":out.id}

# LIMINAL II / ECOLOGY: pure award calculation; State commits once on victory.
static func xp_awards(base: int, finisher: String, start_ids: Array, conscious: Array, participants: Array, share: bool) -> Dictionary:
	var result := {}
	if base < 0 or not start_ids.has(finisher) or not conscious.has(finisher):
		return result
	var seen := {}
	for id in start_ids:
		if seen.has(id):
			return {}
		seen[id] = true
		if conscious.has(id) and (share or id == finisher):
			result[id] = base if id == finisher or participants.has(id) else floori(base / 2.0)
	return result

