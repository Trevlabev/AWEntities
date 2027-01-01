extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fail=0
func ck(v:bool,what:String):
 checks+=1
 if v:print("PASS ",what)
 else:fail+=1;printerr("FAIL ",what)
func go_door(s,dest:String)->bool:
 for d in s.map_data().doors:
  if d.to==dest and s.door_open(d):
   var path=s.route(Vector2i(d.x,d.y))
   if path.is_empty():return false
   for step in path.steps:
    if not s.step(step.x,step.y):return false
   return s.g.map==dest
 return false
func choose(s:S)->Array:
 var p=s.g.party[int(s.g.active)]
 var legal=s.battle_techniques(p).filter(func(n):return s.move_details(n).allowed and int(s.data.moves[n].get("power",0))>0)
 if legal.is_empty():return ["move","Guard"]
 legal.sort_custom(func(a,b):return float(s.move_details(a).damage)*float(s.move_details(a).accuracy)>float(s.move_details(b).damage)*float(s.move_details(b).accuracy))
 var best=legal[0];var plan=s.enemy_intent();var lethal=s.move_details(best).damage>=int(s.g.battle.enemy.hp)
 if not lethal and not str(plan.get("counter","")).is_empty() and s.move_details(str(plan.counter)).allowed:return ["move",str(plan.counter)]
 if not lethal and plan.kind in ["surge","ward","recover"] and s.move_details("Disrupt").allowed:return ["move","Disrupt"]
 if not lethal and plan.kind=="surge" and s.move_details("Guard").allowed:return ["move","Guard"]
 if not lethal and float(p.hp)/float(p.maxHp)<.40 and s.supply_details("salve",int(s.g.active)).usable:return ["item","salve"]
 return ["move",best]
func check_departed(app,tag:String):
 var s=app.state
 var obj=app.world.get_node("Objects/Point_tribunal-guardian")
 var marker=app.world.get_node("Objects/Marker_tribunal-guardian")
 ck(not obj.visible and not marker.visible,"guardian and marker withdrawn "+tag)
 ck(not s.point_available("tribunal-guardian") and s.interact("tribunal-guardian").is_empty(),"resolved guardian cannot be re-engaged "+tag)
 ck(s.point_at(Vector2i(18,6)).is_empty(),"no invisible guardian interaction blocking center "+tag)
 ck(s.g.astralTopology.tribunal=="both","both independent position records retained "+tag)
func press(w,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=down;w._gui_input(e)
func drag(w,i:int,t:Vector2):
 var p=w.point_for(i);press(w,p,true);var e=InputEventMouseMotion.new();e.position=t;w._gui_input(e);press(w,t,false)
func tap(w,i:int):
 var p=w.point_for(i);press(w,p,true);press(w,p,false)
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=app.state
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  for method in ["peaceful","combat"]:
   ck(s.load_case("user://return-tribunal-guardian-"+starter+".json"),"real earned guardian fixture "+starter+" "+method)
   app.reduced_scene_motion=true;app.start_case();await process_frame
   var obj=app.world.get_node("Objects/Point_tribunal-guardian")
   ck(obj.visible and s.point_available("tribunal-guardian"),"guardian visible when actually admitted")
   if method=="peaceful":
    app.show_astral_puzzle("guardian");await process_frame
    var lens=app.layer.get_node_or_null("LivePhantaxisOptics")
    ck(lens!=null and lens.ready_model and app.layer.get_node_or_null("PhantaxisReadingConfirm")==null,"native optical witness instrument, not legacy cards")
    if lens==null:quit(1);return
    drag(lens,0,lens.detent_point(1));await process_frame
    ck(s.g.astralTopology.guardian_steps.is_empty(),"independent lens movement preserves native evidence")
    tap(lens,1);await create_timer(.18).timeout
    ck(s.g.astralTopology.guardian_steps==["reflection"] and s.point_available("tribunal-guardian"),"first actual measurement does not resolve encounter")
    var bench=app.layer.get_node_or_null("PhysicalGuardianRecords")
    ck(bench!=null and bench.ready_model,"second physical record comparison")
    if bench==null:quit(1);return
    drag(bench,0,bench.target_for(0));drag(bench,1,bench.target_for(1));await process_frame
    ck(s.g.liminalChapter.guardian==null,"second physical preview does not commit")
    tap(bench,2);await create_timer(.4).timeout
    ck(s.g.liminalChapter.guardian=="stabilize","actual peaceful resolution "+starter)
    app.refresh_field_objects()
   else:
    ck(s.start_tribunal_battle().get("kind")=="battle","actual combat admission "+starter)
    var result={};var shifted=false
    for turn in range(45):
     if s.g.battle==null:break
     var action=choose(s)
     result=s.action(action[0],action[1])
     if result.get("reborn",false):shifted=true
     if not result.get("ok",false):break
    ck(result.get("won",false) and shifted and s.g.liminalChapter.guardian=="defeat","actual earned two-phase victory "+starter)
    app.finish_battle(result,"AWE-110","move");await process_frame
   check_departed(app,starter+" "+method)
   app.close_panel()
   var save="user://167-guardian-"+starter+"-"+method+".json"
   ck(s.save_case(save) and s.load_case(save),"post-guardian earned save reload")
   app.reduced_scene_motion=true;app.start_case();await process_frame;check_departed(app,"reloaded "+starter+" "+method)
   ck(go_door(s,"astral_vault"),"native Heart route remains traversable "+starter+" "+method)
 print("ASTRAL WITHDRAWAL ",checks-fail,"/",checks)
 quit(int(fail>0))
