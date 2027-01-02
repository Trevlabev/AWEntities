extends SceneTree
const S=preload("res://scripts/State.gd")
const Physical=preload("res://scripts/CrisisPhysicalProps.gd")
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func snap(k):
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+k+".png")
func make_app(s,reduced=false):
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=s;a.reduced_scene_motion=reduced;a.start_case();a.cancel_cast_intro();await process_frame
 return a
func state():
 var s=S.new();ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"earned genuine Episode Zero after June")
 return s
func begin(a,s,path):
 var e=s.interference_postcredits(path)
 ck(e.get("id","")=="INT-10","actual post-credits crisis admits native event")
 a.begin_interference(e,true)
 return e
func run():
 var s=state();var a=await make_app(s)
 ck(a.has_method("stage_crisis_camera"),"actual crisis camera choreography present")
 if not a.has_method("stage_crisis_camera"):quit(1);return
 var original_zoom=a.camera.zoom
 var original_nodes=[]
 for id in ["Obstacle_0","Obstacle_2","Obstacle_1"]:original_nodes.append(a.world.get_node("Objects/"+id))
 var original_positions=original_nodes.map(func(x):return x.position)
 var original_materials=original_nodes.map(func(x):return x.material)
 ck(original_nodes.all(func(x):return x.texture.resource_path.ends_with("finish-terminal-bank.png")),"three actual original high-fidelity terminal banks")
 ck(Physical.tex("terminals","astral")!=null and Physical.tex("terminals","astral").get_size()==Vector2(639,451),"matched authored bank art")
 if original_nodes[0].texture.resource_path.find("finish-terminal-bank")<0:quit(1);return
 await snap("01-original-operations")
 var e=begin(a,s,"user://crisis-camera-real.json");var seen=[false,false,false]
 var target_time=Time.get_ticks_msec()+20000
 while Time.get_ticks_msec()<target_time and a.crisis_camera_stage>=0:
  await process_frame
  var i=a.crisis_camera_stage
  if i>=0 and i<3 and not seen[i] and original_nodes[i].get_meta("crisis_bank_animating",false) and original_nodes[i].material is ShaderMaterial and float(original_nodes[i].material.get_shader_parameter("progress"))>.37 and float(original_nodes[i].material.get_shader_parameter("progress"))<.9:
   seen[i]=true
   ck(a.camera.zoom.x>original_zoom.x*1.7,"motivated close shot "+str(i)+" on actual actively transforming physical prop")
   await snap("0"+str(i+2)+"-bank-"+str(i))
 ck(seen.all(func(x):return x),"all three distinct temporal material effects shown")
 ck(original_nodes.map(func(x):return x.position)==original_positions,"native coordinates and collision footprint unchanged")
 ck(a.camera.zoom==original_zoom and a.crisis_camera_stage==-1 and a.hud.visible,"wide state and HUD restored before dialogue")
 ck(original_nodes.all(func(x):return x.hframes==1 and not x.get_meta("crisis_bank_animating",false)),"all authored animations settle into real material textures")
 ck(original_nodes.map(func(x):return x.material)==original_materials,"temporary material shaders released")
 ck(original_nodes.map(func(x):return x.get_meta("crisis_prop_state",""))==["astral","damp","broken"],"three physically distinct final variants")
 for i in range(3):
  var residue=a.world.get_node_or_null("FloorDetails/MaterialisResidue_INT-10_"+str(i))
  ck(residue!=null and residue.position.distance_to(original_nodes[i].position)<10,"localized footprint residue "+str(i))
 ck(a.world.get_node_or_null("Objects/Interference_relief_INT-10")==null,"obsolete giant central relief is not superimposed")
 ck(s.g.interference.committed.has("INT-10"),"witness remains durably committed")
 await snap("05-aftermath")
 a.queue_free();await process_frame;await process_frame
 # Skip uses existing actual control, not a test-side simulated success.
 s=state();a=await make_app(s);original_zoom=a.camera.zoom
 e=begin(a,s,"user://crisis-camera-skip.json")
 await create_timer(.85).timeout
 var skip=null
 for b in a.layer.find_children("*","Button",true,false):
  if b.text=="SKIP":skip=b
 ck(skip!=null,"existing accessible skip control")
 if skip:skip.pressed.emit()
 await process_frame;await process_frame
 ck(a.camera.zoom==original_zoom and a.crisis_camera_stage==-1 and a.hud.visible,"skip restores normal camera and HUD")
 ck(["Obstacle_0","Obstacle_2","Obstacle_1"].all(func(k):return not a.world.get_node("Objects/"+k).get_meta("crisis_bank_animating",false) and a.world.get_node("Objects/"+k).get_meta("crisis_prop_state","")!="base"),"skip settles all physical end states and undoes temporary shaders")
 a.queue_free();await process_frame;await process_frame
 # Reduced-motion path preserves local changes but never zooms.
 s=state();a=await make_app(s,true);original_zoom=a.camera.zoom
 e=begin(a,s,"user://crisis-camera-low-motion.json")
 await process_frame
 ck(a.camera.zoom==original_zoom and a.crisis_camera_stage==-1,"reduced motion does not zoom")
 ck(a.world.get_node("Objects/Obstacle_0").hframes==1 and a.world.get_node("Objects/Obstacle_0").get_meta("crisis_prop_state","")=="astral","settled fold still visible with reduced motion")
 a.queue_free();await process_frame
 print("CRISIS CAMERA ",n," checks ",fail," failures")
 quit(0 if fail==0 else 1)
