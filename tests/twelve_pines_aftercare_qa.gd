extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(v:bool,msg:String):
	if v:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func at(s,map,id):
	s.visit(map)
	for p in s.map_data().points:
		if p.id==id:
			for d in [Vector2i.LEFT,Vector2i.DOWN,Vector2i.RIGHT,Vector2i.UP]:
				var cell=Vector2i(p.x,p.y)+d
				if s.valid_cell(cell,s.map_data()) and s.point_at(cell).is_empty():
					s.g.x=cell.x;s.g.y=cell.y;return
func ready(s,choice):
	s.choose("AWE-004");s.g.flags.deployed=true;s.evidence("clerk");s.evidence("register");s.evidence("broadcast")
	at(s,"thirteen","occupant");s.interact("occupant")
	s.g.flags.boss=true;at(s,"thirteen","resolve");s.resolve(choice)
func run():
	for decision in ["secure","monitor","protect"]:
		var s=State.new();ready(s,decision)
		at(s,"guest04","story-guest-four-card")
		var before=s.interact("story-guest-four-card")
		ck(not s.g.observations.has("aftercare-inez-action"),"no taking personal belongings without permission "+decision)
		at(s,"thirteen","inez");var r=s.interact("inez")
		ck(s.g.observations.has("aftercare-inez-request") and r.get("pages",[]).any(func(p):return str(p.text).contains("postcard")),"Inez gives specific consent "+decision)
		at(s,"guest04","story-guest-four-card");r=s.interact("story-guest-four-card")
		ck(s.g.observations.has("aftercare-inez-action") and r.get("kind")=="dialogue","retrieve physically adjacent postcard "+decision)
		ck(s.attachment_status()=="unseen","aftercare does not forge investigation trial")
		at(s,"thirteen","inez");r=s.interact("inez")
		ck(s.g.observations.has("aftercare-inez-close") and r.get("pages",[]).size()>=2,"personal postcard handover "+decision)
		var count=s.g.observations.size();var credits=s.g.credits
		s.interact("inez");ck(s.g.observations.size()==count and s.g.credits==credits,"handover is one-time")
		at(s,"thirteen","cal");s.interact("cal")
		at(s,"guest08","story-guest-eight-tape");s.interact("story-guest-eight-tape")
		at(s,"thirteen","cal");s.interact("cal")
		ck(s.g.observations.has("aftercare-cal-close") and s.recording_status()=="unseen","Cal's wish respected without fake experiment "+decision)
		at(s,"thirteen","occupant");s.interact("occupant")
		if s.g.witnessCase.offered:s.choose_witness("anonymous");s.interact("occupant")
		at(s,"guest12","story-guest-twelve-bird");s.interact("story-guest-twelve-bird")
		at(s,"motel","clerk");s.interact("clerk")
		ck(s.g.observations.has("aftercare-noor-close"),"Noor's actual gift delivered to Mara "+decision)
		ck(s.room_objective().contains("Field Operations") or s.room_objective().contains("certification"),"completed aftermath provides return direction")
		var path="user://aftercare-"+decision+".json";ck(s.save_case(path),"write record")
		var reopened=State.new();ck(reopened.load_case(path) and reopened.g.observations.has("aftercare-noor-close"),"real save/reopen "+decision)
		var forged=s.g.duplicate(true);forged.observations.erase("aftercare-inez-request")
		var original=s.g;s.g=forged;s.save_case("user://aftercare-invalid.json");s.g=original
		ck(not State.new().load_case("user://aftercare-invalid.json"),"reject collected item without consent")
		at(s,"thirteen","occupant");var late=s.interact("occupant")
		ck(late.kind=="witnessChoice" and s.choose_witness("anonymous"),"late direct contact preserves the existing consent-led witness case")
		at(s,"motel","clerk");s.interact("clerk")
		ck(s.g.witnessCase.reported,"late witness message reaches Mara once")
	quit(1 if fails else 0)
