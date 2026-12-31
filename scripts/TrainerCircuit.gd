extends RefCounted
# Authored supervised encounters; State alone owns starter choice, completion,
# battle queue and committed rewards. No independent trainer progression clock.
const TRIALS=[
 {"id":"vale_early","role":"vale","map":"lab","point":"training","stage":0,"level":6,"partners":[],"title":"FIRST HYPOTHESIS","line":"I picked the last compatible partner! And I’ve been trying to work out what it does when I’m not directing it. Do you want to try a proper match with us? We can stop whenever we need to."},
 {"id":"vale_astral","role":"vale","map":"lab","point":"training","stage":1,"level":9,"partners":[["AWE-016",8]],"title":"INDEPENDENT RESPONSE","line":"Oh! My partner learned something in the Astral readings. I want to see whether the response survives a real interruption. Would you help me test it? No calibration script this time."},
 {"id":"rhea_return","role":"rhea","map":"operations","point":"rhea-closing","stage":1,"level":11,"partners":[["AWE-038",10],["AWE-029",10]],"title":"AFTER THE RETURN","line":"You got June home. I've been training the others while we waited. If you're up for it, let's see how far we've both come. No score matters as much as getting each other home."},
 {"id":"vale_alder","role":"vale","map":"lab","point":"training","stage":2,"level":14,"partners":[["AWE-017",13],["AWE-023",12]],"title":"TWO VALID READINGS","line":"I found a way to interrupt the same technique by changing the reference instead of the target. It needs another independent team. Oh, and mine has been growing! Would you try it with me?"},
 {"id":"rhea_relay","role":"rhea","map":"operations","point":"rhea-closing","stage":2,"level":15,"partners":[["AWE-038",14],["AWE-030",14],["AWE-032",13]],"title":"BEYOND THE FORECAST","line":"Relay 06 taught me something: don't let anyone tell you what your partner will do next. We trained for that. Show us what you learned."}
]
static func profile(id:String)->Dictionary:
 for row in TRIALS:
  if row.id==id:return row
 return {}
static func starter_root(data:Dictionary,id:String)->String:
 if not data.entities.has(id):return ""
 var family=str(data.entities[id].family)
 for starter in data.starters:
  if str(data.entities[starter].family)==family:return starter
 return ""
static func assignment(g:Dictionary,data:Dictionary)->Dictionary:
 var first=str(g.get("starterPartner",""))
 if first not in data.starters:
  var ordered=(g.get("party",[])+g.get("reserve",[])).duplicate()
  ordered.sort_custom(func(a,b):return str(a.get("specimen_id",""))<str(b.get("specimen_id","")))
  for u in ordered:
   first=starter_root(data,str(u.get("id","")))
   if not first.is_empty():break
 if first not in data.starters:return {}
 var rival=str(g.get("rivalPartner",""))
 if rival not in data.starters or rival==first:rival=data.starters[(data.starters.find(first)+1)%data.starters.size()]
 var third=data.starters.filter(func(id):return id!=first and id!=rival)
 if third.size()!=1:return {}
 return {"player":first,"rhea":rival,"vale":third[0]}
static func gate(g:Dictionary,id:String)->bool:
 if not g.flags.get("rival",false):return false
 if id=="vale_early":return g.flags.get("training",false)
 if not g.flags.get("deployed",false):return false
 match id:
  "vale_astral":return g.get("returnSpine",{}).get("returned",false) or g.flags.get("darkReunited",false)
  "rhea_return":return g.flags.get("darkReunited",false) and g.get("liminalChapter",{}).get("debrief",false)
  "vale_alder":return g.get("alderBasin",{}).get("phase","idle")=="closed"
  "rhea_relay":return g.get("deadAirChapter",{}).get("relay",{}).get("phase","idle")=="closed"
 return false
static func latest(g:Dictionary,role:String)->Dictionary:
 var found={}
 for row in TRIALS:
  if row.role==role and gate(g,row.id):found=row
 if found.is_empty() or g.flags.get("trainer_"+found.id,false):return {}
 return found
static func offer(state,point:String)->Dictionary:
 if state.g.battle!=null or state.direct_exposure_active() or not state.nearby(point):return {}
 var role="vale" if point=="training" else "rhea" if point=="rhea-closing" else ""
 if role.is_empty():return {}
 var row=latest(state.g,role)
 if row.is_empty() or state.g.map!=row.map or point!=row.point:return {}
 if assignment(state.g,state.data).is_empty():return {}
 return row.duplicate(true)
static func roster(state,row:Dictionary)->Array:
 return roster_for(state.g,state.data,row)
static func roster_for(g:Dictionary,data:Dictionary,row:Dictionary)->Array:
 var a=assignment(g,data)
 if a.is_empty():return []
 var root=str(a[row.role]);var family=preload("res://scripts/EntityProgression.gd").family(data,root)
 if family.is_empty() or family.forms.size()<=int(row.stage):return []
 var result=[[family.forms[int(row.stage)],int(row.level)]]
 result.append_array(row.partners)
 return result
static func owner(b:Dictionary)->String:
 var row=profile(str(b.get("trainer_trial","")))
 return "Vale" if row.get("role","")=="vale" else "Rhea"

static func claim_plan(state,role:String)->Dictionary:
 if state.g.map!="lab" or role not in ["vale","rhea"]:return {}
 var a=assignment(state.g,state.data)
 if a.is_empty():return {}
 var station="training" if role=="vale" else "rival"
 var origin=Vector2i(-1,-1);var pod=Vector2i(-1,-1)
 for p in state.map_data().points:
  if p.id==station:origin=Vector2i(p.x,p.y)
  if p.get("entity","")==a[role] and p.kind=="pod":pod=Vector2i(p.x,p.y)
 if pod.x<0 or origin.x<0:return {}
 var blocked=state.navigation_point_index()
 for delta in [Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP]:
  var target=pod+delta
  if target==state.position() or blocked.has(target) or not state.valid_cell(target,state.map_data()) or not state.door_at(target).is_empty():continue
  var route=state.DirectorateContinuity.walk_route(state,origin,target)
  var back=state.DirectorateContinuity.walk_route(state,target,origin)
  if not route.is_empty() and not back.is_empty():return {"role":role,"point":station,"species":a[role],"origin":origin,"pod":pod,"target":target,"path":route,"back":back}
 return {}
static func visible_partner(g:Dictionary,data:Dictionary,role:String)->String:
 var a=assignment(g,data)
 if a.is_empty() or role not in ["vale","rhea"]:return ""
 var stage=0
 for row in TRIALS:
  if row.role==role and gate(g,row.id):stage=maxi(stage,int(row.stage))
 var family=preload("res://scripts/EntityProgression.gd").family(data,str(a[role]))
 return str(family.forms[mini(stage,family.forms.size()-1)]) if not family.is_empty() else str(a[role])
