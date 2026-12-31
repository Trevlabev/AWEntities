extends SceneTree
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error(label)
func frame_signature(t:Texture2D)->Array:
 if t is AtlasTexture:return [t.atlas.resource_path,t.region,t.get_size(),t.filter_clip]
 return [t.resource_path,Rect2(Vector2.ZERO,t.get_size()),t.get_size(),false]
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.set_process(false)
 var state_before=m.state.g.duplicate(true)
 var first=m.battle_actor_texture("AWE-001-front")
 var signature=frame_signature(first)
 var weak=weakref(m.battle_actor_texture("AWE-002-front"))
 var signatures={}
 var peak=0
 for id in range(1,33):
  for side in ["front","back"]:
   var key="AWE-%03d"%id+"-"+side
   if not ResourceLoader.exists("res://assets/sprites/"+key+".png"):continue
   var t=m.battle_actor_texture(key)
   ck(t!=null and t.get_width()>0 and t.get_height()>0,key+" actual visible original frame")
   signatures[key]=frame_signature(t)
   peak=maxi(peak,m.battle_sprite_views.size())
   ck(m.battle_sprite_views.size()<=24,"at most 24 cached battle textures")
 await process_frame
 ck(weak.get_ref()==null,"unreferenced evicted battle view is released")
 ck(is_instance_valid(first) and frame_signature(first)==signature,"active actor retains its exact image after cache eviction")
 for key in signatures:
  ck(frame_signature(m.battle_actor_texture(key))==signatures[key],key+" unchanged original crop after eviction")
 for id in ["AWE-022","AWE-023","AWE-024","AWE-083","AWE-084"]:
  for side in ["front","back"]:
   var idle=m.inverse_flame_pose(id,side,"idle")
   var alert=m.inverse_flame_pose(id,side,"alert")
   var action=m.inverse_flame_pose(id,side,"action")
   ck(idle.region==alert.region and alert.region==action.region,id+" shared canonical crop across poses")
 ck(m.battle_sprite_views.size()<=24,"bounded cache after all pose families")
 ck(m.state.g==state_before,"all lookups strictly presentation-only")
 for audio in m.find_children("*","AudioStreamPlayer",true,false):audio.stop()
 m.queue_free();await process_frame
 print("BATTLE ART RESIDENCY ",checks," checks / ",failures," failures; peak owned art ",peak)
 quit(1 if failures else 0)
