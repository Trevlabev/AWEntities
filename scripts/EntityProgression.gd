extends RefCounted
# Pure progression calculations. State owns all durable unit mutations.
const Morrow=preload("res://scripts/Morrowcall.gd")
const MAX_LEVEL=20
const XP_STEP=14
# Existing phenomenon-specific encounter techniques are also the learnable
# identities of bound partners. Starter family thresholds remain separate.
const SIGNATURES={"AWE-099":"Mimetic Pulse","AWE-100":"Dissonant Resolution","AWE-081":"False Signal","AWE-082":"Unfinished Sentence","AWE-019":"Hush Field","AWE-020":"Echo Sink","AWE-021":"Null Chorus","AWE-034":"Drowsing Pollen","AWE-035":"Reverie Thread","AWE-036":"Lucid Bloom","AWE-050":"Borrowed Second","AWE-051":"Interval Fracture","AWE-056":"False Premise","AWE-057":"Ontic Exception","AWE-033":"Gravitational Collapse","AWE-045":"Future Stampede","AWE-032":"Orbit Break","AWE-044":"Premonition Pounce","AWE-031":"Mass Shift","AWE-043":"Cryptid Rush","AWE-049":"Late Arrival","AWE-055":"Contradict","AWE-001":"Shared Signal","AWE-002":"Feedback Loop","AWE-003":"Feedback Loop","AWE-004":"Pattern Lock","AWE-005":"Resonant Lattice","AWE-006":"Resonant Lattice","AWE-007":"Aperture","AWE-008":"Impossible Angle","AWE-009":"Impossible Angle","AWE-010":"Chromatic Sweep","AWE-016":"Whiteout","AWE-083":"Inverse Flame","AWE-084":"Hollow Mantle","AWE-085":"Prism Ray","AWE-093":"Night Shelter","AWE-013":"Hyphal Touch","AWE-022":"Hinge Lock","AWE-028":"Umbra Bite","AWE-037":"Dead Air","AWE-061":"Object Shift","AWE-063":"Dead Air","AWE-064":"Dead Air","AWE-101":"Hinge Lock","AWE-102":"Doorway Slip","AWE-109":"Aperture","AWE-110":"Impossible Angle","AWE-125":"Quiet Ruin","AWE-129":"Doorway Slip"}
static func signature(data:Dictionary,id:String)->String:
	var name=str(SIGNATURES.get(id,""))
	return name if data.moves.has(name) else ""
static func family(data:Dictionary,id:String)->Dictionary:
	return {} if id==Morrow.ID else data.get("family_progression",{}).get(data.entities[id].family,{})
static func stats(data:Dictionary,unit:Dictionary,calibration=false,realized_profile=true)->Dictionary:
	var e=Morrow.definition(data,str(unit.id));var profile=family(data,unit.id)
	var delta=0 if calibration else maxi(0,int(unit.level)-5)
	# Realized form profiles live in the existing family progression registry.
	# Earlier suspended encounters can still select the unchanged original base.
	var form=profile.get("form_base_stats",{}).get(str(unit.id),{}) if realized_profile else {}
	var out={}
	for k in ["atk","def","sp","res","spd"]:
		var rate=int(profile.get("growth",{}).get(k,1))
		out[k]=int(form.get(k,e[k]))+delta*rate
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
# New tactical techniques preserve existing move identifiers and learnsets.
# They are learned at concrete growth thresholds through ordinary play.
const TACTICAL_LEARNSETS={
	"Patterned":[[6,"Index Target"],[8,"Recursive Strike"]],
	"Light":[[6,"Exposure"],[8,"Radiant Fracture"]],
	"Telekinetic":[[6,"Force Arrest"],[8,"Vector Impact"]],
	"Entropy":[[6,"Corrosion"],[8,"Terminal Dissolution"]],
	"Paradox":[[8,"Fault in Logic"]],
	"Mold":[[6,"Spore Bloom"],[8,"Symbiotic Growth"]],
	"Dream":[[7,"Drowsing Whisper"]],
	"Altered":[[8,"Fracture Seal"],[9,"Property Discharge"]],
	"Darkness":[[7,"Blind Interval"]],
	"Threshold":[[7,"Anchoring Field"]],
	"Art":[[6,"Living Stroke"],[7,"Recomposition"]],
	"Memetic":[[7,"False Signal"]],
	"Paranatural":[[6,"Field Stabilization"],[8,"Resonance Pulse"]],
	"Astral":[[7,"Higher Projection"]],
	"Temporal":[[6,"Deferred Impact"],[8,"Chronal Shelter"]]
}
static func reconcile_tactics(data:Dictionary,unit:Dictionary)->Array:
	var added=[]
	var e=data.entities[unit.id]
	for affinity in e.affinities:
		for row in TACTICAL_LEARNSETS.get(affinity,[]):
			var name:String=row[1]
			if int(unit.level)>=int(row[0]) and data.moves.has(name) and not unit.moves.has(name):
				unit.moves.append(name);added.append(name)
	return added
static func reconcile(data:Dictionary,unit:Dictionary)->Array:
	var added=[]
	for name in unlocked(data,unit):
		if not unit.moves.has(name):unit.moves.append(name);added.append(name)
	return added
# The existing moves array remains the learned library and PP keys stay
# stable. A separate cosmetic loadout selects the four tactical techniques.
const PROCEDURES=["Observe","Reconcile","Scan Field","Guard"]
static func default_equipped(data:Dictionary,unit:Dictionary)->Array:
	var learned=unit.moves.filter(func(n):return not n in PROCEDURES)
	var equipped=learned.slice(0,4)
	var sig=signature(data,str(unit.id))
	if sig in learned and not equipped.has(sig):
		if equipped.size()==4:equipped[3]=sig
		else:equipped.append(sig)
	return equipped
# Select a usable tactical role from the already learned repertoire. This
# never grants techniques, refills PP, or mutates an existing chosen loadout.
static func recommended_equipped(data:Dictionary,unit:Dictionary)->Array:
	var known=unit.moves.filter(func(n):return not n in PROCEDURES and data.moves.has(n))
	var e=data.entities[unit.id];var affinities:Array=e.affinities
	var sig=signature(data,str(unit.id));var result:Array=[]
	var usable=func(n):return int(unit.get("pp",{}).get(n,data.moves[n].get("pp",0)))>0
	var damage=func(n):return int(data.moves[n].get("power",0))>0
	if sig in known and usable.call(sig):result.append(sig)
	# Preserve at least one reliable attack that resonates with this family.
	var attacks=known.filter(func(n):return not result.has(n) and damage.call(n) and usable.call(n))
	attacks.sort_custom(func(a,b):
		var ma=data.moves[a];var mb=data.moves[b]
		var sa=float(ma.power)*float(ma.get("accuracy",100))/100.0+(9.0 if affinities.has(str(ma.get("type",""))) else 0.0)
		var sb=float(mb.power)*float(mb.get("accuracy",100))/100.0+(9.0 if affinities.has(str(mb.get("type",""))) else 0.0)
		return sa>sb if not is_equal_approx(sa,sb) else str(a)<str(b))
	if not attacks.is_empty() and not result.any(damage):result.append(attacks[0])
	# Look for a distinct tactical effect instead of an identically powered
	# generic attack. A secondary affinity's attack provides useful coverage.
	var distinct=known.filter(func(n):return not result.has(n) and usable.call(n) and n!="Strike" and n!="Disrupt")
	distinct.sort_custom(func(a,b):
		var ma=data.moves[a];var mb=data.moves[b]
		var sa=float(ma.get("power",0))*.3+(8 if not str(ma.get("effect","")).is_empty() or not str(ma.get("stage_effect","")).is_empty() else 0)+(6 if affinities.has(str(ma.get("type",""))) else 0)
		var sb=float(mb.get("power",0))*.3+(8 if not str(mb.get("effect","")).is_empty() or not str(mb.get("stage_effect","")).is_empty() else 0)+(6 if affinities.has(str(mb.get("type",""))) else 0)
		return sa>sb if not is_equal_approx(sa,sb) else str(a)<str(b))
	for n in distinct:
		if result.size()>=3:break
		if not result.has(n):result.append(n)
	# Disrupt retains the universally legible boss counterplay if learned;
	# otherwise choose a usable damage or coverage fallback.
	if result.size()<4 and "Disrupt" in known and usable.call("Disrupt") and not result.has("Disrupt"):result.append("Disrupt")
	for n in attacks+known:
		if result.size()>=4:break
		if not result.has(n):result.append(n)
	if not result.any(damage) and known.any(damage):
		var candidate=known.filter(damage)[0]
		if result.size()==4:result[3]=candidate
		else:result.append(candidate)
	return result

static func valid_equipped(data:Dictionary,unit:Dictionary)->bool:
	var equipped=unit.get("equipped_moves")
	if not equipped is Array or equipped.size()>4:return false
	var seen=[]
	for name in equipped:
		if not name is String or not data.moves.has(name) or not unit.moves.has(name) or name in PROCEDURES or seen.has(name):return false
		seen.append(name)
	# Preserve at least one damaging technique when the library has one.
	return not unit.moves.any(func(n):return int(data.moves[n].get("power",0))>0) or equipped.any(func(n):return int(data.moves[n].get("power",0))>0)
static func reconcile_equipped(data:Dictionary,unit:Dictionary)->void:
	if not unit.has("equipped_moves"):unit.equipped_moves=default_equipped(data,unit)
static func prepared(data:Dictionary,unit:Dictionary,legacy=false)->Array:
	return unit.moves.filter(func(n):return not n in PROCEDURES) if legacy else unit.get("equipped_moves",default_equipped(data,unit)).duplicate()
static func award(data:Dictionary,unit:Dictionary,experience:int)->Dictionary:
	var p=unit.duplicate(true);var before=int(p.level);p.xp+=maxi(0,experience)
	while p.xp>=XP_STEP and int(p.level)<MAX_LEVEL:
		p.xp-=XP_STEP;p.level+=1;p.maxHp+=2;p.hp=mini(int(p.maxHp),int(p.hp)+2)
	if p.level>=MAX_LEVEL:p.xp=mini(int(p.xp),XP_STEP-1)
	var added=reconcile(data,p);added.append_array(reconcile_tactics(data,p))
	return {"unit":p,"level_before":before,"level_after":int(p.level),"learned":added}
# All eligibility uses already committed case evidence; no save-only
# evolution flags and no separate progression owner.
static func meets_evidence(data:Dictionary,unit:Dictionary,case:Dictionary,key:String)->bool:
	if key.is_empty():return true
	var f=family(data,unit.id)
	var required=f.get("specimen_requirements",{}).get(key,{})
	# Exact individual observation + the canonical proof written by the
	# Interstice action. An unrelated discovery, another specimen's research,
	# or generic species observation can never satisfy a special edge.
	if required.is_empty():return false
	var discovery=str(required.get("discovery",""))
	var species=str(required.get("species",""))
	if discovery.is_empty() or species!=str(unit.id):return false
	if not unit.get("ics",{}).get("discoveries",[]).has(discovery):return false
	var proof=case.get("research",{}).get(species,{}).get("proof",{})
	if not bool(proof.get("ics_"+discovery,false)):return false
	var extra=str(required.get("case_proof",""))
	return extra.is_empty() or bool(proof.get(extra,false))
static func manifestation(data:Dictionary,unit:Dictionary,case:Dictionary={})->Dictionary:
	var f=family(data,unit.id)
	var stage=f.get("forms",[]).find(unit.id)
	if stage<0 or stage+1>=f.get("forms",[]).size():return {"ready":false,"next":"","minimum":0,"requirement":"","evidence_ready":true,"role":f.get("role","")}
	var target=String(f.forms[stage+1])
	var minimum=int(f.levels[stage]);var evidence=String(f.evidence[stage])
	var valid=meets_evidence(data,unit,case,evidence)
	return {"ready":int(unit.level)>=minimum and valid,"next":target,"minimum":minimum,"requirement":f.get("requirement_text",{}).get(evidence,""),"evidence_ready":valid,"role":f.get("role","")}
static func manifested(data:Dictionary,unit:Dictionary,case:Dictionary={})->Dictionary:
	var d=manifestation(data,unit,case)
	if not d.ready:return {}
	var out=unit.duplicate(true);var gain=int(data.entities[d.next].hp)-int(data.entities[unit.id].hp)
	out.id=d.next;out.maxHp=maxi(1,int(unit.maxHp)+gain)
	# Evolution changes the body, not its injuries. Preserve fainted status
	# and proportionally map remaining HP, with no free recovery.
	out.hp=0 if int(unit.hp)==0 else clampi(roundi(float(unit.hp)*float(out.maxHp)/maxf(1.0,float(unit.maxHp))),1,int(out.maxHp))
	var learned=reconcile(data,out);learned.append_array(reconcile_tactics(data,out))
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

