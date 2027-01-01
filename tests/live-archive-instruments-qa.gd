extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,caption:String):
 checks+=1
 if ok:print("PASS ",caption)
 else:fails+=1;printerr("FAIL ",caption)
func _initialize():call_deferred("run")
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var r=s.route(Vector2i(int(p.x),int(p.y)))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,to:String)->bool:
 if s.g.map==to:return true
 for d in s.map_data().doors:
  if d.to!=to:continue
  var r=s.route(Vector2i(d.x,d.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==to
 return false
func drag(n:Control,a:Vector2,b:Vector2):
 var tx=n.get_global_transform_with_canvas()
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=tx*a;root.push_input(e,true);await process_frame
 var move=InputEventMouseMotion.new();move.button_mask=MOUSE_BUTTON_MASK_LEFT;move.position=tx*b;root.push_input(move,true);await process_frame
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=tx*b;root.push_input(e,true);await process_frame
func key(n:Control,action:String):
 var e=InputEventAction.new();e.action=action;e.pressed=true;n._gui_input(e);await process_frame
func record(n:Control):
 await drag(n,n.part_point("AR_Record"),n.part_point("AR_Record"));await process_frame;await process_frame
func refresh(main):
 main.close_panel();main.load_map();await process_frame
func instrument(main,mode:String)->Control:
 var n=main.layer.get_node_or_null("LiveArchiveInstrument") if is_instance_valid(main.layer) else null
 ck(n!=null and n.ready_model and n.kind==mode,"actual live "+mode+" instrument")
 return n
func run():
 var s=S.new()
 ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"earned Episode Zero fixture")
 var ev=s.interference_postcredits("user://188-case.json")
 ck(ev.get("id","")=="INT-10" and s.interference_acknowledge("INT-10","user://188-case.json"),"crisis native onset and witness")
 ck(s.save_case("user://188-crisis-before.json"),"earned post-crisis photo fixture")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame;app.state=s;app.reduced_scene_motion=true;app.start_case();await process_frame
 app.show_crisis_comparison(app.close_panel);await process_frame
 var n=instrument(app,"crisis")
 if n==null or not n.ready_model:quit(1);return
 var before=s.g.duplicate(true)
 ck(not app.layer.has_node("AttestCrisisComparison"),"no generic file button")
 await record(n);ck(s.g==before,"premature comparison no durable change")
 for i in range(3):await drag(n,n.part_point("AR_Card"+str(i)),n.drop_point(i))
 ck(n.can_file() and s.g==before,"three visible readings remain transient")
 await record(n);ck(s.g==before and not n.locked and n.feedback.contains("disagree"),"native wrong comparison rejected")
 # Actual tags may be lifted out of their previous seats and reordered.
 await drag(n,n.part_point("AR_Card2"),n.drop_point(0))
 await drag(n,n.part_point("AR_Card0"),n.drop_point(1))
 await drag(n,n.part_point("AR_Card1"),n.drop_point(2))
 ck(n.assigned==[2,0,1] and s.g==before,"correct physical readings prepared")
 await record(n)
 ck(s.g.observations.has(S.CRISIS_COMPARISON_ID),"native independent photographs filed")
 ck(app.modal and is_instance_valid(app.dialogue_text) and app.dialogue_text.text.contains("Three banks, same circuit") and app.page_queue.any(func(p):return p.get("role","")=="officer"),"actual Vale response and Mercer follow-up")
 app.close_panel()
 ck(go(s,"ordinary-start"),"native ordinary opening")
 ck(s.ordinary_hours_action("ordinary-start","start","user://188-case.json").ok,"native start")
 for row in [["ordinary-plan","operations",1],["ordinary-access","orientation",2],["ordinary-transfer","reception",0]]:
  if row[1]=="orientation":
   ck(door(s,"lab") and door(s,"orientation"),"ordinary route to Personnel")
  elif row[1]=="reception":ck(door(s,"reception"),"ordinary route to Reception")
  ck(go(s,row[0]),"walk to "+row[0])
  ck(s.save_case("user://188-"+str(row[0])+"-read.json"),"earned original before read")
  await refresh(app);app.interact_world(row[0]);await process_frame
  n=instrument(app,"ordinary")
  if n==null or not n.ready_model:quit(1);return
  before=s.g.duplicate(true)
  ck(n.reading_only and not n.can_file(),"read all original pages before preserving")
  await record(n);ck(s.g==before,"premature preserve rejected")
  if n.photos.size()==2:
   await drag(n,n.part_point("AR_Photo0"),n.part_point("AR_Photo0"))
   ck(n.seen.size()==1 and not n.can_file() and s.g==before,"first plan alone insufficient")
   await drag(n,n.part_point("AR_Photo1"),n.part_point("AR_Photo1"))
  else:await drag(n,n.part_point("AR_Photo0"),n.part_point("AR_Photo0"))
  ck(n.can_file() and s.g==before,"originals examined without mutation")
  await record(n)
  ck(s.g.ordinaryHours.records.has(str(row[0]).trim_prefix("ordinary-")),"native original reading preserved")
  ck(s.save_case("user://188-"+str(row[0])+"-class.json"),"earned classification fixture")
  n=instrument(app,"ordinary")
  if n==null or not n.ready_model:quit(1);return
  before=s.g.duplicate(true)
  ck(not n.reading_only and not n.can_file(),"physical category required")
  var wrong=(int(row[2])+1)%3
  await drag(n,n.part_point("AR_Card"+str(wrong)),n.drop_point(0));await record(n)
  ck(s.g==before,"native wrong classification rejected")
  n=instrument(app,"ordinary")
  if n==null or not n.ready_model:quit(1);return
  await drag(n,n.part_point("AR_Card"+str(row[2])),n.drop_point(0))
  ck(n.can_file() and s.g==before,"correct physical tag prepared")
  await record(n)
  ck(s.g.ordinaryHours.classified.has(str(row[0]).trim_prefix("ordinary-")),"native classification committed")
  app.close_panel()
 ck(s.g.ordinaryHours.phase=="ready","three native classifications unlock control")
 app.queue_free();await process_frame
 # Genuine normal Morrowcall route earned by prior full native campaign.
 s=S.new();ck(s.load_case("user://morrowcall-qa-ended.json"),"earned closed Relay chapter")
 ck(go(s,"chapter2-relay-return"),"walk to return microphone")
 var r=s.chapter2_action("chapter2-relay-return","relay_return","user://188-relay.json")
 ck(r.ok and r.manifestation=="INT-13","actual return creates witnessed warning")
 ck(s.interference_acknowledge("INT-13","user://188-relay.json"),"native witness acknowledged")
 ck(not s.relay_warning_comparison_offer().is_empty(),"actual optional native comparison available")
 ck(s.save_case("user://188-warning-return-before.json"),"earned returned comparison fixture")
 app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame;app.state=s;app.reduced_scene_motion=true;app.start_case();await process_frame
 app.show_relay_warning_comparison(app.close_panel);await process_frame;n=instrument(app,"return")
 if n==null or not n.ready_model:quit(1);return
 before=s.g.duplicate(true);ck(not app.layer.has_node("WarningReadHeadSlider") and not app.layer.has_node("FileRelayWarningComparison"),"no old slider or generic file buttons")
 await record(n);ck(s.g==before,"premature read-only file rejected")
 await drag(n,n.part_point("AR_Head"),n.drop_point(0))
 ck(n.seen==[0] and not n.can_file() and s.g==before,"physical read head reaches original and no event")
 await record(n);ck(s.g==before,"one original cannot commit")
 # Controller explicit grip and right movement on actual head.
 n.focus_idx=0;await key(n,"ui_accept");await key(n,"ui_right");await key(n,"ui_accept")
 ck(n.seen==[0,1] and n.can_file() and s.g==before,"controller reads independent local record")
 await key(n,"ui_accept");await key(n,"ui_accept");await process_frame
 ck(s.g.observations.has(S.RELAY_WARNING_ID),"actual independent warning filed")
 ck(s.g.deadAirChapter==before.deadAirChapter and s.g.interference==before.interference and s.g.party==before.party,"prior warning, event and party unchanged")
 ck(s.save_case("user://188-return-complete.json"),"save genuine record")
 var re=S.new();ck(re.load_case("user://188-return-complete.json") and re.relay_warning_comparison_offer().recorded,"save reload preserves comparison")
 print("LIVE ARCHIVE ",checks-fails,"/",checks);quit(int(fails>0))
