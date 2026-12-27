extends RefCounted
# Authoritative event states are changed only by State after real interactions.
const STAGES=["unseen","breach","choice","responding","ready","resolved","legacy"]
static func fresh()->Dictionary:return {"stage":"unseen","choice":null}
static func legacy()->Dictionary:return {"stage":"legacy","choice":null}
static func valid(record,definition:Dictionary,flags:Dictionary,observations:Array)->bool:
	if not record is Dictionary or record.size()!=2 or not STAGES.has(record.get("stage")) or not record.has("choice"):return false
	var stage=str(record.stage);var choice=record.choice
	if bool(flags.get("orientation",false))!=(stage in ["resolved","legacy"]):return false
	if stage in ["responding","ready","resolved"]:
		if not choice is String or not definition.choices.has(choice) or not observations.has("call"):return false
		if stage in ["ready","resolved"] and not observations.has(definition.choices[choice].target):return false
	else:
		if choice!=null:return false
		if stage=="choice" and not observations.has("call"):return false
	return true
static func objective(record:Dictionary,definition:Dictionary)->String:
	match str(record.stage):
		"breach","choice":return "The disconnected telephone is ringing. Inspect it."
		"responding":return str(definition.choices[record.choice].objective)
		"ready":return "Return to Vale with your observation."
		"resolved","legacy":return "Compatibility lab is east."
		_:return "Attend Instructor Vale’s briefing."
