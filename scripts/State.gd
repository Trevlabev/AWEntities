extends RefCounted
# Native state authority. All presentation consumes committed state.
var data: Dictionary
var g: Dictionary
var last_message = ""
const SAVE_PATH = "user://native-case-v1.json"
const WITNESS_RECORDS=["story-guest-four-card","story-guest-eight-tape","story-guest-twelve-bird"]
const CORRELATION_TERMINAL="story-quality-retention-box"
const CORRELATION_SOURCES={
	"instrument":"story-quality-flooded-equipment",
	"signal":"story-quality-carrier-memo",
	"record":"story-drawer"
}
const CORRELATION_QUESTIONS={
	"instrument":"Physical trace inside a sealed object",
	"signal":"An outgoing signal without a sender",
	"record":"A surviving reference without its record"
}
const CORRELATION_HINTS={
	"instrument":"Abandoned Pump House",
	"signal":"Relay Station 6",
	"record":"Unwritten Archive"
}
const ANCHOR_AFFINITY = {"Standard":[],"Harmonic":["Patterned"],"Isolation":["Memetic"],"Dimensional":["Astral","Threshold"],"Material":["Art","Mold","Altered"]}
func _init():
	data = JSON.parse_string(FileAccess.get_file_as_string("res://data/reference.json"))
	new_case()
func new_case():
	g = data.initial.duplicate(true)
	g.fieldCorrelation={"links":{},"filed":false}
	g.witnessCase={"offered":false,"choice":null,"reported":false}
	last_message = "Report to Personnel & Training."
func note(text: String) -> Dictionary:
	last_message = text
	g.log.append(text)
	while g.log.size()>12: g.log.pop_front()
	return {"kind":"dialogue","message":text,"pages":[]}
func flag(k: String) -> bool: return g.flags.get(k,false)
func map_data() -> Dictionary: return data.maps[g.map]
func position() -> Vector2i: return Vector2i(int(g.x),int(g.y))
func valid_cell(pos: Vector2i, m: Dictionary) -> bool:
	return pos.x>=0 and pos.y>=0 and pos.x<int(m.width) and pos.y<int(m.height) and m.walk[pos.y*int(m.width)+pos.x] and not (g.map=="annex" and pos==Vector2i(9,6) and not flag("annexSolved"))
func point_at(pos: Vector2i) -> Dictionary:
	for p in map_data().points:
		if Vector2i(p.x,p.y)==pos: return p
	return {}
func door_at(pos: Vector2i) -> Dictionary:
	for d in map_data().doors:
		if Vector2i(d.x,d.y)==pos: return d
	return {}
func visit(map_id: String):
	g.map=map_id
	if not g.visited.has(map_id):g.visited.append(map_id)
func step(dx: int,dy: int) -> bool:
	if g.battle!=null or abs(dx)+abs(dy)!=1:return false
	var p=position()+Vector2i(dx,dy)
	g.dir="right" if dx>0 else "left" if dx<0 else "down" if dy>0 else "up"
	if not valid_cell(p,map_data()):
		if g.map=="annex" and p==Vector2i(9,6) and not flag("annexSolved"):note("The shutter holds. Align the three seals first.")
		return false
	var door=door_at(p)
	if not door.is_empty():
		if door.has("gate") and not flag(door.gate):
			note("This passage is not yet cleared. Complete your current assignment.")
			return false
		visit(door.to);g.x=int(door.tx);g.y=int(door.ty)
		note("Entered "+data.maps[g.map].name)
	elif not point_at(p).is_empty():return false
	else:
		g.x=p.x;g.y=p.y
		step_annex_plate(p)
	g.steps+=1
	return true
func adjacent_point() -> Dictionary:
	var d=Vector2i.RIGHT if g.dir=="right" else Vector2i.LEFT if g.dir=="left" else Vector2i.UP if g.dir=="up" else Vector2i.DOWN
	var exact=point_at(position()+d)
	if not exact.is_empty():return exact
	for p in map_data().points:
		if abs(int(p.x)-int(g.x))+abs(int(p.y)-int(g.y))<=1:return p
	return {}
func route(target: Vector2i) -> Dictionary:
	var m=map_data()
	if not valid_cell(target,m):return {}
	var target_point=point_at(target)
	var d=door_at(target)
	if d.has("gate") and not flag(d.gate):return {}
	var q=[position()]
	var seen={position():Vector2i.ZERO}
	var goal=Vector2i(-1,-1)
	var k=0
	while k<q.size():
		var pos:Vector2i=q[k];k+=1
		if (target_point.is_empty() and pos==target) or (not target_point.is_empty() and abs(pos.x-target.x)+abs(pos.y-target.y)==1):
			goal=pos;break
		for v in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
			var nxt:Vector2i=pos+v
			if seen.has(nxt) or not valid_cell(nxt,m) or not point_at(nxt).is_empty() or (not door_at(nxt).is_empty() and nxt!=target):continue
			if g.map=="annex" and not flag("annexSolved") and nxt!=target and annex_plate_index(nxt)>=0:continue
			seen[nxt]=v;q.append(nxt)
	if goal.x<0:return {}
	var steps:Array=[]
	while goal!=position():
		var v:Vector2i=seen[goal];steps.push_front(v);goal-=v
	return {"steps":steps,"point":target_point}
func unit(id: String,level=5) -> Dictionary:
	var u=data.units[id].duplicate(true);u.level=level;return u
func learn(id: String,amount=0,bound=false):
	var r=g.research.get(id,{"seen":true,"bound":false,"level":0,"proof":{}})
	r.seen=true;r.bound=r.bound or bound;r.level=clampi(int(r.level)+amount,0,5);g.research[id]=r
func choose(id: String) -> bool:
	if not g.party.is_empty() or not data.starters.has(id):return false
	g.party.append(unit(id));learn(id,1,true);g.flags.starter=true;note(data.entities[id].name+" is now your partner.");return true
func set_field_lead(index:int)->bool:
	if g.battle!=null or index<0 or index>=g.party.size() or g.party[index].hp<=0:return false
	if index==0:return true
	var selected=g.party.pop_at(index);g.party.push_front(selected);g.active=0
	note(data.entities[selected.id].name+" is now your field lead.")
	return true
func recover():
	for p in g.party+g.reserve:p.hp=p.maxHp;p.pp={}
	for k in g.anchors:g.anchors[k]=maxi(int(g.anchors[k]),5 if k=="Standard" else 1)
func dialogue(id: String) -> Dictionary:
	var r=data.dialogue.get(g.map+":"+id,{}).duplicate(true)
	if r.is_empty():return note("No irregularity detected.")
	if not str(r.get("message","")).is_empty():note(r.message)
	return {"kind":"dialogue","message":r.get("message",""),"pages":r.get("pages",[])}
func evidence(id: String):
	if not g.evidence.has(id):g.evidence.append(id)
	if g.evidence.has("clerk") and g.evidence.has("register") and g.evidence.has("broadcast"):g.flags.roomAccess=true
func interact(id: String) -> Dictionary:
	if g.battle!=null:return {}
	var p:Dictionary={}
	for candidate in map_data().points:
		if candidate.id==id:p=candidate;break
	if p.is_empty() or abs(int(p.x)-int(g.x))+abs(int(p.y)-int(g.y))>1:return {}
	if data.environmentStories.has(id):
		var first=not g.observations.has(id)
		if first:g.observations.append(id)
		var o=data.environmentStories[id]
		var r=note(o.text);r.observation={"title":o.title,"asset":o.asset,"first":first}
		if id==CORRELATION_TERMINAL:r.correlation=true
		return r
	match id:
		"register":g.flags.register=true;return dialogue(id)
		"briefing":
			if not flag("register"):return note("Registration is required. Return to reception.")
			g.flags.orientation=true;return dialogue(id)
		"training":
			if g.party.is_empty():return note("Select a compatibility partner first.")
			if flag("training"):return dialogue(id)
			begin_battle("AWE-010","training","Harmonic Chamber",true);return {"kind":"battle"}
		"rival":
			if not flag("training"):return note("RHEA: Training first.")
			if flag("rival"):return note("RHEA: You did well. Field Operations is through the east door.")
			begin_battle(data.starters[(data.starters.find(g.party[0].id)+1)%3],"rival","Standard Environment",true);return {"kind":"battle"}
		"deploy":g.flags.deployed=true;recover();return dialogue(id)
		"heal","annexRecovery":recover();return note("Recovery complete. Anchors replenished to field minimum.")
		"clerk":
			var known=g.evidence.has("clerk")
			evidence("clerk")
			if not known:return dialogue(id)
			return mara_witness_dialogue()
		"registerClue":evidence("register");return dialogue(id)
		"broadcastClue":evidence("broadcast");return dialogue(id)
		"doorClue":return note("The doorway resolves into a genuine threshold." if flag("roomAccess") else "An unnumbered doorway flickers. Three evidence records are needed to stabilize it.")
		"occupant":
			var known=flag("spoke")
			g.flags.spoke=true
			if not known:return dialogue(id)
			if witness_status().found==3 and g.evidence.has("clerk"):
				if g.witnessCase.choice!=null:
					return witness_pages("NOOR","occupant",["Mara has our thanks. You carried our words without taking away our choice."])
				g.witnessCase.offered=true
				return {"kind":"witnessChoice","message":"NOOR: You found our rooms. Inez and Cal are resting here. Mara helped all three of us, and she must be worried. We want her to know we’re safe. Please give her a private message or leave a note without our names. Which would you prefer?"}
			return dialogue(id)
		"benediction":
			if not flag("spoke"):return note("Speak to the occupant first.")
			if flag("boss"):return note("Their transmitter is quiet. BENEDICTION: If you protect the room, perhaps we misjudged you.")
			begin_battle("AWE-064","boss","Broadcast Interference",true)
			var r=dialogue(id);r.kind="battle";return r
		"resolve":
			if not flag("boss"):return note("The interfering transmitter prevents stable contact.")
			if flag("resolved"):
				if g.decision=="protect":recover()
				return note("The sanctuary is stable. Return to Field Operations.")
			return {"kind":"resolve","message":"Room Thirteen offers a stable connection. Choose protected sanctuary or voluntary monitoring."}
		"certify":
			if not flag("resolved"):return note("Certification pending field resolution.")
			g.completed=true;g.flags.certification=true;return note("CERTIFICATION 01 • JUNIOR FIELD AGENT. Your report is accepted. INCIDENT AXIOM remains classified.")
		"mile-zero":
			if flag("mileFiled"):return note("Mile Zero remains filed.")
			if not flag("mileAccepted"):g.flags.mileAccepted=true;return note("FIELD FILE 00-06 / MILE ZERO. Inspect the receiver east, monument across the bridge, and the lost forestry station at Logging Cut.")
			if flag("mileReceiver") and flag("mileCulvert") and flag("mileSurvey"):
				g.flags.mileFiled=true;g.credits+=30;g.anchors.Isolation+=1;return note("FILE CLOSED / Three independent readings agree. +30 CR and one Isolation Anchor.")
			return note("MILE ZERO · Return with all three independent readings.")
		"mile-receiver","mile-culvert","mile-survey":
			if not flag("mileAccepted"):return note("A survey marker. Read the field log at Access Road first.")
			var key={"mile-receiver":"mileReceiver","mile-culvert":"mileCulvert","mile-survey":"mileSurvey"}[id]
			g.flags[key]=true;return note({"mile-receiver":"RECEIVER / Station 06 transmitted a survey marker before installation.","mile-culvert":"MONUMENT / The original survey carved MILE 00.","mile-survey":"STATION / The missing mile was removed from the official map."}[id])
	if id.begins_with("starter"):
		if not g.party.is_empty():return note("Your compatibility assignment is already established.")
		return {"kind":"starter","entity":p.entity,"message":data.entities[p.entity].concept}
	if id.begins_with("wild"):
		if g.party.is_empty():return note("You need a partner before entering containment.")
		var a=data.entities[p.entity].affinities
		var field="Threshold Intersection" if g.map=="thirteen" or a.has("Threshold") else "Broadcast Interference" if a.has("Memetic") else "Mycelial Network" if a.has("Mold") else "Encroaching Darkness" if a.has("Darkness") else "Standard Environment"
		begin_battle(p.entity,"wild",field,false);return {"kind":"battle"}
	if id.begins_with("quest-"):return quest_interaction(id.trim_prefix("quest-"))
	if id.begins_with("relay-"):return relay_interaction(id)
	if id.begins_with("annex"):return annex_interaction(id)
	return dialogue(id)
# Native side investigations: the verified browser core's exact case
# conditions, research proof and one-time reward authority.
func case_proof(id:String)->String:
	if not data.cases.has(id):return ""
	return data.cases[id].get("proof",{"audience":"suppress","unfinished":"observe","goodIntentions":"guard"}.get(id,""))
func quest_status(id:String)->String:
	if not data.cases.has(id):return "unknown"
	if flag(id+"Complete"):return "complete"
	if not flag(id+"Accepted"):return "unassigned"
	var q=data.cases[id];var r=g.research.get(q.entity,{})
	var ready=bool(r.get("bound",false)) if q.get("bound",false) else int(r.get("level",0))>=int(q.get("level",0))
	var proof=case_proof(id)
	return "ready" if ready and (proof.is_empty() or r.get("proof",{}).get(proof,false)) else "active"
func quest_interaction(id:String)->Dictionary:
	if not data.cases.has(id):return note("Unknown field file.")
	var q=data.cases[id];var status=quest_status(id)
	if status=="complete":return note(q.name+" remains closed. Thank you, Agent.")
	if status=="ready":
		if g.credits>100000000-int(q.reward) or g.anchors[q.anchor]>9998:return note("Make room for the requisition before filing this case.")
		g.flags[id+"Complete"]=true;g.credits+=int(q.reward);g.anchors[q.anchor]+=2
		return note(q.name+" — CASE CLOSED. Documentation accepted. +"+str(int(q.reward))+" CR / 2 "+q.anchor+" Anchors.")
	g.flags[id+"Accepted"]=true
	return note(q.name+" — "+q.brief)
const RELAY_IDS=["relay-tuner-a","relay-tuner-b","relay-tuner-c"]
func relay_assist()->String:
	if g.party.is_empty() or g.party[0].hp<=0:return ""
	var e=data.entities[g.party[0].id]
	return e.name if e.affinities.has("Memetic") or e.affinities.has("Patterned") else ""
func relay_status()->Dictionary:
	var a=g.relayArray;var phases=(data.relayInitial if a==null else a.phases).duplicate()
	var matched=0
	for i in range(3):
		if int(phases[i])==int(data.relayTarget[i]):matched+=1
	return {"state":"unread" if a==null else "complete" if a.claimed else "aligned" if a.solved else "active","phases":phases,"target":data.relayTarget,"matched":matched,"assist":relay_assist()}
func nearby(id:String)->bool:
	for p in map_data().points:
		if p.id==id:return abs(int(p.x)-int(g.x))+abs(int(p.y)-int(g.y))<=1
	return false
func phase_text()->String:
	var d=relay_status()
	return "%d · %d · %d / target %d · %d · %d"%[d.phases[0],d.phases[1],d.phases[2],d.target[0],d.target[1],d.target[2]]
func tune_relay(id:String,assist=false)->bool:
	var i=RELAY_IDS.find(id)
	if i<0 or g.map!="relay" or g.battle!=null or not nearby(id) or g.relayArray==null or g.relayArray.solved or (assist and relay_assist().is_empty()):return false
	var a=g.relayArray
	a.phases[i]=(int(a.phases[i])+1)%3
	if not assist:a.phases[(i+1)%3]=(int(a.phases[(i+1)%3])+1)%3
	a.solved=relay_status().matched==3
	note("All three phases agree. Return to the array console." if a.solved else "Signal "+phase_text()+".")
	return true
func relay_interaction(id:String)->Dictionary:
	if g.map!="relay":return {}
	if id=="relay-calibration":
		if g.relayArray==null:
			g.relayArray={"phases":data.relayInitial.duplicate(),"solved":false,"claimed":false}
			return note("ARRAY 06 / Restore the witness carrier. Target A 2, B 1, C 0. Each dial advances itself and the next clockwise. A healthy Memetic or Patterned field lead can isolate one dial.")
		if g.relayArray.claimed:return note("ARRAY 06 / Stable. Witness carrier logged.")
		if not g.relayArray.solved:return note("ARRAY 06 / "+phase_text()+". Turn the dials; each advances the next clockwise.")
		if g.credits>99999975 or g.anchors.Isolation>=10000:return note("Make room in the requisition inventory first.")
		g.relayArray.claimed=true;g.credits+=25;g.anchors.Isolation+=1
		return note("Witness carrier recovered without coercion. +25 CR, one Isolation Anchor.")
	if RELAY_IDS.has(id):
		if g.relayArray==null:return note("Phase tuner locked. Read the central array console first.")
		if g.relayArray.solved:return note("Phase locked. The array is stable.")
		return {"kind":"relayTune","id":id,"message":"PHASE "+str(RELAY_IDS.find(id)+1)+" / "+phase_text()+". Turn this and the next phase, or isolate with an eligible partner."}
	return {}
func annex_plate_index(pos:Vector2i)->int:
	for i in range(data.annexPlates.size()):
		var p=data.annexPlates[i]
		if pos==Vector2i(p.x,p.y):return i
	return -1
func step_annex_plate(pos:Vector2i):
	if g.map!="annex" or flag("annexSolved"):return
	var i=annex_plate_index(pos)
	if i<0:return
	if not flag("annexInscription"):note("The seal resonates faintly. Read the inscription first.");return
	if i==int(g.annexProgress):
		g.annexProgress+=1
		if int(g.annexProgress)==3:g.flags.annexSolved=true;note("All three seals agree. The central shutter retracts.")
		else:note(data.annexPlates[i].label+" aligned. "+str(int(g.annexProgress))+"/3 — proceed to "+data.annexPlates[int(g.annexProgress)].label+".")
	else:
		g.annexProgress=1 if i==0 else 0
		note("WITNESS aligned; sequence restarted." if i==0 else "The seals disagree. Sequence reset. Return to WITNESS.")
func annex_source()->String:
	if flag("annexAccess"):return "open"
	for p in g.party:
		if p.hp>0:
			var e=data.entities[p.id]
			if e.affinities.has("Astral") or e.affinities.has("Threshold"):return e.name
	var r=g.research.get("AWE-024",{})
	if flag("unwrittenComplete") or (int(r.get("level",0))>=2 and r.get("proof",{}).get("observe",false)):return "documented threshold signature"
	return ""
func annex_objective()->String:
	if flag("annexRecorded"):return "Unfiled Room closed. Return through the archive."
	if flag("annexSolved"):return "File or protect the witness record." if flag("annexWitness") else "Speak to the archive custodian."
	return "WITNESS → REMEMBER → RETURN ("+str(int(g.annexProgress))+"/3)" if flag("annexInscription") else "Read the inscription before activating the seals."
func annex_interaction(id:String)->Dictionary:
	match id:
		"annexScanner":
			var source=annex_source()
			if source.is_empty():return note("A latent threshold. A healthy Astral/Threshold partner or documented Portallax signature can stabilize it.")
			if flag("annexAccess"):return note("The unregistered threshold is stable. The open passage is east.")
			g.flags.annexAccess=true;return note(source+" recognizes a forgotten threshold. The eastern doorway resolves.")
		"annexInscription":
			g.flags.annexInscription=true;return note("Witness what is present. Remember what is missing. Return what was taken. Walk WITNESS → REMEMBER → RETURN.")
		"annexWitness":
			if not flag("annexSolved"):return note("A voice comes from behind the shutter.")
			g.flags.annexWitness=true
			if flag("annexRecorded"):return note("Thank you for preserving the witness’s choice.")
			return dialogue(id)
		"annexRecord":
			if not flag("annexSolved") or not flag("annexWitness"):return note("Speak to the custodian first.")
			if flag("annexRecorded"):return note("RECORD FILED" if g.annexChoice=="file" else "RECORD SEALED")
			return {"kind":"annexChoice","message":"The record contradicts the Directorate’s timeline. File anonymously or leave the statement sealed for the named witnesses."}
	return {}
func resolve_annex(choice:String)->bool:
	if not data.annexReward.has(choice) or g.battle!=null or g.map!="annex" or not nearby("annexRecord") or not flag("annexSolved") or not flag("annexWitness") or flag("annexRecorded"):return false
	var r=data.annexReward[choice]
	if g.credits>100000000-int(r.credits) or g.anchors[r.anchor]>9998:return false
	g.annexChoice=choice;g.flags.annexRecorded=true;g.credits+=int(r.credits);g.anchors[r.anchor]+=2
	note("Discrepancy filed; witness anonymous. +40 CR, two Dimensional Anchors." if choice=="file" else "Statement sealed for voluntary disclosure. +40 CR, two Material Anchors.")
	return true
# Optional evidence board: observations are the only source of evidence.
# The archive is the filing authority; incorrect hypotheses never mutate rewards.
func witness_status()->Dictionary:
	var found=0
	for id in WITNESS_RECORDS:
		if g.observations.has(id):found+=1
	return {"found":found,"offered":g.witnessCase.offered,"choice":g.witnessCase.choice,"reported":g.witnessCase.reported}
func witness_pages(speaker:String,role:String,lines:Array)->Dictionary:
	var pages=[]
	for line in lines:pages.append({"speaker":speaker,"role":role,"text":line})
	note(speaker+": "+str(lines[-1]))
	return {"kind":"dialogue","message":str(lines[-1]),"pages":pages}
func choose_witness(choice:String)->bool:
	if g.battle!=null or g.map!="thirteen" or not nearby("occupant") or not flag("roomAccess") or not flag("spoke") or not g.witnessCase.offered or g.witnessCase.choice!=null or not ["private","anonymous"].has(choice) or witness_status().found!=3:return false
	g.witnessCase.choice=choice
	note("NOOR: Tell Mara privately that all three of us are safe. No names on the radio." if choice=="private" else "NOOR: Please leave the note. No names, only the words 'all three are safe.'")
	return true
func mara_witness_dialogue()->Dictionary:
	var status=witness_status()
	if status.reported:
		return witness_pages("MARA","mara",["I left the radio unplugged. The guests can return whenever they want, or not at all.","Their rooms will stay as they left them until I hear otherwise. Thank you."])
	if status.choice!=null:
		if g.credits>99999965 or int(g.anchors.Material)>=10000:return note("Make room for the field requisition before handing in the witness record.")
		g.witnessCase.reported=true;g.credits+=35;g.anchors.Material+=1
		if status.choice=="private":
			return witness_pages("MARA","mara",["All three? Thank goodness. I kept checking the parking lot. I won't ask where they are.","Inez's sister’s name, Cal's broken radio, Noor's little bird... I understand why none of them came back. I'll keep the front desk quiet.","You can file the case without names. Take these supplies. Please come back if they need anything. +35 CR / one Material Anchor."])
		return witness_pages("MARA","mara",["A note. 'All three are safe.' That's all it says. That's enough.","I don't need the room number. I’ll put it under the desk where nobody can read it but me.","Take these supplies. And thank you for not making their story public. +35 CR / one Material Anchor."])
	if status.found==3:
		return witness_pages("MARA","mara",["Inez, Cal and Noor. They all came down in the same minute, each carrying something different.","If you find them, ask what they want me to know. Please don't announce their names over the radio."])
	return witness_pages("MARA","mara",["I kept the rooms as they left them. Rooms four, eight and twelve, off the guest corridor.","You have my permission to inspect the abandoned rooms. Please leave their belongings where you found them."])
func valid_witness(c:Dictionary)->bool:
	var w=c.get("witnessCase")
	if not w is Dictionary or not w.get("offered") is bool or not w.get("reported") is bool or not w.has("choice"):return false
	if w.choice!=null and not ["private","anonymous"].has(w.choice):return false
	if w.choice!=null and not w.offered:return false
	if w.reported and w.choice==null:return false
	if w.offered:
		if not c.flags.get("spoke",false) or not c.flags.get("roomAccess",false) or not c.evidence.has("clerk"):return false
		for id in WITNESS_RECORDS:
			if not c.observations.has(id):return false
	return true
func correlation_status()->Dictionary:
	var found=0
	for id in CORRELATION_SOURCES.values():
		if g.observations.has(id):found+=1
	return {"found":found,"links":g.fieldCorrelation.links.duplicate(),"filed":g.fieldCorrelation.filed,"started":g.observations.has(CORRELATION_TERMINAL)}
func can_correlate()->bool:
	return g.battle==null and g.map=="archive" and nearby(CORRELATION_TERMINAL) and g.observations.has(CORRELATION_TERMINAL) and not g.fieldCorrelation.filed
func link_correlation(claim:String,id:String)->bool:
	if not can_correlate() or not CORRELATION_SOURCES.has(claim) or not CORRELATION_SOURCES.values().has(id) or not g.observations.has(id):return false
	var links=g.fieldCorrelation.links
	for key in links.keys():
		if links[key]==id:links.erase(key)
	links[claim]=id
	return true
func clear_correlation()->bool:
	if not can_correlate():return false
	g.fieldCorrelation.links.clear()
	return true
func file_correlation()->bool:
	if not can_correlate():return false
	if g.fieldCorrelation.links!=CORRELATION_SOURCES:
		note("The records do not yet support all three findings. Reexamine the evidence.")
		return false
	if g.credits>99999970 or int(g.anchors.Isolation)>=10000:
		note("Make room in requisitions before filing.")
		return false
	g.fieldCorrelation.filed=true;g.credits+=30;g.anchors.Isolation+=1
	note("CASE 00-09 / ABSENCE IS NOT REMOVAL. Three independent traces corroborate an unresolved absence. No entity or person is presumed responsible. +30 CR / one Isolation Anchor.")
	return true
func valid_correlation(c:Dictionary)->bool:
	var a=c.get("fieldCorrelation")
	if not a is Dictionary or not a.get("links") is Dictionary or not a.get("filed") is bool:return false
	if (not a.links.is_empty() or a.filed) and not c.observations.has(CORRELATION_TERMINAL):return false
	var used=[]
	for key in a.links:
		var id=a.links[key]
		if not CORRELATION_SOURCES.has(key) or not CORRELATION_SOURCES.values().has(id) or not c.observations.has(id) or used.has(id):return false
		used.append(id)
	if a.filed and a.links!=CORRELATION_SOURCES:return false
	return true
func resolve(choice: String) -> bool:
	if not flag("boss") or flag("resolved") or not ["protect","monitor"].has(choice):return false
	g.flags.resolved=true;g.decision=choice;learn("AWE-129",5 if choice=="monitor" else 3,true)
	if choice=="protect":g.flags.sanctuaryRecovery=true
	else:g.flags.monitoredSanctuary=true;g.anchors.Dimensional+=2
	note("Room Thirteen is protected." if choice=="protect" else "Voluntary observation protocol accepted.")
	return true
func begin_battle(id: String,kind: String,field: String,trainer: bool) -> bool:
	if g.battle!=null:return false
	var active=-1
	for i in range(g.party.size()):
		if g.party[i].hp>0:active=i;break
	if active<0:return false
	g.active=active;learn(id)
	var e=unit(id,7 if kind=="boss" else 5 if kind=="rival" else 4)
	if kind=="boss":e.hp=48;e.maxHp=48
	elif kind=="rival":e.hp=29;e.maxHp=29
	g.battle={"enemy":e,"trainer":trainer,"kind":kind,"field":field,"turn":0,"observed":false,"synced":false,"suppressed":false,"guard":false,"scanned":false,"repeat":false,"last":"","marked":false,"feared":false,"charging":false}
	note("Encounter: "+data.entities[id].name)
	return true
func effectiveness(ty: String,ids:Array)->float:
	var i=data.affinity.types.find(ty);var r=1.0
	if i<0:return r
	for t in ids:
		var j=data.affinity.types.find(t)
		if j>=0:r*=float(data.affinity.values[i][j])
	return r
func effect(p:Dictionary)->String:return data.abilities[p.id].effect
func field_effect(field: String,ty: String)->float:
	var boosts={"Broadcast Interference":"Memetic","Harmonic Chamber":"Patterned","Threshold Intersection":"Threshold","Encroaching Darkness":"Darkness","Mycelial Network":"Mold","Containment Breach":"Entropy"}
	return 1.15 if boosts.get(field,"")==ty else 1.0
func damage(att:Dictionary,def:Dictionary,m:Dictionary,field:String)->Dictionary:
	var a=data.entities[att.id];var d=data.entities[def.id];var ty=m.get("type",a.affinities[0]);var mult=effectiveness(ty,d.affinities)
	var attack=a.sp if m.get("kind")=="special" else a.atk;var defense=d.res if m.get("kind")=="special" else d.def
	var scale=1.0
	if effect(att)=="low" and att.hp<att.maxHp/2 and ty=="Art":scale*=1.2
	if effect(att)=="threshold" and field=="Threshold Intersection" and ty=="Threshold":scale*=1.15
	if effect(att)=="broadcast" and field=="Broadcast Interference" and ty=="Memetic":scale*=1.13
	return {"amount":maxi(2,roundi((m.get("power",0)*.72+attack*.2-defense*(.03 if m.get("effect")=="pierce" else .09))*mult*field_effect(field,ty)*scale)),"mult":mult}
func protocol_ready()->bool:
	var b=g.battle
	match data.entities[b.enemy.id].protocol:
		"Synchronization":return b.synced or b.repeat
		"Suppression":return b.suppressed
		"Observation":return b.observed
		"Appeasement":return b.guard
		"Environmental":return b.scanned
		"Recursion":return b.repeat
		"Narrative":return g.evidence.size()>=3
		_:return b.enemy.hp*2<=b.enemy.maxHp
func bind_chance(anchor:String)->float:
	var b=g.battle
	if b==null or b.trainer or not ANCHOR_AFFINITY.has(anchor):return 0.0
	var e=data.entities[b.enemy.id];var ready=protocol_ready()
	if ["Suppression","Narrative"].has(e.protocol) and not ready:return 0.0
	var match_aff=false
	for a in e.affinities:match_aff=match_aff or ANCHOR_AFFINITY[anchor].has(a)
	var ratio=float(b.enemy.hp)/b.enemy.maxHp
	var h=1+.3*ratio if e.protocol=="Appeasement" else 1+1.5*(1-ratio)
	return clampf((.18 if int(e.index)==125 else .26)*h*(1.3 if b.suppressed else 1.0)*(2.0 if ready else 1.25)*(1.5 if match_aff else 1.0)*(1+.1*int(g.research.get(e.id,{}).get("level",0))),0,.98)
# Read-only presentation contracts; action() remains the only turn authority.
func move_details(name:String)->Dictionary:
	if g.battle==null or not data.moves.has(name):return {}
	var b=g.battle;var p=g.party[int(g.active)];var m=data.moves[name]
	var is_utility=name in ["Observe","Reconcile","Scan Field"]
	var pp=int(p.pp.get(name,m.get("pp",99)))
	var allowed=(p.moves.has(name) or name in ["Observe","Reconcile","Scan Field","Guard"]) and (pp>0 or is_utility)
	var hit={"amount":0,"mult":1.0}
	if int(m.get("power",0))>0:hit=damage(p,b.enemy,m,b.field)
	var amount=0
	if int(m.get("power",0))>0:
		amount=maxi(1,roundi(hit.amount*(1.2 if b.last==name and effect(p)=="repeat" else 1.0)*(1.1 if b.marked or m.get("effect","")=="mark" else 1.0)))
	return {"name":name,"type":str(m.get("type","Procedure")),"kind":str(m.get("kind","support")),"power":int(m.get("power",0)),"pp":pp,"max_pp":int(m.get("pp",99)),"utility":is_utility,"allowed":allowed,"effect":str(m.get("effect","")),"damage":amount,"effectiveness":float(hit.mult)}
func bind_details(anchor:String)->Dictionary:
	if g.battle==null or not ANCHOR_AFFINITY.has(anchor):return {}
	var b=g.battle;var e=data.entities[b.enemy.id];var match_aff=false
	for a in e.affinities:match_aff=match_aff or ANCHOR_AFFINITY[anchor].has(a)
	var chance=bind_chance(anchor);var quantity=int(g.anchors.get(anchor,0))
	return {"anchor":anchor,"quantity":quantity,"chance":chance,"can_attempt":not b.trainer and chance>0.0 and quantity>0,"compatible":match_aff,"ready":protocol_ready(),"protocol":e.protocol,"hint":e.hint,"research":int(g.research.get(e.id,{}).get("level",0)),"hard_block":chance<=0.0 and not b.trainer,"trainer":b.trainer}
func forecast()->String:
	if g.battle==null:return ""
	if g.battle.charging:return "CHARGED SURGE · Guard or Disrupt"
	if int(g.battle.turn)%4==2:return "GATHER RESONANCE · opening"
	return "TESTING STRIKE" if int(g.battle.turn)%4==1 else "AFFINITY ATTACK"
func victory(bound=false)->Dictionary:
	var b=g.battle;var p=g.party[int(g.active)]
	p.xp+=5 if bound else 8
	while p.xp>=14 and p.level<20:p.xp-=14;p.level+=1;p.maxHp+=2;p.hp=mini(int(p.maxHp),int(p.hp)+2)
	if ["training","rival","boss"].has(b.kind):g.flags[b.kind]=true
	g.credits+=5 if bound else 10;g.battle=null
	note("Relationship recorded. Containment resolved." if bound else "Encounter resolved. Procedure complete.")
	return {"ok":true,"won":true,"bound":bound}
func enemy_turn(msg:String,interrupted=false)->Dictionary:
	var b=g.battle;var p=g.party[int(g.active)];var enemy=b.enemy;var en=data.entities[enemy.id];var name=data.primary.get(en.affinities[0],"Strike")
	if b.charging and interrupted:b.charging=false;b.turn+=1;note(msg+" · Carrier surge interrupted!");return {"ok":true,"enemy_action":"interrupted"}
	if not b.charging and int(b.turn)%4==2:b.charging=true;b.turn+=1;note(msg+" · "+en.name+" gathers resonance.");return {"ok":true,"enemy_action":"charge"}
	var surge=b.charging;var factor=1.7 if surge else .75 if int(b.turn)%4==1 else 1.0
	if not surge and int(b.turn)%4==1:name="Strike"
	var hit=damage(enemy,p,data.moves[name],b.field)
	var amount=maxi(2,roundi(hit.amount*.62*factor*(.45 if effect(p)=="guard" else .55 if b.guard else 1.0)*(.72 if b.suppressed else 1.0)*(.8 if b.feared else 1.0)*(.8 if effect(p)=="first" and b.turn==0 else 1.0)*(.8 if effect(p)=="resist" and hit.mult>1 else 1.0)*(.85 if surge and data.entities[p.id].spd>=en.spd+3 else 1.0)))
	# Guard ability reduction applies only while guarding.
	if effect(p)=="guard" and not b.guard:amount=maxi(2,roundi(hit.amount*.62*factor*(.72 if b.suppressed else 1.0)*(.8 if b.feared else 1.0)*(.85 if surge and data.entities[p.id].spd>=en.spd+3 else 1.0)))
	var before=int(p.hp);p.hp=maxi(0,before-amount);b.charging=false;b.turn+=1
	if p.hp>0 and effect(p)=="regen":p.hp=mini(int(p.maxHp),int(p.hp)+1)
	note(msg+" · "+en.name+" uses "+name+" for "+str(before-p.hp)+" damage.")
	var present={"ok":true,"enemy_action":"attack","enemy_move":name,"enemy_type":str(data.moves[name].get("type","Neutral")),"enemy_damage":before-int(p.hp)}
	if p.hp==0:
		for i in range(g.party.size()):
			if g.party[i].hp>0:g.active=i;b.guard=false;b.observed=false;return present
		g.battle=null;visit("lab");g.x=5;g.y=8;recover();note("Field recovery: returned to laboratory.");present.lost=true;return present
	return present
func action(kind:String,arg:String="",roll=-1.0)->Dictionary:
	var b=g.battle
	if b==null:return {"ok":false}
	var p=g.party[int(g.active)];var e=data.entities[b.enemy.id]
	if kind=="retreat":
		if b.trainer:return {"ok":false}
		g.battle=null;note("Withdrew safely.");return {"ok":true}
	if kind=="switch":
		var i=int(arg)
		if i<0 or i>=g.party.size() or i==g.active or g.party[i].hp<=0:return {"ok":false}
		g.active=i;b.guard=false;b.observed=false;return enemy_turn("Partner switched")
	if kind=="bind":
		var chance=bind_chance(arg)
		if b.trainer or int(g.anchors.get(arg,0))<=0 or chance<=0:note("Protocol blocked: "+e.hint);return {"ok":false}
		g.anchors[arg]-=1
		if (randf() if roll<0 else roll)<chance:
			var u=unit(e.id,b.enemy.level);u.hp=maxi(1,int(b.enemy.hp))
			if g.party.size()<6:g.party.append(u)
			else:g.reserve.append(u)
			learn(e.id,1,true);return victory(true)
		learn(e.id,1);return enemy_turn("Anchor rejected. Research advanced")
	if kind!="move" or not data.moves.has(arg) or (not p.moves.has(arg) and not ["Observe","Reconcile","Scan Field","Guard"].has(arg)):return {"ok":false}
	var m=data.moves[arg];var utility=["Observe","Reconcile","Scan Field"].has(arg)
	if not utility:
		p.pp[arg]=int(p.pp.get(arg,m.pp))
		if p.pp[arg]<=0:note("Technique exhausted.");return {"ok":false}
		p.pp[arg]-=1
	var repeated=b.last==arg;var ef=m.get("effect","")
	var amount=int(move_details(arg).damage)
	if repeated:b.repeat=true;learn(e.id);g.research[e.id].proof.repeat=true
	b.last=arg
	match ef:
		"observe":b.observed=true;learn(e.id,1)
		"sync":b.synced=true
		"suppress":b.suppressed=true
		"guard":b.guard=true
		"field":b.scanned=true;learn(e.id,1)
		"mark":b.marked=true
		"fear":b.feared=true
		"repeat":b.repeat=true
	if ef in ["observe","sync","suppress","guard","field","repeat","mark","fear"]:learn(e.id);g.research[e.id].proof[ef]=true
	var before=int(b.enemy.hp);b.enemy.hp=maxi(0,before-amount)
	if b.enemy.hp==0:learn(e.id,1);return victory(false)
	return enemy_turn(arg+(" · "+str(before-b.enemy.hp)+" damage" if amount>0 else ""),ef=="suppress")
func save_case(path=SAVE_PATH)->bool:
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if f==null:return false
	f.store_string(JSON.stringify({"native_version":1,"case":g}));f.close()
	var from=ProjectSettings.globalize_path(path+".tmp");var to=ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		# New guest-room IDs are additive but old runtimes do not know them.
		# Keep the pre-expansion save byte-for-byte before its first upgrade.
		var existing=JSON.parse_string(FileAccess.get_file_as_string(path))
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("witnessCase") and not FileAccess.file_exists(path+".pre-guest-rooms"):
			if DirAccess.copy_absolute(to,to+".pre-guest-rooms")!=OK:return false
		DirAccess.copy_absolute(to,to+".previous")
	return DirAccess.rename_absolute(from,to)==OK
func load_case(path=SAVE_PATH)->bool:
	if not FileAccess.file_exists(path):return false
	var v=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not v is Dictionary or v.get("native_version")!=1 or not v.get("case") is Dictionary:return false
	var c=v.case
	if not c.has("annexProgress"):c.annexProgress=0
	if not c.has("annexChoice"):c.annexChoice=null
	if not c.has("relayArray"):c.relayArray=null
	if not c.has("fieldCorrelation"):c.fieldCorrelation={"links":{},"filed":false}
	if not c.has("witnessCase"):c.witnessCase={"offered":false,"choice":null,"reported":false}
	if not data.maps.has(c.get("map")) or not c.get("party") is Array or not c.get("flags") is Dictionary:return false
	var m=data.maps[c.map];var pos=Vector2i(int(c.get("x",-1)),int(c.get("y",-1)))
	if pos.x<0 or pos.y<0 or pos.x>=m.width or pos.y>=m.height or not m.walk[pos.y*int(m.width)+pos.x]:return false
	if not c.get("observations") is Array or not c.get("evidence") is Array:return false
	for id in c.observations:
		if not data.environmentStories.has(id):return false
	if not valid_correlation(c) or not valid_witness(c):return false
	var flags=c.flags;var progress=int(c.annexProgress)
	if progress<0 or progress>3 or bool(flags.get("annexSolved",false))!=(progress==3) or (progress>0 and not flags.get("annexInscription",false)) or (flags.get("annexInscription",false) and not flags.get("annexAccess",false)) or (flags.get("annexWitness",false) and not flags.get("annexSolved",false)) or (flags.get("annexRecorded",false) and not ["file","protect"].has(c.annexChoice)):return false
	if c.relayArray!=null:
		var a=c.relayArray
		if not a is Dictionary or not a.get("phases") is Array or a.phases.size()!=3 or not a.get("solved") is bool or not a.get("claimed") is bool:return false
		var match_count=0
		for i in range(3):
			if float(a.phases[i])!=int(a.phases[i]) or int(a.phases[i])<0 or int(a.phases[i])>2:return false
			if int(a.phases[i])==int(data.relayTarget[i]):match_count+=1
		if a.solved!=(match_count==3) or (a.claimed and not a.solved):return false
	g=c;last_message="Case restored.";return true
