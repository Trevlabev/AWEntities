extends RefCounted
# Pure progression calculations. State owns all durable unit mutations.
const MAX_LEVEL=20
const XP_STEP=14
# Existing phenomenon-specific encounter techniques are also the learnable
# identities of bound partners. Starter family thresholds remain separate.
const SIGNATURES={"AWE-019":"Hush Field","AWE-020":"Echo Sink","AWE-021":"Null Chorus","AWE-034":"Drowsing Pollen","AWE-035":"Reverie Thread","AWE-036":"Lucid Bloom","AWE-050":"Borrowed Second","AWE-051":"Interval Fracture","AWE-056":"False Premise","AWE-057":"Ontic Exception","AWE-033":"Gravitational Collapse","AWE-045":"Future Stampede","AWE-032":"Orbit Break","AWE-044":"Premonition Pounce","AWE-031":"Mass Shift","AWE-043":"Cryptid Rush","AWE-049":"Late Arrival","AWE-055":"Contradict","AWE-001":"Shared Signal","AWE-002":"Feedback Loop","AWE-003":"Feedback Loop","AWE-004":"Pattern Lock","AWE-005":"Resonant Lattice","AWE-006":"Resonant Lattice","AWE-007":"Aperture","AWE-008":"Impossible Angle","AWE-009":"Impossible Angle","AWE-010":"Chromatic Sweep","AWE-016":"Whiteout","AWE-083":"Inverse Flame","AWE-084":"Hollow Mantle","AWE-085":"Prism Ray","AWE-093":"Night Shelter","AWE-013":"Hyphal Touch","AWE-022":"Hinge Lock","AWE-028":"Umbra Bite","AWE-037":"Dead Air","AWE-061":"Object Shift","AWE-063":"Dead Air","AWE-064":"Dead Air","AWE-101":"Hinge Lock","AWE-102":"Doorway Slip","AWE-109":"Aperture","AWE-110":"Impossible Angle","AWE-125":"Quiet Ruin","AWE-129":"Doorway Slip"}
static func signature(data:Dictionary,id:String)->String:
	var name=str(SIGNATURES.get(id,""))
	return name if data.moves.has(name) else ""
static func family(data:Dictionary,id:String)->Dictionary:
	return data.get("family_progression",{}).get(data.entities[id].family,{})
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
	if f.is_empty() or not f.get("starter",false):
		# Every preexisting signature stays immediately available; directly
		# bound advanced forms gain their own role-specific techniques.
		var name=signature(data,str(unit.id))
		if not name.is_empty():out.append(name)
		var stage=int(e.stage)
		if not f.is_empty() and stage>=0 and stage<f.stage_moves.size() and (stage==0 or int(unit.level)>=int(f.levels[stage-1])):
			for move in f.stage_moves[stage]:
				if not move in out:out.append(move)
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
# All eligibility uses already committed case evidence; no save-only
# evolution flags and no separate progression owner.
static func meets_evidence(data:Dictionary,unit:Dictionary,case:Dictionary,key:String)->bool:
	if key.is_empty():return true
	var f=family(data,unit.id)
	if f.is_empty():return false
	var required=f.get("specimen_requirements",{}).get(key,{})
	if not required.is_empty():
		var discovery=str(required.get("discovery",""))
		var species=str(required.get("species",""))
		return (not discovery.is_empty() and not species.is_empty() and unit.get("ics",{}).get("discoveries",[]).has(discovery) and case.get("research",{}).get(species,{}).get("proof",{}).get("ics_"+discovery,false))
	# Individual Interstice evidence is tied to the specimen across forms.
	# Save validation verifies all such observations and their species proof.
	if key=="inverse_flame_study":return unit.get("ics",{}).get("discoveries",[]).has("inverse-flame-study") and case.get("research",{}).get("AWE-083",{}).get("proof",{}).get("field_observation",false)
	if not unit.get("ics",{}).get("discoveries",[]).is_empty():return true
	if key=="lens_reading":return case.get("liminalChapter",{}).get("lens",false)
	for id in f.forms:
		var proof=case.get("research",{}).get(id,{}).get("proof",{})
		if key in ["return_call","intention_route"]:
			if proof.get("direct_ritual",false):return true
		elif proof.get("field_observation",false):return true
	return false
static func manifestation(data:Dictionary,unit:Dictionary,case:Dictionary={})->Dictionary:
	var f=family(data,unit.id)
	var stage=f.get("forms",[]).find(unit.id)
	if stage<0 or stage+1>=f.get("forms",[]).size():return {"ready":false,"next":"","minimum":0,"requirement":"","evidence_ready":true,"role":f.get("role","")}
	var target=String(f.forms[stage+1])
	var minimum=int(f.levels[stage]);var evidence=String(f.evidence[stage])
	var valid=meets_evidence(data,unit,case,evidence)
	return {"ready":int(unit.level)>=minimum and int(unit.hp)>0 and valid,"next":target,"minimum":minimum,"requirement":f.get("requirement_text",{}).get(evidence,""),"evidence_ready":valid,"role":f.get("role","")}
static func manifested(data:Dictionary,unit:Dictionary,case:Dictionary={})->Dictionary:
	var d=manifestation(data,unit,case)
	if not d.ready:return {}
	var out=unit.duplicate(true);var gain=int(data.entities[d.next].hp)-int(data.entities[unit.id].hp)
	out.id=d.next;out.maxHp=maxi(1,int(unit.maxHp)+gain);out.hp=clampi(int(unit.hp)+gain,1,int(out.maxHp))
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

