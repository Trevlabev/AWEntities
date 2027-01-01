extends SceneTree
const Field=preload("res://scripts/CoherenceFieldLoops.gd")
const Cue=preload("res://scripts/CoherenceCue.gd")
const Vitality=preload("res://scripts/VitalityField.gd")
const PhonePulse=preload("res://scripts/TelephoneSignal.gd")
class Context:
 var g={"map":"road","darkTopology":{"light":null},"interference":{"committed":{}},"observations":[],"relayArray":{"solved":false}}
 var expanded=true
 func dark_expanded():return expanded
 func map_data():return {}
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if not ok:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func node(parent:Node,n:String)->Node2D:
 var child=Node2D.new();child.name=n;parent.add_child(child);return child
func field(world:Node2D,s:Context)->Node2D:
 var f=Field.new();world.add_child(f);f.configure(world,s,false);return f
func run():
 var world=node(root,"World")
 var floor=node(world,"FloorDetails")
 var decor=node(floor,"ArtDirection")
 var obj=node(world,"Objects")
 var lamp=node(decor,"Dressing_01");lamp.position=Vector2(480,48)
 var depot=Sprite2D.new();depot.name="Door_motel";obj.add_child(depot)
 depot.texture=load("res://assets/world/dressing/landmark-motor-lodge-v2.png")
 depot.position=Vector2(540,120)
 depot.scale=Vector2.ONE*minf(140.0/depot.texture.get_width(),86.0/depot.texture.get_height())
 depot.offset=Vector2(0,-depot.texture.get_height()/2.0)
 depot.set_meta("physical_threshold",{"landmark":"landmark-motor-lodge-v2"})
 var state=Context.new()
 var original=state.g.duplicate(true)
 var road=field(world,state)
 ck(road.spots.has("motel_neon") and road.spots.has("lamp_moths"),"both exact road landmarks placed")
 var neon=road.spots.motel_neon
 var expected=depot.to_global(depot.offset+depot.texture.get_size()*Vector2(.285,-.38))
 ck(neon.global_position.distance_to(expected)<.01,"neon follows painted roof-sign pixel anchor")
 ck(neon.texture.get_size()==Vector2(768,384),"actual 24-frame imported source atlas")
 neon.on_screen=true;neon.sync();ck(neon.is_processing(),"visible active loop processes")
 road.set_reduced(true);ck(not neon.is_processing() and neon.frame==neon.phase,"reduced motion freezes authored phase")
 road.set_reduced(false);ck(neon.is_processing(),"normal mode restores animation")
 depot.hide();road.refresh();ck(not neon.visible and not neon.is_processing(),"hidden portal stops and hides glare")
 depot.show();road.refresh();ck(neon.visible,"anchor restored")
 neon.on_screen=false;neon.sync();ck(not neon.is_processing(),"offscreen loop suspended")
 ck(state.g==original,"road visual configuration never writes case state")
 road.free()
 var desk=node(obj,"Obstacle_0");desk.position=Vector2(120,96)
 var bench=node(obj,"Obstacle_3");bench.position=Vector2(180,240)
 state.g.map="reception"
 var reception=field(world,state)
 ck(reception.spots.desk_dust.position==desk.position+Vector2(0,-22),"dust tracks real non-retired reception desk")
 desk.hide();reception.refresh();ck(not reception.spots.desk_dust.visible,"hidden desk leaves no orphan dust")
 desk.show();reception.free()
 state.g.map="lab"
 var lab=field(world,state)
 ck(lab.spots.desk_dust.position==bench.position+Vector2(0,-18),"dust tracks actual lab working bench")
 lab.free()
 state.g.map="dark_underpass"
 var under=field(world,state)
 ck(under.spots.has("dark_seep") and under.spots.dark_seep.visible,"dark gap has authored seep before intervention")
 ck(under.spots.dark_seep.position==Vector2(16.5,15.0)*24,"seep confined to authored bridge gap")
 under.spots.dark_seep.on_screen=true;under.spots.dark_seep.sync()
 for light in ["lamp","switch"]:
  state.g.darkTopology.light=light;under.refresh()
  ck(not under.spots.dark_seep.visible and not under.spots.dark_seep.is_processing(),"committed "+light+" clears darkness and audio-free processing")
 state.g.darkTopology.light=null;state.expanded=false;under.refresh()
 ck(not under.spots.dark_seep.visible,"legacy/inactive route cannot expose seep")
 state.expanded=true;under.refresh();ck(under.spots.dark_seep.visible,"restored unlit active context")
 under.free()
 state.g.map="motel"
 var motel=field(world,state)
 ck(not motel.spots.reverse_puddle.visible,"no invented motel incident before commit")
 state.g.interference.committed["INT-04"]=true;motel.refresh()
 ck(motel.spots.reverse_puddle.visible,"committed rain residue visible")
 motel.free()
 var cue=Cue.new();ck(cue.configure("phone",false),"real phone atlas imports")
 cue.set_progress(.5);ck(cue.visible,"phone carrier cue has valid in-flight frame")
 cue.set_progress(1.0);ck(not cue.visible,"phone cue ends, no persistent anomaly")
 cue.free()
 var ring=PhonePulse.new();world.add_child(ring)
 ck(ring.is_processing(),"visible ordinary telephone ring animates")
 ring.set_reduced(true);ck(not ring.is_processing(),"reduced motion freezes existing phone ring")
 ring.set_reduced(false);ring.hide();ck(not ring.is_processing(),"hidden ring suspends processing")
 ring.show();ck(ring.is_processing(),"visible ring resumes")
 world.free()
 print("COHERENCE ENVIRONMENT ",checks-fails,"/",checks);quit(int(fails>0))
