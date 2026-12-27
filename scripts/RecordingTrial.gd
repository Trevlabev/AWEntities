extends RefCounted
# State-owned, deliberately initiated experiment; no timer is authoritative.
static func fresh()->Dictionary:return {"stage":"unseen","stimulus":null}
static func valid(record,observations:Array,d:Dictionary)->bool:
	if not record is Dictionary or record.size()!=2 or not record.get("stage") is String or not record.has("stimulus"):return false
	if record.stage=="unseen":return record.stimulus==null
	return record.stage in ["armed","observed","filed"] and record.stimulus is String and d.stimuli.has(record.stimulus) and observations.has(d.tape) and observations.has(d.screen)
