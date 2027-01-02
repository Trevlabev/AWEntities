extends RefCounted
# Additional ordinary-world route and actual witness content. The existing
# AlderBasin state remains sole authority for consent, evidence and guardian.
const MAPS=["alder_square","alder_trail"]
const POINTS=["alder-square-report","alder-square-theo","alder-square-lena","alder-square-rest","alder-trail-a","alder-trail-b","alder-trail-test"]
const RECEIPTS=["alder_square_report","alder_square_commit","alder_trail_a","alder_trail_b","alder_trail_commit"]
static func available(g:Dictionary,id:String)->bool:
 if id not in POINTS:return false
 var p=g.get("alderBasin",{}).get("phase","idle")
 if p in ["idle","accepted"]:return false
 return (g.map=="alder_square" and id.begins_with("alder-square-")) or (g.map=="alder_trail" and p in ["surveying","resolved","closed"] and id.begins_with("alder-trail-"))
static func valid(g:Dictionary)->bool:
 var o=g.observations
 if o.has("alder_square_commit") and not o.has("alder_square_report"):return false
 if o.has("alder_trail_commit") and (not o.has("alder_trail_a") or not o.has("alder_trail_b")):return false
 for rid in RECEIPTS:
  if o.has(rid) and not g.visited.has("alder_square" if rid.begins_with("alder_square") else "alder_trail"):return false
 return true
static func offer(g:Dictionary,id:String)->Dictionary:
 if not available(g,id):return {}
 var o=g.observations
 var speaker="FIELD RECORD";var role="";var text="";var options=[]
 match id:
  "alder-square-report":
   text="Two dispatch orders were printed on the same machine within a minute. Both send municipal staff to the same address, but the attached parcel maps place it on opposite sides of Orchard Lane. The names have been removed; the locations are independently verifiable."
   if not o.has("alder_square_report"):options=[["RECORD BOTH PARCEL MAPS","region_record"]]
   else:text+="\n\nBoth original maps preserved."
  "alder-square-theo":
   speaker="THEO BELL";role="theo"
   if not o.has("alder_square_report"):text="Look at the two dispatch maps on the board first. I can show you the actual road; I don’t know what the printer thinks it is."
   elif not o.has("alder_square_commit"):text="I've been surveying here for years. I know which lot that address belongs to. Both work orders came from the same county office. They're not just sending people to the wrong street. Some people are seeing the houses that the maps describe.";options=[["ASK WHERE THIS FIRST HAPPENED","region_commit"]]
   elif g.alderBasin.phase=="closed":text="Elsie has her property and her mail again. The crews know which road to use. I’ve kept both dispatch orders, though; the second parcel edge is still in the ground."
   else:text="Elsie was the first person to report it. Orchard Lane is east of here. She'll tell you what changed before we arrived."
  "alder-square-lena":
   speaker="LENA ORTIZ";role="lena";text="I keep copies for residents when addresses and reports disagree. I've also got a recording from the county relay that shouldn't exist. I don't have enough to show you yet, but I will call if it happens again."
   if g.deadAirChapter.phase=="closed":
    text="The old relay is quiet now. I keep the original with the county records and the separate copy in my own custody. Everyone in Switchback deserves an independent warning if the gorge floods."
    if g.deadAirChapter.relay.phase=="closed":text="The people in Switchback have their own observations of the flood warning now. I still keep both recordings; what happened to the relay matters even when the valley is quiet."
   elif g.deadAirChapter.phase not in ["idle","accepted"]:text="I left the original at the ridge. Meet me there when you’re ready; I'm not asking the council to explain it before we've listened ourselves."
   else:options=[["ASK WHAT THE COUNTY IS DOING","region_talk"]]
  "alder-square-rest":
   text="A sheltered public bench. Recover here without disturbing the active investigation.";options=[["RECOVER PARTY","region_rest"]]
  "alder-trail-a":
   text="The independent survey stake is set into old bedrock. Its engraved number and Theo's paper survey agree. The trail from here still leads to the orchard."
   if not o.has("alder_trail_a"):options=[["RECORD ORIGINAL MARKER","region_record"]]
  "alder-trail-b":
   text="A second concrete edge sits in the undergrowth; roots emerge from a straight seam where none were planted. It agrees with the duplicated parcel map, not the old stake."
   if not o.has("alder_trail_b"):options=[["RECORD DISPLACED EDGE","region_record"]]
  "alder-trail-test":
   if o.has("alder_trail_commit"):text="Original marker held. The old orange-ribbon survey stakes identify the verified approach to the orchard. The displaced edge remains physical."
   elif o.has("alder_trail_a") and o.has("alder_trail_b"):
    text="Theo’s survey instrument gives two incompatible positions. The old ribbon-marked stakes agree with bedrock; the new edge agrees with the duplicated parcel map. Which reference should guide the team?"
    options=[["FOLLOW THE NEW CONCRETE EDGE","region_wrong"],["USE THE ORIGINAL SURVEY STAKE","region_commit"]]
   else:text="Compare the original stake and displaced edge before choosing the route."
 return {"kind":"alderCase","id":id,"speaker":speaker,"role":role,"message":text,"options":options}
static func objective(g:Dictionary)->String:
 var o=g.observations
 if g.map=="alder_square":
  if g.alderBasin.phase=="closed":return "Visit the village, return to Orchard Lane, or head back to the Directorate."
  if not o.has("alder_square_report"):return "Inspect the county’s two dispatch maps beside the post office."
  if not o.has("alder_square_commit"):return "Speak to Theo about the physical address discrepancy."
  return "Follow Orchard Lane to Elsie Hudson."
 if g.map=="alder_trail":
  if g.alderBasin.phase in ["resolved","closed"]:return "Return along the independently measured route to Orchard Lane."
  if not o.has("alder_trail_a") or not o.has("alder_trail_b"):return "Compare the survey stake and the displaced concrete boundary."
  if not o.has("alder_trail_commit"):return "Test which boundary maintains the stable route."
  return "Follow the stable boundary to the old orchard."
 return ""
static func guide(state)->Array:
 var g=state.g;var o=g.observations
 var ids=[];var dest=""
 if g.map=="alder_square":
  if g.alderBasin.phase=="closed":return []
  if not o.has("alder_square_report"):ids=["alder-square-report"]
  elif not o.has("alder_square_commit"):ids=["alder-square-theo"]
  else:dest="alder_town"
 elif g.map=="alder_trail":
  if g.alderBasin.phase in ["resolved","closed"]:dest="alder_town"
  else:
   if not o.has("alder_trail_a"):ids.append("alder-trail-a")
   if not o.has("alder_trail_b"):ids.append("alder-trail-b")
   if ids.is_empty():
    if not o.has("alder_trail_commit"):ids=["alder-trail-test"]
    else:dest="alder_habitat"
 var out=[]
 for p in state.field_points():
  if p.id in ids:out.append({"id":p.id,"target":Vector2i(p.x,p.y),"label":p.label,"kind":"point","optional":false})
 for d in state.map_data().doors:
  if d.to==dest and state.door_open(d):out.append({"id":dest,"target":Vector2i(d.x,d.y),"label":d.label,"kind":"exit","optional":false})
 return out
