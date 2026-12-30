extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func shot(name:String):
 await process_frame;await RenderingServer.frame_post_draw
 if not OS.get_environment("EVIDENCE").is_empty():
  root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+name+".png")
func run():
 var s=State.new()
 ck(s.load_case(OS.get_environment("EARNED")),"restore genuine earned Drowseed encounter")
 if s.g.battle==null:quit(1);return
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.state=s;m.start_case();await process_frame;await process_frame
 m.render_battle_controls("techniques");await process_frame
 var matchers=m.battle_controls.find_children("*","Button",true,false).filter(func(n):return n.get_meta("move_id","")=="Drowsing Pollen")
 ck(matchers.size()==1 and not matchers[0].disabled,"actual native menu offers new signature")
 if matchers.is_empty():quit(1);return
 var btn=matchers[0];btn.grab_focus();await process_frame
 var before=int(s.g.battle.enemy.hp);var pp=int(s.g.party[int(s.g.active)].pp.get("Drowsing Pollen",s.data.moves["Drowsing Pollen"].pp))
 ck(m.battle_detail.text.contains("Cancel next entity action") and btn.accessibility_description==m.battle_detail.text,"focus and accessibility expose actual tactical consequence")
 await shot("01-drowsing-pollen-forecast")
 btn.pressed.emit()
 await create_timer(.35).timeout;await shot("02-committed-animation")
 var limit=12.0
 while m.battle_animating and limit>0.0:
  await create_timer(.1).timeout;limit-=.1
 ck(not m.battle_animating and int(s.g.party[int(s.g.active)].pp.get("Drowsing Pollen",0))==pp-1,"native press spends one PP and returns control")
 ck(s.g.battle!=null and int(s.g.battle.enemy.hp)<before,"real target HP decreased")
 await shot("03-resolved-pollen")
 print("CONVERGENCE UI ",checks," checks / ",failures," failures")
 m.queue_free();await process_frame;quit(1 if failures else 0)
