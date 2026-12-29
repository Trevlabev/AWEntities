extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func capture(name:String):
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("user://"+name+".png")
func press(m,caption:String):
 var b=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with(caption))
 ck(b.size()==1 and not b[0].disabled,"enabled UI "+caption)
 if b.size()==1 and not b[0].disabled:b[0].pressed.emit()
 await process_frame
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var folder="/tmp/awe-p6/data/godot/app_userdata/AWEntities- IRREGULAR"
 for row in [["bound-road-AWE-010","AWE-011"],["bound-astral-AWE-016","AWE-017"],["bound-dark_street-AWE-085","AWE-086"],["bound-dark_street-AWE-093","AWE-094"]]:
  var s=State.new();ck(s.load_case(folder+"/"+row[0]+".json"),"real captured specimen "+row[0])
  var idx=s.g.party.size()-1;ck(s.set_field_lead(idx),"select captured lead")
  var sid=s.g.party[0].specimen_id
  # Deterministic fixture boundary using the actual native XP award owner.
  s.award_field_growth(14*7)
  ck(s.manifestation_details(0).ready,"native evolution threshold and committed evidence")
  ck(s.save_case("user://evolution-ready-"+row[1]+".json"),"persist UI qualification fixture")
  m.state=s;m.start_case();await process_frame;m.reduced_scene_motion=false
  m.show_partner_details(0,false);await process_frame
  ck(m.layer.get_node_or_null("ManifestPartner")!=null and not m.layer.get_node("ManifestPartner").disabled,"actual accessible Manifest control")
  await capture("profile-"+row[1])
  await press(m,"MANIFEST "+s.data.entities[row[1]].name.to_upper())
  var before=s.g.party[0].duplicate(true);await press(m,"CANCEL");ck(s.g.party[0]==before,"cancel preserves committed specimen")
  await press(m,"MANIFEST "+s.data.entities[row[1]].name.to_upper());await press(m,"MANIFEST")
  ck(m.layer.name=="ManifestationPresentation" and s.g.party[0].id==row[1] and s.g.party[0].specimen_id==sid,"actual committed original evolution "+row[1])
  await create_timer(1.8).timeout
  var source=m.layer.get_node("PreviousForm");var target=m.layer.get_node("ManifestedForm");var motion=m.layer.get_node_or_null("ManifestationAffinityMotion")
  ck(source.material is ShaderMaterial and target.material is ShaderMaterial and source.material.get_shader_parameter("disintegration")>0.0 and motion!=null and motion.visible,"animated exact art and authored affinity motion")
  await capture("morph-"+row[1])
  await press(m,"SKIP REVEAL")
  ck(target.visible and target.material==null and s.g.party[0].id==row[1] and s.g.party[0].specimen_id==sid,"skip completes presentation only")
  await capture("revealed-"+row[1])
  await press(m,"PROFILE")
  ck(s.g.party[0].id==row[1],"new form profile exactly retained")
  m.close_panel();await process_frame
 print("EVOLVED FAMILIES UI ",checks," checks; ",failures," failures");quit(1 if failures else 0)
