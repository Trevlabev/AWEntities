extends RefCounted
const STAGES=["unseen","transit","arrived","legacy"]
static func fresh()->Dictionary:return {"stage":"unseen","observations":[]}
static func valid(data,definition:Dictionary,map_id:String,flags:Dictionary)->bool:
	if not data is Dictionary or data.size()!=2 or not STAGES.has(data.get("stage")) or not data.get("observations") is Array:return false
	if data.stage=="transit" and (map_id!="orientation" or not flags.get("register",false) or flags.get("orientation",false)):return false
	if data.stage in ["unseen","legacy"] and not data.observations.is_empty():return false
	var seen=[]
	for id in data.observations:
		if not id is String or not definition.has(id) or seen.has(id):return false
		seen.append(id)
	return true
