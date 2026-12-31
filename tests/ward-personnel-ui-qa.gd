extends SceneTree
var failures:=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.state.choose("AWE-004");m.state.g.flags.training=true;m.state.g.flags.rival=true;m.state.g.rheaEvaluation="won";m.state.visit("lab")
 var point=m.state.map_data().points.filter(func(p):return p.id=="rival")[0]
 for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  var q=Vector2i(point.x,point.y)+d
  if m.state.valid_cell(q,m.state.map_data()) and m.state.point_at(q).is_empty() and m.state.door_at(q).is_empty():m.state.g.x=q.x;m.state.g.y=q.y;break
 m.load_map()
 var conversation=m.state.interact("rival")
 ck(conversation.kind=="rheaPersonal","native personal scene after evaluation")
 ck(conversation.pages.filter(func(p):return p.get("illustration","")=="ward-personnel-photo").size()==1,"only original Ward testimony carries the photo")
 m.handle(conversation);await process_frame
 var seen:=0
 for i in range(10):
  if m.layer.name=="RheaPersonalChoice":break
  if m.layer.get_node_or_null("WardPersonnelPhotograph")!=null:
   seen+=1
   var photo=m.layer.get_node("WardPersonnelPhotograph")
   ck(photo.texture!=null and photo.texture.resource_path.ends_with("ward-personnel-photo.webp"),"actual canonical archive-photo closeup renders")
   ck(photo.position.y+photo.size.y<142,"photograph remains above dialogue")
   ck(m.layer.find_children("*","Label",true,false).any(func(n):return n.text=="E. WARD  /  STATUS: MISSING"),"missing status not altered to death or confirmed cause")
  m.advance_page();await process_frame
 ck(seen==1 and m.layer.name=="RheaPersonalChoice","image clears before existing player choice")
 var button=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with("I WANT TO HELP PEOPLE"))[0]
 button.pressed.emit();await process_frame
 ck(m.state.g.rheaMotivation=="help","existing native state commits selected motivation")
 m.queue_free();await process_frame;quit(1 if failures else 0)
