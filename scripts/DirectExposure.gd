extends RefCounted
const Population=preload("res://scripts/FieldPopulation.gd")
# Pure encounter calculation. State.gd alone owns admission, rewards and recovery.
const SITES={"motel:wild61":{
 "species":"AWE-061","name":"RINGRING / UNREALIZED CALL",
 "sequence":["ground","attune","anchor","seal"],
 "hazards":[["psychic",20],["psychic",16],["physical",12]],
 "clues":["The receiver rings without a caller. Ground yourself before answering.","The second ring repeats the first exactly. Attune to its return tone.","The caller cannot leave the loop. Anchor the receiver to this room.","The final ring resolves. Seal the return relation, not the voice."],
 "safe":[7,4],"intro":"The payphone rings twice, then repeats. No call can reach this line. Step into its resonance field yourself."
},"astral_archive:wild101":{
 "species":"AWE-101","name":"HINGELET / THE INTENDED DOOR","level":9,"visual":"threshold",
 "sequence":["inscribe","ground","attune","anchor","seal"],
 "hazards":[["psychic",17],["psychic",21],["physical",12],["psychic",16],["physical",15]],
 "clues":["Write the intended destination: the Archive. Do not follow the image.","The frame tries to pull you into a remembered doorway. Ground yourself.","The view changes when your intention changes. Attune to the fixed address.","Anchor its point of departure. The Archive remains beneath your feet.","The door shows the same destination twice. Seal the relation, not the room."],
 "safe":[17,21],"intro":"The little door turns toward your thoughts. You see the Directorate for a moment, then a platform that should not be here. Stay on the Archive terrace; give it a definite address.",
 "success":"Hingelet folds its miniature door shut, then opens it toward you. It has chosen to remain beside you.",
 "blackout":"You find yourself at the Archive's entrance. Your partner is unharmed; Hingelet is still waiting at the original frame.",
 "withdraw":"You step away from the frame. The view vanishes, but Hingelet remains.",
 "resolved":"The frame is empty. Hingelet's own return relation is now recorded.",
 "hint":"Inscribe the intended location, ground yourself, attune to the address, anchor its origin, then seal. Only the recruit enters the field."
},"office:wild62":{
 "species":"AWE-062","name":"DIALGEIST / UNFINISHED CALL","level":6,"visual":"telephone",
 "sequence":["inscribe","ground","anchor","attune","seal"],
 "hazards":[["psychic",16],["physical",13],["psychic",17],["physical",15],["psychic",15]],
 "clues":["Compare the repeated call, not the apparent speaker."],
 "safe":[10,3],"intro":"The dial turns, but no voice stays the same. The reading suggests an unfinished call. Compare three independent attempts before you decide what the entity preserves.",
 "success":"The dial finally comes to rest. Dialgeist repeats the interval once, then waits for your answer.",
 "blackout":"Mara finds you by the office door. The line is still open. Your partners are unharmed.",
 "withdraw":"You leave the receiver undisturbed. Dialgeist stays in the office.",
 "resolved":"Only the empty receiver remains."
},"astral_gallery:gallery-wild24":{
 "species":"AWE-024","name":"PORTALLAX / THE FIXED POINT","level":10,"visual":"threshold",
 "sequence":["inscribe","ground","anchor","attune","seal"],
 "hazards":[["physical",16],["psychic",17],["physical",14],["psychic",18],["physical",14]],
 "clues":["Compare three positions rather than follow a reflected destination."],
 "safe":[10,22],"intro":"Three doorways rotate through the same architecture, but their reflections disagree. Your partner can remain on the gallery floor while you identify the position that does not change.",
 "success":"Portallax closes the contradictory apertures and leaves a single clear opening toward you. It chooses to travel with you.",
 "blackout":"You regain your footing on the lower gallery terrace. Portallax remains at its original relation; your partners are unharmed.",
 "withdraw":"You step away. The reflected doors continue to turn.",
 "resolved":"The gallery opening is silent."
},"thirteen:wild125":{
 "species":"AWE-125","name":"POCKET ABSENCE / A PLACE LEFT OPEN","level":6,"visual":"void",
 "sequence":["inscribe","shield","anchor","attune","seal"],
 "hazards":[["physical",18],["psychic",18],["physical",16],["psychic",19],["physical",16],["psychic",13]],
 "clues":["Compare the three places without deciding what needs to occupy them."],
 "safe":[2,6],"intro":"The missing shape makes room for your partner, then recoils when the spare seat is occupied. The motel guests' belongings are safe where they are. Investigate what survives when an offered place changes; do not force the absence nearer.",
 "success":"You leave the place beside your partner unoccupied. The little absence crosses the boundary on its own and settles there. Nothing has been taken from the room.",
 "blackout":"You recover beside the corridor entrance. Your partner and the guests are unharmed. Pocket Absence still waits at the empty place.",
 "withdraw":"You step back and leave the vacant place undisturbed. Pocket Absence remains.",
 "resolved":"The place is still open, but the little absence has chosen to accompany you."
},"lab:return-switch":{
 "name":"RETURN SWITCH / ALTERED ARTIFACT","artifact":true,
 "sequence":["inscribe","anchor","attune","seal"],
 "hazards":[["psychic",16],["physical",14],["psychic",22],["physical",18]],
 "clues":["Inscribe the address on June’s ticket: Platform Three, 11:17.","Anchor the socket to the lab before operating the switch.","Attune the doorway’s reflection; the lamp stays off.","Seal the aligned doorway while keeping the lab as your point of departure."],
 "safe":[12,7],"intro":"The switch is in the examination socket. The independent lamp remains off. Enter the resonance field yourself and establish a return relation."
}}
const ACTIONS=["ground","attune","anchor","seal","shield","stabilize","withdraw","inscribe","observe"]
# The marker is a versioned replay receipt, not a command. Historical actions,
# including unsuccessful ones, replay exactly under their original rules.
const RELATION_MODE="relation:v2"
const ADDRESS_MODE="relation:v3"
const WITNESS_MODE="relation:v4"
const WITNESS_CHOICES={
 "office:wild62":[["inscribe:voice","VOICE"],["inscribe:cadence","CADENCE"],["inscribe:room","ROOM"]],
 "astral_gallery:gallery-wild24":[["inscribe:appearance","APPEARANCE"],["inscribe:destination","DESTINATION"],["inscribe:origin","ORIGIN"]],
 "thirteen:wild125":[["inscribe:person","PERSON"],["inscribe:chair","CHAIR"],["inscribe:vacancy","VACANCY"]]
}
const WITNESS_ANSWER={"office:wild62":"inscribe:cadence","astral_gallery:gallery-wild24":"inscribe:origin","thirteen:wild125":"inscribe:vacancy"}
static func optional_site(site:String)->bool:return WITNESS_CHOICES.has(site)
static func witness_choices(site:String)->Array:return WITNESS_CHOICES.get(site,[]).duplicate(true)
const ADDRESSES=["inscribe:archive","inscribe:directorate","inscribe:platform"]
const DIPLOMATIC_FACTS={
 "motel:wild61":{
  "ground":"Boundary between the caller and the recruit is stable.",
  "anchor":"The receiver is held in the lobby's physical relation.",
  "attune":"The repeated cadence has been distinguished from the borrowed voice.",
  "seal":"The receiver's return is established."},
 "astral_archive:wild101":{
  "inscribe":"The Archive is specified as destination.",
  "anchor":"The origin is fixed on the terrace.",
  "ground":"The projection no longer pulls the recruit toward memory.",
  "attune":"The aperture agrees with the intended destination.",
  "seal":"The observed spatial relation is established."},
 "office:wild62":{
  "inscribe":"The repeated interval survives each different voice.",
  "ground":"You recognize your own thoughts beneath the borrowed call.",
  "anchor":"The office receiver is the stable physical reference.",
  "attune":"The altered call accepts its cadence rather than an invented identity.",
  "seal":"The unfinished call resolves without assuming a caller."},
 "astral_gallery:gallery-wild24":{
  "inscribe":"All three observations agree at the origin, not the destination.",
  "ground":"You stop following the moving reflections.",
  "anchor":"The gallery floor remains the local reference.",
  "attune":"The aperture now respects its fixed origin.",
  "seal":"The observed spatial relation is stable."},
 "thirteen:wild125":{
  "inscribe":"The absence follows unoccupied space, not a particular person or chair.",
  "shield":"You stand between the pressure and the vacant place without filling it yourself.",
  "anchor":"The protected boundary remains open, independent of the furniture.",
  "attune":"The empty shape settles at the edge; you let it decide whether to approach.",
  "seal":"It crosses of its own accord. You preserve the open place."},
 "lab:return-switch":{
  "inscribe":"The ticket establishes Platform Three, 11:17.",
  "anchor":"The socket remains at the lab.",
  "attune":"The doorway reflects the addressed relation.",
  "seal":"The object is attuned; the independent exit-light check remains."}}
static func new_actions(site:String="")->Array:return [WITNESS_MODE] if optional_site(site) else [ADDRESS_MODE] if site=="astral_archive:wild101" else [RELATION_MODE]
static func uses_relation(mode:String)->bool:return mode in [RELATION_MODE,ADDRESS_MODE,WITNESS_MODE]
static func relation_requirements(site:String,action:String)->Array:
 if site=="thirteen:wild125":
  if action=="anchor":return ["shield"]
  if action=="attune":return ["inscribe","shield","anchor"]
  if action=="seal":return ["inscribe","shield","anchor","attune"]
  return []
 if optional_site(site):
  if action=="attune":return ["inscribe","ground","anchor"]
  if action=="seal":return ["inscribe","ground","anchor","attune"]
  return []
 match site:
  "motel:wild61":
   match action:
    "attune":return ["ground"]
    "seal":return ["ground","anchor","attune"]
  "astral_archive:wild101":
   match action:
    "attune":return ["inscribe","ground"]
    "seal":return ["inscribe","anchor","ground","attune"]
  "lab:return-switch":
   match action:
    "attune":return ["inscribe"]
    "seal":return ["inscribe","anchor","attune"]
 return []
static func relation_clue(site:String,s:Dictionary)->String:
 var done:Array=s.get("relations",[])
 if site=="thirteen:wild125":
  if done.has("attune"):return "The outline approaches the protected vacancy without displacing anyone. Leave the opening intact."
  if done.has("shield") and done.has("inscribe"):return "The protected empty place persists even when the furniture moves. Anchor its boundary without filling it."
  return "A / empty chair: outline holds. B / chair occupied: outline shifts to empty floor. C / chair removed: outline holds in the empty space." if s.get("evidence",false) else "A spare place seems to move with the absence. Observe what it keeps when the seat is occupied or removed."
 if optional_site(site):
  if done.has("inscribe") and done.has("attune"):return "The independent readings now agree. The physical reference is stable."
  if site=="office:wild62":
   return "A / woman, office: 2 clicks · pause · 1 click. B / man, hall: 2 · pause · 1. C / child, stairwell: 2 · pause · 1." if s.get("evidence",false) else "Three calls interrupt one another. The same dial turns. A deliberate observation may expose what persists."
  return "A / office, brass: floor mark 06. B / station, iron: floor mark 06. C / arch, stone: floor mark 06." if s.get("evidence",false) else "The projected destinations differ; a physical reading may reveal their shared reference."
 if site=="motel:wild61":
  if done.has("ground") and done.has("anchor") and done.has("attune"):return "The tone and its physical origin agree. No voice needs an answer."
  return "Three different voices share the same pause pattern. The handset is physically in the lobby." if s.get("evidence",false) else "Three calls, different voices. The same handset keeps ringing. Your thoughts feel unfamiliar."
 if site=="astral_archive:wild101":
  if done.size()==4:return "The aperture now shows the intended Archive twice; its origin is stable."
  return "The terrace is fixed while the aperture follows your memories. The Archive location is written on the survey." if s.get("evidence",false) else "The aperture shows familiar rooms, then an impossible platform. The ground remains unchanged."
 if done.size()==3:return "The ticket, doorway and laboratory socket agree. The lamp is still an independent test."
 return "Ticket: Platform Three, 11:17. Socket: lab. The doorway responds to the address; the lamp is independent." if s.get("evidence",false) else "The ticket rests beside the socket. The doorway changes, but the examination lamp remains dark."
static func relation_turn(s:Dictionary,profile:Dictionary,action:String)->Dictionary:
 if s.status!="active":return {}
 var address_error=""
 var address_mode=s.get("mode","")==ADDRESS_MODE
 var witness_mode=s.get("mode","")==WITNESS_MODE
 if witness_mode and action.begins_with("inscribe:"):
  var choices=witness_choices(str(s.site))
  if not choices.any(func(c):return c[0]==action):return {}
  if not s.get("evidence",false):address_error="An interpretation needs an independent reading."
  elif action!=WITNESS_ANSWER.get(s.site,""):
   address_error={"inscribe:voice":"Three different voices; the identity is not stable.","inscribe:room":"The rooms differ: office, hall and stairwell.","inscribe:appearance":"Brass, iron and stone do not agree.","inscribe:destination":"The three destinations differ.","inscribe:person":"The outline stays even when nobody occupies the place.","inscribe:chair":"The outline remains after the chair is removed."}.get(action,"Compare what changes between observations.")
  action="inscribe"
 elif address_mode and action in ADDRESSES:
  if not s.get("evidence",false):address_error="An address must rest on an observed relation, not a guess."
  elif action!="inscribe:archive":address_error="That view is a borrowed memory, not the observed destination."
  action="inscribe"
 elif not action in ACTIONS or ((address_mode or witness_mode) and action=="inscribe"):return {}
 var n=s.duplicate(true);var site:String=s.site
 if action=="withdraw":n.status="withdrawn";n.feedback="You step away. No relation is committed.";return n
 var hazard:Array=profile.hazards[int(s.turn)%profile.hazards.size()]
 var channel:String=hazard[0];var damage:int=hazard[1]
 var known:Dictionary=DIPLOMATIC_FACTS[site];var done:Array=n.relations
 var needed=relation_requirements(site,action)
 var independent=address_error.is_empty() and known.has(action) and not done.has(action) and needed.all(func(x):return done.has(x)) and int(n.focus)>=10
 if independent:
  n.focus-=10;done.append(action);n.step=done.size()
  n.feedback=known[action]
 elif not address_error.is_empty():
  n.focus=maxi(0,int(n.focus)-5);n.feedback=address_error
 elif action=="observe":
  n.evidence=true;n.feedback="Observed: a new physical reading is available." if not s.get("evidence",false) else "The repeated reading adds no new proof."
 elif action=="stabilize":
  n.focus=mini(100,int(n.focus)+25);n.feedback="You collect your thoughts."
 elif action in ["shield","ground"]:
  n.feedback="You brace; the relation is unchanged."
 elif done.has(action):
  n.feedback="Already established; repeating it creates no new evidence."
 else:
  n.focus=maxi(0,int(n.focus)-5)
  n.feedback="The relationship is unsupported." if action!="seal" else "The incomplete relation snaps back."
  if site=="thirteen:wild125":
   if action=="anchor" and not done.has("shield"):n.feedback="Without protection, the empty place collapses."
   elif action=="attune":n.feedback="The absence keeps its distance until the observed place is protected."
   elif action=="seal":n.feedback="Forcing a bond would close the empty place."
  if action=="seal":damage+=10
 if (action=="shield" and channel=="physical") or (action=="ground" and channel=="psychic"):damage=ceili(damage/4.0)
 if action=="observe" and n.evidence:damage=maxi(1,ceili(damage*.65))
 n[channel]=maxi(0,int(n[channel])-damage);n.turn+=1
 n.feedback+=" "+str(damage)+" "+channel+" exposure."
 if int(n.physical)==0 or int(n.psychic)==0:n.status="blackout"
 elif done.has("seal"):n.status="bound"
 return n
static func fresh()->Dictionary:return {"active":null,"resolved":{}}
static func initial()->Dictionary:return {"physical":100,"psychic":100,"focus":100,"step":0,"turn":0,"status":"active","feedback":"The ringing begins."}
static func turn(s:Dictionary,profile:Dictionary,action:String)->Dictionary:
 if uses_relation(str(s.get("mode",""))):return relation_turn(s,profile,action)
 if s.status!="active" or not action in ACTIONS or action=="observe":return {}
 var n=s.duplicate(true)
 if action=="withdraw":n.status="withdrawn";n.feedback="You step away from the resonance field.";return n
 var hazard:Array=profile.hazards[int(s.turn)%profile.hazards.size()]
 var channel:String=hazard[0];var damage:int=hazard[1]
 var correct=action==profile.sequence[int(s.step)] and int(s.focus)>=10
 if correct:
  n.focus-=10;n.step+=1;n.feedback="The relation settles into place."
 elif action=="stabilize":
  n.focus=mini(100,int(n.focus)+25);n.feedback="You collect your thoughts."
 elif action in ["shield","ground"]:n.feedback="You brace against the disturbance."
 else:
  n.focus=maxi(0,int(n.focus)-5);n.feedback="That does not resolve the current relation."
 if (action=="shield" and channel=="physical") or (action=="ground" and channel=="psychic"):damage=ceili(damage/4.0)
 if action=="seal" and not correct:damage+=10;n.feedback="The premature seal snaps back."
 n[channel]=maxi(0,int(n[channel])-damage);n.turn+=1
 n.feedback+=" "+str(damage)+" "+channel+" exposure."
 if int(n.physical)==0 or int(n.psychic)==0:n.status="blackout"
 elif int(n.step)==profile.sequence.size():n.status="bound"
 return n
static func replay(active:Dictionary)->Dictionary:
 var profile=SITES.get(active.get("site",""),{})
 if profile.is_empty() or not active.get("actions") is Array or active.actions.size()>128:return {}
 var result=initial()
 if profile.get("artifact",false):result.feedback="The independent lamp remains dark."
 elif profile.get("visual","")=="threshold":result.feedback="The aperture waits for an intended destination."
 elif profile.get("visual","")=="void":result.feedback="The empty space remains. The absence keeps its distance."
 var actions:Array=active.actions
 if optional_site(str(active.site)) and (actions.is_empty() or actions[0]!=WITNESS_MODE):return {}
 if not actions.is_empty() and uses_relation(str(actions[0])):
  if actions[0]==WITNESS_MODE and not optional_site(str(active.site)):return {}
  if actions[0]==ADDRESS_MODE and active.site!="astral_archive:wild101":return {}
  result.mode=actions[0];result.site=active.site;result.relations=[];result.evidence=false
  actions=actions.slice(1)
 for action in actions:
  if not action is String:return {}
  result=turn(result,profile,action)
  if result.is_empty():return {}
 return result
static func valid(c:Dictionary,data:Dictionary)->bool:
 var r=c.get("directExposure")
 if not r is Dictionary or r.size()!=2 or not r.has("active") or not r.get("resolved") is Dictionary:return false
 var claimed=[]
 for site in r.resolved:
  if not site is String or not SITES.has(site) or SITES[site].get("artifact",false) or not c.flags.get("deployed",false) or not c.visited.has(site.split(":")[0]):return false
  var sid=r.resolved[site]
  if not sid is String or sid in claimed:return false
  var units=(c.party+c.reserve).filter(func(u):return u.get("specimen_id","")==sid)
  if units.size()!=1:return false
  # Future family evolution must retain this specimen; proof remains species-wide.
  var species=SITES[site].species
  if not c.research.get(species,{}).get("bound",false) or not c.research[species].get("proof",{}).get("direct_ritual",false):return false
  if data.entities[units[0].id].family!=data.entities[species].family:return false
  if optional_site(str(site)) and (c.get("fieldPopulation",{}).get("resolved",{}).get(site,"")!="contained" or not c.get("fieldReadings",{}).has(site)):return false
  claimed.append(sid)
 if r.active==null:return true
 var a=r.active
 if not a is Dictionary or a.size()!=2 or not a.get("site") is String or not SITES.has(a.site) or r.resolved.has(a.site):return false
 if c.battle!=null or not c.flags.get("deployed",false) or c.party.is_empty() or not c.visited.has(c.map):return false
 var parts=a.site.split(":")
 if parts[0]!=c.map:return false
 var profile=SITES[a.site]
 if profile.get("artifact",false) and (not c.get("returnSpine",{}).get("returned",false) or c.returnSpine.artifact!="socketed" or not c.liminalChapter.astral_return):return false
 var pt=data.maps[c.map].points.filter(func(p):return p.id==parts[1] and (profile.get("artifact",false) or p.get("entity")==profile.get("species")))
 if pt.size()!=1:return false
 var point=Population.projected(c.fieldPopulation,str(c.map),pt[0])
 if abs(int(c.x)-int(point.x))+abs(int(c.y)-int(point.y))!=1:return false
 if optional_site(str(a.site)) and (not c.get("fieldReadings",{}).has(a.site) or c.fieldPopulation.resolved.has(a.site)):return false
 var result=replay(a)
 return not result.is_empty() and result.status=="active"

