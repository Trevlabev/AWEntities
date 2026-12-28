extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var s=State.new();var fixture=OS.get_environment("LIMINAL_FOLD_FIXTURE")
 if not fixture.is_empty():
  ck(s.load_case(fixture),"restore actual connected journey fixture")
 else:
  s.choose("AWE-004");s.g.flags.merge({"deployed":true,"astralAccess":true,"astralLampWest":true,"astralLampEast":true,"astralLamps":true},true)
  s.g.orientationDebrief="witness";s.g.liminalChapter.hook=true
  s.g.traversal["astral-approach-span"]={"method":"partner","partner":"AWE-004"}
  s.visit("astral");s.g.x=6;s.g.y=7
 m.state=s;m.start_case();await process_frame
 ck(m.world.has_node("Objects/Point_astral-fold-console") and m.world.get_node("Objects/Point_astral-fold-console").visible,"actual new console visible")
 ck(not s.valid_cell(Vector2i(9,5),s.map_data()),"actual collision remains blocked")
 m.handle(s.interact("astral-fold-console"));await process_frame
 ck(m.layer.name=="LiminalFold" and m.layer.has_node("FoldOrientation1"),"actual puzzle choices")
 m.layer.get_node("FoldOrientation0").pressed.emit();await process_frame
 ck(not s.g.traversal.has("astral-fold"),"wrong direction cannot commit")
 m.show_liminal_fold();await process_frame;m.layer.get_node("FoldOrientation1").pressed.emit()
 await create_timer(1.1).timeout
 ck(s.valid_cell(Vector2i(9,5),s.map_data()),"real walkable geometry committed")
 var cell=m.world.get_node_or_null("FloorDetails/ResonantCrossings/FoldCell_9_5")
 ck(cell!=null and cell.get_meta("committed_walkable",false) and cell.position==Vector2(216,120),"rendered bridge occupies exact newly walkable cell")
 ck(m.world.get_node("Objects/Point_astral-witness-lens").visible,"lens reveals only after fold")
 m.queue_free();await process_frame;quit(1 if fails else 0)
