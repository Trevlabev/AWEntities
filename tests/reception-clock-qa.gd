extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,t:String):
 checks+=1
 if ok:print("PASS ",t)
 else:fails+=1;printerr("FAIL ",t)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var route=s.route(target)
 if route.is_empty():return false
 for d in route.steps:
  if not s.step(d.x,d.y):return false
 return true
func look(s,id:String)->Dictionary:
 for p in s.map_data().points:
  if p.id==id and go(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func send(n:Control,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=n.get_global_transform_with_canvas()*p;root.push_input(e,true);await process_frame
func move(n:Control,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=n.get_global_transform_with_canvas()*p;e.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(e,true);await process_frame
func key(n:Control,name:String):
 var e=InputEventAction.new();e.action=name;e.pressed=true;n._gui_input(e);await process_frame
func run():
 var overlay=OS.get_environment("AWE_REFUGE_OVERLAY")
 if not overlay.is_empty():ck(ProjectSettings.load_resource_pack(overlay,true),"load private candidate overlay")
 var s=S.new();s.set_ecology_enabled(false);look(s,"register");ck(s.register_recruit("Marlow").ok,"actual registration")
 ck(not s.choose_reception_clock("listen").get("ok",false),"clock unavailable until observed")
 var r=look(s,"story-punchclock");ck(r.get("kind","")=="receptionClock","earned actual clock offer")
 if r.get("kind","")!="receptionClock":quit(1);return
 ck(s.save_case("user://190-reception-before.json"),"earned original clock fixture")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.state=s;m.reduced_scene_motion=true;m.start_case();await process_frame
 var initial=s.g.duplicate(true);m.handle(r);await process_frame
 var n=m.layer.get_node_or_null("PhysicalReceptionClock")
 ck(n!=null and n.ready_model,"actual rendered clock and card rack loaded")
 if n==null or not n.ready_model:quit(1);return
 for pt in [n.point(0),n.point(1),n.target()]:ck(Rect2(Vector2.ZERO,n.size).has_point(pt),"physical point inside viewport "+str(pt))
 print("CLOCK POINTS ",[n.point(0),n.point(1),n.target()])
 var dial_before=n.dial.transform
 await send(n,n.point(0),true);await create_timer(.65).timeout
 ck(n.ticks>=1 and n.ticks<10 and s.g==initial and n.dial.transform==dial_before,"tick count without moving hands or committing")
 await send(n,n.point(0),false);ck(n.ticks==0 and not n.locked and s.g==initial,"early release cancels count")
 var p=n.point(1);await send(n,p,true);await move(n,p.lerp(n.target(),.25));await send(n,p.lerp(n.target(),.25),false)
 ck(s.g==initial and n.progress==0,"incomplete card movement returns original")
 n.selected=1;await key(n,"ui_accept");await key(n,"ui_right");await key(n,"ui_cancel")
 ck(s.g==initial and n.progress==0,"keyboard cancellation no state")
 p=n.point(1);var target=n.target();await send(n,p,true);await move(n,target);ck(n.progress>.9 and s.g==initial,"real retained card follows pointer")
 await send(n,target,false);await process_frame
 ck(s.reception_clock_stage()=="seeking","compare route only records intent")
 var direct=S.new();direct.g=initial.duplicate(true);ck(direct.choose_reception_clock("compare").ok and s.g==direct.g,"native canonical equivalent compare")
 ck(not s.choose_reception_clock("listen").get("ok",false),"no second route on same case")
 var reload=S.new();ck(reload.load_case() and reload.reception_clock_stage()=="seeking","comparison intent persists")
 var mail=look(s,"story-quality-misdirected-mail")
 ck(s.reception_clock_stage()=="compared" and not mail.is_empty(),"actual mail observation completes comparison")
 m.close_panel();ck(s.load_case("user://190-reception-before.json"),"restore original earned fixture independently for listen")
 m.load_map();m.refresh_hud();await process_frame;m.handle(r);await process_frame
 n=m.layer.get_node("PhysicalReceptionClock");ck(n.ready_model,"reload clock model")
 var initial_listen=s.g.duplicate(true)
 for k in s.g:
  if initial.get(k)!=s.g[k]:print("RELOAD DIFF ",k)
 n.selected=0;await key(n,"ui_accept")
 await create_timer(2.1).timeout;ck(n.ticks>=4 and n.ticks<10 and s.g==initial_listen,"real timer, mid-count no mutation")
 await create_timer(3.1).timeout
 ck(s.reception_clock_stage()=="listened","ten ticks commits actual native listening")
 direct=S.new();direct.g=initial_listen.duplicate(true);ck(direct.choose_reception_clock("listen").ok and s.g==direct.g,"canonical equivalent listen, original count recorded")
 ck(not s.choose_reception_clock("compare").get("ok",false),"listen excludes compare as before")
 reload=S.new();ck(reload.load_case() and reload.reception_clock_stage()=="listened","listening finding persists")
 print("RECEPTION_190 ",checks-fails,"/",checks);quit(1 if fails else 0)
