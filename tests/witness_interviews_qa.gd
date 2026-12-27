extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("motel");s.g.x=8;s.g.y=5
	ck(s.interact("clerk").kind=="dialogue","first established Mara briefing remains intact")
	var interview=s.interact("clerk");ck(interview.kind=="witnessInterview" and interview.topics.size()==2,"voluntary contextual follow-up")
	var before=s.g.evidence.duplicate();var line=s.commit_witness_interview("clerk","people");ck(line.pages.size()==2 and s.g.observations.has("interview-clerk-people"),"actual narrative note recorded without fabricating evidence")
	ck(s.g.evidence==before,"optional interview never bypasses independent case evidence")
	s.evidence("register");s.evidence("broadcast");s.visit("thirteen");s.g.x=5;s.g.y=5
	ck(not s.point_available("inez") and not s.point_available("cal"),"witnesses not revealed ahead of Noor's established introduction")
	s.interact("occupant");ck(s.point_available("inez") and s.point_available("cal"),"both guests now present after actual introduction")
	for row in [["inez",7,6,"letter"],["cal",12,7,"silence"]]:
		s.g.x=row[1];s.g.y=row[2];var r=s.interact(row[0]);ck(r.kind=="witnessInterview",row[0]+" independent actual conversation")
		var record=s.commit_witness_interview(row[0],row[3]);ck(record.pages.size()==2 and record.pages[0].speaker==row[0].to_upper(),row[0]+" specific authored response")
		var count=s.g.observations.size();s.commit_witness_interview(row[0],row[3]);ck(s.g.observations.size()==count,row[0]+" cannot duplicate record")
	ck(s.witness_status().found==0,"voluntary interviews do not fake physical witness records")
	var path="user://witness-interview-qa.json";s.save_case(path);var restored=State.new();ck(restored.load_case(path) and restored.g.observations.has("interview-inez-letter") and restored.g.observations.has("interview-cal-silence"),"precise independent statements persist on reload")
	var game=load("res://scenes/Main.tscn").instantiate();root.add_child(game);await process_frame;game.state=restored;game.start_case();await process_frame
	ck(game.world.has_node("Objects/Point_inez") and game.world.has_node("Objects/Point_cal"),"actual original field sprites integrated")
	ck(game.speaker_portrait("inez")!=null and game.speaker_portrait("cal")!=null,"actual original portraits render")
	game.state.g.x=7;game.state.g.y=6;game.load_map();game.handle(game.state.interact("inez"));await process_frame
	ck(game.layer.name=="WitnessInterview" and game.layer.has_node("WitnessTopic_future"),"actual contextual choice interface")
	game.layer.get_node("WitnessTopic_future").pressed.emit();await process_frame
	ck(game.state.g.observations.has("interview-inez-future"),"actual UI commits chosen voluntary statement")
	game.queue_free();await process_frame;quit(1 if failures else 0)
