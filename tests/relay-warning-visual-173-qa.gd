extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func pause(sec:float):await create_timer(sec).timeout
func snap(name:String):
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("QA_OUT")+"/"+name+".png")
func run():
 var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main);await pause(.3)
 var s=main.state
 ck(s.load_case("user://warning-ready-preserve.json"),"earned return and acknowledged witness")
 # The player stands where the native return placed them. Step once to the
 # actual residue's interaction range rather than injecting a case flag.
 var origin=s.position()
 var reached=false
 for d in [Vector2i(1,0),Vector2i(0,1)]:
  if s.step(d.x,d.y):reached=true;break
 ck(reached and s.position()!=origin,"normal local step to receiver")
 main.start_case();await pause(.6)
 ck(main.field_context_action().point.get("id","")=="interference:INT-13","actual adjacent action advertises manifested receiver")
 main.use_near();await pause(.3)
 ck(is_instance_valid(main.layer) and main.layer.name=="RelayWarningComparison","actual field interaction opens read-only receiver")
 if not is_instance_valid(main.layer) or main.layer.name!="RelayWarningComparison":quit(1);return
 var slider=main.layer.get_node("WarningReadHeadSlider") as HSlider
 var apply=main.layer.get_node("FileRelayWarningComparison") as Button
 ck(slider!=null and apply!=null and apply.disabled,"fresh read head cannot file")
 await snap("01-warning-parked")
 slider.value=0.0;await pause(.2)
 ck(apply.disabled and main.layer.get_node("WarningSource").text=="SOURCE / READ","source read leaves local gate closed")
 await snap("02-original-source")
 slider.value=1.0;await pause(.2)
 ck(not apply.disabled and main.layer.get_node("WarningLocal").text=="LOCAL / READ","local reading enables attestation")
 await snap("03-local-warning")
 apply.pressed.emit();await pause(.55)
 ck(s.g.observations.has("relay-independent-warning"),"real UI button commits native archive")
 if is_instance_valid(main.cast_intro_layer):main.finish_cast_intro();await pause(.35)
 await snap("04-vale-response")
 main.show_institutional_record("relay-independent-warning",main.close_panel);await pause(.3)
 ck(main.layer.name=="InstitutionalRecord","native archive renders retained document")
 await snap("05-archive")
 quit(int(fails>0))
