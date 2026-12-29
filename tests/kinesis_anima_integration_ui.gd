extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(v:bool,msg:String):
 if not v:failures+=1;push_error(msg)
 else:print("PASS "+msg)
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=State.new()
 if not s.load_case("user://four-affinity-battle-AWE-049.json"):push_error("actual encounter test fixture unavailable");quit(1);return
 app.state=s;app.start_case();app.show_battle();await process_frame
 var view=app.ally_view
 ck(view.get_meta("CreatureArtId","")=="AWE-004","actual combat starter")
 ck(view.get_meta("KinesisAction","")=="idle","starter uses original animated battle atlas")
 var before=s.portable_record()
 await app.actor_gesture(view,"strike",1.0)
 ck(view.get_meta("KinesisAction","")=="idle","committed gesture restores idle atlas")
 ck(s.portable_record()==before,"animation cannot change actual game record")
 app.reduced_scene_motion=true;await process_frame
 ck(view.scale==Vector2.ONE,"reduced motion keeps scale steady")
 ck(view.get_meta("KinesisFrame",-1)==0,"reduced motion freezes to first frame")
 ck(app.enemy_view.get_meta("KinesisAction","")=="","nonstarter retains existing presentation")
 quit(1 if failures else 0)
