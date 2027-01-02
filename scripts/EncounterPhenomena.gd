extends RefCounted
# Authored field encounters. This module only describes the consequence of
# canonical, already committed observations and battle state. State owns writes.
const SITES={
 "clearing:habitat-AWE-034":"AWE-034",
 "dark_street:habitat-AWE-034":"AWE-034",
 "service:habitat-AWE-019":"AWE-019",
 "listening_gorge:habitat-AWE-019":"AWE-019",
 "reservoir:habitat-AWE-031":"AWE-031",
 "listening_gorge:habitat-AWE-043":"AWE-043",
 "astral_archive:habitat-AWE-049":"AWE-049",
 "dark_signal_house:habitat-AWE-055":"AWE-055",
 "road:wild10":"AWE-010",
 "road:habitat-AWE-010":"AWE-010",
 "road:habitat-AWE-013":"AWE-013",
 "road:habitat-AWE-028":"AWE-028",
 "clearing:habitat-AWE-013":"AWE-013",
 "clearing:habitat-AWE-037":"AWE-037",
 "dark_street:habitat-AWE-028":"AWE-028",
 "clearing:habitat-AWE-014":"AWE-014",
 "astral:habitat-AWE-109":"AWE-109",
 "astral:habitat-AWE-016":"AWE-016",
 "dark_street:habitat-AWE-085":"AWE-085",
 "dark_street:habitat-AWE-093":"AWE-093",
 "dark_street:habitat-AWE-083":"AWE-083",
 "dark_underpass:habitat-AWE-083":"AWE-083",
 "dark_underpass:habitat-AWE-084":"AWE-084",
 "dark_underpass:habitat-AWE-085":"AWE-085",
 "dark_underpass:habitat-AWE-093":"AWE-093",
 "road:wild13":"AWE-013",
 "road:wild37":"AWE-037",
 "road:wild28":"AWE-028",
 "motel:wild61":"AWE-061",
 "hall:wild22":"AWE-022",
 "thirteen:wild125":"AWE-125",
 "office:habitat-AWE-125":"AWE-125",
 "service:habitat-AWE-022":"AWE-022"
}
static func revised(b:Dictionary)->bool:
 return int(b.get("field_rules",1))==2 and b.has("field_site")
static func id(b:Dictionary)->String:
 var site=str(b.get("field_site",""))
 if site not in ["road:wild10","road:wild13","road:wild37","road:wild28"] and not revised(b):return ""
 return str(SITES.get(site,"")) if b.get("kind","")=="wild" and not b.get("trainer",false) and SITES.get(site,"") == b.enemy.id else ""
static func valid(b:Dictionary,map_id:String)->bool:
 if not b.has("field_site"):return not b.has("field_rules") # legacy encounter
 if b.has("field_rules") and (not (b.field_rules is int or b.field_rules is float) or b.field_rules!=2):return false
 return b.field_site is String and not id(b).is_empty() and b.field_site.begins_with(map_id+":")
# All containment presentation and actual readiness share these same conditions.
# A suggestion is not a forced sequence; players can establish facts in any legal order.
const REQUIREMENTS={
 "AWE-019":[["scan","Scan Field to trace the quiet boundary."],["suppress","Disrupt the carrier."]],
 "AWE-034":[["observe","Observe the dream rhythm."],["sync","Reconcile with its rhythm."],["guard","Guard without attacking."]],
 "AWE-031":[["scan","Scan Field to measure the gravity shift."],["guard","Guard against the gravity shift."]],
 "AWE-043":[["observe","Observe the advance footprints."],["guard","Guard through the predicted approach."]],
 "AWE-049":[["observe","Observe the echo."],["repeat","Reconcile twice to repeat the instant."]],
 "AWE-055":[["scan","Scan Field to establish its properties."],["sync","Reconcile the changing plates."],["suppress","Disrupt the changing plates."]],
 "AWE-083":[["scan","Scan Field to map the inverse flame."],["sync","Reconcile the inverse flame."],["suppress","Disrupt the inverse flame."]],
 "AWE-084":[["scan","Scan Field to map its mantle."],["guard","Guard through the hollow flame."],["sync","Reconcile its mantle."],["suppress","Disrupt its mantle."]],
 "AWE-016":[["scan","Scan Field to trace the advance image."],["sync","Reconcile the future signal."]],
 "AWE-085":[["observe","Observe the tail aperture."],["guard","Guard without forcing a passage."]],
 "AWE-093":[["scan","Scan Field to trace the bitten shadow."],["guard","Guard without attacking."]],
 "AWE-109":[["observe","Observe the displaced image."],["scan","Scan Field to compare both positions."]],
 "AWE-014":[["scan","Scan Field to map the colony."],["suppress","Disrupt the network before it regrows."]],
 "AWE-010":[["observe","Observe its outline."],["outline","Reconcile or reduce its HP to half."]],
 "AWE-013":[["scan","Scan Field to map the roots."]],
 "AWE-037":[["observe","Observe the carrier."],["suppress","Disrupt the carrier before binding."]],
 "AWE-028":[["guard","Guard and leave space; attacking breaks trust."]],
 "AWE-061":[["observe","Observe the call."],["repeat","Repeat a procedure to answer its cadence."]],
 "AWE-022":[["observe","Observe the doorway."]],
 "AWE-125":[["guard","Guard without attacking."],["sync","Reconcile without forcing contact."]],
}
const READY_GUIDANCE={
 "AWE-019":"Quiet boundary established. Standard anchor.",
 "AWE-034":"Dream rhythm settled. Standard anchor.",
 "AWE-031":"Gravity stable. Standard anchor.",
 "AWE-043":"Predicted approach accepted. Standard anchor.",
 "AWE-049":"Repeated instant aligned. Standard anchor.",
 "AWE-055":"Properties stabilized. Standard anchor.",
 "AWE-083":"Inverse flame isolated. Isolation anchor.",
 "AWE-084":"Hollow flame stable. Isolation anchor.",
 "AWE-016":"Future trace aligned. Standard anchor.",
 "AWE-085":"Safe opening. Standard anchor.",
 "AWE-093":"Stable shadow edge. Standard anchor.",
 "AWE-109":"Positions reconciled. Dimensional anchor.",
 "AWE-014":"Network isolated. Material anchor.",
 "AWE-010":"Outline stable. Material anchor can bind safely.",
 "AWE-013":"Roots mapped. Material anchor can bind safely.",
 "AWE-037":"Carrier damped NOW. Use an Isolation anchor.",
 "AWE-028":"It trusts your stillness. Standard anchor can bind safely.",
 "AWE-061":"Call answered. Material anchor can bind safely.",
 "AWE-022":"Boundary confirmed. Dimensional anchor can bind safely.",
 "AWE-125":"It accepts your presence. Dimensional anchor can bind safely.",
}
static func requirements(b:Dictionary)->Array:
 var rules=REQUIREMENTS.get(id(b),[])
 if rules.is_empty():return []
 var facts={"scan":b.scanned,"observe":b.observed,"sync":b.synced,"guard":b.guard,"repeat":b.repeat,"suppress":int(b.status.suppression)>0,"outline":b.synced or b.enemy.hp*2<=b.enemy.maxHp}
 var result=[]
 for rule in rules:result.append({"id":rule[0],"complete":bool(facts[rule[0]]),"instruction":rule[1]})
 return result
static func progress(b:Dictionary)->Dictionary:
 var steps=requirements(b)
 var count=0;var next=""
 for step in steps:
  if step.complete:count+=1
  elif next.is_empty():next=step.instruction
 return {"complete":count,"total":steps.size(),"next":next}
static func ready(b:Dictionary)->bool:
 var p=progress(b)
 return p.total>0 and p.complete==p.total
static func hint(b:Dictionary)->String:
 var p=progress(b)
 if p.total==0:return ""
 if p.complete==p.total:return str(READY_GUIDANCE[id(b)])
 return "%d/%d prepared · %s"%[p.complete,p.total,p.next]
static func protocol_label(b:Dictionary,fallback:String)->String:
 return {"AWE-019":"Acoustic Boundary","AWE-034":"Voluntary Reverie","AWE-031":"Gravitational Field","AWE-043":"Advance Trace","AWE-049":"Recursion","AWE-055":"Property Revision","AWE-083":"Inverse Flame","AWE-084":"Hollow Mantle","AWE-016":"Future Trace","AWE-085":"Passage","AWE-093":"Shadow Boundary","AWE-109":"Indirect Observation","AWE-014":"Isolation","AWE-010":"Outline","AWE-013":"Network","AWE-037":"Suppression","AWE-028":"Appeasement","AWE-061":"Recursion","AWE-022":"Boundary","AWE-125":"Trust"}.get(id(b),fallback)
static func guaranteed_anchor(b:Dictionary)->String:
 if not ready(b):return ""
 return {"AWE-019":"Standard","AWE-034":"Standard","AWE-031":"Standard","AWE-043":"Standard","AWE-049":"Standard","AWE-055":"Standard","AWE-083":"Isolation","AWE-084":"Isolation","AWE-016":"Standard","AWE-085":"Standard","AWE-093":"Standard","AWE-109":"Dimensional","AWE-014":"Material","AWE-010":"Material","AWE-013":"Material","AWE-037":"Isolation","AWE-028":"Standard","AWE-061":"Material","AWE-022":"Dimensional","AWE-125":"Dimensional"}.get(id(b),"")
static func damage_scale(b:Dictionary,name:String,m:Dictionary)->float:
 match id(b):
  "AWE-019":
   if not b.scanned:return .57
   if b.last==name and int(b.status.suppression)==0:return .72
  "AWE-034":
   if not b.observed:return .55
   if not b.synced:return .78
  "AWE-031":
   if not b.scanned:return .55
  "AWE-043":
   if not b.observed:return .65
  "AWE-049":
   if not b.repeat:return .52
  "AWE-055":
   if b.last==name and int(b.status.suppression)==0:return .48
   if not b.scanned:return .68
  "AWE-083","AWE-084":
   if not b.scanned:return .60
   if not b.synced and m.get("effect","")!="suppress":return .84
  "AWE-016":
   if not b.scanned:return .48
  "AWE-085":
   if not b.observed:return .6
  "AWE-093":
   if not b.scanned:return .55
  "AWE-109":
   if not b.observed or not b.scanned:return .55
  "AWE-014":
   if not b.scanned:return .5
  "AWE-010":
   if not b.observed:return .35 if b.difficulty!="Narrative" else .6
  "AWE-013":
   if not b.scanned:return .5 if b.difficulty!="Narrative" else .75
  "AWE-037":
   if b.last==name and int(b.status.suppression)==0 and m.get("effect")!="suppress":return .35 if b.difficulty!="Narrative" else .6
  "AWE-061":
   if not b.repeat:return .48 if b.difficulty!="Narrative" else .75
  "AWE-022":
   if not b.observed:return .42 if b.difficulty!="Narrative" else .65
  "AWE-125":
   if not b.guard:return .72 if b.difficulty!="Narrative" else .9
 return 1.0
# Forecast from the previous committed action, never from the current command.
static func aggressive(b:Dictionary)->bool:
 return not str(b.last) in ["","Observe","Reconcile","Scan Field","Guard","Soothe"]
static func plan(b:Dictionary)->Dictionary:
 if not revised(b):return legacy_plan(b)
 var phenotype=id(b);var turn=int(b.turn)
 if phenotype.is_empty():return {}
 var advanced=b.difficulty in ["Operational","Critical"]
 var critical=b.difficulty=="Critical"
 var suppressed=int(b.status.suppression)>0
 var repeated=critical and b.recent_repeat and aggressive(b) and not suppressed
 if b.charging:
  return {"kind":"surge","move":"Dead Air","caption":"CARRIER SURGE / Disrupt"} if phenotype=="AWE-037" else {}
 match phenotype:
  "AWE-019":
   if ready(b):return {"kind":"settle","move":"","caption":"QUIET PERIMETER / Standard anchor"}
   if not b.scanned:return {"kind":"ward","move":"","caption":"SOUND VANISHES / Scan Field","counter":"Scan Field"}
   return {"kind":"attack","move":"Hush Field","caption":"CARRIER DRAWS IN / Disrupt"}
  "AWE-034":
   if ready(b) and not aggressive(b):return {"kind":"settle","move":"","caption":"VOLUNTARY REVERIE / Standard anchor"}
   if not b.observed:return {"kind":"ward","move":"","caption":"CLOSED BUD / Observe","counter":"Observe"}
   if not b.synced:return {"kind":"test","move":"Drowsing Pollen","caption":"POLLEN DREAM / Reconcile"}
   return {"kind":"test","move":"Strike","caption":"PETAL WITHDRAWS / Guard"}
  "AWE-031":
   if ready(b):return {"kind":"settle","move":"","caption":"GRAVITY STABLE / Standard anchor"}
   if not b.scanned:return {"kind":"ward","move":"","caption":"REVERSED GRAVITY / Scan Field","counter":"Scan Field"}
   return {"kind":"test","move":"Mass Shift","caption":"FALLING STONES / Guard"}
  "AWE-043":
   if ready(b):return {"kind":"settle","move":"","caption":"SAFE APPROACH / Standard anchor"}
   if not b.observed:return {"kind":"ward","move":"","caption":"ADVANCE FOOTPRINTS / Observe","counter":"Observe"}
   return {"kind":"pounce","move":"Cryptid Rush","caption":"PREMONITORY CHARGE / Guard"}
  "AWE-049":
   if ready(b):return {"kind":"settle","move":"","caption":"REPEATED INSTANT ALIGNED / Standard anchor"}
   if b.enemy.hp<b.enemy.maxHp and not b.repeat:return {"kind":"recover","move":"","caption":"PRIOR INSTANT RESTORES / repeat a technique"}
   if not b.observed:return {"kind":"ward","move":"","caption":"DISPLACED ECHO / Observe","counter":"Observe"}
   return {"kind":"test","move":"Late Arrival","caption":"SAME INSTANT / repeat Reconcile"}
  "AWE-055":
   if ready(b):return {"kind":"settle","move":"","caption":"CONTRADICTION STABLE / Standard anchor"}
   if not b.scanned:return {"kind":"ward","move":"","caption":"PROPERTY REVISION / Scan Field","counter":"Scan Field"}
   if not b.synced:return {"kind":"test","move":"Strike","caption":"CONFLICTING STRUCTURE / Reconcile"}
   return {"kind":"attack","move":"Contradict","caption":"REVISES ITS SURFACE / Disrupt"}
  "AWE-083":
   if ready(b):return {"kind":"settle","move":"","caption":"INVERSE FLAME ISOLATED / Isolation anchor"}
   if not b.scanned and turn%2==0:return {"kind":"ward","move":"","caption":"LIGHT DRAW / Scan Field","counter":"Scan Field"}
   if b.scanned and not b.synced:return {"kind":"test","move":"Night Run","caption":"MAPPED FLAME / Reconcile"}
   if turn%3==0:return {"kind":"ward","move":"","caption":"DRAW RENEWS / Disrupt","counter":"Disrupt"}
   return {"kind":"attack","move":"Inverse Flame","caption":"DRAWING REFLECTIONS / Disrupt"}
  "AWE-084":
   if ready(b):return {"kind":"settle","move":"","caption":"HOLLOW FLAME STABLE / Isolation anchor"}
   if not b.scanned:return {"kind":"ward","move":"","caption":"HOLLOW BOUNDARY / Scan Field","counter":"Scan Field"} if turn%2==0 else {"kind":"attack","move":"Inverse Flame","caption":"HOLLOW BOUNDARY / Scan Field"}
   if not b.guard:return {"kind":"test","move":"Night Run","caption":"WITHDRAW LIGHT / Guard"}
   if not b.synced:return {"kind":"ward","move":"","caption":"REFLECTED PULSE / Reconcile","counter":"Reconcile"}
   return {"kind":"attack","move":"Hollow Mantle" if turn%2==0 else "Inverse Flame","caption":"HOLLOW DRAW / Disrupt"}
  "AWE-016":
   if ready(b) and not aggressive(b):return {"kind":"settle","move":"","caption":"FUTURE TRACE ALIGNED / Standard anchor"}
   if b.scanned and not b.synced:return {"kind":"test","move":"Strike","caption":"ADVANCE TRACE / Reconcile"}
   if turn%3==0:return {"kind":"ward","move":"","caption":"FUTURE IMAGE / Scan Field","counter":"Scan Field"}
   return {"kind":"attack","move":"Prism Ray","caption":"FUTURE IMAGE / Scan Field"}
  "AWE-085":
   if ready(b) and not aggressive(b):return {"kind":"settle","move":"","caption":"SAFE OPENING / Standard anchor"}
   if b.observed:return {"kind":"test","move":"Strike","caption":"PASSAGE OPENING / Guard"}
   return {"kind":"ward","move":"","caption":"VEILED APERTURE / Observe","counter":"Observe"} if turn%2==0 else {"kind":"attack","move":"Prism Ray","caption":"VEILED APERTURE / Observe"}
  "AWE-093":
   if ready(b) and not aggressive(b):return {"kind":"settle","move":"","caption":"SHADOW BOUNDARY STABLE / Standard anchor"}
   if b.scanned:return {"kind":"pounce","move":"Night Run","caption":"SHADOW FEEDING / Guard"}
   if b.enemy.hp<b.enemy.maxHp and turn%2==0:return {"kind":"recover","move":"","caption":"SHADOW RECONSTRUCTS / Scan Field"}
   return {"kind":"attack","move":"Night Run","caption":"LOST SHADOW / Scan Field"}
  "AWE-109":
   if ready(b) and not aggressive(b):return {"kind":"settle","move":"","caption":"POSITIONS RECONCILED / Dimensional anchor"}
   if not b.observed:return {"kind":"ward","move":"","caption":"DISPLACED IMAGE / Observe","counter":"Observe"}
   return {"kind":"test","move":"Fold","caption":"COMPARE THE TWO POSITIONS / Scan Field"}
  "AWE-014":
   if int(b.status.suppression)>0 and b.scanned:return {"kind":"settle","move":"","caption":"NETWORK ISOLATED / Material anchor"}
   if not b.scanned and b.enemy.hp<b.enemy.maxHp:return {"kind":"recover","move":"","caption":"NETWORK REGENERATES / Scan Field"}
   return {"kind":"attack","move":"Spore Veil","caption":"NETWORK MAPPED / Disrupt" if b.scanned else "CONNECTED NETWORK / Scan Field"}
  "AWE-010":
   if repeated and b.observed:return {"kind":"reframe","move":"","caption":"OUTLINE SHIFTS / Observe"}
   if advanced and not b.observed and turn%3==0:return {"kind":"ward","move":"","caption":"INK WARD / Observe","counter":"Observe"}
   if ready(b) and not aggressive(b):return {"kind":"settle","move":"","caption":"OUTLINE STABLE / Material anchor"}
   return {"kind":"attack","move":"Chromatic Sweep" if not b.observed else "Strike","caption":"SHIFTING OUTLINE / Observe" if not b.observed else "OUTLINE EXPOSED / Reconcile"}
  "AWE-013":
   if repeated and b.scanned:return {"kind":"reconnect","move":"","caption":"ROOTS RECONNECT / Scan Field"}
   if b.scanned and not aggressive(b):return {"kind":"settle","move":"","caption":"ROOTS MAPPED / Material anchor"}
   if not b.scanned and b.enemy.hp<b.enemy.maxHp:return {"kind":"recover","move":"","caption":"ROOTS REGENERATE / Scan Field"}
   return {"kind":"attack","move":"Hyphal Touch","caption":"ROOTS DEFEND / Scan Field" if b.scanned else "CONNECTED ROOTS / Scan Field"}
  "AWE-037":
   if suppressed:return {"kind":"settle","move":"","caption":"CARRIER DAMPED / Isolation anchor"}
   if turn%(2 if advanced else 3)==0 or repeated:return {"kind":"charge","move":"","caption":"TUNING CARRIER / Disrupt"}
   return {"kind":"attack","move":"Dead Air","caption":"ECHO INTERFERENCE / Vary or Disrupt"}
  "AWE-028":
   if b.guard:return {"kind":"settle","move":"","caption":"WISPUP CALMS / Standard anchor"}
   if repeated:return {"kind":"surge","move":"Umbra Bite","caption":"PANIC SURGE / Guard"}
   return {"kind":"pounce","move":"Umbra Bite","caption":"FEAR RESPONSE / Guard"}
  "AWE-061":
   if ready(b) and not aggressive(b):return {"kind":"settle","move":"","caption":"CALL ANSWERED / Material anchor"}
   if not b.observed or turn%2==0:return {"kind":"attack","move":"Ring Back","caption":"CALL REPEATS / Observe twice"}
   return {"kind":"test","move":"Strike","caption":"AWAITING ECHO / Repeat procedure"}
  "AWE-022":
   if repeated and b.observed:return {"kind":"reframe","move":"","caption":"APERTURE SHIFTS / Observe"}
   if not b.observed and (advanced or turn%2==0):return {"kind":"ward","move":"","caption":"BOUNDARY WARD / Observe","counter":"Observe"}
   if b.observed and not aggressive(b):return {"kind":"settle","move":"","caption":"BOUNDARY HELD / Dimensional anchor"}
   return {"kind":"attack","move":"Hinge Snap","caption":"FRAME STRIKE / Re-observe"}
  "AWE-125":
   if b.guard:return {"kind":"settle","move":"","caption":"PRESENCE ACCEPTED / Reconcile" if not b.synced else "QUIET OPENING / Dimensional anchor"}
   if repeated:return {"kind":"surge","move":"Void Touch","caption":"ABSENCE SURGES / Guard"}
   return {"kind":"attack","move":"Void Touch","caption":"GRASPING ABSENCE / Guard"}
 return {}
static func legacy_plan(b:Dictionary)->Dictionary:
 var phenotype=id(b);var turn=int(b.turn)
 if phenotype.is_empty():return {}
 if b.charging:return {"kind":"surge","move":"Dead Air","caption":"CARRIER SURGE / Disrupt"} if phenotype=="AWE-037" else {}
 match phenotype:
  "AWE-010":
   if ready(b):return {"kind":"settle","move":"","caption":"OUTLINE STABLE / Material anchor"}
   if not b.observed:return {"kind":"attack","move":"Chromatic Sweep","caption":"SHIFTING OUTLINE / Observe"}
   return {"kind":"attack","move":"Strike","caption":"OUTLINE EXPOSED / Reconcile or weaken"}
  "AWE-013":
   if b.scanned:return {"kind":"settle","move":"","caption":"ROOTS MAPPED / Material anchor"}
   if b.enemy.hp<b.enemy.maxHp:return {"kind":"recover","move":"","caption":"ROOTS REGENERATE / Scan Field"}
   return {"kind":"attack","move":"Hyphal Touch","caption":"CONNECTED ROOTS / Scan Field"}
  "AWE-037":
   if int(b.status.suppression)>0:return {"kind":"settle","move":"","caption":"CARRIER DAMPED / Isolation anchor"}
   if turn%3==0:return {"kind":"charge","move":"","caption":"TUNING CARRIER / Observe, then Disrupt"}
   return {"kind":"attack","move":"Dead Air","caption":"ECHO INTERFERENCE / Vary or Disrupt"}
  "AWE-028":
   if b.guard:return {"kind":"settle","move":"","caption":"WISPUP CALMS / Standard anchor"}
   return {"kind":"pounce","move":"Umbra Bite","caption":"FEAR RESPONSE / Guard"}
 return {}

# Region-specific tactical plans for the realized Alder / Memetic ecology.
# Ordinary containment and field research REMAIN INDEPENDENT. These are not
# evidence-gated authored field_site procedures and never mutate a battle.
const REGIONAL_SITES={
 "alder_trail":["AWE-067","AWE-068","AWE-069","AWE-070","AWE-091"],
 "alder_habitat":["AWE-067","AWE-068","AWE-069","AWE-070","AWE-091","AWE-092"],
 "broadcast_ridge":["AWE-081","AWE-089","AWE-099","AWE-100"],
 "relay_approach":["AWE-081","AWE-089"],
 "relay_woods":["AWE-081","AWE-089","AWE-090"],
 "relay_archive":["AWE-081","AWE-089","AWE-090","AWE-099"],
 "relay_assembly":["AWE-081","AWE-090","AWE-100","AWE-130"]
}
static func regional_species(map_id:String,id:String)->bool:
 return id in REGIONAL_SITES.get(map_id,[])
static func regional_valid(b:Dictionary,map_id:String)->bool:
 if not b.has("regional_tactics_revision"):return true
 var revision=b.regional_tactics_revision
 return (revision is int or revision is float) and revision==1 and b.get("kind","")=="wild" and not b.get("trainer",false) and not b.has("field_site") and b.get("adversary",false) and b.has("conditions") and regional_species(map_id,str(b.enemy.id))
static func regional_move_legal(data:Dictionary,b:Dictionary,name:String)->bool:
 return b.enemy.moves.has(name) and data.moves.has(name) and int(b.enemy.pp.get(name,data.moves[name].get("pp",0)))>0
static func regional_action(data:Dictionary,b:Dictionary,name:String,caption:String)->Dictionary:
 if not regional_move_legal(data,b,name):return {}
 return {"kind":"support" if int(data.moves[name].get("power",0))==0 else "attack","move":name,"caption":caption}
static func regional_choices(data:Dictionary,b:Dictionary,choices:Array)->Dictionary:
 for c in choices:
  var result=regional_action(data,b,str(c[0]),str(c[1]))
  if not result.is_empty():return result
 return {}
static func regional_plan(data:Dictionary,b:Dictionary,target:Dictionary,healthy:int)->Dictionary:
 if int(b.get("regional_tactics_revision",0))!=1 or not b.get("adversary",false) or b.get("trainer",false):return {}
 # Do not let an opponent choose an endless support loop after exhausting
 # its damaging techniques. The established adversary engine handles Strain.
 if not b.enemy.moves.any(func(n):return regional_move_legal(data,b,n) and int(data.moves[n].get("power",0))>0):return {}
 var turn=int(b.turn);var status=b.status
 if turn==0 and b.observed:return {"kind":"settle","move":"","caption":"FIELD WITNESS / one safe opening","regional_observed":true}
 var major=b.get("conditions",{}).get("major",{})
 var own_key="enemy:"+str(b.enemy.get("combat_id",""))
 var target_key="player:"+str(target.get("specimen_id",""))
 var own_condition=major.get(own_key,{})
 var target_condition=major.get(target_key,{})
 var own_stages=b.get("stages",{}).get(own_key,{})
 var target_stages=b.get("stages",{}).get(target_key,{})
 var negative=own_stages.values().any(func(v):return int(v)<0)
 var boosted=target_stages.values().any(func(v):return int(v)>0)
 var marked=int(status.get("player_mark",0))>0
 var guarded=int(status.get("guard",0))>0 or str(b.last)=="Guard"
 var suppressed=int(status.get("suppression",0))>0
 var shelter=int(status.get("enemy_guard",0))==0 and not suppressed
 var hp=float(b.enemy.hp)/maxf(1.0,float(b.enemy.maxHp))
 var choices=[]
 match str(b.enemy.id):
  "AWE-067":
   if shelter and turn%4==0 and hp>.30:choices.append(["Rain Pocket","RAIN POCKET / Shelter · break or suppress ward"])
   if target_condition.is_empty() and turn%3==1:choices.append(["Fracture Seal","WATER PRESSURE / Fracture Seal"])
   choices.append(["Ring Back","RAIN BENEATH THE CANOPY / Ring Back"])
  "AWE-068":
   if shelter and turn%4==0 and hp>.25:choices.append(["Rain Pocket","CANOPY CLOSES / Rain Pocket"])
   if target_condition.is_empty() and healthy>1:choices.append(["Rain Boundary","RAIN AT THE THRESHOLD / Anchor · switching at risk"])
   choices.append(["Rain Boundary","RAIN BOUNDARY / Threshold attack"] if turn%2==1 else ["Property Discharge","CANOPY PRESSURE / Property Discharge"])
   choices.append(["Ring Back","RETAINED WEATHER / Ring Back"])
  "AWE-069":
   if guarded:choices.append(["Permission Cut","LATCH TURNS / Permission Cut · pierces Guard"])
   if healthy>1 and target_condition.is_empty() and turn%3==1 and not suppressed:choices.append(["Anchoring Field","LATCH CLOSES / Anchoring Field · switching at risk"])
   choices.append(["Hinge Snap","LATCH RECOILS / Hinge Snap"] if turn%2==0 else ["Permission Cut","PERMISSION CUT / guard-breaking strike"])
  "AWE-070":
   if guarded:choices.append(["Permission Cut","LOCK PICKS YOUR GUARD / Permission Cut"])
   if target_condition.is_empty() and healthy>1:choices.append(["Lock the Relation","THE LOCK CLOSES / Anchor · switching at risk"])
   choices.append(["Permission Cut","PERMISSION CUT / guard-breaking strike"] if turn%2==0 else ["Lock the Relation","PROPERTY LINE / Lock the Relation"])
   choices.append(["Hinge Snap","RELEASING THE LATCH / Hinge Snap"])
  "AWE-091","AWE-092":
   if (negative or not own_condition.is_empty()) and not suppressed:choices.append(["Inside Out","INSIDE OUT / Clears condition; reverses negative stages"])
   if b.enemy.id=="AWE-092" and boosted:choices.append(["No Outside","NO OUTSIDE / Reverses boosted stat stages"])
   if guarded:choices.append(["Fault in Logic","BROKEN SEAM / Fault in Logic · guard-break"])
   choices.append(["Contradict","TURNING GRAIN / Contradict"])
   if b.enemy.id=="AWE-092":choices.append(["No Outside","CONTINUOUS SURFACE / No Outside"])
  "AWE-081":
   # The player can vary the technique; forecast names an already committed
   # phrase, never the player's hidden current input.
   if turn%3==1 and not suppressed and int(status.get("player_suppression",0))==0 and int(data.moves.get(str(b.last),{}).get("power",0))>0:
    var echo=regional_action(data,b,"False Signal","FALSE SIGNAL / Vary your last technique")
    if not echo.is_empty():echo.echo_word=str(b.last);return echo
   choices.append(["Pulse","CALL AND RESPONSE / Pulse"] if turn%2==0 else ["Strike","BROKEN PHRASE / Strike"])
  "AWE-089":
   if not marked:choices.append(["Caption Trace","WRITING A CAPTION / Mark"])
   if marked:choices.append(["Living Stroke","THE FIGURE REAPPEARS / Living Stroke"])
   choices.append(["Ink Lash","PAGE UNFOLDS / Ink Lash"])
  "AWE-090":
   if marked:choices.append(["Delete the Caption","DELETE THE CAPTION / Marked target amplified"])
   if not own_condition.is_empty() and not suppressed and turn%2==0:choices.append(["Recomposition","RECOMPOSES / Clears its condition"])
   if not marked:choices.append(["Caption Trace","EDITS THE ORIGINAL / Caption Trace · mark"])
   choices.append(["Ink Lash","EDITING THE FRAME / Ink Lash"])
  "AWE-099","AWE-100":
   if b.enemy.id=="AWE-100" and boosted:choices.append(["Dissonant Resolution","DISSONANT RESOLUTION / Clears positive stat stages"])
   if b.enemy.id=="AWE-100" and shelter and hp<.65 and turn%4==0:choices.append(["Harmonic Shelter","HARMONIC SHELTER / Ward"])
   if marked:choices.append(["Borrowed Syllable","BORROWED SYLLABLE / Amplified against mark"])
   if not marked:choices.append(["Mimetic Pulse","FILTERING A VOICE / Mimetic Pulse · mark"])
   choices.append(["Pulse","SIGNAL PASSES / Pulse"])
  "AWE-130":
   var pending=b.get("deferred",{}).has(target_key)
   if not pending and turn%3==0:choices.append(["Standing Ovation","STANDING OVATION / Delayed impact · brace"])
   if marked:choices.append(["Living Stroke","AUDIENCE REPEATS / Living Stroke"])
   choices.append(["Pulse","THE AUDIENCE ANSWERS / Pulse"] if turn%2==0 else ["Disrupt","AUDIENCE DISSENTS / Disrupt"])
 return regional_choices(data,b,choices)
