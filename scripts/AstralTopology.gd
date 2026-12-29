extends RefCounted
# A pure admission and presentation resolver. State.gd is the sole writer.
const ReturnSpine=preload("res://scripts/ReturnSpine.gd")
const MAPS=["astral_archive","astral_gallery","astral_tribunal"]
const BRIDGE=[Vector2i(15,12),Vector2i(16,12),Vector2i(17,12),Vector2i(18,12)]
const ARCHIVE_READINGS=["archive-origin","archive-substituted"]
const GALLERY_READINGS=["gallery-near","gallery-far"]
const TRIBUNAL_READINGS=["tribunal-voice","tribunal-left","tribunal-right"]
const WITNESS_STEPS=["reflection","relation"]
static func fresh(enable:bool=true)->Dictionary:
 return {"enabled":enable,"archive":null,"gallery":null,"tribunal":null,"guardian_steps":[]}
static func active(c:Dictionary)->bool:
 var d=c.get("astralTopology",{})
 return d is Dictionary and c.get("returnSpine") is Dictionary and c.get("liminalChapter") is Dictionary and c.get("flags") is Dictionary and c.get("traversal") is Dictionary and d.get("enabled",false)==true and ReturnSpine.causal(c) and c.get("returnSpine",{}).get("ruptured",false)
static func observed(c:Dictionary,ids:Array)->bool:
 var o=c.get("observations",[])
 return o is Array and ids.all(func(k):return o.has(k))
static func archive_open(c:Dictionary)->bool:
 var f=c.get("flags",{});return active(c) and f.get("astralWest",false) and f.get("astralEast",false) and c.liminalChapter.lens and c.get("traversal",{}).has("astral-fold")
static func gallery_open(c:Dictionary)->bool:return active(c) and c.astralTopology.archive=="substituted"
static func tribunal_open(c:Dictionary)->bool:return gallery_open(c) and c.astralTopology.gallery=="convergent" and observed(c,["gallery-echo"])
static func guardian_open(c:Dictionary)->bool:return tribunal_open(c) and c.astralTopology.tribunal=="both"
static func extra_cell(c:Dictionary,map_id:String,pos:Vector2i)->bool:
 return map_id=="astral_gallery" and active(c) and c.astralTopology.get("gallery")=="convergent" and BRIDGE.has(pos)
static func visible_door(c:Dictionary,map_id:String,d:Dictionary)->bool:
 if d.get("created_with","")=="liminal-ii-astral":return active(c)
 if active(c) and ((map_id=="astral" and d.to=="astral_vault") or (map_id=="astral_vault" and d.to=="astral")):return false
 return true
static func valid(c:Dictionary)->bool:
 var d=c.get("astralTopology");var visited=c.get("visited",[])
 if not d is Dictionary or d.size()!=5 or not d.get("enabled") is bool or not d.get("guardian_steps") is Array or not visited is Array:return false
 if d.get("archive") not in [null,"substituted"] or d.get("gallery") not in [null,"convergent"] or d.get("tribunal") not in [null,"both"]:return false
 if d.guardian_steps.size()>2 or d.guardian_steps!=WITNESS_STEPS.slice(0,d.guardian_steps.size()):return false
 if not active(c):
  return d.archive==null and d.gallery==null and d.tribunal==null and d.guardian_steps.is_empty() and not MAPS.has(c.get("map")) and not visited.any(func(v):return MAPS.has(v))
 if ARCHIVE_READINGS.any(func(id):return observed(c,[id])) and not visited.has("astral_archive"):return false
 if GALLERY_READINGS.any(func(id):return observed(c,[id])) and not visited.has("astral_gallery"):return false
 if TRIBUNAL_READINGS.any(func(id):return observed(c,[id])) and not visited.has("astral_tribunal"):return false
 if visited.has("astral_archive") and not archive_open(c):return false
 if d.archive!=null and (not visited.has("astral_archive") or not observed(c,ARCHIVE_READINGS)):return false
 if visited.has("astral_gallery") and not gallery_open(c):return false
 if d.gallery!=null and (not visited.has("astral_gallery") or not observed(c,GALLERY_READINGS)):return false
 if observed(c,["gallery-echo"]) and d.gallery==null:return false
 if visited.has("astral_tribunal") and not tribunal_open(c):return false
 if d.tribunal!=null and (not visited.has("astral_tribunal") or not observed(c,TRIBUNAL_READINGS)):return false
 if not d.guardian_steps.is_empty() and not guardian_open(c):return false
 var solved=c.get("liminalChapter",{}).get("guardian")
 if d.guardian_steps.size()==2 and solved!="stabilize":return false
 if d.guardian_steps.size()==1 and solved!=null:return false
 if solved!=null and (not guardian_open(c) or not visited.has("astral_tribunal")):return false
 if c.flags.get("astralFiled",false) and solved==null:return false
 for m in MAPS:
  if c.get("map")==m and not visited.has(m):return false
 return true
static func puzzle(c:Dictionary,kind:String)->Dictionary:
 var a=c.astralTopology
 match kind:
  "archive":
   if a.archive!=null:return {}
   return {"kind":"archive","title":"ARCHIVE / CORRELATE THE RECORDS","prompt":"Both tablets carry departure J-00. The first says Compatibility Lab; the second says Platform III, 11:17. What actually changed?","choices":[["two","Two unrelated departures"],["substituted","One departure, a substituted destination"]],"asset":"astral-position-archive"}
  "gallery":
   if a.gallery!=null:return {}
   return {"kind":"gallery","title":"GALLERY / ALIGN THE REFLECTIONS","prompt":"Two angles show the same image. Near marks the left edge; far marks the right edge. How can both edges form the missing span?","choices":[["apart","Keep the two angles isolated"],["convergent","Converge near and far on one plane"]],"asset":"astral-lens-near"}
  "tribunal":
   if a.tribunal!=null:return {}
   return {"kind":"tribunal","title":"THE UNCOUNTED / AN INDEPENDENT ROUTE","prompt":"The voice insists one record must be surrendered. The origin and destination markers remain separate and intact. Which relation should we hold?","choices":[["erase","Erase the original departure"],["both","Keep both positions; reject the false choice"]],"asset":"astral-witness-pillar"}
  "guardian":
   if a.guardian_steps.size()>=2:return {}
   var i=a.guardian_steps.size()
   return {"kind":"guardian","title":"PHANTAXIS / PREPARED INTERVENTION","prompt":["The angle moves the reflection, not June. Which signal should your partner match?","The two plates hold both positions. What must remain as the aperture closes?"][i],"choices":[[["force","Force the reflected image to move"],["reflection","Match the stable body, not its reflection"]],[["relation","Keep both relations; let the guardian withdraw"],["erase","Collapse one recorded position"]]][i],"asset":"AWE-110-front"}
 return {}
static func objectives(c:Dictionary)->Dictionary:
 if not active(c):return {}
 var a=c.astralTopology;var m=str(c.map);var obs=c.observations
 if m=="astral" and archive_open(c):
  return {"ids":[],"exits":["astral_archive"],"optional":[],"optional_exits":[],"text":"The two plinths agree. Walk through the Archive gateway at the east end of the northern terrace."}
 if m=="astral_archive":
  if a.archive!=null:return {"ids":[],"exits":["astral_gallery"],"optional":["archive-repeat"],"optional_exits":["astral"],"text":"The destination was substituted. Cross north into the Observation Gallery."}
  var missing=ARCHIVE_READINGS.filter(func(id):return not obs.has(id))
  return {"ids":["archive-correlator"] if missing.is_empty() else missing,"exits":[],"optional":["archive-repeat"],"optional_exits":["astral"],"text":"Compare both independent return records (west and east decks)." if not missing.is_empty() else "Use the correlation desk on the central terrace to reconcile the two records."}
 if m=="astral_gallery":
  if tribunal_open(c):return {"ids":[],"exits":["astral_tribunal"],"optional":["gallery-extra"],"optional_exits":["astral_archive"],"text":"The image is a retained observation, not June. Continue through the north-eastern gate."}
  if a.gallery!=null:return {"ids":["gallery-echo"],"exits":[],"optional":["gallery-extra"],"optional_exits":["astral_archive"],"text":"The span is real. Walk across it to examine June’s image on the far terrace."}
  var missing=GALLERY_READINGS.filter(func(id):return not obs.has(id))
  return {"ids":["gallery-alignment"] if missing.is_empty() else missing,"exits":[],"optional":[],"optional_exits":["astral_archive"],"text":"Inspect both near and far lenses; the left and right markers refer to the same image." if not missing.is_empty() else "At Convergence Control, align the two observed edges to reveal the missing span."}
 if m=="astral_tribunal":
  if c.liminalChapter.guardian!=null:return {"ids":[],"exits":["astral_vault"],"optional":[],"optional_exits":["astral_gallery"],"text":"The guardian withdrew. The Heart is north; recover June’s destination and the instrument."}
  if a.tribunal!=null:return {"ids":["tribunal-guardian"],"exits":[],"optional":[],"optional_exits":["astral_gallery"],"text":"Approach Phantaxis. Stabilize its reflection with your prepared evidence, or confront it."}
  if not obs.has("tribunal-voice"):return {"ids":["tribunal-voice"],"exits":[],"optional":[],"optional_exits":["astral_gallery"],"text":"Approach the voice at the entrance to the Tribunal."}
  var missing=TRIBUNAL_READINGS.filter(func(id):return not obs.has(id))
  return {"ids":["tribunal-choice"] if missing.is_empty() else missing,"exits":[],"optional":[],"optional_exits":["astral_gallery"],"text":"Compare the western origin marker and eastern destination marker before answering the voice." if not missing.is_empty() else "Use the central plinth to answer the voice with the two records."}
 return {}
