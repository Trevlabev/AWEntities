extends SceneTree
var n=0
var failures=0
var stage: Control
func _initialize():call_deferred("run")
func ck(v:bool,msg:String):
 n+=1
 if v:print("PASS ",msg)
 else:failures+=1;printerr("FAIL ",msg)
func add_tool(name:String,config:Array=[],extent:=Vector2(462,199)):
 var t=load("res://scripts/"+name+".gd").new();t.position=Vector2(9,33);t.size=extent
 if not config.is_empty():t.callv("configure",config)
 stage.add_child(t);return t
func press(t:Control,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=down;t._gui_input(e)
func motion(t:Control,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=p;t._gui_input(e)
func key(t:Control,action:String):
 var e=InputEventAction.new();e.action=action;e.pressed=true;t._gui_input(e)
func joy(t:Control,b:int):
 var e=InputEventJoypadButton.new();e.button_index=b;e.pressed=true;t._gui_input(e)
func touch(t:Control,p:Vector2,down:bool):
 var e=InputEventScreenTouch.new();e.position=p;e.pressed=down;t._gui_input(e)
func finger(t:Control,p:Vector2):
 var e=InputEventScreenDrag.new();e.position=p;t._gui_input(e)
func remove_tool(t:Control):
 t.queue_free();await process_frame;await process_frame
func render(t:Control,label:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame;await RenderingServer.frame_post_draw
 await process_frame;await RenderingServer.frame_post_draw
 var im=root.get_texture().get_image()
 if im!=null and not im.is_empty():im.save_png(OS.get_environment("AWE_QA_OUT")+"/"+label+".png")
func quality(t:Control,cam:Camera3D):
 var target=Vector2(t.vp.size);var aspect=t.size.x/t.size.y;ck(absf(target.x/target.y-aspect)<.01 and target.x>=1100 and target.y>=470 and t.vp.msaa_3d==Viewport.MSAA_DISABLED,"bounded, sharp true-aspect Balanced surface "+str(t.name))
func run():
 var overlay=OS.get_environment("AWE_PUZZLE_OVERLAY")
 if not overlay.is_empty() and not ProjectSettings.load_resource_pack(overlay,true):printerr("Overlay failed");quit(1);return
 load("res://scripts/RitualPhysicalUI.gd").set_profile("Balanced")
 root.size=Vector2i(960,576)
 stage=Control.new();stage.size=Vector2(480,288);stage.scale=Vector2(2,2);root.add_child(stage)
 var fold=add_tool("LiveAstralFold",[[2,0],true],Vector2(460,207));await process_frame
 ck(fold.ready_model,"actual Fold rig loaded");quality(fold,fold.cam)
 var prior=fold.draft.duplicate();var edge=fold.mark_point(0,0);press(fold,edge,true);press(fold,edge,false)
 ck(fold.draft==prior,"clicking edge without dragging does not rotate either stone")
 var p=fold.mark_point(0,int(fold.draft[0]));var q=fold.mark_point(0,0)
 press(fold,p,true);motion(fold,q);press(fold,q,false)
 ck(fold.draft[0]==0,"physical clockwise stone movement reaches selected detent")
 var r=fold.mark_point(1,int(fold.draft[1]));var s=fold.mark_point(1,2)
 press(fold,r,true);motion(fold,s);press(fold,s,false)
 ck(fold.draft==[0,2],"both stone marks face each other")
 await render(fold,"01-fold")
 var verified=[];fold.verified.connect(func(o,d):verified.append([o,d]))
 var center=fold.point_for(2);press(fold,center,true);press(fold,center,false)
 ck(verified==[[1,[0,2]]],"actual independent lens submits correct existing orientation")
 await remove_tool(fold)
 var circuit=add_tool("LiveCircuitWorkbench",["intervention",0,true]);await process_frame
 ck(circuit.ready_model,"actual circuit loaded");quality(circuit,circuit.camera)
 var choices=[];circuit.operated.connect(func(c):choices.append(c))
 var cp=circuit.point_for(0)+Vector2(0,9)
 press(circuit,cp,true);press(circuit,cp,false)
 ck(choices.is_empty() and not circuit.committed and circuit.value<.01,"off-center click does not impersonate a lever movement")
 press(circuit,cp,true);motion(circuit,cp+Vector2(0,33));await render(circuit,"02-circuit-gripped");press(circuit,cp+Vector2(0,33),false)
 ck(choices==["disconnect"],"actual horn feed retains existing independent choice")
 await remove_tool(circuit)
 var clock=add_tool("LiveReceptionClock",[true,-80.]);await process_frame
 ck(clock.ready_model,"actual reception clock loaded");quality(clock,clock.camera)
 var records=[];clock.operated.connect(func(c):records.append(c))
 var card=clock.point(1)+Vector2(8,3);var dest=clock.target()+Vector2(8,3)
 press(clock,card,true);motion(clock,card+Vector2(4,0));press(clock,card+Vector2(4,0),false)
 ck(records.is_empty() and not clock.locked,"short card gesture cancels")
 press(clock,card,true);motion(clock,dest);await render(clock,"03-clock-gripped");press(clock,dest,false)
 ck(records==["compare"],"grab offset physical card reaches felt tray")
 await remove_tool(clock)
 var refuge=add_tool("LiveRefugeTable");await process_frame
 ck(refuge.ready_model,"actual refuge rig loaded");quality(refuge,refuge.camera)
 var opened=[];refuge.opened.connect(func():opened.append(true))
 for i in range(3):
  var at=refuge.point(i);press(refuge,at,true);press(refuge,at,false)
 ck(opened.is_empty(),"inspecting all guests does not move belongings or open door")
 var handle=refuge.point(3);press(refuge,handle,true);motion(refuge,handle+Vector2(-46,0));await render(refuge,"04-refuge-hinge");press(refuge,handle+Vector2(-46,0),false)
 ck(opened==[true],"pulling real handle opens door once")
 await remove_tool(refuge)
 var last=add_tool("LiveLastCallCrossing",["ground"]);await process_frame
 ck(last.ready_model,"actual Last Call grounding rig loaded");quality(last,last.camera)
 var routes=[];last.operated.connect(func(m):routes.append(m))
 var clip=last.part_point()+Vector2(6,4);var socket=last.target()+Vector2(6,4)
 press(last,clip,true);motion(last,socket);await render(last,"05-ground-clip");press(last,socket,false)
 ck(routes==["ground"],"real grounding clip commits original route")
 await remove_tool(last)
 var f2=add_tool("LiveAstralFold",[[2,0],true],Vector2(460,207));await process_frame
 f2.selected=0;joy(f2,JOY_BUTTON_A);key(f2,"ui_right")
 ck(f2.draft[0]!=2,"controller A grip plus direction changes actual stone")
 joy(f2,JOY_BUTTON_B)
 ck(f2.draft==[2,0] and f2.active<0,"controller B cancels uncommitted stone")
 await remove_tool(f2)
 var c2=add_tool("LiveCircuitWorkbench",["circuit",0,true]);await process_frame
 var wrong=[];c2.operated.connect(func(c):wrong.append(c))
 var e2=c2.point_for(1);touch(c2,e2,true);finger(c2,e2+Vector2(0,35));touch(c2,e2+Vector2(0,35),false)
 ck(wrong==["both"],"touch independent exit remains genuine wrong choice, not auto-selected")
 await remove_tool(c2)
 var c3=add_tool("LiveCircuitWorkbench",["circuit",1,true]);await process_frame
 var valid=[];c3.operated.connect(func(c):valid.append(c))
 c3.selected=2;joy(c3,JOY_BUTTON_A);joy(c3,JOY_BUTTON_A)
 ck(valid==["verify"],"controller A reaches independent battery test")
 await remove_tool(c3)
 var e3=add_tool("LiveLastCallCrossing",["echo"]);await process_frame
 var echo=[];e3.operated.connect(func(m):echo.append(m))
 var wheel=e3.part_point();touch(e3,wheel,true);finger(e3,wheel+Vector2(46,0));touch(e3,wheel+Vector2(46,0),false)
 ck(echo==["echo"],"touch reflected receiver preserves alternate route")
 await remove_tool(e3)
 var clk=add_tool("LiveReceptionClock",[true,-80.]);await process_frame
 var listen=[];clk.operated.connect(func(c):listen.append(c))
 var clkpoint=clk.point(0);press(clk,clkpoint,true)
 for i in range(10):clk._process(.46)
 await create_timer(.16).timeout
 ck(listen==["listen"],"stopped clock listening retains ten ticks and existing native choice")
 await remove_tool(clk)
 print("STORY PHYSICAL INPUT ",n," checks ",failures," failures");quit(1 if failures else 0)
