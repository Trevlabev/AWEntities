extends RefCounted
# LOCUS II content projection. State.gd owns all durable observations,
# transaction/save/rollback, battle, navigation, and choices.
const MAPS=["relay_approach","relay_woods","relay_studio","relay_archive","relay_chamber","relay_assembly","relay06_threshold","relay_interior"]
const PREFIX="chapter2-voice-"
const DATA="res://data/memetic-domain.json"
static var _data:Dictionary={}
static func content()->Dictionary:
 if _data.is_empty():_data=JSON.parse_string(FileAccess.get_file_as_string(DATA))
 return _data
static func spec_for_map(map_id:String)->Dictionary:
 for row in content().get("stages",[]):
  if row.map==map_id:return row
 return {}
static func spec_for_point(id:String)->Dictionary:
 for row in content().get("stages",[]):
  if id in row.points:return row
 return {}
static func admitted(g:Dictionary)->bool:
 return g.get("deadAirChapter",{}).get("phase","")=="closed" and g.get("deadAirChapter",{}).get("relay",{}).get("phase","") in ["verified","resolved","closed"]
static func completed(g:Dictionary,row:Dictionary)->bool:
 return g.get("observations",[]).has(row.receipts[2])
static func available(g:Dictionary,id:String)->bool:
 if not admitted(g):return false
 var row=spec_for_point(id)
 return not row.is_empty() and g.get("map","")==row.map
static func valid(g:Dictionary)->bool:
 for row in content().get("stages",[]):
  var any_read=row.receipts.any(func(k):return g.observations.has(k))
  if any_read and (not admitted(g) or not g.visited.has(row.map)):return false
  if completed(g,row) and (not g.observations.has(row.receipts[0]) or not g.observations.has(row.receipts[1])):return false
 if g.get("map","") in MAPS and not admitted(g):return false
 return true
static func offer(g:Dictionary,id:String)->Dictionary:
 if not available(g,id):return {}
 var row=spec_for_point(id);var index=row.points.find(id)
 var obs=g.observations
 var text="";var options:Array=[]
 if index<2:
  text=row.readings[index]
  if not obs.has(row.receipts[index]):options.append(["RECORD WHAT YOU OBSERVED","memetic_read"])
  else:text+="\n\nOriginal observation preserved."
 elif completed(g,row):
  text=row.settled+"\n\nVerified relation retained on return."
 elif not obs.has(row.receipts[0]) or not obs.has(row.receipts[1]):
  text=row.objective+" The two independent observations are required before choosing an intervention."
 else:
  text="What follows from the two independent observations? Choose an intervention. The environment may respond differently depending on what you do."
  options=[[row.correct_short,"memetic_commit"],[row.wrong_short,"memetic_wrong"]] if MAPS.find(g.map)%2==0 else [[row.wrong_short,"memetic_wrong"],[row.correct_short,"memetic_commit"]]
 return {"kind":"chapter2Case","id":id,"speaker":row.title.to_upper(),"role":"","message":text,"options":options}
static func objective(g:Dictionary)->String:
 var row=spec_for_map(str(g.get("map","")))
 if row.is_empty():
  return "Follow the known road through Listening Gorge. The old relay is not the source."
 if completed(g,row):
  if row.next=="relay_gorge":return "Cross the manifested bridge to the Signal Locus."
  var next=spec_for_map(row.next)
  return "The relation is stable. Continue to "+str(next.get("title","the next passage"))+"."
 if not g.observations.has(row.receipts[0]) or not g.observations.has(row.receipts[1]):
  return row.objective
 return "Use the two observed records to test the relation."
static func guide(state)->Array:
 var row=spec_for_map(str(state.g.map));var out:Array=[]
 if row.is_empty():
  if state.g.map=="switchback_village" and admitted(state.g):
   for d in state.map_data().doors:
    if d.to==MAPS[0] and state.door_open(d):out.append({"id":d.to,"target":Vector2i(d.x,d.y),"label":d.label,"kind":"exit","optional":false})
  return out
 if completed(state.g,row):
  for d in state.map_data().doors:
   if d.to==row.next and state.door_open(d):out.append({"id":d.to,"target":Vector2i(d.x,d.y),"label":d.label,"kind":"exit","optional":false})
  return out
 var missing=[]
 for i in range(2):
  if not state.g.observations.has(row.receipts[i]):missing.append(row.points[i])
 if missing.is_empty():missing=[row.points[2]]
 for p in state.field_points():
  if p.id in missing:out.append({"id":p.id,"target":Vector2i(p.x,p.y),"label":p.label,"kind":"point","optional":false})
 return out
