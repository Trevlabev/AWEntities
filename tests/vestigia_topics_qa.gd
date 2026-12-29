extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func near(s,id:String)->bool:
 var a=s.field_points().filter(func(p):return p.id==id)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y))
func look(s,id:String)->Dictionary:
 return s.interact(id) if near(s,id) else {}
func door(s,dest:String)->bool:
 var a=s.map_data().doors.filter(func(d):return d.to==dest)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y)) and s.g.map==dest
func fixture(path:String)->State:
 var s=State.new();ck(s.load_case(path),"load actual prior progression save "+path.get_file());s.set_ecology_enabled(false);return s
func topic(s,point:String,id:String):
 ck(near(s,point),"walk to real NPC "+point)
 var rows=s.personhood_topics(point).filter(func(r):return r.id==id)
 ck(rows.size()==1,"actual contextual topic "+id)
 if rows.is_empty():return
 var before=s.g.duplicate(true)
 var pages=rows[0].pages
 ck(pages.size()>=3 and pages.any(func(p):return p.role=="recruit") or pages.size()>=3,"authored character exchange "+id)
 ck(s.personhood_complete(point,id,rows[0].token,"user://topic-"+id+".json"),"complete and persist real conversation "+id)
 var after=s.g.duplicate(true);after.erase("personhood");before.erase("personhood")
 ck(after==before,"no world/reward/quest mutations "+id)
 ck(s.personhood_topics(point).all(func(r):return r.id!=id),"one-time scene no repeat "+id)
 var t=State.new();ck(t.load_case("user://topic-"+id+".json") and t.g.personhood.seen.has(id),"completed scene survives restore "+id)
func run():
 var f=OS.get_environment("EXACT")
 var r=OS.get_environment("RECORDS")
 var s=fixture(f+"/right-of-return-full.json")
 topic(s,"return-june","vestigia_june_station")
 topic(s,"return-june","vestigia_june_future")
 topic(s,"rhea-closing","vestigia_rhea_protect")
 ck(s.personhood_topics("rhea-closing").all(func(x):return x.id not in ["vestigia_rhea_monitor","vestigia_rhea_secure"]),"only actual selected guest disposition acknowledged")
 topic(s,"deploy","vestigia_mercer_meridian")
 ck(door(s,"lab"),"actual return lab")
 topic(s,"training","vestigia_vale_meridian")
 ck(door(s,"orientation") and door(s,"reception"),"actual return reception")
 ck(near(s,"register"),"actual reception officer")
 ck(s.personhood_topics("register").all(func(x):return x.id!="vestigia_mercer_appointment"),"appointment topic withheld before physical record")
 look(s,"vestigia-packet-appointments")
 ck(s.g.observations.has("vestigia-vst-r01"),"actual record recovered")
 topic(s,"register","vestigia_mercer_appointment")
 s=fixture(r+"/records-vestigia-packet-key-record.json")
 topic(s,"clerk","vestigia_mara_key")
 s=fixture(r+"/records-vestigia-packet-survey-fragment.json")
 ck(s.g.observations.has("vestigia-vst-r19"),"genuine recovered survey")
 look(s,"archive-correlator");ck(s.astral_puzzle_action("archive","substituted").ok,"real archive relation")
 ck(door(s,"astral_gallery"),"real gallery");look(s,"gallery-near");look(s,"gallery-far");look(s,"gallery-alignment");ck(s.astral_puzzle_action("gallery","convergent").ok,"actual bridge alignment")
 ck(go(s,Vector2i(16,12)),"physically cross bridge");look(s,"gallery-echo")
 ck(door(s,"astral_tribunal"),"real tribunal");look(s,"tribunal-voice");look(s,"tribunal-left");look(s,"tribunal-right");look(s,"tribunal-choice")
 ck(s.astral_puzzle_action("tribunal","both").ok,"real preserved relations")
 look(s,"tribunal-guardian");ck(s.astral_puzzle_action("guardian","reflection").ok and s.astral_puzzle_action("guardian","relation").ok,"real peaceful guardian")
 ck(door(s,"astral_vault"),"real Heart");look(s,"astral-june");look(s,"astral-heart");ck(s.complete_astral("listen").ok,"actual ticket")
 look(s,"astral-heart");ck(s.return_from_heart().ok and s.g.map=="lab","real independent exit to lab")
 look(s,"return-switch");ck(s.acknowledge_liminal("astral_return"),"actual Meridian exchange")
 topic(s,"training","vestigia_vale_survey")
 print("ACTUAL TOPICS ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
