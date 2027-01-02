extends RefCounted
# LOCUS II content projection. State.gd owns all durable observations,
# transaction/save/rollback, battle, navigation, and choices.
const MAPS=["relay_approach","relay_woods","relay_studio","relay_archive","relay_chamber","relay_assembly","relay06_threshold","relay_interior"]
const PREFIX="chapter2-voice-"
const EXPERIMENTS=["studio","archive","chamber"]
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
static func trial_keys(row:Dictionary)->Array:
 if row.id=="studio":return ["memetic_trial_studio_spoken","memetic_trial_studio_verified"]
 if row.id in ["archive","chamber"]:return ["memetic_trial_"+row.id+"_0","memetic_trial_"+row.id+"_1"]
 return []
static func ready(g:Dictionary,row:Dictionary)->bool:
 return g.observations.has(row.receipts[0]) and g.observations.has(row.receipts[1])
static func trial_complete(g:Dictionary,row:Dictionary)->bool:
 return trial_keys(row).all(func(k):return g.observations.has(k))
static func trial_receipt(row:Dictionary,index:int,action:String)->String:
 var keys=trial_keys(row)
 if keys.is_empty():return ""
 if row.id=="studio":
  if index==2 and action=="memetic_speak_dark":return keys[0]
  if index==1 and action=="memetic_verify_transcript":return keys[1]
 elif index<2 and action==("memetic_seal_tape" if row.id=="archive" else "memetic_isolate_receiver"):return keys[index]
 return ""
static func trial_message(row:Dictionary,index:int,action:String)->String:
 if row.id=="studio":
  if action=="memetic_speak_dark":return "You say, ‘The lamp stays dark.’ The reel begins turning without power. Read the independent transcript, not the prediction at the microphone."
  return "The independent paper now reads: ‘The lamp stayed dark.’ The earlier prediction is still intact on the other sheet."
 if row.id=="archive":return ("Tape A" if index==0 else "Tape B")+" is sealed with its original ending and source intact. The second outcome cannot overwrite it."
 return ("Left" if index==0 else "Right")+" receiver freed from the shared signal. Its own rhythm remains audible."
static func trial_target(g:Dictionary,row:Dictionary)->Array:
 if row.id not in EXPERIMENTS or trial_complete(g,row):return [row.points[2]]
 var keys=trial_keys(row)
 if row.id=="studio":return [row.points[1] if g.observations.has(keys[0]) else row.points[2]]
 var out=[]
 for i in range(2):
  if not g.observations.has(keys[i]):out.append(row.points[i])
 return out
static func trial_objective(g:Dictionary,row:Dictionary)->String:
 if trial_complete(g,row):return "Use the final marked control to open the route."
 if row.id=="studio":
  return "Check the independent transcript beside the unlit lamp." if g.observations.has(trial_keys(row)[0]) else "Speak a sentence that contradicts the printed prediction at the microphone."
 if row.id=="archive":return "Seal the two original reels separately; bring both records to the archive terminal."
 return "Disconnect the shared timing reference at both receivers. Their individual rhythms must survive."
static func valid(g:Dictionary)->bool:
 for row in content().get("stages",[]):
  var any_read=row.receipts.any(func(k):return g.observations.has(k))
  if any_read and (not admitted(g) or not g.visited.has(row.map)):return false
  if completed(g,row) and not ready(g,row):return false
  var keys=trial_keys(row)
  if keys.any(func(k):return g.observations.count(k)>1):return false
  if keys.any(func(k):return g.observations.has(k)):
   if not admitted(g) or not g.visited.has(row.map) or not ready(g,row):return false
   if row.id=="studio" and g.observations.has(keys[1]) and not g.observations.has(keys[0]):return false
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
  if row.id in EXPERIMENTS and ready(g,row) and not completed(g,row):
   var keys=trial_keys(row)
   if row.id=="studio" and index==1 and obs.has(keys[0]):
    text="The lamp remains dark. The original prediction says ‘The lamp is on.’ Below it, a new independent line reads ‘The lamp stayed dark.’"
    if not obs.has(keys[1]):options.append(["VERIFY NEW TRANSCRIPT","memetic_verify_transcript"])
    else:text+="\n\nBoth versions retained."
   elif row.id in ["archive","chamber"]:
    if not obs.has(keys[index]):
     options.append(["SEAL ORIGINAL REEL","memetic_seal_tape"] if row.id=="archive" else ["ISOLATE THIS RECEIVER","memetic_isolate_receiver"])
    else:text+="\n\n"+trial_message(row,index,"")
 elif completed(g,row):
  text=row.settled+"\n\nVerified relation retained on return."
 elif not ready(g,row):
  text=row.objective+" The two independent observations are needed before using this instrument."
 elif row.id in EXPERIMENTS:
  text=trial_objective(g,row)
  if trial_complete(g,row):
   var final_label={"studio":"CONFIRM CHANGED RECORD","archive":"FILE BOTH ORIGINALS","chamber":"OPEN INDEPENDENT PASSAGE"}[row.id]
   options=[[final_label,"memetic_commit"]]
  elif row.id=="studio" and not obs.has(trial_keys(row)[0]):
   text="The paper anticipates your next sentence: ‘The lamp is on.’ The actual lamp is dark. Say one sentence into the powerless microphone."
   options=[["THE LAMP IS ON","memetic_repeat_prediction"],["THE LAMP STAYS DARK","memetic_speak_dark"]]
  elif row.id=="chamber":options=[["SYNC BOTH RECEIVERS","memetic_wrong"]]
 else:
  text=str(row.get("intervention_prompt",row.objective))
  options=[[row.correct_short,"memetic_commit"],[row.wrong_short,"memetic_wrong"]] if MAPS.find(g.map)%2==0 else [[row.wrong_short,"memetic_wrong"],[row.correct_short,"memetic_commit"]]
 var out={"kind":"chapter2Case","id":id,"speaker":row.title.to_upper(),"role":"","message":text,"options":options}
 if row.id=="studio" and index==1:
  out.comparison={"prediction":"THE LAMP IS ON.","independent":"THE LAMP STAYED DARK." if obs.has("memetic_trial_studio_spoken") or completed(g,row) else "NO UTTERANCE YET"}
 return out
static func objective(g:Dictionary)->String:
 var row=spec_for_map(str(g.get("map","")))
 if row.is_empty():
  return "Follow the known road through Listening Gorge. The old relay is not the source."
 if completed(g,row):
  if row.next=="relay_gorge":return "Cross the manifested bridge to the Signal Locus."
  var next=spec_for_map(row.next)
  return "Passage open. Continue to "+str(next.get("title","the next passage"))+"."
 if not g.observations.has(row.receipts[0]) or not g.observations.has(row.receipts[1]):
  var targets=row.get("read_objectives",[])
  if targets.size()==2:
   if g.observations.has(row.receipts[0]):return str(targets[1])+" (1/2 recorded)"
   if g.observations.has(row.receipts[1]):return str(targets[0])+" (1/2 recorded)"
  return row.objective
 if row.id in EXPERIMENTS:return trial_objective(g,row)
 return str(row.get("intervention_prompt",row.objective))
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
 if missing.is_empty():missing=trial_target(state.g,row)
 for p in state.field_points():
  if p.id in missing:out.append({"id":p.id,"target":Vector2i(p.x,p.y),"label":p.label,"kind":"point","optional":false})
 return out
