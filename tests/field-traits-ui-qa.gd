extends SceneTree
const S=preload("res://scripts/State.gd")
var checks:=0
var failures:=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:failures+=1;printerr("FAIL "+msg)
func _initialize():call_deferred("run")
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+name+".png")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var s=S.new()
 ck(s.load_case("user://field-trait-current.json"),"actual saved Relaygon encounter loads in Main")
 m.state=s;m.start_case();m.reduced_scene_motion=true;await process_frame
 ck(m.enemy_view!=null and m.enemy_view.get_meta("CreatureArtId","")=="AWE-100","registered canonical Relaygon battle sprite")
 var p=s.g.party[int(s.g.active)]
 var names=s.equipped_techniques(p).filter(func(n):return s.data.moves[n].kind=="special" and int(s.data.moves[n].power)>0 and s.move_details(n).allowed)
 if names.is_empty():ck(false,"equipped special attack exists");quit(1);return
 var d=s.move_details(names[0])
 var button=m.battle_controls.get_children().filter(func(n):return n is Button and n.get_meta("quick_move","")==names[0])
 if button.is_empty():ck(false,"actual quick technique button exists");quit(1);return
 button[0].grab_focus();await process_frame
 ck(button[0].has_focus(),"actual keyboard focus selects the special technique")
 ck(is_instance_valid(m.battle_detail) and m.battle_detail.text.contains("SIGNAL FILTRATION"),"actual technique inspector communicates passive adjustment")
 ck(m.battle_detail.accessibility_name.contains("SIGNAL FILTRATION"),"keyboard and accessible technique text")
 await capture("field-trait-battle-actual")
 m.clear(m.battle_layer);await process_frame
 var bound=S.new()
 ck(bound.load_case("user://vox-evolved.json"),"genuine evolved Relaygon record loads")
 m.state=bound;m.start_case();await process_frame
 var i=bound.g.party.find_custom(func(u):return u.id=="AWE-100")
 ck(i>=0,"owned Relaygon available")
 m.show_partner_details(i,false);await process_frame
 var desc=m.layer.find_child("AbilityDescription",true,false)
 ck(desc!=null and desc.text.contains("Special damage reduced 15% in broadcast fields") and desc.text.contains("FIELD"),"actual partner profile explains contextual trait")
 await capture("field-trait-profile-actual")
 m.queue_free();await process_frame
 print("FIELD TRAITS UI ",checks," checks / ",failures," failures; rendering=",DisplayServer.get_name())
 quit(int(failures>0))
