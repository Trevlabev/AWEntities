extends RefCounted
## INTERSTITIUM / Ordinary Hours. The existing native case owns every mutation.
## This helper defines only authored point projections, legal phase and evidence contracts.
const PHASES=["idle","collecting","ready","controlled","manifested","resolved","closed"]
const RECORDS=["transfer","plan","access"]
const CLASSIFICATION={"transfer":"authorization","plan":"geometry","access":"acceptance"}
const SPECIES="AWE-022"
const MAREN_RETURNED="ordinary-maren-returned"
# An individual borrowed from the existing painted recruit customization bank.
const EMPLOYEE_PROFILE={"base":6,"skin":10,"hair":11,"eyes":2,"jacket":6,"shirt":9,"accessory":2}
const STATIONS=[
 {"id":"ordinary-start","map":"operations","x":6,"y":4,"kind":"story","asset":"archive-folio-directorate","label":"ORDINARY HOURS / NEW ASSIGNMENT","width":27,"height":23},
 {"id":"ordinary-personnel","map":"reception","x":9,"y":5,"kind":"story","asset":"map-counter","label":"PERSONNEL / TRANSFER","width":39,"height":32},
 {"id":"ordinary-transfer","map":"reception","x":10,"y":4,"kind":"story","asset":"archive-folio-directorate","label":"SIGNED TRANSFER","width":27,"height":22},
 {"id":"ordinary-plan","map":"operations","x":16,"y":7,"kind":"story","asset":"archive-folio-directorate","label":"FACILITIES PLAN","width":27,"height":22},
 {"id":"ordinary-access","map":"orientation","x":3,"y":5,"kind":"story","asset":"cross-domain-monitor","label":"ACCESS READER LOG","width":32,"height":26},
 {"id":"ordinary-lab","map":"lab","x":8,"y":8,"kind":"story","asset":"cross-domain-monitor","label":"VALE / CONTROL MEASUREMENTS","width":42,"height":31},
 {"id":"ordinary-marker","map":"orientation","x":13,"y":9,"kind":"story","asset":"dark-underpass-lamp-painterly","label":"INDEPENDENT RETURN MARKER","width":29,"height":35},
 {"id":"ordinary-panel","map":"orientation","x":14,"y":7,"kind":"story","asset":"ordinary-designation-panel","label":"PORTABLE DESIGNATION PANEL","width":40,"height":40},
 {"id":"ordinary-employee","map":"orientation","x":15,"y":5,"kind":"npc","asset":"map-agent","label":"MAREN ELLIS","width":28,"height":36},
 {"id":"ordinary-manifestation","map":"orientation","x":14,"y":8,"kind":"story","asset":"AWE-022-front","label":"BORROWED THRESHOLD","width":38,"height":38}
]
static func fresh()->Dictionary:
 return {"phase":"idle","records":[],"classified":[],"consent":false,"control":false,"return_verified":false,"badge_removed":false,"response_observed":false,"resolution":"","reassigned":false,"rewarded":false}
static func gate(g:Dictionary)->bool:
 return bool(g.get("flags",{}).get("resolved",false)) and bool(g.get("flags",{}).get("darkReunited",false)) and bool(g.get("liminalChapter",{}).get("debrief",false)) and bool(g.get("returnSpine",{}).get("future",false)) and bool(g.get("returnSpine",{}).get("dark_exit",false))
# Earlier game versions admitted Alder Basin before Ordinary Hours was mandatory.
# Do not manufacture completion or present the earlier case as a new obligation.
static func earlier_optional(g:Dictionary)->bool:
 return gate(g) and str(g.get("ordinaryHours",{}).get("phase","idle"))!="closed" and str(g.get("alderBasin",{}).get("phase","idle"))!="idle"
static func valid(g:Dictionary)->bool:
 var c=g.get("ordinaryHours")
 if not c is Dictionary or c.size()!=fresh().size() or str(c.get("phase","")) not in PHASES:return false
 for k in ["consent","control","return_verified","badge_removed","response_observed","reassigned","rewarded"]:
  if not c.get(k) is bool:return false
 for k in ["records","classified"]:
  if not c.get(k) is Array:return false
  for id in c[k]:
   if id not in RECORDS or c[k].count(id)!=1:return false
 for id in c.classified:
  if not c.records.has(id):return false
 var phase=PHASES.find(c.phase)
 if phase==0:return c==fresh() and not g.get("observations",[]).has(MAREN_RETURNED)
 if not gate(g):return false
 if g.get("observations",[]).has(MAREN_RETURNED) and not (c.phase=="closed" and g.get("alderBasin",{}).get("phase","")=="closed"):return false
 if phase>=2 and c.classified.size()!=3:return false
 if phase<2 and (c.control or c.return_verified or c.consent):return false
 if phase>=3 and not c.control:return false
 if phase>=4 and not (c.return_verified and c.consent):return false
 if phase<4 and (c.badge_removed or c.response_observed):return false
 if c.response_observed and not c.badge_removed:return false
 if phase<5 and c.resolution!="":return false
 if phase>=5 and c.resolution not in ["separation","encounter"]:return false
 if c.resolution=="separation" and not c.response_observed:return false
 if phase==6 and not (c.reassigned and c.rewarded):return false
 if phase<6 and (c.reassigned or c.rewarded):return false
 var b=g.get("battle")
 if b is Dictionary and b.get("ordinary_hours",false) and (phase!=4 or g.get("map")!="orientation" or b.get("enemy",{}).get("id")!=SPECIES or b.get("kind")!="wild"):return false
 return true
static func maren_returned(g:Dictionary)->bool:
 return g.ordinaryHours.phase=="closed" and g.alderBasin.phase=="closed" and g.get("observations",[]).has(MAREN_RETURNED)
static func available(state,id:String)->bool:
 if not gate(state.g):return false
 var c=state.g.ordinaryHours
 if id=="ordinary-start":return state.g.map=="operations" and c.phase=="idle"
 if c.phase=="idle":return false
 if id in ["ordinary-transfer","ordinary-plan","ordinary-access"]:return not c.classified.has(id.trim_prefix("ordinary-"))
 if id=="ordinary-personnel":return c.phase!="closed"
 if id=="ordinary-lab" and c.phase=="closed" and state.g.alderBasin.phase!="idle":return false
 if id=="ordinary-manifestation":return c.phase=="manifested"
 if id=="ordinary-panel" or id=="ordinary-marker":return c.phase in ["ready","controlled","manifested"]
 if id=="ordinary-employee":return (c.phase=="resolved" and state.g.map=="reception") or (maren_returned(state.g) and state.g.map=="reception") or (c.phase in ["ready","controlled","manifested"] and state.g.map=="orientation")
 return true
static func points(state,occupied:Array)->Array:
 var result=[]
 if not gate(state.g):return result
 for raw in STATIONS:
  var p=raw.duplicate(true)
  if p.id=="ordinary-employee" and state.g.ordinaryHours.phase in ["resolved","closed"]:
   p.map="reception";p.x=11;p.y=5
   if state.g.ordinaryHours.phase=="closed" and state.g.map=="reception":
    # The north terminal bank is actual reception furniture, not a new point
    # inserted into the walkway. Choose an unoccupied adjacent work position.
    var terminal_cells=[Vector2i(15,4),Vector2i(14,4),Vector2i(16,4),Vector2i(15,5)]
    var free=terminal_cells.filter(func(q):return state.valid_cell(q,state.map_data()) and state.door_at(q).is_empty() and not occupied.any(func(o):return Vector2i(o.x,o.y)==q))
    if free.is_empty():continue
    p.x=free[0].x;p.y=free[0].y;p.label="MAREN ELLIS / PERSONNEL";p.workstation=true
  if p.map!=state.g.map or not available(state,p.id):continue
  var pos=Vector2i(p.x,p.y)
  if not state.valid_cell(pos,state.map_data()) or not state.door_at(pos).is_empty():continue
  if occupied.any(func(q):return Vector2i(q.x,q.y)==pos):continue
  p.ordinary_hours=true
  if p.id=="ordinary-start" and state.g.ordinaryHours.phase=="closed":p.label="ORDINARY HOURS / FILED"
  result.append(p)
 return result
static func objective(g:Dictionary)->String:
 if not gate(g):return ""
 var c=g.ordinaryHours
 match c.phase:
  "idle":return "Ordinary Hours: find the new assignment folder in Field Operations."
  "collecting":return "Compare the signed transfer (Reception), plan (Operations) and access log (Personnel & Training)."
  "ready":return "Ask Vale at the lab monitor to establish a controlled comparison."
  "controlled":
   if not c.consent and not c.return_verified:return "Obtain Maren's consent and verify the independent return lamp."
   if not c.consent:return "Ask Maren to consent to the reader test."
   if not c.return_verified:return "Verify the independent return lamp."
   return "Use the designation reader's green power control."
  "manifested":
   if not c.badge_removed:return "Ask Maren to set her badge down."
   if not c.response_observed:return "Observe the borrowed threshold after badge removal."
   return "Isolate the reader or stabilize the manifestation in battle."
  "resolved":return "Return to the Personnel desk in Reception to arrange a temporary assignment and preserve the evidence."
  "closed":return "Ordinary Hours filed. Explore the Directorate or rest."
 return ""
static func retreat(c:Dictionary):
 c.phase="controlled";c.return_verified=false;c.consent=false;c.badge_removed=false;c.response_observed=false
static func target_ids(g:Dictionary)->Array:
 var c=g.ordinaryHours
 match c.phase:
  "idle":return ["ordinary-start"]
  "collecting":return RECORDS.filter(func(id):return not c.classified.has(id)).map(func(id):return "ordinary-"+id)
  "ready":return ["ordinary-lab"]
  "controlled":
   var ids=[]
   if not c.consent:ids.append("ordinary-employee")
   if not c.return_verified:ids.append("ordinary-marker")
   return ["ordinary-panel"] if ids.is_empty() else ids
  "manifested":return ["ordinary-manifestation","ordinary-employee"] if not c.badge_removed else ["ordinary-manifestation"]
  "resolved":return ["ordinary-personnel"]
 return []
static func guide(state)->Array:
 var ids=target_ids(state.g);var result=[]
 for p in state.field_points():
  if p.id in ids:result.append({"id":p.id,"target":Vector2i(p.x,p.y),"label":p.label,"kind":"point","optional":false})
 if not result.is_empty():return result
 var maps=["reception","orientation","lab","operations"]
 var at=maps.find(state.g.map)
 if at<0:return []
 var targets=STATIONS.filter(func(p):return p.id in ids)
 if targets.is_empty():return []
 targets.sort_custom(func(a,b):return absi(maps.find(a.map)-at)<absi(maps.find(b.map)-at))
 var to=maps.find(targets[0].map)
 if to==at:return []
 var goal=maps[at+(1 if to>at else -1)]
 for d in state.map_data().doors:
  if d.to==goal and state.door_open(d):result.append({"id":goal,"target":Vector2i(d.x,d.y),"label":state.data.maps[goal].name,"kind":"exit","optional":false})
 return result
