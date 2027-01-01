extends RefCounted
# Pure progression calculations. State owns all durable unit mutations.
const Morrow=preload("res://scripts/Morrowcall.gd")
const MAX_LEVEL=20
const XP_STEP=14
# Existing phenomenon-specific encounter techniques are also the learnable
# identities of bound partners. Starter family thresholds remain separate.
const SIGNATURES={"AWE-091":"Inside Out","AWE-092":"No Outside","AWE-089":"Caption Trace","AWE-090":"Delete the Caption","AWE-130":"Standing Ovation","AWE-067":"Rain Pocket","AWE-068":"Rain Boundary","AWE-069":"Permission Cut","AWE-070":"Lock the Relation","AWE-099":"Mimetic Pulse","AWE-100":"Dissonant Resolution","AWE-081":"False Signal","AWE-082":"Unfinished Sentence","AWE-019":"Hush Field","AWE-020":"Echo Sink","AWE-021":"Null Chorus","AWE-034":"Drowsing Pollen","AWE-035":"Reverie Thread","AWE-036":"Lucid Bloom","AWE-050":"Borrowed Second","AWE-051":"Interval Fracture","AWE-056":"False Premise","AWE-057":"Ontic Exception","AWE-033":"Gravitational Collapse","AWE-045":"Future Stampede","AWE-032":"Orbit Break","AWE-044":"Premonition Pounce","AWE-031":"Mass Shift","AWE-043":"Cryptid Rush","AWE-049":"Late Arrival","AWE-055":"Contradict","AWE-001":"Shared Signal","AWE-002":"Feedback Loop","AWE-003":"Feedback Loop","AWE-004":"Pattern Lock","AWE-005":"Resonant Lattice","AWE-006":"Resonant Lattice","AWE-007":"Aperture","AWE-008":"Impossible Angle","AWE-009":"Impossible Angle","AWE-010":"Chromatic Sweep","AWE-016":"Whiteout","AWE-083":"Inverse Flame","AWE-084":"Hollow Mantle","AWE-085":"Prism Ray","AWE-093":"Night Shelter","AWE-013":"Hyphal Touch","AWE-022":"Hinge Lock","AWE-028":"Umbra Bite","AWE-037":"Dead Air","AWE-061":"Object Shift","AWE-063":"Dead Air","AWE-064":"Dead Air","AWE-101":"Hinge Lock","AWE-102":"Doorway Slip","AWE-109":"Aperture","AWE-110":"Impossible Angle","AWE-125":"Quiet Ruin","AWE-129":"Doorway Slip"}
# These later-form identities already exist in their authored stage
# learnsets. The designation is not a new grant: the stage gate remains the
# authority, and existing base repertoire is never removed.
const MILESTONE_SIGNATURES={"AWE-012":"Palimpsest","AWE-015":"Colony Bloom","AWE-017":"Prism Ray","AWE-018":"Second Before","AWE-024":"Doorway Slip","AWE-029":"Night Shelter","AWE-030":"Lucid Drift","AWE-038":"Shared Signal","AWE-062":"Wrong Number","AWE-086":"Doorway Slip","AWE-094":"Abyssal Collapse"}
static func signature(data:Dictionary,id:String)->String:
	var name=str(SIGNATURES.get(id,MILESTONE_SIGNATURES.get(id,"")))
	return name if data.moves.has(name) else ""
# Existing canonical boss/training signatures remain unchanged. New milestone
# labels only enter ordinary wild opponent intent when the technique is
# actually learned and the encounter opts into the new rules.
static func encounter_signature(data:Dictionary,unit:Dictionary,battle:Dictionary)->String:
	var id=str(unit.id)
	var name=signature(data,id)
	if not SIGNATURES.has(id) and MILESTONE_SIGNATURES.has(id):
		if battle.get("family_signature_revision",0)!=1 or battle.get("kind","")!="wild" or battle.get("trainer",false) or not unit.get("moves",[]).has(name):return ""
	return name
static func family(data:Dictionary,id:String)->Dictionary:
	return {} if Morrow.unique(id) else data.get("family_progression",{}).get(data.entities[id].family,{})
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
		var name=str(SIGNATURES.get(str(unit.id),""))
		if data.moves.has(name):out.append(name)
		var stage=int(e.stage)
		# A directly acquired advanced form inherits already established
		# family behavior. Later moves still honor their original milestones.
		if not f.is_empty() and stage>=0 and stage<f.stage_moves.size():
			for earlier in range(stage+1):
				if earlier>0 and int(unit.level)<int(f.levels[earlier-1]):continue
				for move in f.stage_moves[earlier]:
					if data.moves.has(move) and not move in out:out.append(move)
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
	var known:Array=unit.moves.filter(func(n):return not n in PROCEDURES and data.moves.has(n))
	var affinities:Array=data.entities[unit.id].affinities
	var sig=signature(data,str(unit.id));var result:Array=[]
	var usable=func(n):return int(unit.get("pp",{}).get(n,data.moves[n].get("pp",0)))>0
	var damage=func(n):return int(data.moves[n].get("power",0))>0
	var effect=func(n):return str(data.moves[n].get("effect",""))
	var move_type=func(n):return str(data.moves[n].get("type","Neutral"))
	var role=func(n):
		var ef:String=effect.call(n)
		return "charge_counter" if ef in ["suppress","interrupt_charge"] else ef if not ef.is_empty() else "damage" if damage.call(n) else "support"
	var available:Array=known.filter(usable)
	var points=func(n):
		var m=data.moves[n]
		return float(m.get("power",0))*float(m.get("accuracy",100))/100.0+float(int(unit.get("pp",{}).get(n,m.get("pp",0))))*.12+(4.0 if affinities.has(move_type.call(n)) else 0.0)
	available.sort_custom(func(a,b):
		var sa:float=points.call(a);var sb:float=points.call(b)
		return sa>sb if not is_equal_approx(sa,sb) else str(a)<str(b))
	var marks:Array=available.filter(func(n):return effect.call(n)=="mark")
	var has_mark=func():return result.any(func(n):return effect.call(n)=="mark")
	# The move still does base damage without a mark. When a learned, usable
	# generator exists, however, never recommend its consumer in isolation.
	var dependency_ok=func(n):return effect.call(n)!="consume_mark" or marks.is_empty() or has_mark.call()
	var choose=func(n):
		if not result.has(n) and result.size()<4 and dependency_ok.call(n):result.append(n)
	if sig in available:
		if effect.call(sig)=="consume_mark" and not marks.is_empty():choose.call(marks[0])
		choose.call(sig)
	# A usable damaging technique is mandatory whenever any learned attack has
	# PP. This is a general field loadout, not a forecast for a specific enemy.
	var attacks:Array=available.filter(damage)
	if not result.any(damage):
		for n in attacks:
			if dependency_ok.call(n):choose.call(n);break
		if not result.any(damage) and not attacks.is_empty():
			if not marks.is_empty():choose.call(marks[0])
			choose.call(attacks[0])
	# Keep a second damage affinity when possible, prioritizing a Neutral fallback
	# against resistance to the lead's native affinity.
	var attack_types:Array=result.filter(damage).map(move_type)
	if result.size()<4 and not attack_types.is_empty():
		var coverage:Array=attacks.filter(func(n):return not result.has(n) and not attack_types.has(move_type.call(n)) and dependency_ok.call(n))
		var neutral=coverage.filter(func(n):return move_type.call(n)=="Neutral")
		if not neutral.is_empty():choose.call(neutral[0])
		elif not coverage.is_empty():choose.call(coverage[0])
	# A single clear charge counter is valuable against the telegraphed bosses;
	# two suppress moves do not create two different tactical roles.
	if result.size()<4 and not result.any(func(n):return role.call(n)=="charge_counter"):
		var counters:Array=available.filter(func(n):return not result.has(n) and role.call(n)=="charge_counter")
		if not counters.is_empty():choose.call(counters[0])
	while result.size()<4:
		var existing_roles:Array=result.map(role)
		var options:Array=available.filter(func(n):return not result.has(n) and dependency_ok.call(n))
		if options.is_empty():break
		options.sort_custom(func(a,b):
			var sa:float=points.call(a)+(18.0 if not existing_roles.has(role.call(a)) else 0.0)+(4.0 if effect.call(a)=="mark" and not has_mark.call() else 0.0)
			var sb:float=points.call(b)+(18.0 if not existing_roles.has(role.call(b)) else 0.0)+(4.0 if effect.call(b)=="mark" and not has_mark.call() else 0.0)
			return sa>sb if not is_equal_approx(sa,sb) else str(a)<str(b))
		choose.call(options[0])
	# A fully exhausted library still needs one legal damaging slot so native
	# emergency Strain behavior remains available; never refill Power Points.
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
	var p=unit.duplicate(true);var before=int(p.level);var old_xp=int(p.xp);p.xp+=maxi(0,experience)
	while p.xp>=XP_STEP and int(p.level)<MAX_LEVEL:
		p.xp-=XP_STEP;p.level+=1;p.maxHp+=2;p.hp=mini(int(p.maxHp),int(p.hp)+2)
	if p.level>=MAX_LEVEL:p.xp=mini(int(p.xp),XP_STEP-1)
	var added=reconcile(data,p);added.append_array(reconcile_tactics(data,p))
	return {"unit":p,"level_before":before,"level_after":int(p.level),"xp_before":old_xp,"xp_after":int(p.xp),"xp_applied":maxi(0,(int(p.level)-before)*XP_STEP+int(p.xp)-old_xp),"learned":added}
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

