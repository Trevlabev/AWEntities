extends SceneTree
const State=preload("res://scripts/State.gd")
var fail=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fail+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func ids(s,held=false):return s.field_objectives(held).map(func(v):return v.id)
func at(s,id):
 var p=s.map_data().points.filter(func(v):return v.id==id)[0]
 var r=s.route(Vector2i(p.x,p.y))
 for d in r.steps:ck(s.step(d.x,d.y),"actual cell")
 return s.interact(id)
func door(s,id):
 var p=s.map_data().doors.filter(func(v):return v.to==id)[0]
 var r=s.route(Vector2i(p.x,p.y))
 for d in r.steps:ck(s.step(d.x,d.y),"actual doorway cell")
 ck(s.g.map==id,"actual door "+id)
func run():
 var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("motel")
 at(s,"clerk");at(s,"registerClue");door(s,"hall");at(s,"broadcastClue")
 var before=s.g.duplicate(true);ck(ids(s).has("guest04") and ids(s).has("guest08") and ids(s).has("guest12") and s.g==before,"three known guest investigation routes")
 ck(s.field_objectives().any(func(v):return v.id=="thirteen" and not v.optional) and s.field_objectives().filter(func(v):return v.id in ["guest04","guest08","guest12"]).all(func(v):return v.optional),"main Room XIII route is primary; guest trials explicitly optional")
 door(s,"guest04");ck(ids(s)==["story-guest-four-card"],"postcard initial target")
 at(s,"story-guest-four-card");ck(ids(s)==["story-guest-four-card"] and ids(s,true)==["story-guest-four-case"],"carry guide follows actual transient holding")
 at(s,"story-guest-four-case");ck(s.place_attachment_card(),"controlled placement");ck(ids(s)==["hall"],"leave to observe restoration")
 door(s,"hall");door(s,"guest04");ck(ids(s)==["story-guest-four-card"],"returned postcard must be inspected");at(s,"story-guest-four-card");ck(ids(s)==["hall"],"filed room points back to corridor")
 door(s,"hall");door(s,"guest08");ck(ids(s)==["story-guest-eight-tape"],"tape initial target");at(s,"story-guest-eight-tape");ck(ids(s)==["story-guest-eight-screen"],"next actual screen");at(s,"story-guest-eight-screen");ck(s.start_recording_trial("silence"),"trial");ck(ids(s)==["story-guest-eight-screen"],"observe unpowered screen");at(s,"story-guest-eight-screen");ck(ids(s)==["story-guest-eight-tape"],"compare tape");at(s,"story-guest-eight-tape");ck(ids(s)==["hall"],"filed room returns")
 door(s,"hall");door(s,"guest12");ck(ids(s)==["story-guest-twelve-meal"],"inspect places before bird");at(s,"story-guest-twelve-meal");ck(ids(s)==["story-guest-twelve-bird"],"bird unlocked after reading");at(s,"story-guest-twelve-bird");ck(s.open_antechamber("share"),"shared threshold");ck(ids(s)==["guest12-memory"],"actual visible alcove, not revealed early");at(s,"guest12-memory");door(s,"hall");ck(s.field_objectives().any(func(v):return v.id=="thirteen" and not v.optional),"all three findings lead to shelter")
 print("CHAPTER GUIDANCE FAILURES ",fail);quit(1 if fail else 0)
