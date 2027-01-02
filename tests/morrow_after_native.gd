extends SceneTree
var passed=0
var failed=0
func ck(ok:bool,why:String):
 if ok:passed+=1;print("PASS ",why)
 else:failed+=1;printerr("FAIL ",why)
func _initialize():call_deferred("run")
func run():
 var a=OS.get_cmdline_user_args()
 if a.size()>1:ck(ProjectSettings.load_resource_pack(a[1],true),"candidate mounted")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await create_timer(.14).timeout
 ck(m.has_method("present_morrowcall_aftermath"),"actual map aftermath presentation implemented")
 if failed:quit(1);return
 ck(m.state.load_case(a[0]+"/before-morrow-victory.json"),"earned pre-victory case")
 m.reduced_scene_motion=true;m.start_case();await create_timer(.14).timeout
 var action=JSON.parse_string(FileAccess.get_file_as_string(a[0]+"/before-morrow-victory-move.json"))
 var s=m.state
 await m.battle_use(str(action.kind),str(action.arg),0)
 await create_timer(.2).timeout
 ck(s.g.battle==null and s.g.deadAirChapter.relay.phase=="resolved","native actual victory and route gate")
 ck(s.point_available("chapter2-relay-route") and not s.point_available("chapter2-relay-morrowcall"),"native route available; defeated manifestation removed")
 var actor=m.world.get_node_or_null("Objects/Point_chapter2-relay-morrowcall")
 ck(is_instance_valid(actor) and not actor.visible,"actual world sprite hidden after victory")
 var before=s.g.duplicate(true)
 await m.present_morrowcall_aftermath()
 ck(s.g==before,"aftermath is presentation-only, no duplicate reward or native outcome")
 ck(not m.busy,"reduced-motion aftermath restores field authority")
 print("MORROW AFTERMATH NATIVE ",passed,"/",passed+failed);quit(int(failed>0))
