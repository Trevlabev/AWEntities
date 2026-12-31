extends SceneTree
const Domain=preload("res://scripts/MemeticDomain.gd")
var checks=0
var fails=0
func ck(ok:bool,m:String):
 checks+=1
 if ok:print("PASS ",m)
 else:fails+=1;push_error(m)
func _initialize():call_deferred("run")
func near(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func run():
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 ck(a.state.load_case("user://memetic-archive-before.json"),"earned archive record")
 a.reduced_scene_motion=true;a.start_case();await process_frame
 var row=Domain.spec_for_map(a.state.g.map)
 var obj=a.world.get_node_or_null("Objects/Point_chapter2-voice-archive-a")
 var fx=obj.get_node_or_null("CanonicalReels")
 ck(fx!=null and fx.spools.size()==2 and not fx.visible,"two masked reels attached to actual canonical recorder, initially inactive")
 if fx==null:quit(1);return
 ck(not fx.is_processing(),"offscreen/reduced effect no per-frame work")
 var before=a.state.g.duplicate(true)
 ck(near(a.state,row.points[0]),"actual route to physical recorder")
 a.load_map();await process_frame
 a.interact_world(row.points[0]);await process_frame
 var instrument=a.layer.get_node_or_null("MemeticWorkbench")
 ck(instrument!=null,"actual independent reel operation")
 var confirm=a.layer.get_node_or_null("MemeticWorkbenchConfirm")
 ck(confirm!=null,"actual native confirmation available")
 # Actual state action used by the instrument. Presentation must follow,
 # not decide, the committed independent observation.
 await a.commit_alder_case(row.points[0],"memetic_seal_tape","reel0");await process_frame
 fx=a.world.get_node("Objects/Point_chapter2-voice-archive-a/CanonicalReels")
 ck(a.state.g.observations.has("memetic_trial_archive_0") and fx.visible,"actual committed reel runs associated hardware")
 a.state.save_case("user://canonical-reel-running.json")
 ck(fx.spools[0].texture.get_size()==Vector2(84,84) and fx.spools[1].texture.get_size()==Vector2(84,84),"assets derive from the real painted cabinet")
 fx.on_screen=true;fx.set_reduced(false)
 ck(fx.is_processing(),"motion starts only on camera")
 var angle=fx.spools[0].rotation
 fx._process(.2);ck(fx.spools[0].rotation!=angle and fx.spools[0].rotation!=fx.spools[1].rotation,"two physically separate reels articulate")
 fx.on_screen=false;fx.sync();ck(not fx.is_processing(),"culling stops motion")
 fx.set_reduced(true);ck(fx.spools[0].rotation==0 and not fx.is_processing(),"reduced-motion state retains original cabinet")
 a.close_panel();ck(near(a.state,row.points[1]),"reach independent second recorder")
 a.load_map();await process_frame
 await a.commit_alder_case(row.points[1],"memetic_seal_tape","reel1")
 a.close_panel();ck(near(a.state,row.points[2]),"reach attestation")
 a.load_map();await process_frame
 await a.commit_alder_case(row.points[2],"memetic_commit");await process_frame
 fx=a.world.get_node("Objects/Point_chapter2-voice-archive-a/CanonicalReels")
 ck(Domain.completed(a.state.g,row) and not fx.visible,"settled evidence shuts down active reel overlay")
 for player in a.find_children("*","AudioStreamPlayer",true,false):player.stop()
 a.queue_free();await process_frame;await process_frame
 print("CANONICAL REEL MOTION ",checks," / ",fails," failures");quit(int(fails>0))
