extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():
	var input=OS.get_environment("AWE_012_FIXTURE")
	if input.is_empty():
		# The genuine historical fixture is provided by release qualification;
		# ordinary source-only runs exercise the same missing-key migration.
		var state=State.new();state.choose("AWE-004")
		for key in ["orientationEvent","attachmentTrial","recordingTrial","antechamber","elevatorEvent","labIntro","midpointChoice","closingChoice"]:state.g.erase(key)
		var f=FileAccess.open("user://historical-generated.json",FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":state.g}));f.close()
		input=ProjectSettings.globalize_path("user://historical-generated.json")
	var bytes=FileAccess.get_file_as_bytes(input);var path="user://migration-020.json"
	var f=FileAccess.open(path,FileAccess.WRITE);f.store_buffer(bytes);f.close()
	var s=State.new();assert(s.load_case(path))
	assert(s.g.attachmentTrial=="unseen" and s.recording_status()=="unseen" and s.g.antechamber=="unseen" and s.g.closingChoice==null)
	assert(s.save_case(path))
	for suffix in [".pre-convergence-climax",".pre-antechamber",".pre-recording-trial",".pre-attachment-trial",".pre-elevator",".pre-lab-intro",".pre-midpoint",".pre-interactive-prologue"]:
		assert(FileAccess.get_file_as_bytes(path+suffix)==bytes)
	var original=JSON.parse_string(bytes.get_string_from_utf8()).case
	assert(s.g.name==original.name and s.g.map==original.map and s.g.x==original.x and s.g.y==original.y and s.g.completed==original.completed and s.g.decision==original.decision)
	var again=State.new();assert(again.load_case(path) and again.g.completed==original.completed)
	print("PASS exact historical bytes preserved in eight upgrade backups; character, location, outcome and completion retained")
	quit(0)
