extends RefCounted
# Pure validation for the unique story artifact and irreversible scene transitions.
# Existing Liminal and flags remain the canonical quest/outcome authority.
const DirectExposure=preload("res://scripts/DirectExposure.gd")
const STAGES=["none","recovered","examined","socketed","bound","ready"]
static func fresh(enabled:bool=true)->Dictionary:
 return {"causal":enabled,"ruptured":false,"artifact":"none","returned":false,"dark_exit":false,"future":false,"ritual_receipt":[],"carrier_steps":[]}
static func causal(c:Dictionary)->bool:
 return bool(c.get("returnSpine",{}).get("causal",false)) and bool(c.get("liminalChapter",{}).get("sequence",false)) and c.get("orientationDebrief")!=null
static func valid(c:Dictionary)->bool:
 var r=c.get("returnSpine")
 if not r is Dictionary or r.size()!=8 or not r.get("artifact") in STAGES:return false
 if not r.get("ritual_receipt") is Array or not r.get("carrier_steps") is Array:return false
 for k in ["causal","ruptured","returned","dark_exit","future"]:
  if not r.get(k) is bool:return false
 if not causal(c):
  return not r.ruptured and r.artifact=="none" and not r.returned and not r.dark_exit and not r.future and r.ritual_receipt.is_empty() and r.carrier_steps.is_empty()
 var f=c.get("flags",{});var l=c.get("liminalChapter",{})
 var expected=["letter","recording","refuge"]
 if r.carrier_steps.size()>3 or r.carrier_steps!=expected.slice(0,r.carrier_steps.size()):return false
 if not r.carrier_steps.is_empty():
  if c.get("attachmentTrial")!="filed" or c.get("recordingTrial",{}).get("stage")!="filed" or c.get("antechamber")!="filed" or not f.get("spoke",false):return false
  for id in ["interview-inez-letter","interview-inez-future","interview-cal-signal","interview-cal-silence"]:
   if not c.observations.has(id):return false
  if r.carrier_steps.size()==3 and (not f.get("boss",false) or not f.get("carrierSeparated",false)):return false
  if r.carrier_steps.size()<3 and f.get("boss",false):return false
 # Old fixtures and beta saves retain their existing authority until an actual rupture.
 if r.ruptured and (not l.get("hook",false) or not f.get("astralAccess",false) or not f.get("certification",false) or not c.visited.has("astral_approach")):return false
 if r.artifact!="none" and (not r.ruptured or not f.get("astralFiled",false) or not c.visited.has("astral_vault")):return false
 if r.ruptured and f.get("astralFiled",false) != (r.artifact!="none"):return false
 if r.returned and (r.artifact=="none" or not c.visited.has("lab")):return false
 if r.artifact in ["bound","ready"]:
  var receipt=DirectExposure.replay({"site":"lab:return-switch","actions":r.ritual_receipt})
  if receipt.is_empty() or receipt.status!="bound":return false
 elif not r.ritual_receipt.is_empty():return false
 if r.artifact in ["examined","socketed","bound","ready"] and (not r.returned or not l.get("astral_return",false)):return false
 if r.ruptured and f.get("darkAccess",false) and r.artifact!="ready":return false
 if r.dark_exit and (not r.returned or not f.get("darkFiled",false) or not c.visited.has("operations")):return false
 if r.ruptured and f.get("darkReunited",false) and not r.dark_exit:return false
 if r.future and not l.get("debrief",false):return false
 return true
