extends RefCounted
# One optional authored experiment. State owns commits and route transitions.
const STAGES=["unseen","placed","left","returned","filed"]
static func valid(status,observations:Array,def:Dictionary,map_id:String)->bool:
	if not status is String or not STAGES.has(status):return false
	if status=="unseen":return true
	if not observations.has(def.object) or not observations.has(def.destination):return false
	if status=="placed" and map_id!=def.map:return false
	if status=="left" and map_id==def.map:return false
	return true
static func moved(status:String,from:String,to:String,def:Dictionary)->String:
	if status=="placed" and from==def.map and to!=def.map:return "left"
	if status=="left" and from!=def.map and to==def.map:return "returned"
	return status
