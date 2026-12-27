extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func look(s,id):
	for p in s.map_data().points:
		if p.id==id:
			var route=s.route(Vector2i(p.x,p.y))
			assert(not route.is_empty())
			for v in route.steps:assert(s.step(v.x,v.y))
			return s.interact(id)
	return {}
func run():
	var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("guest08");s.g.x=10;s.g.y=8
	check(not s.recording_status().is_empty(),"recording state initialized")
	check(not s.start_recording_trial("silence"),"cannot start without evidence")
	look(s,"story-guest-eight-tape")
	check(not s.start_recording_trial("silence"),"tape alone insufficient")
	var r=look(s,"story-guest-eight-screen")
	check(r.kind=="recordingTrial","disconnected screen plus tape permits test")
	check(not s.start_recording_trial("invalid"),"invalid trial rejected")
	check(s.start_recording_trial("silence"),"controlled silence committed")
	check(not s.start_recording_trial("phrase"),"cannot change committed stimulus")
	check(s.recording_status()=="armed","not filed on button press")
	var path="user://recording-test.json"
	check(s.save_case(path),"checkpoint")
	var other=State.new()
	check(other.load_case(path) and other.recording_status()=="armed","restore pending reading")
	r=look(other,"story-guest-eight-tape")
	check(other.recording_status()=="armed","tape cannot substitute screen")
	r=look(other,"story-guest-eight-screen")
	check(other.recording_status()=="observed" and r.pages.size()>=2,"screen unexpectedly answers")
	r=look(other,"story-guest-eight-tape")
	check(other.recording_status()=="filed" and r.pages.size()>=2,"compare two records for evidence")
	check(other.save_case(path),"persist result")
	var again=State.new();check(again.load_case(path) and again.recording_status()=="filed","restore evidence")
	again.g.recordingTrial.stage="invalid";again.save_case(path);check(not State.new().load_case(path),"reject corrupted status")
	var phrase=State.new();phrase.choose("AWE-007");phrase.g.flags.deployed=true;phrase.visit("guest08");phrase.g.x=10;phrase.g.y=8
	look(phrase,"story-guest-eight-tape");look(phrase,"story-guest-eight-screen")
	check(phrase.start_recording_trial("phrase"),"alternate stimulus available with different starter")
	r=look(phrase,"story-guest-eight-screen");check(r.message.contains("ignores"),"different stimulus yields intentionally fixed retained message")
	look(phrase,"story-guest-eight-tape")
	check(phrase.recording_status()=="filed","alternate stimulus files same finding")
	var old=State.new();old.g.erase("recordingTrial")
	var oldpath="user://recording-legacy.json"
	var f=FileAccess.open(oldpath,FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":old.g}));f.close()
	var original=FileAccess.get_file_as_string(oldpath)
	var migrated=State.new();check(migrated.load_case(oldpath) and migrated.recording_status()=="unseen","legacy saves migrate without new evidence")
	check(migrated.save_case(oldpath) and FileAccess.get_file_as_string(oldpath+".pre-recording-trial")==original,"exact legacy rollback bytes")
	quit(1 if failures else 0)
