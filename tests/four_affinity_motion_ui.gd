extends SceneTree
const State=preload("res://scripts/State.gd")
const Signature=preload("res://scripts/SignatureTechniqueField.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func path_for(t:Texture2D)->String:return t.atlas.resource_path if t is AtlasTexture else t.resource_path
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 for id in ["AWE-031","AWE-043","AWE-049","AWE-055"]:
  var s=State.new();ck(s.load_case("user://four-affinity-field-"+id+".json"),"actual earned field fixture "+id)
  app.state=s;app.start_case();await process_frame
  var p=s.habitat_point()
  ck(p.entity==id,"real roaming entity "+id)
  var actor=app.world.get_node_or_null("Objects/HabitatManifestation")
  ck(actor!=null and actor.texture.resource_path.ends_with(p.asset+".png"),"actual field texture "+id)
  ck(s.interact(p.id).get("kind")=="battle","begin real pending world encounter "+id)
  app.show_battle();await process_frame
  if not is_instance_valid(app.enemy_view):
   ck(false,"native battle sprite "+id);continue
  var original=app.enemy_view.texture;var state_before=s.portable_record()
  ck(path_for(original).ends_with(id+"-front.png"),"battle idle sprite "+id)
  ck(app.select_battle_pose(app.enemy_view,"action") and path_for(app.enemy_view.texture).ends_with(id+"-front-action.png"),"native action artwork "+id)
  ck(app.enemy_view.texture.get_size()==original.get_size(),"shared pose crop size "+id)
  app.enemy_view.texture=original;app.configure_creature_pose(app.enemy_view,id)
  await app.actor_gesture(app.enemy_view,"strike",-1)
  ck(app.enemy_view.texture==original and s.portable_record()==state_before,"action recovers without gameplay mutation "+id)
  app.reduced_scene_motion=true;await app.actor_gesture(app.enemy_view,"strike",-1)
  ck(app.enemy_view.texture==original,"reduced motion retains exact sprite "+id)
  app.reduced_scene_motion=false
  app.clear(app.battle_layer);await process_frame
 for move in ["Mass Shift","Gravity Fold","Cryptid Rush","Unseen Witness","Late Arrival","Second Before","Contradict","Exception Clause"]:
  ck(Signature.TECHNIQUES.has(move),"authored technique FX "+move)
  var fx=Signature.new();fx.configure(move,Vector2(0,0),Vector2(100,20),Color.WHITE,false);root.add_child(fx);await process_frame
  ck(fx.get_meta("technique")==move,"native effect instance "+move);fx.queue_free()
 print("FOUR AFFINITY NATIVE UI ",checks," checks; ",fails," failures");quit(1 if fails else 0)
