extends RefCounted
const Morrow=preload("res://scripts/Morrowcall.gd")
const Bosses=preload("res://scripts/BossEscalation.gd")
# Deterministic, read-only combat rules. State alone commits health, PP, timers,
# evidence, inventory, turns, and encounter resolution.
const Difficulty=preload("res://scripts/DifficultyRules.gd")
const Phenomena=preload("res://scripts/EncounterPhenomena.gd")
const Growth=preload("res://scripts/EntityProgression.gd")
const STATUSES={"guard":0,"suppression":0,"fear":0,"mark":0,"player_suppression":0,"player_fear":0,"player_mark":0,"enemy_guard":0}
static func effect(data:Dictionary,p:Dictionary)->String:return "" if Morrow.unique(str(p.id)) else data.abilities[p.id].effect
static func effectiveness(data:Dictionary,ty:String,ids:Array)->float:
	var i=data.affinity.types.find(ty);var r=1.0
	if i<0:return r
	for t in ids:
		var j=data.affinity.types.find(t)
		if j>=0:r*=float(data.affinity.values[i][j])
	return r
static func field_effect(field:String,ty:String)->float:
	var boosts={"Broadcast Interference":"Memetic","Harmonic Chamber":"Patterned","Threshold Intersection":"Threshold","Encroaching Darkness":"Darkness","Mycelial Network":"Mold","Containment Breach":"Entropy","Astral Plane":"Astral"}
	return 1.15 if boosts.get(field,"")==ty else 1.0
const STAGE_STATS=["atk","def","sp","res","spd"]
static func stage_key(u:Dictionary)->String:
	return "enemy:"+str(u.combat_id) if u.has("combat_id") else "player:"+str(u.get("specimen_id",""))
static func stage_record(b:Dictionary,u:Dictionary)->Dictionary:
	return b.get("stages",{}).get(stage_key(u),{})
static func stage_factor(n:int)->float:
	n=clampi(n,-3,3)
	return 1.0+.5*n if n>=0 else 1.0/(1.0+.5*-n)
static func stage_transform(record:Dictionary,operation:String)->Dictionary:
	var result=record.duplicate(true)
	match operation:
		"raise_def":result.def=clampi(int(result.get("def",0))+1,-3,3)
		"lower_def":result.def=clampi(int(result.get("def",0))-1,-3,3)
		"invert_negative":
			for key in STAGE_STATS:
				if int(result.get(key,0))<0:result[key]=-int(result[key])
		"reverse":
			for key in result.keys():result[key]=-int(result[key])
		"clear_boosts":
			for key in result.keys():
				if int(result[key])>0:result.erase(key)
	for key in result.keys():
		if int(result[key])==0:result.erase(key)
	return result
static func stage_record_valid(record)->bool:
	if not record is Dictionary or record.is_empty() or record.size()>STAGE_STATS.size():return false
	for key in record:
		var n=record[key]
		if not key in STAGE_STATS or not(n is int or n is float) or n!=int(n) or n==0 or abs(int(n))>3:return false
	return true
# One native profile selection for offense, defense, initiative and the
# inspector. Old active battles lack a revision, and authored boss enemies
# retain their calibrated original base even with new protagonist partners.
static func combat_stats(data:Dictionary,u:Dictionary,b:Dictionary,calibration=false)->Dictionary:
	var realized=b.is_empty() or (b.get("species_stats_revision",0)==1 and (u.has("specimen_id") or (b.get("kind","")=="wild" and not b.get("trainer",false))))
	return Growth.stats(data,u,calibration,realized)
static func staged_stats(data:Dictionary,u:Dictionary,b:Dictionary,calibration=false)->Dictionary:
	var out=combat_stats(data,u,b,calibration);var rec=stage_record(b,u)
	for k in STAGE_STATS:out[k]=maxi(1,roundi(float(out[k])*stage_factor(int(rec.get(k,0)))))
	return out
# CONVERGENCE: signature mechanics use the same condition and deferred-event
# rules as ordinary techniques. Authored phenomenon/boss procedures and battles
# suspended in older builds retain their established effects.
static func technique_effect(b:Dictionary,name:String,m:Dictionary)->String:
	# Preserve every earlier active encounter and authored boss/phenomenon
	# mechanism. Only new ordinary field encounters get these family tactics.
	if b.get("family_signature_revision",0)==1 and b.kind=="wild" and Phenomena.id(b).is_empty():
		match name:
			"Wrong Number":return "disorient"
			"Colony Bloom":return "colonize"
			"Palimpsest":return "fracture"
	# New ordinary encounters only; older suspended encounters retain exact effects.
	if b.get("convergence_signature_revision",0)==2 and b.kind=="wild" and Phenomena.id(b).is_empty():
		match name:
			"Pattern Lock":return "mark"
			"Hinge Lock":return "anchor"
			"False Premise":return "bonus_guarded"
	if b.get("convergence_signatures",false) and b.kind=="wild" and Phenomena.id(b).is_empty():
		match name:
			"Drowsing Pollen":return "drowse"
			"Lucid Bloom":return "lucid_restore"
			"Interval Fracture":return "deferred_hit"
	return str(m.get("effect",""))
static func move_for_round(b:Dictionary,m:Dictionary)->Dictionary:
	if not b.has("field_until") or not m.get("alternate_category",false):return m
	var resolved=m.duplicate(true)
	resolved.kind="physical" if int(b.get("turn",0))%2==0 else "special"
	return resolved
static func dampened(b:Dictionary)->bool:
	return b.has("field_until") and int(b.field_until)>int(b.turn)
static func combat_field(b:Dictionary,field:String)->String:
	return "Standard Environment" if dampened(b) else field
# Field traits are metadata on the canonical ability records. The same pure
# damage calculation drives both previews and committed ordinary encounters.
# Legacy fights and authored manifestation procedures stay unchanged.
static func field_traits_valid(b)->bool:
	if b==null:return true
	if not b is Dictionary:return false
	if not b.has("field_traits_revision"):return true
	var revision=b.field_traits_revision
	return (revision is int or revision is float) and (revision==1 or revision==2) and b.get("kind","")=="wild" and not b.get("trainer",false)
static func field_traits(data:Dictionary,att:Dictionary,def:Dictionary,m:Dictionary,b:Dictionary,field:String)->Dictionary:
	var result={"scale":1.0,"labels":[]}
	var revision=int(b.get("field_traits_revision",0))
	if revision not in [1,2] or b.get("kind","")!="wild" or b.get("trainer",false) or not Phenomena.id(b).is_empty() or int(m.get("power",0))<=0 or m.get("effect","")=="strain":return result
	var a=data.abilities.get(str(att.id),{}).get("field_trait",{})
	var d=data.abilities.get(str(def.id),{}).get("field_trait",{})
	if int(a.get("revision",1))>revision:a={}
	if int(d.get("revision",1))>revision:d={}
	var enemy_side=att.has("combat_id")
	var target_mark=timer(b,"player_mark" if enemy_side else "mark")>0
	var attacker_mark=timer(b,"mark" if enemy_side else "player_mark")>0
	var target_suppression=timer(b,"player_suppression" if enemy_side else "suppression")>0
	var target_condition=b.get("conditions",{}).get("major",{}).get(stage_key(def),{})
	var target_fear=timer(b,"player_fear" if enemy_side else "fear")>0
	var ty=str(m.get("type","Neutral"))
	var kind=str(m.get("kind","physical"))
	var boost=false
	match str(a.get("id","")):
		"glimpse":boost=ty=="Light" and target_mark
		"premature":boost=kind=="physical" and staged_stats(data,att,b).spd>staged_stats(data,def,b).spd
		"reverie":boost=ty in ["Dream","Mold"] and not target_condition.is_empty()
		"counterpoint":boost=ty=="Memetic" and target_suppression
		# Families use readable conditions already present in the native battle.
		"carrier_lock":boost=ty=="Memetic" and target_mark
		"colony_contact":boost=ty=="Mold" and target_condition.get("kind","")=="colonized"
		"closed_passage":boost=ty=="Threshold" and target_condition.get("kind","")=="anchored"
		"night_hunt":boost=ty=="Darkness" and target_fear
		"unanswered_call":boost=ty=="Altered" and target_suppression
	if boost:
		result.scale*=1.15;result.labels.append(str(a.label).to_upper()+" +15%")
	var reduce=false
	match str(d.get("id","")):
		"oblique":reduce=kind=="special" and attacker_mark
		"negative_light":reduce=ty=="Light"
		"quiet":reduce=ty=="Memetic"
		"filtration":reduce=kind=="special" and field=="Broadcast Interference"
		"redrawn_outline":reduce=kind=="physical" and attacker_mark
	if reduce:
		result.scale*=.85;result.labels.append(str(d.label).to_upper()+" −15%")
	return result
static func damage(data:Dictionary,att:Dictionary,def:Dictionary,m:Dictionary,field:String,calibration=false,battle:Dictionary={})->Dictionary:
	m=move_for_round(battle,m)
	field=combat_field(battle,field)
	var a=Morrow.definition(data,str(att.id));var d=Morrow.definition(data,str(def.id));var ty=m.get("type",a.affinities[0]);var mult=effectiveness(data,ty,d.affinities)
	var ap=combat_stats(data,att,battle,calibration);var dp=combat_stats(data,def,battle,calibration)
	var attack=ap.sp if m.get("kind")=="special" else ap.atk;var defense=dp.res if m.get("kind")=="special" else dp.def
	# The existing subtractive raw damage curve makes a +1 defense stage
	# disappear through rounding. Apply the documented stage ratio once to
	# baseline damage, rather than compounding two scaling models.
	var special=m.get("kind")=="special"
	var offense=stage_factor(int(stage_record(battle,att).get("sp" if special else "atk",0)))
	var defense_factor=1.0 if m.get("ignore_defense_stage",false) else stage_factor(int(stage_record(battle,def).get("res" if special else "def",0)))
	var scale=offense/defense_factor
	if effect(data,att)=="low" and att.hp<att.maxHp/2 and ty=="Art":scale*=1.2
	if effect(data,att)=="threshold" and field=="Threshold Intersection" and ty=="Threshold":scale*=1.15
	if effect(data,att)=="broadcast" and field=="Broadcast Interference" and ty=="Memetic":scale*=1.13
	if m.get("effect","")=="resonance_field" and field!="Standard Environment":scale*=1.3
	if m.get("effect","")=="property_discharge":scale*=1.0+.25*maxi(0,int(stage_record(battle,att).get("def",0)))
	var field_modifier=field_traits(data,att,def,m,battle,field)
	scale*=float(field_modifier.scale)
	var result={"amount":maxi(2,roundi((m.get("power",0)*.72+attack*.2-defense*(.03 if m.get("effect")=="pierce" else .09))*mult*field_effect(field,ty)*scale)),"mult":mult}
	if not field_modifier.labels.is_empty():result.trait_caption=" · ".join(field_modifier.labels)
	return result
static func modern(b:Dictionary)->bool:return not b.trainer or b.get("kind","")=="boss" or bool(b.get("modern",false)) or Difficulty.advanced(b)
static func timer(b:Dictionary,id:String)->int:return int(b.get("status",{}).get(id,0))
# An entity's phenomenon determines how it responds to already committed
# investigation. No hidden reaction to the action the player has just chosen.
static func alignment_opening(data:Dictionary,b:Dictionary)->Dictionary:
	if b.trainer or b.charging or not modern(b):return {}
	var turn=int(b.turn)
	var cadence=5 if Difficulty.advanced(b) else 3 if b.get("difficulty","Standard")=="Narrative" else 4
	if turn<=0 or turn%cadence!=cadence-1:return {}
	var e=Morrow.definition(data,str(b.enemy.id));var caption=""
	match str(e.protocol):
		"Environmental":
			if b.scanned:caption="COLONY ALIGNS / environmental opening" if e.affinities.has("Mold") else "FIELD ALIGNS / environmental opening"
		"Observation":
			if b.observed:caption="ACKNOWLEDGES OBSERVATION / binding opening"
		"Recursion":
			if b.repeat:caption="RECURSIVE RESPONSE / binding opening"
		"Synchronization":
			if b.synced or b.repeat:caption="HARMONIC RESPONSE / binding opening"
		"Appeasement":
			if b.guard:caption="WITHHOLDS RESPONSE / appeasement opening"
		"Suppression":
			if b.suppressed and timer(b,"suppression")>0:caption="DAMPED RESPONSE / suppression opening"
	if caption.is_empty():return {}
	return {"kind":"settle","move":"","caption":caption,"factor":0.0}
static func intent(data:Dictionary,b:Dictionary)->Dictionary:
	var e=Morrow.definition(data,str(b.enemy.id));var turn=int(b.turn);var cycle=turn%4
	var authored=Phenomena.plan(b)
	if not authored.is_empty():
		if not str(authored.move).is_empty() and int(b.enemy.pp.get(authored.move,data.moves[authored.move].get("pp",99)))<=0:
			authored.move="Strike";authored.caption="EXHAUSTED / Strike"
		return authored
	if b.kind=="boss" and not b.charging:
		if int(b.phase)==1 and turn%3==1:return {"kind":"ward","move":"","caption":"PRESERVATION / WARD · Suppress or pierce"}
		if int(b.phase)==2 and turn%3==0 and int(b.enemy.hp)<int(b.enemy.maxHp)-8:return {"kind":"recover","move":"","caption":"RESTORE PRIOR STATE · Suppress the carrier"}
	var opening=alignment_opening(data,b)
	if not opening.is_empty():return opening
	var tactical=Difficulty.intent(data,b)
	if not tactical.is_empty():
		if tactical.kind in ["attack","surge","pounce"]:
			var specific=Growth.encounter_signature(data,b.enemy,b)
			if (tactical.kind=="surge" or turn%3==0) and data.moves.has(specific) and int(b.enemy.pp.get(specific,data.moves[specific].get("pp",10)))>0:tactical.move=specific
			if int(b.enemy.pp.get(tactical.move,data.moves[tactical.move].get("pp",99)))<=0:tactical.move="Strike"
			if tactical.kind in ["attack","surge","pounce","test"]:tactical.caption=tactical.kind.to_upper()+" / "+str(tactical.move).to_upper()
		return tactical
	if modern(b):
		match str(e.protocol):
			"Suppression":cycle=(turn+2)%4
			"Recursion":cycle=(turn+1)%4
			"Appeasement":cycle=(turn+3)%4
	var kind="surge" if b.charging else "charge" if cycle==2 else "test" if cycle==1 else "attack"
	var name="Strike" if kind=="test" else str(data.primary.get(e.affinities[0],"Strike"))
	if modern(b) and (kind=="surge" or (kind=="attack" and turn%3==0)):
		var special=Growth.encounter_signature(data,b.enemy,b)
		if data.moves.has(special) and int(b.enemy.pp.get(special,data.moves[special].get("pp",10)))>0:name=special
	if kind!="charge" and modern(b) and int(b.enemy.pp.get(name,data.moves[name].get("pp",99)))<=0:name="Strike"
	var title={"surge":"CHARGED SURGE · Guard or Disrupt","charge":"GATHER RESONANCE · opening","test":"TESTING STRIKE","attack":"AFFINITY ATTACK"}[kind]
	if modern(b) and kind in ["attack","surge"] and kind!="charge":title=("SURGE · " if kind=="surge" else "ATTACK · ")+name.to_upper()
	return {"kind":kind,"move":name if kind!="charge" else "","caption":title}
static func player_multiplier(data:Dictionary,p:Dictionary,b:Dictionary,name:String,m:Dictionary)->float:
	var mult=1.2 if b.last==name and effect(data,p)=="repeat" else 1.0
	var ef=technique_effect(b,name,m)
	if not modern(b):
		if b.get("adversary",false) and ef=="consume_mark" and timer(b,"mark")>0:return mult*1.5
		if ef=="bonus_charge" and b.charging:return mult*1.5
		return mult*(1.1 if b.marked or ef=="mark" else 1.0)
	if timer(b,"mark")>0:mult*=1.5 if ef=="consume_mark" else 1.18
	if ef=="bonus_charge" and b.charging:mult*=1.5
	if ef=="bonus_guarded" and timer(b,"enemy_guard")>0:mult*=1.5
	if timer(b,"enemy_guard")>0 and ef!="guard_break" and not (Difficulty.advanced(b) and ef in ["suppress","pierce"]):mult*=.62
	if timer(b,"player_suppression")>0:mult*=.85
	if timer(b,"player_fear")>0:mult*=.8
	return mult*Phenomena.damage_scale(b,name,m)*(Bosses.OPENING_DAMAGE if b.get("boss_tactics",false) and b.get("boss_opening",false) and int(m.get("power",0))>0 else 1.0)
static func enemy_damage(data:Dictionary,b:Dictionary,p:Dictionary,active:int,name:String,kind:String)->Dictionary:
	var en=Morrow.definition(data,str(b.enemy.id));var hit=damage(data,b.enemy,p,data.moves[name],b.field,b.kind=="training",b)
	var surge=kind=="surge";var factor=1.7 if surge else .75 if kind=="test" else 1.3 if kind=="pounce" else 1.0
	var brace=timer(b,"guard")>0 if modern(b) else b.guard
	var suppress=timer(b,"suppression")>0 if modern(b) else b.suppressed
	var fear=timer(b,"fear")>0 if modern(b) else b.feared
	var first=effect(data,p)=="first" and (not b.get("first_hits",[]).has(active) if modern(b) else b.turn==0)
	var shield=(.45 if effect(data,p)=="guard" else .55) if brace else 1.0
	var speed=staged_stats(data,p,b,b.kind=="training").spd
	var enemy_speed=staged_stats(data,b.enemy,b,b.kind=="training").spd
	var mult=shield*(.72 if suppress else 1.0)*(.8 if fear else 1.0)*(.8 if first else 1.0)*(.8 if effect(data,p)=="resist" and hit.mult>1 else 1.0)*(.85 if surge and speed>=enemy_speed+3 else 1.0)
	var enemy_effect=technique_effect(b,name,data.moves[name])
	if enemy_effect=="bonus_guarded" and brace:mult*=1.5
	if (modern(b) or b.get("adversary",false)) and timer(b,"player_mark")>0:
		mult*=1.5 if enemy_effect=="consume_mark" else 1.18
	if enemy_effect=="guard_break" and brace:mult/=maxf(.01,shield)
	var condition=b.get("conditions",{}).get("major",{}).get("player:"+str(p.get("specimen_id","")),{})
	var boss_pressure=1.0
	if b.get("boss_tactics",false):boss_pressure=1.1 if b.difficulty=="Operational" else 1.2 if b.difficulty=="Critical" else 1.0
	var amount=maxi(2,roundi(hit.amount*.62*factor*mult*Difficulty.incoming_scale(b)*boss_pressure*condition_damage_scale(condition)))
	if b.get("item_brace",false):amount=maxi(1,roundi(amount*.5))
	var result={"amount":amount,"mult":hit.mult,"first":first}
	if hit.has("trait_caption"):result.trait_caption=hit.trait_caption
	return result

# Per-combatant conditions remain inside State.gd's existing battle record.
# Pure rules: no HP mutations, RNG, scene or quest changes here. A round is
# identified by its pre-action committed turn number.
const MAJOR_DURATIONS={"colonized":3,"fractured":2,"drowsing":1,"dissolving":3,"disoriented":2,"anchored":2}
static func condition_apply(current:Dictionary,cooldown:int,kind:String,round_id:int,resists_drowse:bool=false)->Dictionary:
	if not MAJOR_DURATIONS.has(kind):return {"ok":false,"reason":"Unknown condition."}
	if kind in ["drowsing","disoriented","anchored"] and resists_drowse:return {"ok":false,"reason":"Manifestation resists "+kind+"."}
	if kind=="drowsing" and round_id<cooldown:return {"ok":false,"reason":"Already resisted sleep; recovery interval active."}
	if not current.is_empty():return {"ok":false,"reason":"Already affected; existing condition kept."}
	return {"ok":true,"record":{"kind":kind,"remaining":MAJOR_DURATIONS[kind],"applied_turn":round_id}}
static func condition_tick(record:Dictionary,round_id:int,hp:int,maximum:int)->Dictionary:
	if record.is_empty() or record.kind=="drowsing" or round_id<=int(record.applied_turn):return {"record":record.duplicate(true),"damage":0}
	var damage=mini(hp,maxi(1,ceili(float(maximum)/(8.0 if record.kind=="colonized" else 10.0)))) if record.kind in ["colonized","dissolving"] else 0
	var result=record.duplicate(true);result.remaining=int(result.remaining)-1
	if int(result.remaining)<=0:result={}
	return {"record":result,"damage":damage}
static func condition_before_action(record:Dictionary,round_id:int)->Dictionary:
	if record.get("kind","")!="drowsing":return {"skip":false,"record":record.duplicate(true)}
	return {"skip":true,"record":{},"cooldown":round_id+3}
static func condition_damage_scale(record:Dictionary)->float:
	return 1.25 if record.get("kind","")=="fractured" else 1.0
# Accuracy is scoped to newly admitted battles; old active battles retain the
# previous resolution contract. Rolls depend only on saved round, seed and side.
static func attack_accuracy(move:Dictionary,record:Dictionary)->int:
	if int(move.get("power",0))<=0 or move.get("effect","")=="strain":return 100
	var base=clampi(int(move.get("accuracy",100)),0,100)
	return floori(float(base)*.8) if record.get("kind","")=="disoriented" else base
static func accuracy_roll(seed:int,round_id:int,enemy_side:bool)->int:
	var value=(seed ^ ((round_id+1)*0x45d9f3b) ^ (0x68bc21eb if enemy_side else 0x02e5be93)) & 0xffffffff
	value=(((value >> 16) ^ value)*0x45d9f3b) & 0xffffffff
	value=(((value >> 16) ^ value)*0x45d9f3b) & 0xffffffff
	return posmod((value >> 16) ^ value,100)
# Independent deterministic tie-break; no additional random state or
# dependence on the player's uncommitted choice in the enemy policy.
static func initiative_order(player_priority:int,enemy_priority:int,player_speed:int,enemy_speed:int,seed:int,round_id:int)->String:
	if player_priority!=enemy_priority:return "player" if player_priority>enemy_priority else "enemy"
	if player_speed!=enemy_speed:return "player" if player_speed>enemy_speed else "enemy"
	return "player" if accuracy_roll(seed ^ 0x3b7c911f,round_id,false)<50 else "enemy"
static func attack_hits(b:Dictionary,move:Dictionary,record:Dictionary,enemy_side:bool)->bool:
	if not b.has("accuracy_seed"):return true
	return accuracy_roll(int(b.accuracy_seed),int(b.turn),enemy_side)<attack_accuracy(move,record)
# Temporal delay is a separate one-event pending record, not a major condition.
# Persist the damage determined when the legal scheduled technique hit.
static func deferred_schedule(record:Dictionary,amount:int,round_id:int)->Dictionary:
	if not record.is_empty() or amount<=0:return {}
	return {"hp":clampi(amount,1,9999),"due":round_id+1}
static func deferred_ready(record:Dictionary,round_id:int)->bool:
	return not record.is_empty() and int(record.due)<=round_id
static func deferred_valid(record,round_id:int)->bool:
	if not record is Dictionary or record.size()!=2:return false
	for k in ["hp","due"]:
		var v=record.get(k)
		if not (v is int or v is float) or v!=int(v):return false
	return int(record.hp)>=1 and int(record.hp)<=9999 and int(record.due)>=1 and int(record.due)<=round_id+1
static func condition_valid(record,turn:int)->bool:
	if not record is Dictionary or record.size()!=3:return false
	var kind=str(record.get("kind",""));if not MAJOR_DURATIONS.has(kind):return false
	for k in ["remaining","applied_turn"]:
		var v=record.get(k);if not (v is int or v is float) or v!=int(v):return false
	return int(record.remaining)>=1 and int(record.remaining)<=int(MAJOR_DURATIONS[kind]) and int(record.applied_turn)>=0 and int(record.applied_turn)<=turn
