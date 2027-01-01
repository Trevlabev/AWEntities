extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,t:String):
 checks+=1
 if ok:print("PASS ",t)
 else:fails+=1;printerr("FAIL ",t)
func _initialize():call_deferred("run")
# Earned continuous campaign save; isolated supplemental site admission
# fixture uses real map cells and native observation, not a fabricated flag.
func site(s,map_id,point)->bool:
 s.visit(map_id)
 for p in s.field_points():
  if p.id!=point:continue
  for d in [Vector2i(0,1),Vector2i(1,0),Vector2i(0,-1),Vector2i(-1,0)]:
   var pos=Vector2i(p.x,p.y)+d
   if s.valid_cell(pos,s.map_data()) and s.point_at(pos).is_empty() and s.door_at(pos).is_empty():
    s.g.x=pos.x;s.g.y=pos.y;s.g.dir="up" if d.y==1 else "down" if d.y==-1 else "left" if d.x==1 else "right";return s.nearby(point)
 return false
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func drag(n:Control,a:Vector2,b:Vector2):
 var tx=n.get_global_transform_with_canvas()
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=tx*a;root.push_input(e,true);await process_frame
 var move=InputEventMouseMotion.new();move.button_mask=MOUSE_BUTTON_MASK_LEFT;move.position=tx*b;root.push_input(move,true);await process_frame
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=tx*b;root.push_input(e,true);await process_frame
func touch(n:Control,a:Vector2,b:Vector2):
 var e=InputEventScreenTouch.new();e.index=0;e.pressed=true;e.position=a;n._gui_input(e);await process_frame
 var m=InputEventScreenDrag.new();m.index=0;m.position=b;n._gui_input(m);await process_frame
 e=InputEventScreenTouch.new();e.index=0;e.pressed=false;e.position=b;n._gui_input(e);await process_frame
func key(n:Control,a:String):
 var e=InputEventAction.new();e.action=a;e.pressed=true;n._gui_input(e);await process_frame
func operate(n:Control,i:int):
 var name="PX_Action"+str(i)
 var p=n.part_point(name);var q=n.slot_point() if n._is_drag(name) else p+Vector2(0,18) if n._is_axis(name) else p
 await drag(n,p,q)
func run():
 var s=S.new();ck(s.load_case("user://right-of-return-full.json"),"real connected campaign save")
 s.set_ecology_enabled(false)
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=s;a.reduced_scene_motion=true;a.start_case();await process_frame
 for def in s.coherence.puzzles:
  if def.id=="coh-par-index":
   s.recover()
   ck(site(s,"archive","annexScanner"),"actual annex entrance")
   s.interact("annexScanner");ck(s.flag("annexAccess"),"existing threshold admission")
   var door=s.map_data().doors.filter(func(d):return d.to=="annex")[0]
   ck(go(s,Vector2i(door.x,door.y)) and s.g.map=="annex","actual annex doorway")
   ck(site(s,"annex","annexInscription"),"native inscription")
   s.interact("annexInscription")
   for p in s.data.annexPlates:ck(go(s,Vector2i(p.x,p.y)),"native seal walk "+p.label)
   ck(s.flag("annexSolved"),"native annex solved before optional study")
  ck(site(s,def.map,def.point),"actual local admission "+def.id)
  if not def.get("records",[]).all(func(r):return s.g.observations.has(r)):s.interact(def.point)
  var offers=s.coherence_offers(def.point).filter(func(r):return r.id==def.id)
  ck(offers.size()==1,"native available physical study")
  if offers.is_empty():quit(1);return
  ck(s.save_case("user://189-"+def.id+"-before.json"),"earned qualified study checkpoint")
  a.close_panel();a.load_map();a.refresh_hud();await process_frame
  a.open_coherence_offer(def.point,offers[0]);await process_frame
  var n=a.layer.get_node_or_null("LiveParadoxInstrument")
  ck(a.layer.name=="PhysicalFieldStudy" and n!=null and n.ready_model,"actual rendered physical study replaces buttons")
  if n==null or not n.ready_model:quit(1);return
  var l=a.layer.get_node_or_null("PhysicalStudyBrief")
  ck(l!=null and l.get_visible_line_count()==l.get_line_count() and l.size.x<=452.5 and l.get_line_count()<=3,"full authored evidence clue readable")
  ck(n.controls.size()==def.actions.size()+3,"every authored operation has a physical part "+str(n.controls)+" count="+str(def.actions.size()))
  for part in n.controls:ck(Rect2(Vector2.ZERO,n.size).has_point(n.part_point(part)),"reachable physical control "+part)
  ck(n.has_focus(),"physical focus receives keyboard or controller without clicking")
  var before=s.g.duplicate(true)
  await drag(n,n.part_point("PX_Record"),n.part_point("PX_Record"))
  ck(s.g==before and n.state.log.is_empty(),"premature filing does not touch native history")
  if def.id=="coh-par-clock":
   await drag(n,n.part_point("PX_Action0"),n.part_point("PX_Action0")+Vector2(4,70))
   ck(n.state.log.is_empty(),"unseated physical card costs no action")
   n.selected=0;await key(n,"ui_accept");await key(n,"ui_right");await key(n,"ui_accept")
   ck(n.state.log==[0] and s.g==before,"controller places physical previous card without filing")
   await operate(n,1);await operate(n,2)
  elif def.id=="coh-par-mail":
   await operate(n,1);ck(not n.state.solved and s.g==before,"unsupported mail claim does not file")
   await drag(n,n.part_point("PX_Reset"),n.part_point("PX_Reset"))
   ck(n.state.log.is_empty(),"actual reset restores the unfiled observation")
   await operate(n,0)
  elif def.id=="coh-par-path":
   for i in def.solution:await touch(n,n.part_point("PX_Action"+str(int(i))),n.slot_point())
  else:
   for i in def.solution:await operate(n,int(i))
  ck(n.state.solved and s.g==before,"physical solution prepared, durable state unchanged")
  ck(n.state.log==def.solution.map(func(i):return int(i)),"native authoritative action sequence "+def.id)
  await drag(n,n.part_point("PX_Record"),n.part_point("PX_Record"));await process_frame
  ck(s.g.coherence.findings.has(def.id),"native record filed through physical contact "+def.id)
  var old=before.duplicate(true);old.erase("coherence");var current=s.g.duplicate(true);current.erase("coherence")
  ck(current==old,"optional apparatus cannot change canonical world, party or progression")
  ck(not s.coherence_file_puzzle(def.id,def.point,def.solution,"user://189-duplicate.json"),"repeat reward/history denied")
  a.close_panel()
 ck(s.save_case("user://189-optional-studies-complete.json"),"all optional studies save")
 var r=S.new();ck(r.load_case("user://189-optional-studies-complete.json") and s.coherence.puzzles.all(func(d):return r.g.coherence.findings.has(d.id)),"eight real findings survive reload")
 print("LIVE PARADOX ",checks-fails,"/",checks);quit(int(fails>0))
