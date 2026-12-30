extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var s=State.new();ck(s.load_case(OS.get_environment("ROAD_ACTION")) and s.g.map=="road","real earned case at the road folio")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.state=s;m.start_case();m.set_process(false);await process_frame
 var c=m.field_context_action();var initial=str(c.point.get("id",""));var initial_caption=m.action_button.tooltip_text
 print("INITIAL ",initial," CAPTION ",initial_caption)
 ck(not initial.is_empty() and initial.begins_with("research-packet-"),"initial HUD visibly advertises the folio")
 m.reduced_scene_motion=true
 m.action_button.button_down.emit()
 var changed=false
 for i in range(64):
  m.advance_idle_patrol(1.7)
  c=m.field_context_action()
  if not c.point.is_empty() and str(c.point.id)!=initial:
   changed=true;break
 ck(changed,"actual idle patrol changes the adjacent action target")
 if changed:
  print("NEW ",c.point.id," LABEL ",c.point.label," CAPTION ",m.action_button.tooltip_text)
  ck(m.action_button.tooltip_text.contains(str(c.point.label)),"HUD caption updates with the new actual target without a movement input")
  ck(s.g.battle==null and s.g.dossierRecovered.is_empty(),"passive action projection has no gameplay effect")
  m.action_button.pressed.emit();await process_frame
  ck(s.g.dossierRecovered.has("AWE-037") and s.g.battle==null and m.layer.name=="ResearchArchive","a held folio button still recovers the advertised reachable file instead of opening the new roaming creature")
 m.close_panel()
 var t=State.new();ck(t.load_case(OS.get_environment("ROAD_ACTION")),"same authentic case for no-longer-near action")
 m.state=t;m.start_case();await process_frame;m.reduced_scene_motion=true
 var target=""
 for i in range(65):
  var ct=m.field_context_action();if ct.point.get("kind","")=="wild":target=str(ct.point.id);break
  m.advance_idle_patrol(1.7)
 ck(not target.is_empty(),"actual mobile creature becomes the advertised action")
 if not target.is_empty():
  m.action_button.button_down.emit()
  var pt=t.field_points().filter(func(p):return p.id==target)[0];var away=t.position()-Vector2i(pt.x,pt.y)
  ck(t.step(away.x,away.y) and not t.nearby(target),"held creature target leaves interaction range")
  m.refresh_hud(false);var before=JSON.stringify(t.g);m.action_button.pressed.emit();await process_frame
  ck(JSON.stringify(t.g)==before and t.g.battle==null and not m.modal,"released old target does not open a different action or commit gameplay")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame
 print("OVERWORLD ACTION ",checks," checks / ",failures," failures");quit(1 if failures else 0)
