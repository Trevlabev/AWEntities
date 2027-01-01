extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,label:String):
 if ok:print("PASS "+label)
 else:fails+=1;push_error(label)
func _initialize():call_deferred("run")
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("user://"+name+".png")
func load_fixture(m,name:String)->bool:
 var folder=OS.get_environment("RETURN_FIXTURES")
 var s=State.new()
 if not s.load_case(folder+"/"+name+".json"):
  ck(false,"fixture "+name+" failed");return false
 m.state=s;m.start_case()
 await process_frame
 return true
func press(m,caption:String)->bool:
 if m.layer==null:return false
 var buttons=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text==caption and not b.disabled)
 ck(buttons.size()==1,"actual control "+caption)
 if buttons.size()!=1:return false
 buttons[0].pressed.emit();await process_frame
 return true
func wait_ready(m):
 for i in range(150):
  if not m.field_transitioning:break
  await create_timer(.03).timeout
 await process_frame
func pages(m):
 var limit=m.page_queue.size()+1
 for i in range(limit):
  m.advance_page();await process_frame
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 if not await load_fixture(m,"return-carrier-field"):quit(1);return
 m.reduced_scene_motion=true;m.handle(m.state.interact("benediction"));await process_frame
 if not await press(m,"ISOLATE SIGNAL"):quit(1);return
 ck(m.layer.name=="CarrierField" and m.state.g.battle==null,"prepared intervention is distinct from combat")
 await capture("return-carrier-intervention")
 m.layer.get_node("CarrierFieldChoice1").pressed.emit();await process_frame
 ck(m.state.g.returnSpine.carrier_steps.is_empty(),"wrong reading has no mutation")
 for i in [0,1,0]:
  m.layer.get_node("CarrierFieldChoice"+str(i)).pressed.emit();await process_frame
 ck(m.state.flag("carrierSeparated") and m.state.flag("boss") and m.state.g.battle==null,"actual UI three findings resolve carrier")
 if not await load_fixture(m,"return-before-rupture"):quit(1);return
 m.reduced_scene_motion=false;m.handle(m.state.interact("return-radio"));await process_frame
 ck(m.state.g.map=="motel","dialogue before rupture is in-world")
 await capture("return-motel-prelude")
 await pages(m);await wait_ready(m)
 ck(m.state.g.map=="astral_approach" and m.world.name=="Map_astral_approach" and m.state.g.returnSpine.ruptured,"actual cinematic commits and loads Astral")
 await capture("return-astral-arrival")
 await press(m,"CONTINUE")
 if not await load_fixture(m,"return-before-fold"):quit(1);return
 m.reduced_scene_motion=true
 var console=m.world.get_node("Objects/Point_astral-fold-console")
 ck(console.visible and console.texture.resource_path.ends_with("astral-relation-console-painterly.png"),"donor console in actual connected map")
 var gate=m.world.get_node("Objects/Door_astral_archive") if m.state.astral_expanded() else m.world.get_node("Objects/Door_astral_vault")
 ck(gate.texture.resource_path.ends_with("astral-threshold-painterly.png") and gate.modulate!=Color.WHITE,"authoritative closed heart gate retains painted art")
 await capture("return-donor-console")
 m.handle(m.state.interact("astral-fold-console"));await process_frame
 m.layer.get_node("FoldOrientation1").pressed.emit();await process_frame
 ck(m.state.valid_cell(Vector2i(9,5),m.state.map_data()),"actual Fold geometry now traversable")
 var slab=m.world.get_node("FloorDetails/ResonantCrossings/FoldCell_9_5/RenderedBasalt")
 ck(slab.texture.resource_path.ends_with("astral-fold-slab.png"),"new original Blender slab at exact collision cell")
 if not await load_fixture(m,"return-after-fold"):quit(1);return
 var lens=m.world.get_node("Objects/Point_astral-witness-lens")
 ck(lens.visible and lens.texture.resource_path.ends_with("astral-observation-lens-painterly.png"),"new lens visible after Fold from real journey")
 await capture("return-donor-lens")
 if not await load_fixture(m,"return-switch-offer"):quit(1);return
 var before=m.state.g.party.duplicate(true)
 m.handle(m.state.interact("return-switch"));await process_frame
 await capture("return-switch-offer")
 if not await press(m,"BEGIN RITUAL"):quit(1);return
 # Explicitly exercise the retained direct-input accessibility path; the default physical mechanism has its own native tests.
 if not m.ritual_direct_controls:
  m.layer.get_node("RitualInputMode").pressed.emit();await process_frame
 ck(m.layer.name=="DirectExposure" and m.layer.get_node("RitualEntity").texture.resource_path.ends_with("return-switch.png"),"real protagonist art and actual unique artifact in direct ritual UI")
 await capture("return-switch-ritual")
 for cmd in ["inscribe","anchor","attune","seal"]:
  var b=m.layer.get_node_or_null("RitualAction_"+cmd)
  ck(b is Button,"actual artifact command "+cmd)
  if b==null:quit(1);return
  b.pressed.emit();await process_frame
 ck(m.state.g.returnSpine.artifact=="bound" and m.state.g.party==before and m.state.g.directExposure.resolved.is_empty(),"artifact bound without recruiting or harming partner")
 await capture("return-switch-bound")
 m.close_panel();m.show_artifacts();await process_frame
 ck(m.layer.find_children("*","Button",true,false).any(func(b):return b.text=="RETURN SWITCH"),"unique recovered artifact is visible in actual Altered Items")
 if await press(m,"RETURN SWITCH"):await capture("return-switch-dossier")
 if not await load_fixture(m,"return-dark-exit"):quit(1);return
 m.reduced_scene_motion=true;m.handle(m.state.interact("dark-exit-note"));await process_frame
 await capture("return-june-exit")
 if not await press(m,"LET JUNE GO FIRST"):quit(1);return
 await wait_ready(m)
 ck(m.state.g.map=="operations" and m.state.g.returnSpine.dark_exit and not m.state.flag("darkReunited"),"actual chosen exit loads Directorate; reunion still requires interaction")
 await capture("return-june-directorate")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame;print("RIGHT OF RETURN UI FAILURES ",fails);quit(1 if fails else 0)
