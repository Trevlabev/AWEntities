extends RefCounted
# Inanimate Altered Items are investigated and related to, never recruited.
# This catalog describes authored prompts and actual supported field uses.
const ITEMS={
	"clock":{
		"id":"clock","name":"Chronal Index","designation":"AI-0001 / RECEPTION CLOCK",
		"map":"reception","point":"story-punchclock","asset":"bureau-clock",
		"description":"A portable record of the clock's conflicting timestamps. The physical clock remains in Reception.",
		"target_map":"road","target_point":"mile-receiver","target_flag":"mileReceiver",
		"field_hint":"After investigating the abandoned receiver in Mile Zero, consult the index while beside it.",
		"trace":"The receiver copied its one survey transmission into two incompatible timestamps. The same operator signed both; the distortion lies in the record, not the operator.",
		"steps":[
			{"prompt":"Observe the two punch cards carefully. What persists when their timestamps disagree?","choices":["The employee's signature","The printed date","The order of arrival"],"correct":0,"feedback":"The signatures are identical. The dates need not be."},
			{"prompt":"The hands are stopped, but the sound continues. How can both readings be preserved?","choices":["Destroy the older card","Record both times in parallel","Advance both hands until they agree"],"correct":1,"feedback":"Both observations have been retained. No original record was erased."},
			{"prompt":"A low resonance gathers at the duplicate slot. Establish a safe relation to the anomaly.","choices":["Remove the clock from the building","Order the clock to stop","Attest the relation; preserve the clock"],"correct":2,"feedback":"The clock remains where it belongs. Its relation is recorded in the Chronal Index."}
		]
	}
}
static func fresh()->Dictionary:return {"step":0,"bound":false,"traced":false}
static func valid(record:Variant,definition:Dictionary)->bool:
	if not record is Dictionary or record.size()!=3:return false
	var step=record.get("step")
	if not (step is int or step is float) or step!=int(step) or step<0 or step>definition.steps.size():return false
	if not record.get("bound") is bool or not record.get("traced") is bool:return false
	return bool(record.bound)==(int(step)==definition.steps.size()) and (not record.traced or record.bound)
