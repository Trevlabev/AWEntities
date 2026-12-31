extends RefCounted
# Chapter II / Dead Air. Existing optional Dead Air and Last Call remain
# independent. State alone owns mutations, reward, map travel and durable case.
const Relay=preload("res://scripts/Relay06.gd")
const Domain=preload("res://scripts/MemeticDomain.gd")
const MAPS=["broadcast_ridge","broadcast_station","switchback_village","relay_gorge"]+Domain.MAPS
const PHASES=["idle","accepted","collecting","verified","manifested","resolved","closed"]
const RECORDS=["programme","maintenance","copy"]
const SPECIES="AWE-082"
static var _content:Dictionary={}
static func content()->Dictionary:
 if _content.is_empty():_content=JSON.parse_string(FileAccess.get_file_as_string("res://data/chapter02-content.json"))
 return _content
const START={"id":"chapter2-assignment","map":"operations","x":8,"y":8,"kind":"story","asset":"deadair-copy","label":"DEAD AIR / BROADCAST RIDGE","width":27,"height":23}
static func fresh()->Dictionary:
 return {"phase":"idle","records":[],"consent":false,"marker":false,"isolated":false,"independent":false,"tone":false,"disposition":"","custody":"","contact":false,"rewarded":false,"relay":Relay.fresh()}
static func gate(g:Dictionary)->bool:
 return str(g.get("alderBasin",{}).get("phase","idle"))=="closed"
static func active(g:Dictionary)->bool:
 return gate(g) and (str(g.get("deadAirChapter",{}).get("phase","idle")) not in ["idle","closed"] or Relay.active(g))
static func valid(g:Dictionary)->bool:
 var c=g.get("deadAirChapter")
 if not c is Dictionary or c.size()!=fresh().size() or str(c.get("phase","")) not in PHASES:return false
 for k in ["consent","marker","isolated","independent","tone","contact","rewarded"]:
  if not c.get(k) is bool:return false
 if not c.get("records") is Array:return false
 for id in c.records:
  if id not in RECORDS or c.records.count(id)!=1:return false
 var n=PHASES.find(c.phase)
 if n==0:return c==fresh() and str(g.get("map","")) not in MAPS
 if not gate(g):return false
 if n==1 and (c.consent or not c.records.is_empty() or str(g.get("map","")) in MAPS):return false
 if n>=3 and not (c.consent and c.records.size()==3):return false
 if n<3 and (c.marker or c.isolated or c.independent or c.tone):return false
 if c.isolated and not c.marker:return false
 if c.independent and not c.isolated:return false
 if str(g.get("map",""))=="broadcast_station" and not c.marker:return false
 if n>=4 and not c.independent:return false
 if n<4 and c.tone:return false
 if n<5 and c.disposition!="":return false
 if n>=5 and (c.disposition not in ["reconciled","stabilized","contained"] or not c.tone):return false
 if n<6 and (c.custody!="" or c.contact or c.rewarded):return false
 if n==6 and (c.custody not in ["sealed","anonymized"] or not c.contact or not c.rewarded):return false
 if not Relay.valid(g) or not Domain.valid(g):return false
 var b=g.get("battle")
 if b is Dictionary and b.get("dead_air_chapter",false):
  if n!=4 or not c.tone or g.get("map")!="broadcast_station" or b.get("enemy",{}).get("id")!=SPECIES or b.get("kind")!="wild":return false
 return true
static func available(state,id:String)->bool:
 if not gate(state.g):return false
 var c=state.g.deadAirChapter
 if id==START.id:return state.g.map=="operations"
 if id.begins_with(Domain.PREFIX):return Domain.available(state.g,id)
 if id.begins_with(Relay.PREFIX):return Relay.available(state.g,id)
 if c.phase in ["idle","accepted"]:return false
 if id=="chapter2-meridian-case":return state.g.map=="broadcast_ridge" and c.consent
 match id:
  "chapter2-lena":return not (c.phase=="collecting" and c.consent and c.records.size()==3)
  "chapter2-compare":return c.phase=="collecting" and c.consent and c.records.size()==3
  "chapter2-marker":return c.phase in ["verified","manifested","resolved","closed"]
  "chapter2-isolate","chapter2-check":return c.marker
  "chapter2-tone","chapter2-refrain":return c.phase=="manifested"
  "chapter2-custody":return c.phase in ["resolved","closed"]
  _:return true
static func points(state,occupied:Array)->Array:
 if not available(state,START.id):return []
 var p=START.duplicate(true)
 if occupied.any(func(q):return q.x==p.x and q.y==p.y) or not state.valid_cell(Vector2i(p.x,p.y),state.map_data()):return []
 p.chapter2_dynamic=true
 if state.g.deadAirChapter.phase=="closed":p.label="RELAY 06 / FOLLOW-UP" if state.g.deadAirChapter.relay.phase=="idle" else "BROADCAST RIDGE / RETURN VISIT"
 return [p]
static func objective(g:Dictionary)->String:
 var c=g.deadAirChapter
 if c.phase=="closed":
  if g.map in Domain.MAPS or (g.map=="switchback_village" and c.relay.phase=="verified"):return Domain.objective(g)
  return Relay.objective(g)
 match c.phase:
  "idle":return "Field Operations: inspect the new Dead Air assignment."
  "accepted":return "Depart for Broadcast Ridge from Field Operations."
  "collecting":
   if not c.consent:return "Meet Lena Ortiz by the ridge vehicle."
   if c.records.size()<3:return "Compare the original receiver, paper schedule and Lena's independent copy."
   return "Meet Lena at the ridge junction and compare the three original records."
  "verified":
   if not c.marker:return "Verify the independent receiver power marker near the station path."
   if not c.isolated:return "Enter the decommissioned relay and isolate the power at the cutout."
   return "Observe the isolated monitor; do not recreate the recorded failure."
  "manifested":
   if not c.tone:return "Verify the stable calibration tone, then approach Refrain."
   return "Choose a stable independent reference or a supervised encounter."
  "resolved":return "Visit the record custody terminal and decide how to preserve the original."
  "closed":return "Dead Air filed. Revisit Broadcast Ridge or return to the Directorate."
 return ""
static func target_ids(g:Dictionary)->Array:
 var c=g.deadAirChapter
 if c.phase=="closed" and Relay.active(g):return Relay.target_ids(g)
 match c.phase:
  "idle","accepted":return [START.id]
  "collecting":
   if not c.consent:return ["chapter2-lena"]
   var ids=RECORDS.filter(func(id):return not c.records.has(id)).map(func(id):return "chapter2-"+id)
   return ["chapter2-compare"] if ids.is_empty() else ids
  "verified":
   if not c.marker:return ["chapter2-marker"]
   if not c.isolated:return ["chapter2-isolate"]
   return ["chapter2-check"]
  "manifested":return ["chapter2-tone"] if not c.tone else ["chapter2-refrain"]
  "resolved":return ["chapter2-custody"]
 return []
static func guide(state)->Array:
 if state.g.map in Domain.MAPS or (state.g.map=="switchback_village" and state.g.deadAirChapter.relay.phase=="verified"):return Domain.guide(state)
 var ids=target_ids(state.g);var result=[]
 for p in state.field_points():
  if p.id in ids:result.append({"id":p.id,"target":Vector2i(p.x,p.y),"label":p.label,"kind":"point","optional":false})
 if not result.is_empty():return result
 var target="switchback_village" if Relay.active(state.g) and state.g.deadAirChapter.relay.phase in ["accepted","collecting"] else "relay_gorge" if Relay.active(state.g) else "broadcast_station" if ids.any(func(id):return id in ["chapter2-isolate","chapter2-check","chapter2-tone","chapter2-refrain","chapter2-custody"]) else "broadcast_ridge"
 if state.g.map in MAPS and state.g.map!=target:
  for d in state.map_data().doors:
   if (d.to==target or (target=="relay_gorge" and d.to=="switchback_village")) and state.door_open(d):result.append({"id":target,"target":Vector2i(d.x,d.y),"label":d.label,"kind":"exit","optional":false})
 return result
