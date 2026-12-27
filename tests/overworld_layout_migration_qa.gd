extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.start_case();m.state.choose("AWE-004");m.state.g.flags.deployed=true
	for id in m.state.data.maps:
		var layout=m.state.data.maps[id].get("reconstruction",[])
		if layout.is_empty():continue
		m.state.visit(id);m.state.g.x=2;m.state.g.y=6;m.load_map();await process_frame
		var count=0
		for row in layout:
			for cell in row.cells:
				var q=Vector2i(cell[0],cell[1]);count+=1
				ck(not m.state.valid_cell(q,m.state.map_data()),id+" actual new architectural cell blocked")
				ck(m.world.get_node("CollisionFromReference").has_node("Layout_%d_%d"%[q.x,q.y]),id+" physical scene collision follows reference")
		ck(m.world.get_node("Objects/AuthoredPartitions").get_child_count()==count,id+" all authored partitions visibly built")
		# Every authored point and exit is accessible from the first legal spawn through actual route authority.
		for p in m.state.map_data().points:
			if not m.state.point_available(str(p.id)):continue
			var r=m.state.route(Vector2i(p.x,p.y));ck(not r.is_empty(),id+" connected point "+p.id)
		# Genuine previous-layout record: keep all saved facts and only rehome the old coordinate.
		var q=Vector2i(layout[0].cells[0][0],layout[0].cells[0][1]);var old=m.state.g.duplicate(true);old.erase("worldLayoutSchema");old.x=q.x;old.y=q.y
		var path="user://layout-old-"+id+".json";var f=FileAccess.open(path,FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":old}));f.close();var raw=FileAccess.get_file_as_bytes(path)
		var s=State.new();ck(s.load_case(path),id+" valid old coordinate rehomes safely")
		ck(s.g.worldLayoutSchema==1 and s.position()!=q and s.valid_cell(s.position(),s.map_data()),id+" new coordinate is legally walkable")
		ck(JSON.parse_string(JSON.stringify(s.g.party))==JSON.parse_string(JSON.stringify(old.party)) and s.g.flags==old.flags and s.g.map==old.map,id+" identity, flags, location retained")
		ck(s.save_case(path) and FileAccess.get_file_as_bytes(path+".pre-world-layout")==raw,id+" exact previous save bytes preserved")
	m.queue_free();await process_frame;quit(1 if fails else 0)
