extends RefCounted
# Pure admission and presentation; State.gd owns every mutation.
const ReturnSpine=preload("res://scripts/ReturnSpine.gd")
const MAPS=["dark_underpass","dark_signal_house"]
const BRIDGE=[Vector2i(16,14),Vector2i(17,14),Vector2i(18,14),Vector2i(19,14),Vector2i(20,14),Vector2i(16,15),Vector2i(17,15),Vector2i(18,15),Vector2i(19,15),Vector2i(20,15)]
const UNDER_READINGS=["underpass-june","underpass-lamp","underpass-switch","underpass-chalk"]
const CIRCUIT_READINGS=["signal-speaker-circuit","signal-exit-circuit"]
const CIRCUIT_STEPS=["isolate","verify"]
const INTERVENTION_STEPS=["disconnect","keep_exit"]
static func fresh(enable:bool=true)->Dictionary:
 return {"enabled":enable,"light":null,"circuit":[],"intervention":[]}
static func active(c:Dictionary)->bool:
 var d=c.get("darkTopology",{})
 return d is Dictionary and c.get("returnSpine") is Dictionary and c.get("liminalChapter") is Dictionary and c.get("flags") is Dictionary and d.get("enabled",false)==true and ReturnSpine.causal(c) and c.returnSpine.get("ruptured",false) and c.returnSpine.get("returned",false) and c.flags.get("darkAccess",false)
static func observed(c:Dictionary,ids:Array)->bool:
 var o=c.get("observations",[])
 return o is Array and ids.all(func(k):return o.has(k))
static func crossed(c:Dictionary)->bool:
 return active(c) and c.darkTopology.light!=null and observed(c,["underpass-chalk"])
static func verified(c:Dictionary)->bool:
 return active(c) and c.darkTopology.circuit==CIRCUIT_STEPS
static func ready(c:Dictionary)->bool:
 return verified(c) and c.flags.get("darkSignal",false) and observed(c,["dark-june-platform"])
static func extra_cell(c:Dictionary,map_id:String,pos:Vector2i)->bool:
 return map_id=="dark_underpass" and active(c) and c.darkTopology.get("light") in ["switch","lamp"] and BRIDGE.has(pos)
static func visible_door(c:Dictionary,map_id:String,d:Dictionary)->bool:
 if d.get("created_with","")=="liminal-ii-dark":return active(c)
 if active(c):
  # A real new mandatory first approach, not an optional detour.
  # After June identifies the bag, its shutter provides a street shortcut.
  if (map_id=="dark_street" and d.to=="dark_lost_property") or (map_id=="dark_lost_property" and d.to=="dark_street"):return c.liminalChapter.lost
  if (map_id=="dark_station" and d.to=="dark_platform") or (map_id=="dark_platform" and d.to=="dark_station"):return false
 return true
static func valid(c:Dictionary)->bool:
 var d=c.get("darkTopology");var visited=c.get("visited",[]);var f=c.get("flags",{})
 if not d is Dictionary or d.size()!=4 or not d.get("enabled") is bool or not d.get("circuit") is Array or not d.get("intervention") is Array or not visited is Array:return false
 if d.get("light") not in [null,"switch","lamp"]:return false
 if d.circuit.size()>2 or d.circuit!=CIRCUIT_STEPS.slice(0,d.circuit.size()):return false
 if d.intervention.size()>2 or d.intervention!=INTERVENTION_STEPS.slice(0,d.intervention.size()):return false
 if not active(c):
  return d.light==null and d.circuit.is_empty() and d.intervention.is_empty() and not MAPS.has(c.get("map")) and not visited.any(func(v):return MAPS.has(v)) and not (UNDER_READINGS+CIRCUIT_READINGS+["signal-june","signal-dispatch-record"]).any(func(id):return observed(c,[id]))
 var l=c.liminalChapter
 if visited.has("dark_underpass") and l.loop!=3:return false
 if UNDER_READINGS.any(func(id):return observed(c,[id])) and not visited.has("dark_underpass"):return false
 if d.light!=null and (not visited.has("dark_underpass") or not observed(c,["underpass-june","underpass-switch" if d.light=="switch" else "underpass-lamp"])):return false
 if observed(c,["underpass-chalk"]) and d.light==null:return false
 if visited.has("dark_lost_property") and not crossed(c):return false
 if l.lost and not crossed(c):return false
 if visited.has("dark_station") and not l.lost:return false
 if visited.has("dark_signal_house") and (not l.lost or not f.get("darkBoard",false) or not f.get("darkJune",false)):return false
 if (CIRCUIT_READINGS+["signal-june","signal-dispatch-record"]).any(func(id):return observed(c,[id])) and not visited.has("dark_signal_house"):return false
 if not d.circuit.is_empty() and (not visited.has("dark_signal_house") or not observed(c,CIRCUIT_READINGS+["signal-june"])):return false
 if visited.has("dark_platform") and not verified(c):return false
 if observed(c,["dark-june-platform"]) and (not visited.has("dark_platform") or not verified(c)):return false
 if not d.intervention.is_empty() and (not ready(c) or not visited.has("dark_platform")):return false
 if f.get("darkFiled",false) and (not ready(c) or (c.get("realmChoices",{}).get("dark")=="silence" and d.intervention!=INTERVENTION_STEPS) or (c.get("realmChoices",{}).get("dark")=="confront" and not d.intervention.is_empty())):return false
 if d.intervention.size()==2 and not f.get("darkFiled",false):return false
 for m in MAPS:
  if c.get("map")==m and not visited.has(m):return false
 return true
static func puzzle(c:Dictionary,kind:String)->Dictionary:
 var d=c.darkTopology
 match kind:
  "switch":
   if d.light!=null:return {}
   return {"kind":"switch","title":"UNDERPASS / ALIGN THE WALKWAY","prompt":"The Return Switch changes where a doorway opens, not the railway's power. Use it to line up the near and far walkway thresholds. The train announcement is irrelevant.","choices":[["announcement","Follow the departure announcement"],["align","Align the two walkway thresholds"]],"asset":"return-switch"}
  "lamp":
   if d.light!=null:return {}
   return {"kind":"lamp","title":"UNDERPASS / INDEPENDENT WORK LAMP","prompt":"June found a work lamp on an independent battery. In this place, the lit boards stay where you can observe them. Aim the lamp along the missing walkway.","choices":[["platform","Aim toward the station departure sign"],["aim","Illuminate the walkway boards"]],"asset":"underpass-service-lamp"}
  "circuit":
   if d.circuit.size()>=2:return {}
   var i=d.circuit.size()
   return {"kind":"circuit","title":"SIGNAL HOUSE / TRACE TWO CIRCUITS","prompt":["Amber ANNOUNCE feeds only the horn. White EXIT has a separate battery. Which feed can you isolate without blocking the way home?","The horn is quiet at the test relay; the white exit indicator is still lit. What does that prove?"][i],"choices":[[["both","Disconnect both feeds"],["isolate","Isolate ANNOUNCE only"]],[["joined","The circuits must share power"],["verify","EXIT remains independently powered"]]][i],"asset":"signal-house-patchboard"}
  "intervention":
   if d.intervention.size()>=2:return {}
   var i=d.intervention.size()
   return {"kind":"intervention","title":"PLATFORM THREE / PREPARED INTERVENTION","prompt":["June wants to leave. The horn repeats its call, but your separate-feed test means you can silence the sound without changing the route. Which line is safe to disconnect?","The horn is disconnected; the exit light holds. June asks you not to answer the station. Which condition must remain?"][i],"choices":[[["exit","Cut the EXIT line"],["disconnect","Disconnect ANNOUNCE at the horn"]],[["keep_exit","Keep EXIT powered; let June choose"],["answer","Obey the repeated departure"]]][i],"asset":"signal-house-patchboard"}
 return {}
static func goals(ids:Array,exits:Array,text:String,optional:Array=[],optional_exits:Array=[])->Dictionary:
 return {"ids":ids,"exits":exits,"optional":optional,"optional_exits":optional_exits,"text":text}
static func objectives(c:Dictionary)->Dictionary:
 if not active(c):return {}
 var d=c.darkTopology;var m=str(c.map);var o=c.observations;var f=c.flags;var l=c.liminalChapter
 if f.get("darkFiled",false) and c.returnSpine.dark_exit:
  match m:
   "dark_platform":return goals([],["dark_signal_house"],"The station is quiet. Return south through the Signal House.")
   "dark_signal_house":return goals([],["dark_station"],"Both feeds are stable. Return to the waiting room.",[],["dark_platform"])
   "dark_station":return goals([],["dark_street"],"June is home. Return south to Last Street.",[],["dark_signal_house"])
   "dark_lost_property":return goals([],["dark_street"],"The personal belongings are safe. Return through the claims shutter.")
   "dark_underpass":return goals([],["dark_street"],"The walkway holds. Return west to Last Street.",[],["dark_lost_property"])
   "dark_street":return goals([],["expedition"],"The street is quiet. Return south through the tether to the Compatibility Lab.")
 if m=="dark_street" and l.loop==3 and not l.lost:return goals([],["dark_underpass"],"The side alley is stable. Enter the Underpass southwest.",[],["expedition"])
 if m=="dark_underpass":
  if crossed(c):return goals([],["dark_lost_property"],"The far chalk mark is real. Walk north through the Lost Property doorway.",[],["dark_street"])
  if d.light!=null:return goals(["underpass-chalk"],[],"Cross the lit walkway; inspect June's chalk mark on the east deck.",[],["dark_street"])
  if not o.has("underpass-june"):return goals(["underpass-june"],[],"Meet June beside the lower service stairs. Ask about the missing walkway.",[],["dark_street"])
  return goals(["underpass-switch","underpass-lamp"],[],"Use the Switch at the railing or the work lamp northwest.",[],["dark_street"])
 if m=="dark_lost_property" and l.lost:return goals([],["dark_street"],"June corrected the inventory. The claims shutter is open: return to Last Street.",[],["dark_underpass"])
 if m=="dark_station" and f.get("darkBoard",false) and f.get("darkJune",false) and l.lost:return goals([],["dark_signal_house"],"The timetable never changes. Enter the Signal House east.",[],["dark_street"])
 if m=="dark_signal_house":
  if verified(c):return goals([],["dark_platform"],"The exit light is independent. Walk north to Platform Three.",["signal-dispatch-record"],["dark_station"])
  if not o.has("signal-june"):return goals(["signal-june"],[],"Meeting June in the Signal House: ask which light she trusts.",[],["dark_station"])
  var missing=CIRCUIT_READINGS.filter(func(id):return not o.has(id))
  return goals(["signal-patchboard"] if missing.is_empty() else missing,[],"Use the central patchboard to test the two independent feeds." if missing.is_empty() else "Read the amber speaker relay west and white exit breaker east.",["signal-dispatch-record"],["dark_station"])
 if m=="dark_platform" and not f.get("darkFiled",false):
  if not f.get("darkSignal",false):return goals(["dark-signal"],[],"At the eastern signal panel, verify the independent exit light on the platform.",[],["dark_signal_house"])
  if not o.has("dark-june-platform"):return goals(["dark-june-platform"],[],"Ask June what she wants. She can choose her own departure.",[],["dark_signal_house"])
  return goals(["dark-speaker"],[],"Approach Broadcastor at the horn. Isolate ANNOUNCE or confront it.",[],["dark_signal_house"])
 return {}
