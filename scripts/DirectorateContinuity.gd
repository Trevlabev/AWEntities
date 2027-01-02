extends RefCounted
# A projection of existing case facts: no new durable timeline or NPC save state.
const MAPS=["reception","orientation","lab","operations"]
const SURFACES={
 "vestigia-packet-appointments":["Obstacle_0",Vector2(-17,-29)],
 "vestigia-packet-memorial":["PersonnelMemorial",Vector2(-8,-21)],
 "vestigia-packet-region":["Obstacle_0",Vector2(18,-29)],
 "research-packet-lab-fam-001":["Obstacle_0",Vector2(0,-16)],
 "research-packet-lab-fam-002":["Obstacle_1",Vector2(12,-16)],
 "research-packet-lab-fam-003":["Obstacle_2",Vector2(8,-15)],
 "vestigia-packet-primer":["Obstacle_1",Vector2(-13,-16)],
 "vestigia-packet-correspondence":["Obstacle_2",Vector2(-12,-15)],
 "vestigia-packet-return-instruments":["CrossDomainMonitoringConsole",Vector2(-12,-29)],
 "vestigia-packet-qualification":["CrisisEvidenceShelf",Vector2(7,-24)],
 "vestigia-packet-regional-circular":["Point_story-quality-retired-records",Vector2(0,-15)],
 "vestigia-packet-return-record":["Point_story-caseboard",Vector2(-13,-21)],
 "vestigia-packet-site-survey":["Point_registerClue",Vector2(-11,-9)],
 "vestigia-packet-carrier":["Point_return-radio",Vector2(10,-8)],
 "vestigia-packet-key-record":["Point_story-keyrack",Vector2(9,-12)],
 "research-packet-office-room-thirteen":["Point_key-staff-ledger",Vector2(15,-9)],
 "research-packet-archive-fam-008":["Obstacle_1",Vector2(0,-14)],
 "vestigia-packet-station-survey":["Point_dark-board",Vector2(14,-10)],
 "vestigia-packet-appointment-envelope":["Point_dark-lost-bag",Vector2(9,-8)]
}
const RETIRED_DECOR={
 "reception":["Dressing_02","Dressing_03"], # lamp/mail duplicate active desk and shelf
 "orientation":["Dressing_01","Dressing_03"],
 "lab":["Dressing_00","Dressing_01","Dressing_02","Dressing_03"],
 "operations":["Dressing_00","Dressing_01","Dressing_02","Dressing_03"]
}
static func packet(p:Dictionary)->Dictionary:
 if not SURFACES.has(p.id):return p
 var row=SURFACES[p.id];p.surface=row[0];p.surface_offset=row[1]
 return p
static func rematch_terminal(state)->bool:
 return state.flag("deployed") and state.flag("certification") and not state.flag("rivalRematch")
static func admitted(state,id:String)->bool:
 match id:
  "register":return not state.g.visited.has("orientation")
  "briefing":return not state.g.visited.has("lab")
  "rival":return not state.g.visited.has("operations") or rematch_terminal(state)
  "rhea-closing":return state.flag("certification") or (state.g.map=="operations" and state.flag("rival") and not state.g.visited.has("road"))
 return true
static func point(state,p:Dictionary)->Dictionary:
 if p.id=="rival" and rematch_terminal(state):
  var q=p.duplicate(true);q.asset="map-console";q.label="EVALUATION SCHEDULE";q.kind="terminal";q.relocated_contact=true;return q
 if p.id=="training" and state.flag("training"):
  var q=p.duplicate(true);q.label="VALE / PRACTICE" if not state.TrainerCircuit.latest(state.g,"vale").is_empty() else "VALE / RESEARCH";return q
 if p.id=="rhea-closing" and not state.TrainerCircuit.latest(state.g,"rhea").is_empty():
  var q=p.duplicate(true);q.label="RHEA / PRACTICE";return q
 return p
static func context(state,id:String)->Dictionary:
 var g=state.g
 # The post-DEAD AIR material witness has already happened, not merely
 # been predicted. Let each character speak to the actual earned event
 # instead of reverting to their earlier generic Relay status.
 if g.observations.has(state.MERIDIAN_ANCHOR_ID):
  match id:
   "deploy":
    var opening="You're back where you actually started. Good. Rao has announced she's seeking emergency county oversight. She's waiting near the road access with her petition. That doesn't grant her clearance." if not g.observations.has(state.MERIDIAN_OVERSIGHT_ID) else "Rao delivered her petition in person. She has left Operations; the original refusal and unissued receipt are still separate. Nothing has been granted."
    var r=state.witness_pages("ADRIAN MERCER","officer",[opening,"I understand why she wants another set of eyes on us. We have made mistakes. But I can't send anyone somewhere because a future record says they went. The independent evidence is available; the threshold stays under the existing safety procedure."],"focused")
    r.pages[0].leitmotif_cue="leitmotif_mercer";r.pages[0].vitalityBeat="protection";return r
   "training":
    var r=state.witness_pages("INSTRUCTOR VALE","vale",["Oh! Your return position is exactly where it was, even though the anchor acquired an entirely different geometry. That's a beautiful contradiction. Really, look at it! The physical ring changed; the relation didn't!","So a thing may acquire the shape of a possible outcome without acquiring the relationship that makes that outcome true. I want to test that with an empty apparatus, not an occupied habitat. We are not going to use your partner as a control."],"excited")
    r.pages[0].vitalityBeat="delight";r.pages[0].leitmotif_cue="rv_hypothesis";r.pages[1].expression="focused";r.pages[1].vitalityBeat="command";return r
   "rhea-closing":
    var first="Elsie's paper nearly took away her address. The people in Switchback lost a shelter. And now Rao's paperwork says someone has been in our habitats before they have even arrived." if g.observations.has(state.MeridianEvidence.COUNTY_TRIAL) else "Rao's paperwork says someone has been in our habitats before they have even arrived."
    var r=state.witness_pages("AGENT RHEA","rhea",[first,"I know why Rao's angry. There are people waiting for a return date, just like we were. But I remember June's hand when we crossed. I won't let anyone trade a person we already have for the chance of getting somebody else back."],"concern")
    r.pages[1].expression="focused";r.pages[1].vitalityBeat="resolve";return r
   "return-june":
    var r=state.witness_pages("JUNE","june",["When you told me the ring had changed, I thought about my ticket again. It felt like the record was telling me the person who came home wasn't me.","You don't have to keep proving that you got back. You're here. I'm here. I want us to remember that if the paperwork ever starts saying otherwise."],"concern")
    r.pages[0].leitmotif_cue="leitmotif_june";r.pages[1].expression="relieved";return r
 if g.observations.has(state.MERIDIAN_VISITOR_ID):
  if id=="deploy":
   return state.witness_pages("ADRIAN MERCER","officer",["We have both the original refusal and the unissued visitor receipt. Neither is authority to bring Rao into containment. The projection and the proper exchange terminal are still usable."],"focused")
  if id=="training":
   var r=state.witness_pages("INSTRUCTOR VALE","vale",["An application and a completed visit in the same log, with nobody crossing! That's extraordinary. We have to keep both sheets, and keep looking at the actual people and specimens they describe."],"excited")
   r.pages[0].vitalityBeat="delight";r.pages[0].leitmotif_cue="rv_hypothesis";return r
 if g.observations.has(state.RELAY_WARNING_ID):
  if id=="deploy":
   var r=state.witness_pages("ADRIAN MERCER","officer",["We compared the warning. It was a record, not an order. If you're willing, project through your own anchor and check the visitor tray on the east side of the Interstice exchange desk. Keep any physical originals separate.","You are not being dispatched to tomorrow. The existing projection and return procedure applies. Come back here when you are ready."],"focused")
   r.pages[0].leitmotif_cue="leitmotif_mercer";return r
  if id=="training":
   var r=state.witness_pages("INSTRUCTOR VALE","vale",["Oh, we have two independent recordings of a conditional warning! The comparison isn't complete if we just sit here arguing about the destination. I want to see the actual visitor tray, but without energizing anything or admitting anyone.","If you choose to check it in the Interstice, photograph the actual objects. Let the original anchor bring you home."],"excited")
   r.pages[0].vitalityBeat="delight";r.pages[0].leitmotif_cue="rv_hypothesis";return r
 if id=="deploy" and state.flag("deployed"):
  var line="The field assignment is active. Mara has been waiting for someone to listen. Use the requisition station if your partners need supplies."
  if state.flag("darkReunited"):
   if g.deadAirChapter.relay.phase=="closed":line="Relay 06 is filed. We have a warning about the Interstice, not permission to walk into it. We will verify containment before any deployment."
   elif g.deadAirChapter.phase=="closed":line="The recording is filed, but the community still relies on the old warning. Check in with Lena at the ridge before we clear the relay for good."
   elif g.deadAirChapter.phase!="idle":line="Lena's recording is the current case. Keep the original safe and don't mistake a forecast for an order."
   elif g.alderBasin.phase=="closed":line="Theo filed the survey. Elsie’s house stays where it is. Lena has a recording dated tomorrow; she’s still holding the original. I need you to listen before anybody orders a repair."
   elif g.alderBasin.phase!="idle":line="Alder Basin is the current case. Let the county and Elsie tell us what changed. We can provide equipment, not make that decision for them."
   else:line="June is here. Leave her some room. We've got incompatible reports outside this building now; check the current assignment instead of reopening the motel case."
  elif state.flag("certification"):line="The motel is filed. Keep the witnesses' records in their own custody. Vale is working on the signal."
  return state.witness_pages("ADRIAN MERCER","officer",[line])
 if id=="training" and state.flag("training"):
  if state.flag("darkReunited"):
   var line="Oh, you're back! We're retaining both traces of the same return. I want to know what decides which world gets to be the original. But June is a person, not a test."
   if g.deadAirChapter.relay.phase=="closed":line="Two independent recordings, one conditional warning. We can test the disagreement without asking June to cross another threshold. That's the important part."
   elif g.deadAirChapter.phase=="closed":line="We kept Lena’s original and the isolated trace. That’s the part I can test. What I can’t tell you yet is whether the village has a safe warning after we silenced the old relay. Ask Lena before we touch another receiver."
   elif g.deadAirChapter.phase!="idle":line="Oh, I keep looking at Lena’s timestamp! Two receivers can hear the same voice but disagree on when it spoke. If that difference survives isolation, it’s an entirely testable hypothesis."
   elif g.alderBasin.phase=="closed":line="Maren and Elsie both had a place the instrument insisted they belonged to. But they didn't choose it. I want to know what it is that’s being preserved. The address? The designation? The relation itself? That matters before we test the next one." if g.ordinaryHours.phase=="closed" else "Elsie’s post was going to a house she'd already left. What exactly was the effect preserving? The address? Her connection to the house? That matters before we test the next one."
   elif g.alderBasin.phase!="idle":line="Alder Basin isn't just a displaced object. The physical address and someone's relationship to it are disagreeing. We can change one variable at a time."
   var r=state.witness_pages("INSTRUCTOR VALE","vale",[line]);r.pages[0].vitalityBeat="delight";r.pages[0].leitmotif_cue="rv_hypothesis";return r
  if g.returnSpine.returned:return state.witness_pages("INSTRUCTOR VALE","vale",["The Return Switch is on the examination bench. Compare the lamp, the address and the tether independently. No more guesses."])
  if state.flag("deployed"):return state.witness_pages("INSTRUCTOR VALE","vale",["Welcome back. Keep the evidence from the field in its original form. We can use the recovery station before we test anything else."])
 if id=="rhea-closing" and not state.flag("certification") and g.rheaMotivation==null and not g.visited.has("road"):return state.rhea_personal_scene()
 if id=="rhea-closing" and not state.flag("certification"):return state.witness_pages("AGENT RHEA","rhea",["Mercer's got the field briefing. I'll head out with you when we're done."])
 if id=="rhea-closing" and state.flag("darkReunited") and g.liminalChapter.debrief and g.deadAirChapter.phase!="idle":
  if bool(g.deadAirChapter.relay.delivered):return state.witness_pages("AGENT RHEA","rhea",["Lena called. They’ve checked the lower houses themselves. That’s what I wanted to hear, not a report saying the equipment was cleared. We should let Mercer know we’re back; no one needs to rush us into another passage."])
  if g.deadAirChapter.phase=="closed":return state.witness_pages("AGENT RHEA","rhea",["Lena's recording is safe. We still have to go down to the village; they relied on the old warning. I don't want a quiet receiver to be the last thing we leave them."])
  return state.witness_pages("AGENT RHEA","rhea",["The recordings are getting harder to separate from real people. Keep your partner close. We'll follow the current case together."])
 if id=="return-june" and state.flag("darkReunited") and g.liminalChapter.debrief and g.alderBasin.phase!="idle":
  return state.witness_pages("JUNE","june",["I heard about the addresses at Alder Basin. It's frightening when a familiar place is suddenly wrong. I'm glad you're asking the people who live there."])
 return {}
# A staged actor may walk only through real walkable cells; these routes
# have no effect on player collision or quest state. Other points are avoided.
static func walk_route(state,origin:Vector2i,destination:Vector2i)->Array:
 var blocked=state.navigation_point_index()
 var q=[origin];var previous={origin:origin};var cursor=0
 while cursor<q.size():
  var here:Vector2i=q[cursor];cursor+=1
  if here==destination:break
  for offset in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP,Vector2i.LEFT]:
   var at=here+offset
   if previous.has(at) or not state.valid_cell(at,state.map_data()):continue
   if at!=destination and (blocked.has(at) or not state.door_at(at).is_empty() or at==state.position()):continue
   q.append(at);previous[at]=here
 if not previous.has(destination):return []
 var path=[];var step=destination
 while step!=origin:
  path.push_front(step);step=previous[step]
 return path
static func handoff(state,door:Dictionary)->Array:
 var dest=str(door.get("to",""));var here=str(state.g.map)
 if state.g.visited.has(dest) or not state.door_open(door):return []
 var cast=[]
 if here=="reception" and dest=="orientation" and state.flag("register"):cast=[["rhea-reception","rhea"],["register","officer"]]
 elif here=="orientation" and dest=="lab" and state.g.orientationDebrief!=null:cast=[["briefing","vale"]]
 elif here=="lab" and dest=="operations" and state.flag("rival"):cast=[["rival","rhea"]]
 elif here=="operations" and dest=="road" and state.flag("deployed"):cast=[["rhea-closing","rhea"]]
 var result=[]
 for row in cast:
  var points=state.map_data().points.filter(func(p):return p.id==row[0])
  if points.is_empty():continue
  var p=points[0];var origin=Vector2i(p.x,p.y)
  var route=walk_route(state,origin,Vector2i(door.x,door.y))
  if not route.is_empty():result.append({"point":row[0],"role":row[1],"path":route})
 return result

# On the other side of the same door, show the already-admitted actor finish
# the journey rather than popping into the authored final anchor.
static func arrival(state,from_map:String)->Array:
 var here=str(state.g.map);var pair=[]
 if from_map=="orientation" and here=="lab":pair=[["training","vale"],["rival","rhea"]]
 elif from_map=="lab" and here=="operations":pair=[["rhea-closing","rhea"]]
 elif from_map=="operations" and here=="road":pair=[["rhea-field","rhea"]]
 else:return []
 var origin=Vector2i(-1,-1)
 for d in state.map_data().doors:
  if d.to==from_map:origin=Vector2i(d.x,d.y);break
 if origin.x<0:return []
 var result=[]
 for row in pair:
  var points=state.field_points().filter(func(p):return p.id==row[0])
  if points.is_empty():continue
  var p=points[0];var target=Vector2i(p.x,p.y);var route=walk_route(state,origin,target)
  if not route.is_empty():result.append({"point":row[0],"role":row[1],"origin":origin,"path":route})
 return result

