extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.start_case();await process_frame
	for pair in [["AWE-001","AWE-002"],["AWE-002","AWE-003"],["AWE-004","AWE-005"],["AWE-005","AWE-006"],["AWE-007","AWE-008"],["AWE-008","AWE-009"]]:
		m.state.g.party=[m.state.owned_unit(pair[0],14)];var r=m.state.manifest_partner(0,false);ck(r.ok and r.to==pair[1],pair[0]+" actual canonical form transition")
		var actual=m.state.g.duplicate(true);m.show_manifestation(r,0,false);await process_frame
		var node=m.layer.get_node_or_null("AnatomicalMorph");ck(node is TextureRect and node.texture is AtlasTexture,pair[0]+" real authored geometry frame atlas integrated")
		await create_timer(1.25).timeout
		ck(node.visible and int(node.get_meta("morph_frame",0))>0,pair[0]+" actual in-between frames during cinematic")
		var skip=m.layer.get_children().filter(func(n):return n is Button and n.text=="SKIP REVEAL")[0];skip.pressed.emit();await process_frame
		ck(m.layer.get_node("ManifestedForm").visible and not node.visible and m.state.g==actual,pair[0]+" skip reveals exact committed identity without additional mutation")
		m.close_panel();await process_frame
	m.queue_free();await process_frame;quit(1 if fails else 0)
