extends SceneTree
const S=preload("res://scripts/State.gd")
var count=0
var fails=0
func ck(ok:bool,msg:String):
 if ok:count+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func walk(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func look(s,id:String)->Dictionary:
 for p in s.map_data().points:
  if str(p.id)==id and walk(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if str(d.to)==to:return walk(s,Vector2i(d.x,d.y)) and s.g.map==to
 return false

func inside(a:Rect2,b:Rect2)->bool:
 return b.encloses(a)
func geometry(app,mode:String):
 app.render_battle_controls(mode)
 await process_frame;await process_frame;await process_frame
 var deck=app.battle_controls
 var detail=app.battle_detail
 ck(is_instance_valid(detail),mode+" has an inspector")
 if not is_instance_valid(detail):return
 var actual=detail.get_global_rect()
 for button in deck.find_children("*","Button",true,false):
  ck(not actual.intersects(button.get_global_rect()),mode+" inspector does not overlap "+button.text.replace("\n"," / "))
 ck(inside(actual,deck.get_global_rect()),mode+" inspector within screen")
 if mode in ["techniques","protocol"]:
  var back=deck.find_child("InspectorBack",true,false)
  var panel=deck.find_child("ExpandedInspectorPanel",true,false)
  ck(is_instance_valid(back) and is_instance_valid(panel) and back.get_index()>panel.get_index(),mode+" back button draws above inspector panel")
func run():
 var s=S.new();s.set_ecology_enabled(false)
 look(s,"register");ck(s.register_recruit("Avery").ok,"registered")
 look(s,"story-punchclock");look(s,"story-quality-misdirected-mail")
 ck(door(s,"orientation") and s.complete_elevator(),"ordinary briefing route")
 look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"chose grounding")
 look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"filed search")
 ck(door(s,"lab") and s.complete_lab_intro(),"ordinary lab")
 look(s,"starter7");ck(s.choose("AWE-007"),"bound Facet")
 look(s,"training")
 var app=load("res://scenes/Main.tscn").instantiate()
 if OS.has_environment("HUD_CANDIDATE"):
  var candidate=load(OS.get_environment("HUD_CANDIDATE"))
  if candidate==null:push_error("candidate unavailable");quit(2);return
  app.set_script(candidate)
 root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame;await process_frame

 ck(app.ally_view.texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR,"painted ally artwork uses smooth sampling")
 ck(app.enemy_view.texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR,"painted enemy artwork uses smooth sampling")
 await geometry(app,"commands")
 await geometry(app,"techniques")
 await geometry(app,"protocol")
 for name in ["Observe","Reconcile","Guard"]:
  ck(s.action("move",name).ok,"committed lesson "+name)
 ck(s.action("calibrate","complete").get("training_calibrated",false),"completed real lesson")
 look(s,"heal");look(s,"rival")
 ck(s.g.battle!=null and s.g.battle.kind=="rival","entered actual Rhea evaluation")
 ck(s.save_case("user://field102-rival-start.json"),"earned Rhea browser fixture")
 var restored=S.new()
 ck(restored.load_case("user://field102-rival-start.json"),"newly started Rhea battle must reload its stages schema")
 ck(restored.g.battle!=null and restored.g.battle.kind=="rival","Rhea encounter survives portable reload")
 app.show_battle();await process_frame;await process_frame
 await geometry(app,"commands")
 await geometry(app,"techniques")
 var before=JSON.stringify(s.g.battle)
 for btn in app.battle_controls.find_children("*","Button",true,false):
  if not btn.has_meta("move_id") or btn.disabled:continue
  btn.grab_focus();await process_frame
  var d=s.move_details(str(btn.get_meta("move_id")))
  ck(app.battle_detail.text==app.move_hint(d),"focus reveals real "+str(d.name)+" technique information")
  ck(app.battle_detail.text==btn.accessibility_description,"pointer, keyboard and accessibility details agree")
  ck(before==JSON.stringify(s.g.battle),"inspection does not commit "+str(d.name))
 await geometry(app,"protocol")
 var turn=s.action("move","Fold",0.1)
 ck(turn.ok and s.g.battle!=null,"actual damaging rival turn committed")
 ck(s.save_case("user://field102-rival-active.json"),"mid-evaluation durable record")
 var mid=S.new()
 ck(mid.load_case("user://field102-rival-active.json"),"mid-evaluation record restores")
 ck(mid.g.battle!=null and int(mid.g.battle.turn)==int(s.g.battle.turn) and mid.g.battle.enemy.hp==s.g.battle.enemy.hp and mid.g.battle.stages==s.g.battle.stages,"rival round, HP and stat stages persist")
 app.queue_free();await process_frame
 print("COMBAT INSPECTOR QA ",count," checks / ",fails," failures");quit(1 if fails else 0)
