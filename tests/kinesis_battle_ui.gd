extends SceneTree
const State=preload("res://scripts/State.gd")
const Poses=preload("res://scripts/ActorPoseLibrary.gd")
var failed=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failed+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=State.new()
 if not s.load_case("user://four-affinity-battle-AWE-049.json"):push_error("earned field fixture missing");quit(1);return
 app.state=s;app.start_case();await process_frame
 var before=int(s.g.battle.turn)
 var original_hp=int(s.g.battle.enemy.hp)
 app.battle_use("move","Tessellate",0.0)
 await process_frame
 var e=app.battle_effects.find_children("KinesisMotion_tessellate","Sprite2D",true,false)
 ck(e.size()==1,"real Tessellate action uses source effect atlas")
 var commit=s.portable_record()
 app.battle_use("move","Tessellate",0.0)
 ck(s.portable_record()==commit,"double action while animation active cannot commit twice")
 for i in range(160):
  if not app.battle_animating:break
  await create_timer(.05).timeout
 ck(not app.battle_animating,"battle command becomes available again")
 ck(s.g.battle==null or int(s.g.battle.turn)==before+1,"animation preserves one turn")
 ck(s.g.battle==null or int(s.g.battle.enemy.hp)<original_hp,"canonical attack resolved")
 var actor=Sprite2D.new();root.add_child(actor)
 Poses.set_world_pose(actor,"rhea","talk",38.0,false)
 ck(actor.texture is AtlasTexture and actor.has_meta("ActorMotion"),"world cinematic actor uses authentic talking frames")
 var first=actor.texture.region;await create_timer(.2).timeout
 ck(actor.texture.region!=first,"world actor changes actual atlas frame")
 Poses.stop_world_motion(actor)
 var still=actor.texture.region;await create_timer(.2).timeout
 ck(actor.texture.region==still,"restoration stops pose playback")
 print("KINESIS BATTLE UI failures ",failed);quit(1 if failed else 0)
