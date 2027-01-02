extends RefCounted
## Chapter One / Ordinary Things. Presentation and legal-state validation only.
## State.gd owns every mutation; no new save store or detached combat rules.
const Region=preload("res://scripts/AlderRegion.gd")
const MAPS=["alder_town","alder_habitat"]+Region.MAPS
const PHASES=["idle","accepted","investigating","surveying","resolved","closed"]
const GUARDIAN="unique-occupant"
const LEGACY_GUARDIAN="AWE-023"
const RECORDS=["receipt","old_address","current_address"]
const DISPOSITIONS=["relocated","stabilized","contained"]
const START={"id":"alder-assignment","map":"operations","x":13,"y":7,"kind":"story","asset":"archive-folio-road","label":"ORDINARY THINGS / ALDER BASIN","width":27,"height":23}
static func fresh()->Dictionary:
 return {"phase":"idle","records":[],"resident":false,"consent":false,"theo":false,"marker":false,"response":false,"rhea":false,"disposition":"","returned":false,"rewarded":false,"contact":false}
static func gate(g:Dictionary)->bool:
 return bool(g.get("flags",{}).get("resolved",false)) and bool(g.get("flags",{}).get("darkReunited",false)) and bool(g.get("liminalChapter",{}).get("debrief",false)) and bool(g.get("returnSpine",{}).get("future",false)) and bool(g.get("returnSpine",{}).get("dark_exit",false))
static func active(g:Dictionary)->bool:
 return gate(g) and str(g.get("alderBasin",{}).get("phase","idle")) not in ["idle","closed"]
static func admitted(g:Dictionary)->bool:
 return gate(g) and str(g.get("alderBasin",{}).get("phase","idle"))!="idle"
static func valid(g:Dictionary)->bool:
 var c=g.get("alderBasin")
 if not c is Dictionary or c.size()!=fresh().size() or str(c.get("phase","")) not in PHASES:return false
 for k in ["resident","consent","theo","marker","response","rhea","returned","rewarded","contact"]:
  if not c.get(k) is bool:return false
 if not c.get("records") is Array:return false
 for id in c.records:
  if id not in RECORDS or c.records.count(id)!=1:return false
 var n=PHASES.find(c.phase)
 if n==0:return c==fresh() and str(g.get("map", "")) not in MAPS
 if not gate(g):return false
 if n==1 and (not c.records.is_empty() or c.resident or c.consent or c.theo or str(g.get("map","")) in MAPS):return false
 if c.consent and not c.resident:return false
 if c.theo and not (c.consent and c.records.size()==3):return false
 if n>=3 and not c.theo:return false
 if str(g.get("map","")) in ["alder_habitat","alder_trail"] and n<3:return false
 if not Region.valid(g):return false
 if n<3 and (c.marker or c.response or c.rhea):return false
 if c.response and not c.marker:return false
 if c.rhea and not c.response:return false
 if n<4 and c.disposition!="":return false
 if n>=4 and (c.disposition not in DISPOSITIONS or not c.rhea):return false
 if n<5 and (c.returned or c.rewarded or c.contact):return false
 if n==5 and not (c.returned and c.rewarded):return false
 var b=g.get("battle")
 if b is Dictionary and b.get("alder_guardian",false):
  if n!=3 or not c.rhea or g.get("map")!="alder_habitat" or not ((b.get("enemy",{}).get("id")==GUARDIAN and b.get("kind")=="occupant") or (b.get("enemy",{}).get("id")==LEGACY_GUARDIAN and b.get("kind")=="wild")):return false
 return true
static func available(state,id:String)->bool:
 if not gate(state.g):return false
 var c=state.g.alderBasin
 if id==START.id:return state.g.map=="operations"
 if not admitted(state.g):return false
 if id in Region.POINTS:return Region.available(state.g,id)
 if id=="alder-meridian-case":return state.g.map=="alder_town" and c.phase in ["investigating","surveying","resolved","closed"]
 if id=="alder-rhea":return c.phase in ["surveying","resolved"]
 if id in ["alder-resident","alder-theo","alder-receipt","alder-old-address","alder-current-address","alder-rest"]:return true
 if id=="alder-marker":return c.phase in ["surveying","resolved","closed"]
 if id=="alder-guardian":return c.phase=="surveying"
 if id=="alder-habitat-log":return c.phase in ["surveying","resolved","closed"]
 return false
static func points(state,occupied:Array)->Array:
 if not available(state,START.id):return []
 var p=START.duplicate(true)
 if occupied.any(func(q):return q.x==p.x and q.y==p.y):return []
 if not state.valid_cell(Vector2i(p.x,p.y),state.map_data()):return []
 p.alder_dynamic=true
 if state.g.alderBasin.phase=="closed":p.label="ALDER BASIN / RETURN VISIT"
 return [p]
static func objective(g:Dictionary)->String:
 var c=g.alderBasin
 var map_id=str(g.map)
 if map_id in Region.MAPS:return Region.objective(g)
 match c.phase:
  "idle":return "Field Operations: review the Alder Basin assignment."
  "accepted":return "Depart from Field Operations for Alder Basin."
  "investigating":return "Ask Elsie for permission; inspect the gift receipt, old doorstep and occupied house. Report to Theo."
  "surveying":
   if not c.marker:return "Follow the orchard trail; inspect the fixed brass survey stake."
   if not c.response:return "Watch the Occupant beside the stake. Does it leave the old doorstep?"
   if not c.rhea:return "Talk to Rhea by the orchard. Decide whether the entity can be moved without harming Elsie."
   return "At the Occupant, guide it to the empty foundation or battle to stabilize it."
  "resolved":return "Return to the resident in Alder Basin. Confirm her wishes and file the outcome."
  "closed":return "Ordinary Things filed. Revisit Alder Basin or return to the Directorate."
 return ""
static func target_ids(g:Dictionary)->Array:
 var c=g.alderBasin
 match c.phase:
  "idle","accepted":return [START.id]
  "investigating":
   var p=[]
   if not c.consent:p.append("alder-resident")
   for id in RECORDS:
    if not c.records.has(id):p.append("alder-"+id.replace("_","-"))
   return ["alder-theo"] if p.is_empty() else p
  "surveying":
   if not c.marker:return ["alder-marker"]
   if not c.response:return ["alder-guardian"]
   if not c.rhea:return ["alder-rhea"]
   return ["alder-guardian"]
  "resolved":return ["alder-resident"]
 return []
static func guide(state)->Array:
 if state.g.map in Region.MAPS:return Region.guide(state)
 var ids=target_ids(state.g)
 var result=[]
 for p in state.field_points():
  if p.id in ids:result.append({"id":p.id,"target":Vector2i(p.x,p.y),"label":p.label,"kind":"point","optional":false})
 if not result.is_empty():return result
 var current=str(state.g.map)
 var next=""
 if current=="alder_town" and state.g.alderBasin.phase=="surveying":next="alder_trail"
 elif current=="alder_habitat" and state.g.alderBasin.phase=="resolved":next="alder_town"
 elif current=="reception":next="orientation"
 elif current=="orientation":next="lab"
 elif current=="lab":next="operations"
 elif current=="road":next="operations"
 if not next.is_empty():
  for d in state.map_data().doors:
   if d.to==next and state.door_open(d):return [{"id":next,"target":Vector2i(d.x,d.y),"label":state.data.maps[next].name,"kind":"exit","optional":false}]
 if current=="operations" and admitted(state.g):
  for p in state.field_points():
   if p.id==START.id:return [{"id":p.id,"target":Vector2i(p.x,p.y),"label":"ALDER BASIN / DEPARTURE","kind":"point","optional":false}]
 return []
