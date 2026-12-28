extends RefCounted
# Inanimate Altered Items are investigated and related to, never recruited.
# This catalog describes authored prompts and actual supported field uses.
const ITEMS={
	"clock":{
		"id":"clock","name":"Chronal Index","designation":"AI-0001 / RECEPTION CLOCK",
		"map":"reception","point":"story-punchclock","asset":"bureau-clock",
		"description":"A portable record of the clock's conflicting timestamps. The physical clock remains in Reception.",
		"target_map":"road","target_point":"mile-receiver","target_flag":"mileReceiver","research_entity":"AWE-037","research_proof":"temporal_trace","consult_label":"CONSULT INDEX","ritual_theme":"Patterned","requirement":"Investigate the clock in Reception after training.",
		"field_hint":"After investigating the abandoned receiver in Mile Zero, consult the index while beside it.",
		"trace":"The receiver copied its one survey transmission into two incompatible timestamps. The same operator signed both; the distortion lies in the record, not the operator.",
		"steps":[
			{"prompt":"Observe the two punch cards carefully. What persists when their timestamps disagree?","choices":["The employee's signature","The printed date","The order of arrival"],"correct":0,"feedback":"The signatures are identical. The dates need not be."},
			{"prompt":"The hands are stopped, but the sound continues. How can both readings be preserved?","choices":["Destroy the older card","Record both times in parallel","Advance both hands until they agree"],"correct":1,"feedback":"Both observations have been retained. No original record was erased."},
			{"prompt":"A low resonance gathers at the duplicate slot. Establish a safe relation to the anomaly.","choices":["Remove the clock from the building","Order the clock to stop","Attest the relation; preserve the clock"],"correct":2,"feedback":"The clock remains where it belongs. Its relation is recorded in the Chronal Index."}
		]
	},
	"phone":{
		"id":"phone","name":"Unlisted Extension","designation":"AI-0002 / UNCONNECTED TELEPHONE",
		"map":"orientation","point":"call","asset":"map-phone",
		"description":"A reproducible trace of a borrowed voice. The telephone remains in the briefing room.",
		"target_map":"hall","target_point":"broadcastClue","target_flag":"roomAccess","research_entity":"AWE-063","research_proof":"voice_trace",
		"consult_label":"CONSULT EXTENSION","ritual_theme":"Memetic","requires_orientation_debrief":true,
		"requirement":"File the attendance investigation, complete training, then return to the telephone.",
		"field_hint":"After gathering the three motel records, consult the extension beside the guest corridor radio.",
		"trace":"The carrier copies a voice, but not its pauses. Three distinct witnesses remain in the silences. A reproduced voice is not proof of the speaker’s identity.",
		"steps":[
			{"prompt":"The caller sounds like Vale. What does the evidence establish?","choices":["Vale must have called herself","A voice is not an identity","The caller is the missing employee"],"correct":1,"feedback":"A reproduced voice cannot establish the original speaker."},
			{"prompt":"The same call has two timestamps. How should the record be kept?","choices":["Retain both observations","Erase the older entry","Choose the convenient time"],"correct":0,"feedback":"Both records remain available without deciding which is true."},
			{"prompt":"The handset waits. Establish a relation without taking the object.","choices":["Answer in the missing person’s name","Remove the telephone","Attest the voice relation"],"correct":2,"feedback":"The relation is recorded as the Unlisted Extension. The handset stays here."}
		]
	},
	"key":{
		"id":"key","name":"Return Relation","designation":"AI-0003 / KEY XIII",
		"map":"motel","point":"story-keyrack","asset":"key-thirteen",
		"description":"A documented relationship between the spare key and the possibility of returning. The key remains with Mara.",
		"target_map":"hall","target_point":"key-staff-hatch","target_flag":"keyPassage",
		"research_entity":"AWE-022","research_proof":"return_relation","consult_label":"ALIGN STAFF LATCH","ritual_theme":"Threshold",
		"requirement":"Speak with Mara, read the register, then examine the key rack.",
		"field_hint":"Return to the staff latch in the guest corridor. Use the record to align the forgotten staff passage.",
		"trace":"The key did not unlock a guest’s room. The staff latch aligns with the route by which Mara always returned. The old staff passage to the office is now open; the guests’ doors remain untouched.",
		"steps":[
			{"prompt":"Mara permitted an independent observation. Record the key, then set it in the empty enamel dish.","action":"place","feedback":"Key XIII is now in the dish. Visit the staff latch in the guest corridor without taking the key."},
			{"prompt":"Leave the reception and inspect the staff latch. Compare a second location with the recorded key position.","action":"observe","feedback":"The latch bears a fresh impression, but no key is in it. Return to the reception rack for the independent reading."},
			{"prompt":"The same key has returned to the original hook. Establish a relation to the possibility of return, not to the occupants’ room.","action":"attest","feedback":"The key remains on Mara’s hook. Its relation has been recorded without removing the object."}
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
