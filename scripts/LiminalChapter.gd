extends RefCounted
# Native presentation/admission helpers only. State owns every commit.
static func fresh()->Dictionary:
 return {"schema":1,"sequence":true,"mara":false,"hook":false,"astral_return":false,"debrief":false,"lens":false,"guardian":null,"loop":0,"lost":false}
static func legacy()->Dictionary:
 var r=fresh();r.sequence=false;return r
static func strict(c:Dictionary)->bool:
 return bool(c.get("liminalChapter",{}).get("sequence",false)) and c.get("orientationDebrief")!=null
static func valid(c:Dictionary)->bool:
 var r=c.get("liminalChapter")
 if not r is Dictionary or r.size()!=10 or r.get("schema") not in [1,1.0]:return false
 for k in ["sequence","mara","hook","astral_return","debrief","lens","lost"]:
  if not r.get(k) is bool:return false
 if r.get("guardian") not in [null,"stabilize","defeat"]:return false
 if not (r.get("loop") is int or r.get("loop") is float) or r.loop!=int(r.loop) or r.loop<0 or r.loop>3:return false
 r.loop=int(r.loop)
 var f=c.get("flags",{})
 if r.mara and not f.get("resolved",false):return false
 if r.hook and (not f.get("certification",false) or c.get("closingChoice")==null):return false
 if r.astral_return and not f.get("astralFiled",false):return false
 if r.debrief and (not f.get("darkReunited",false) or not f.get("certification",false) or not r.hook):return false
 if r.lens and (not f.get("astralAccess",false) or not c.get("traversal",{}).has("astral-fold") or not c.visited.has("astral")):return false
 if r.guardian!=null and (not r.lens or not f.get("astralWest",false) or not f.get("astralEast",false)):return false
 if r.loop>0 and (not f.get("darkPhone",false) or not f.get("darkTicket",false) or not c.visited.has("dark_street")):return false
 if r.lost and (r.loop!=3 or not c.visited.has("dark_lost_property")):return false
 if strict(c):
  if f.get("certification",false) and not r.mara:return false
  if f.get("astralAccess",false) and not r.hook:return false
  if f.get("astralFiled",false) and r.guardian==null:return false
  if f.get("darkAccess",false) and not r.astral_return:return false
  if f.get("darkFiled",false) and not r.lost:return false
 return true
static func witnesses(c:Dictionary)->Dictionary:
 var obs=c.get("observations",[])
 return {"inez":obs.has("interview-inez-letter") and obs.has("interview-inez-future"),"cal":obs.has("interview-cal-signal") and obs.has("interview-cal-silence")}
static func realm_allowed(c:Dictionary,id:String)->bool:
 if not strict(c):return true
 var r=c.liminalChapter
 return r.hook if id=="astral" else r.hook and r.astral_return and c.flags.get("astralFiled",false) if id=="dark" else false
