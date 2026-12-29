extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func look(s,id:String)->Dictionary:
 var a=s.field_points().filter(func(p):return p.id==id)
 if a.is_empty():return {}
 if not go(s,Vector2i(a[0].x,a[0].y)):return {}
 return s.interact(id)
func door(s,dest:String)->bool:
 var a=s.map_data().doors.filter(func(d):return d.to==dest)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y)) and s.g.map==dest
func run():
 var s=State.new();ck(s.load_case(OS.get_environment("COMPLETE")),"earned completed 0.72 campaign record")
 s.set_ecology_enabled(false)
 ck(door(s,"lab") and door(s,"orientation"),"actual post-debrief return to old telephone")
 look(s,"call")
 ck(not s.relation_puzzle_details("phone").is_empty(),"telephone relation accessible at actual instrument")
 var credit=s.g.credits;var snapshot=s.g.rituals.duplicate(true)
 var wrong=s.submit_relation_puzzle("phone",[1,2,3],"user://ritual-phone.json")
 ck(wrong.ok and not wrong.advanced and "1/3" in wrong.message and s.g.credits==credit and s.g.rituals==snapshot,"wrong cadence returns count only; no mutations")
 ck(not s.ritual_choice("phone",1).ok,"old obvious quiz API cannot bypass puzzle")
 var right=s.submit_relation_puzzle("phone",[1,3,2],"user://ritual-phone.json")
 ck(right.get("bound",false) and s.g.rituals.phone.bound and s.g.credits==credit+10,"actual cadence submission establishes relation and grants once")
 ck(not s.submit_relation_puzzle("phone",[1,3,2],"user://ritual-phone.json").ok and s.g.credits==credit+10,"same relation cannot reward again")
 var loaded=State.new();ck(loaded.load_case("user://ritual-phone.json") and loaded.g.rituals.phone.bound,"commit persists on actual reload");s=loaded;s.set_ecology_enabled(false)
 ck(door(s,"reception"),"actual reception route");look(s,"story-punchclock")
 ck(not s.relation_puzzle_details("clock").is_empty(),"clock available after actual reference observation")
 credit=s.g.credits;snapshot=s.g.rituals.duplicate(true)
 wrong=s.submit_relation_puzzle("clock",[0,-4,3],"user://ritual-clock.json")
 ck(wrong.ok and not wrong.advanced and "out of phase" in wrong.message and s.g.rituals==snapshot,"wrong timeline is rejected without change")
 wrong=s.submit_relation_puzzle("clock",[0,-5,2],"user://ritual-clock.json")
 ck(wrong.ok and not wrong.advanced and "interval" in wrong.message,"reply distinguishes misread interval from offsets")
 right=s.submit_relation_puzzle("clock",[2,-3,3],"user://ritual-clock.json")
 ck(right.get("bound",false) and s.g.credits==credit+10,"equivalent common timeline shift accepted")
 loaded=State.new();ck(loaded.load_case("user://ritual-clock.json") and loaded.g.rituals.clock.bound,"both completed relations persist");s=loaded;s.set_ecology_enabled(false)
 ck(door(s,"orientation") and door(s,"lab") and door(s,"operations") and door(s,"road"),"real field travel after puzzles")
 look(s,"mile-zero");look(s,"mile-receiver");ck(s.artifact_details("clock").can_use,"clock trace available at actual surveyed receiver")
 ck(s.use_artifact("clock").ok and s.g.research["AWE-037"].proof.temporal_trace,"real chronal research proof and trace")
 ck(door(s,"motel"),"actual motel route");look(s,"story-keyrack")
 ck(s.ritual_submit_key("place","","","user://ritual-key.json").ok,"physical key stays in dish")
 ck(door(s,"hall"),"actual independent latch visit");look(s,"key-staff-hatch");ck(door(s,"motel"),"real return to rack");look(s,"story-keyrack")
 ck(not s.relation_puzzle_details("key").is_empty(),"can compare boundaries only after independent observation")
 credit=s.g.credits;snapshot=s.g.rituals.duplicate(true)
 wrong=s.submit_relation_puzzle("key",["staff","corridor"],"user://ritual-key.json")
 ck(wrong.ok and not wrong.advanced and s.g.credits==credit and s.g.rituals==snapshot,"wrong return boundary does not commit")
 ck(not s.key_ritual_action("attest").get("advanced",false),"old direct attestation cannot bypass boundary submission")
 right=s.submit_relation_puzzle("key",["staff","staff"],"user://ritual-key.json")
 ck(right.get("bound",false) and s.g.credits==credit+10,"correct independent return relation committed")
 ck(door(s,"hall"),"real return to latch after binding");look(s,"key-staff-hatch")
 ck(s.use_artifact("key").ok and s.flag("keyPassage"),"existing staff shortcut and proof remain functional")
 look(s,"broadcastClue")
 ck(s.artifact_details("phone").can_use,"actual Unlisted Extension trace contextualized")
 ck(s.use_artifact("phone").ok and s.g.research["AWE-063"].proof.voice_trace,"actual voice trace and original narrative contract")
 ck(s.save_case("user://ritual-all-final.json"),"all relations compatible with canonical save")
 print("RITUALIS ",checks," checks / ",fails," failures");quit(1 if fails else 0)
