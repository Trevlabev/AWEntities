extends RefCounted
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
},"lab:return-switch":{
 "name":"RETURN SWITCH / ALTERED ARTIFACT","artifact":true,
 "sequence":["inscribe","anchor","attune","seal"],
 "hazards":[["psychic",16],["physical",14],["psychic",22],["physical",18]],
 "clues":["Inscribe the address on June’s ticket: Platform Three, 11:17.","Anchor the socket to the lab before operating the switch.","Attune the doorway’s reflection; the lamp stays off.","Seal the aligned doorway while keeping the lab as your point of departure."],
 "safe":[12,7],"intro":"The switch is in the examination socket. The independent lamp remains off. Enter the resonance field yourself and establish a return relation."
}}
const ACTIONS=["ground","attune","anchor","seal","shield","stabilize","withdraw","inscribe"]
static func fresh()->Dictionary:return {"active":null,"resolved":{}}
static func initial()->Dictionary:return {"physical":100,"psychic":100,"focus":100,"step":0,"turn":0,"status":"active","feedback":"The ringing begins."}
static func turn(s:Dictionary,profile:Dictionary,action:String)->Dictionary:
 if s.status!="active" or not action in ACTIONS:return {}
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
 for action in active.actions:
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
 if pt.size()!=1 or abs(int(c.x)-int(pt[0].x))+abs(int(c.y)-int(pt[0].y))!=1:return false
 var result=replay(a)
 return not result.is_empty() and result.status=="active"
