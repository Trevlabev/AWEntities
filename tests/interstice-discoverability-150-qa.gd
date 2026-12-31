extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0;var f=0
func ck(v:bool,m:String):
 n+=1
 if v:print("PASS ",m)
 else:f+=1;push_error(m)
func _initialize():call_deferred("run")
func label_text(layer:Node)->String:
 return " ".join(layer.find_children("*","Label",true,false).map(func(x):return x.text))
func run():
 var s=S.new();ck(s.load_case("user://150-before-vale-lesson.json"),"earned actual pre-training lab fixture")
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame;a.reduced_scene_motion=true;a.state=s;a.start_case();await process_frame
 a.show_party();await process_frame
 var p=a.layer.get_node_or_null("PartyProjection")
 ck(p is Button and p.text=="INTERSTICE","visible Interstice entry even before clearance")
 if p:p.pressed.emit();await process_frame
 ck(label_text(a.layer).contains("Vale’s supervised lesson"),"early access explains mandatory lesson")
 a.close_panel();await process_frame
 s=S.new();ck(s.load_case("user://chapter-before-rhea.json"),"earned post-lesson fixture")
 a.state=s;a.start_case();await process_frame;a.show_menu();await process_frame
 var m=a.layer.get_node_or_null("TerminalInterstice")
 ck(m is Button and m.text=="INTERSTICE","clear explicit field terminal entry")
 if m:m.pressed.emit();await process_frame
 ck(label_text(a.layer).contains("deployment clearance from Mercer"),"post-lesson explains deployment requirement")
 a.close_panel();await process_frame
 var late=S.new();ck(late.load_case("user://episode-zero-qualified-AWE-004.json"),"earned deployed save")
 for p2 in late.field_points():
  var route=late.route(Vector2i(p2.x,p2.y));if route.is_empty():continue
  for d in route.steps:late.step(d.x,d.y)
  if late.projection_available():break
 ck(late.projection_available(),"actual open tile permits projection")
 a.state=late;a.start_case();await process_frame;a.show_party();await process_frame
 p=a.layer.get_node_or_null("PartyProjection");ck(p is Button,"deployed party entry persists")
 if p:p.pressed.emit()
 for i in range(120):
  if not a.field_transitioning:break
  await create_timer(.025).timeout
 ck(late.g.map=="interstice" and a.world.name=="Map_interstice","real actual Interstice map still works")
 for au in a.find_children("*","AudioStreamPlayer",true,false):au.stop()
 a.queue_free();await process_frame;print("INTERSTICE DISCOVERABILITY ",n-f,"/",n);quit(int(f>0))
