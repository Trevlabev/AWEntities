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
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=app.state
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  for method in ["peaceful","combat"]:
   ck(s.load_case("user://return-tribunal-guardian-"+starter+".json"),"real earned guardian fixture "+starter+" "+method)
   app.start_case();await process_frame
   var obj=app.world.get_node("Objects/Point_tribunal-guardian")
   ck(obj.visible and s.point_available("tribunal-guardian"),"guardian visible when actually admitted")
   if method=="peaceful":
    app.show_astral_puzzle("guardian");await process_frame
    var pick=app.layer.get_node_or_null("AstralPuzzleChoice1")
    var confirm=app.layer.get_node_or_null("PhantaxisReadingConfirm")
    ck(pick!=null and confirm!=null and confirm.disabled,"native visual witness workbench")
    if pick==null or confirm==null:quit(1);return
    pick.pressed.emit();await process_frame
    ck(s.g.astralTopology.guardian_steps.is_empty() and not confirm.disabled,"visual preview preserves native evidence")
    confirm.pressed.emit();await process_frame
    ck(s.g.astralTopology.guardian_steps==["reflection"] and s.point_available("tribunal-guardian"),"first actual measurement does not resolve encounter")
    pick=app.layer.get_node_or_null("AstralPuzzleChoice0");confirm=app.layer.get_node_or_null("PhantaxisReadingConfirm")
    ck(pick!=null and confirm!=null and confirm.disabled,"second visual record comparison")
    if pick==null or confirm==null:quit(1);return
    pick.pressed.emit();await process_frame
    ck(s.g.liminalChapter.guardian==null,"second preview does not commit")
    confirm.pressed.emit();await process_frame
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
   app.start_case();await process_frame;check_departed(app,"reloaded "+starter+" "+method)
   ck(go_door(s,"astral_vault"),"native Heart route remains traversable "+starter+" "+method)
 print("ASTRAL WITHDRAWAL ",checks-fail,"/",checks)
 quit(int(fail>0))
