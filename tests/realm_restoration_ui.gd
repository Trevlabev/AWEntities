extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("user://"+name+".png")
func load_record(m,name:String)->bool:
 var s=State.new()
 var ok=s.load_case(OS.get_environment("RETURN_FIXTURES")+"/"+name+".json")
 ck(ok,"load earned gameplay fixture "+name)
 if not ok:return false
 m.state=s;m.start_case();await process_frame
 m.reduced_scene_motion=true
 return true
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 if not await load_record(m,"return-archive-before"):quit(1);return
 await capture("astral-archive-restored")
 ck(m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("finish-astral-archive.webp"),"actual restored archive floor")
 var route=m.state.route(Vector2i(11,7));ck(not route.is_empty(),"native walking route to Hingelet")
 for d in route.steps:await m.do_step(d);await process_frame
 ck(m.state.nearby("wild101"),"walk to the actual threshold entity")
 var before=m.state.g.party.duplicate(true)
 m.handle(m.state.interact("wild101"));await process_frame
 ck(m.state.g.battle==null,"direct ritual offer, no partner combat")
 var buttons=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="BEGIN RITUAL")
 ck(buttons.size()==1,"actual direct ritual button")
 if buttons.size()!=1:quit(1);return
 m.reduced_scene_motion=false;buttons[0].pressed.emit();await process_frame
 # Explicitly exercise the retained direct-input accessibility path; the default physical mechanism has its own native tests.
 if not m.ritual_direct_controls:
  m.layer.get_node("RitualInputMode").pressed.emit();await process_frame
 ck(m.layer.name=="DirectExposure" and m.layer.get_node("RitualEntity").texture.get_image().get_data()==m.battle_actor_texture("AWE-101-front").get_image().get_data(),"actual protagonist and Hingelet reveal")
 await capture("hingelet-ritual");await create_timer(.8).timeout;await capture("hingelet-ritual-motion")
 for cmd in ["observe","inscribe","inscribe_archive","ground","attune","anchor","seal"]:
  var control=m.layer.get_node_or_null("RitualAction_"+cmd)
  ck(is_instance_valid(control),"actual ritual command "+cmd)
  if control==null:quit(1);return
  control.pressed.emit();await process_frame
 ck(m.state.g.battle==null and m.state.g.party.size()==before.size()+1 and m.state.g.party[-1].id=="AWE-101","ritual binds one individual")
 ck(m.state.g.party[0]==before[0],"no partner health or XP changed")
 ck(m.state.g.directExposure.resolved.has("astral_archive:wild101") and m.state.point_at(Vector2i(11,7)).is_empty(),"site now vacant")
 await capture("hingelet-bound")
 var sid=m.state.g.party[-1].specimen_id;ck(m.state.save_case("user://hingelet-bound.json"),"save actual bound record")
 var restored=State.new();ck(restored.load_case("user://hingelet-bound.json") and restored.g.party[-1].specimen_id==sid,"restore exact individual")
 restored.set_field_lead(restored.g.party.size()-1);restored.award_field_growth(14*3)
 ck(restored.manifestation_details(0).ready,"real ritual proof admits levelled evolution")
 var evolution=restored.manifest_partner(0);ck(evolution.ok and restored.g.party[0].id=="AWE-102" and restored.g.party[0].specimen_id==sid,"real evolution retains individual")
 for pair in [["return-gallery-before","astral-gallery-restored"],["return-tribunal-guardian","astral-tribunal-restored"],["return-underpass-bridge","dark-underpass-restored"],["return-signal-before","dark-signal-restored"],["return-platform-prepared","dark-platform-restored"]]:
  if not await load_record(m,pair[0]):quit(1);return
  await capture(pair[1])
  if pair[0]=="return-signal-before":
   ck(m.world.get_node("FloorDetails").find_children("RealmRestoration_*","Sprite2D",true,false).size()>=3,"actual original facade and switchgear displayed")
 for pair in [["return-tribunal-guardian","astral_guardian","AWE-110"],["return-platform-prepared","dark_guardian","AWE-039"]]:
  if not await load_record(m,pair[0]):quit(1);return
  var r=m.state.start_tribunal_battle() if pair[1]=="astral_guardian" else m.state.resolve_dark("confront")
  ck(m.state.g.battle!=null and m.state.g.battle.kind==pair[1],"actual story boss admitted")
  if m.state.g.battle==null:quit(1);return
  m.show_battle();await process_frame;await capture(pair[2]+"-phase1")
  # The focused visual test supplies a near-defeat meter; the connected
  # three-starter journey separately exercises actual combat progression.
  m.state.g.battle.enemy.hp=1
  await m.battle_use("move","Strike");await process_frame
  ck(m.state.g.battle!=null and m.state.g.battle.phase==2,"actual transformation committed")
  ck(m.enemy_view.texture.resource_path.ends_with(pair[2]+"-phase2.png"),"actual unique transformed sprite")
  await capture(pair[2]+"-phase2")
 print("REALM RESTORATION UI ",checks," checks ",failures," failures");quit(1 if failures else 0)
