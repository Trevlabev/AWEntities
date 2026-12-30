extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,m:String):
 checks+=1
 if ok:print("PASS ",m)
 else:failures+=1;push_error(m)
func _initialize():call_deferred("run")
func artpath(id:String,side:String,stage:String)->String:
 return "res://assets/sprites/"+(id+"-"+side+".png" if stage=="idle" else "action/"+id+"-"+side+"-"+stage+".png")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.set_process(false)
 var ids=["AWE-022","AWE-023","AWE-024"]
 for id in ids:
  for side in ["front","back"]:
   var idle=m.battle_actor_texture(id+"-"+side)
   ck(idle is AtlasTexture and idle.atlas.get_width()>=512,id+" "+side+" high-resolution alpha-bounded art")
   if not idle is AtlasTexture:continue
   for stage in ["alert","action"]:
    ck(ResourceLoader.exists(artpath(id,side,stage)),id+" "+side+" "+stage+" authored asset")
   # Actual battle renderer's own texture selection for front and rear
   # is exercised in the subsequent controlled combat presentation.
 for id in ids:
  m.state.new_case();m.state.choose("AWE-004");m.state.visit("road")
  var owned=m.state.owned_unit(id);m.state.g.party[0]=owned
  m.state.begin_battle(id,"wild","Standard Environment",false);m.load_map();m.build_battle();await process_frame;await process_frame
  var before=JSON.stringify(m.state.g)
  for view in [m.enemy_view,m.ally_view]:
   var side="front" if view==m.enemy_view else "back"
   var idle=view.texture
   if not idle is AtlasTexture:ck(false,id+" "+side+" common idle");continue
   var region=idle.region
   ck(m.select_battle_pose(view,"alert") and view.texture is AtlasTexture and view.texture.region==region and view.texture.atlas.resource_path.ends_with(id+"-"+side+"-alert.png"),id+" "+side+" anticipation retains shared optical crop")
   ck(m.select_battle_pose(view,"action") and view.texture is AtlasTexture and view.texture.region==region and view.texture.atlas.resource_path.ends_with(id+"-"+side+"-action.png"),id+" "+side+" attack retains shared optical crop")
   view.texture=idle;m.configure_creature_pose(view,id)
   await m.actor_gesture(view,"strike",-1.0 if side=="front" else 1.0)
   ck(view.texture==idle,id+" "+side+" actual timed gesture restores the same idle")
  ck(JSON.stringify(m.state.g)==before,id+" presentation-only motion does not mutate battle state")
 for p in m.find_children("*","AudioStreamPlayer",true,false):p.stop()
 m.queue_free();await process_frame
 print("THRESHOLD FAMILY ART ",checks," checks / ",failures," failures");quit(1 if failures else 0)
