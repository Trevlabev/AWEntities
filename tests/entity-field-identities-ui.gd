extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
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
 # Isolated native UI fixture: uses real existing assets, Main, battle
 # and controls. Not an earned Wispup specimen save or public release.
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var s=S.new()
 ck(s.load_case("user://01-Alder-trail-roaming-specimen.json"),"earned map and campaign backdrop loads")
 s.g.party=[s.owned_unit("AWE-028",16)];s.g.active=0;s.set_ecology_enabled(false)
 s.begin_battle("AWE-016","wild","Standard Environment",false,12)
 var p=s.g.party[0];p.equipped_moves=["Umbra Bite"];p.pp["Umbra Bite"]=8
 s.g.battle.enemy.maxHp=130;s.g.battle.enemy.hp=130
 s.g.battle.enemy.moves=["Strike"];s.g.battle.enemy.pp={"Strike":10}
 s.g.battle.accuracy_seed=1
 ck(s.action("move","Umbra Bite").get("ok",false),"native technique creates Fear before showing UI")
 m.state=s;m.reduced_scene_motion=true;m.start_case();await process_frame
 ck(m.enemy_view!=null and m.enemy_view.get_meta("CreatureArtId","")=="AWE-016","canonical opposing asset in Main")
 var buttons=m.battle_controls.get_children().filter(func(n):return n is Button and n.get_meta("quick_move","")=="Umbra Bite")
 if buttons.is_empty():ck(false,"actual quick technique button exists");quit(1);return
 buttons[0].grab_focus();await process_frame
 ck(buttons[0].has_focus(),"keyboard focus selects the actual technique")
 ck(is_instance_valid(m.battle_detail) and m.battle_detail.text.contains("NIGHT HUNT"),"native technique inspector explains conditional rule")
 ck(m.battle_detail.accessibility_name.contains("NIGHT HUNT"),"accessible name explains conditional rule")
 await capture("night-hunt-battle-native")
 s.g.battle=null;m.clear(m.battle_layer);await process_frame
 m.show_partner_details(0,false);await process_frame
 var desc=m.layer.find_child("AbilityDescription",true,false)
 ck(desc!=null and desc.text.contains("Darkness damage +15% vs fear (wild only)"),"native partner profile shows exact requirement")
 await capture("night-hunt-profile-native")
 m.queue_free();await process_frame
 print("ENTITY FIELD IDENTITIES UI ",checks," checks / ",failures," failures; rendering=",DisplayServer.get_name())
 quit(int(failures>0))
