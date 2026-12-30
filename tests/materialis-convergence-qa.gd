extends SceneTree
const State=preload("res://scripts/State.gd")
const I=preload("res://scripts/Interference.gd")
const F=preload("res://scripts/InterferenceField.gd")
var passed=0
var failed=0
func ck(ok:bool,msg:String):
 if ok:passed+=1;print("PASS ",msg)
 else:failed+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=app.state
 ck(s.load_case("user://episode-zero-post.json"),"earned Episode Zero record")
 app.reduced_scene_motion=true;app.start_case();await process_frame
 var route=s.route(Vector2i(4,5))
 for step in route.steps:ck(s.step(step.x,step.y),"walk to the real return record")
 app.interact_world("story-caseboard");await process_frame
 var original=s.g.duplicate(true)
 var words=preload("res://scripts/EpisodeConclusion.gd").pages(s)
 var recruit_rows=words.filter(func(p):return p.role=="recruit")
 ck(recruit_rows.size()==1,"one protagonist line")
 if recruit_rows.is_empty():quit(1);return
 var recruit=recruit_rows[0]
 ck(not str(recruit.text).contains("your name") and not str(recruit.text).contains("You haven't"),"first-person protagonist dialogue")
 for row in words:
  if row.has("manifestationBeat"):
   ck(ResourceLoader.exists("res://assets/manifestation/expressions/"+row.role+"-"+row.manifestationBeat+".webp"),"authored expression "+row.role)
 ck(app.current_field_objective()=="Episode Zero / The Right of Return","finale HUD does not announce sequel prematurely")
 ck(s.interference_postcredits("user://nonexistent/failure.json").is_empty() and s.g==original,"failed explicit save does not mutate durable state")
 app.show_episode_summary();await process_frame
 var b=app.layer.find_child("ContinueAfterEpisode",true,false)
 ck(b!=null,"credits admission exists")
 b.pressed.emit();await process_frame
 ck(s.g.interference.committed.has("INT-10") and s.g.interference.pending==["INT-10"],"exact mandatory crisis committed on explicit choice")
 var nodes=F.materialis_layers(app.world,I.by_id("INT-10"))
 ck(nodes.size()==5,"five real Directorate cross-domain surface and debris layers")
 for n in nodes:
  ck(n.get_parent().name=="FloorDetails" and n.texture!=null and absf(n.modulate.a-float(n.get_meta("rest_alpha")))<.001,"settled overlay "+str(n.name))
 ck(s.g.ordinaryHours.phase=="idle" and s.g.returnSpine==original.returnSpine,"no premature chapter or changed return spine")
 ck(s.g.x==original.x and s.g.y==original.y,"chapter reveal does not relocate player")
 var before_count=app.world.get_node("FloorDetails").get_child_count()
 F.restore(app.world,s)
 ck(app.world.get_node("FloorDetails").get_child_count()==before_count,"idempotent residue projection")
 app.finish_interference(I.by_id("INT-10"));await process_frame
 ck(s.g.ordinaryHours.phase=="collecting" and s.g.interference.pending.is_empty(),"native story advances after witness")
 ck(app.current_field_objective().contains("signed transfer"),"actual interlude objective visible")
 ck(s.save_case("user://quality125-ordinary.json"),"save native continuation")
 app.close_panel();app.start_case();await process_frame
 ck(F.materialis_layers(app.world,I.by_id("INT-10")).size()==5 and s.g.interference.pending.is_empty(),"residue persists without re-trigger")
 var old=s.g.duplicate(true)
 ck(s.interference_postcredits("user://quality125-duplicate.json").is_empty() and s.g==old,"admission cannot duplicate")
 # Every declared material asset must resolve and be nonzero. Recipe data must
 # remain entirely presentational and use the same twelve event IDs.
 for id in F.MATERIALIS_RECIPES:
  ck(not I.by_id(id).is_empty(),"existing event "+id)
  for r in F.MATERIALIS_RECIPES[id]:
   var path=F.MATERIALIS_DIR+str(r[0])+".webp"
   ck(ResourceLoader.exists(path) and load(path).get_width()>0,"real supplied residue "+str(r[0]))
 app.queue_free();await process_frame
 print("MATERIALIS CONVERGENCE ",passed," passed / ",failed," failed")
 quit(int(failed>0))
