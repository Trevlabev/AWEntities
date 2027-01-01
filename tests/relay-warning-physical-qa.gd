extends SceneTree
const S=preload("res://scripts/State.gd")
var passed=0
var failed=0
func ck(ok:bool,t:String):
 if ok:passed+=1;print("PASS ",t)
 else:failed+=1;printerr("FAIL ",t)
func _initialize():call_deferred("run")
func drag(n:Control,a:Vector2,b:Vector2):
 var tx=n.get_global_transform_with_canvas()
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=tx*a;root.push_input(e,true);await process_frame
 var move=InputEventMouseMotion.new();move.button_mask=MOUSE_BUTTON_MASK_LEFT;move.position=tx*b;root.push_input(move,true);await process_frame
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=tx*b;root.push_input(e,true);await process_frame
func run():
 for side in [0,1]:
  var s=S.new()
  ck(s.load_case("user://187-warning-before.json"),"earned three-phase Morrowcall defeat")
  var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
  app.state=s;app.reduced_scene_motion=true;app.start_case();await process_frame
  app.interact_world("chapter2-relay-route");await process_frame
  var n=app.layer.get_node_or_null("LiveFieldEvidence");ck(n!=null,"actual warning apparatus")
  if n==null:quit(1);return
  var before=s.g.duplicate(true)
  ck(not n.ready() and not app.layer.has_node("RelayWarningWorkbench"),"no legacy menu or automatic policy")
  await drag(n,n.part_point("FA_Record"),n.part_point("FA_Record"))
  ck(s.g==before,"premature filing rejected")
  await drag(n,n.part_point("FA_Plug"),n.drop_point(side))
  ck(n.ready() and n.reference==side and s.g==before,"physical plug changes draft only")
  await drag(n,n.part_point("FA_Record"),n.part_point("FA_Record"));await process_frame;await process_frame
  print("ROUTE ",s.g.deadAirChapter.relay)
  ck(s.g.deadAirChapter.relay.route==("preserve" if side==0 else "quiet"),"actual legitimate native route choice")
  ck(s.g.party==before.party and s.g.inventory==before.inventory if s.g.has("inventory") else s.g.party==before.party,"party unaffected")
  ck(s.save_case("user://187-warning-"+str(side)+".json"),"save native route")
  var re=S.new();ck(re.load_case("user://187-warning-"+str(side)+".json") and re.g.deadAirChapter.relay.route==s.g.deadAirChapter.relay.route,"reload route exactly")
  app.queue_free();await process_frame
 print("RELAY PHYSICAL ",passed,"/",passed+failed);quit(int(failed>0))
