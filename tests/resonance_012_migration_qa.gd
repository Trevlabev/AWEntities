extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
	var old=State.new();old.choose("AWE-004");old.g.flags.register=true
	for key in ["orientationDebrief","traversal","rheaCase","orientationEvent"]:old.g.erase(key)
	var path="user://legacy-011-"+str(Time.get_ticks_usec())+".json"
	var original=JSON.stringify({"native_version":1,"case":old.g})
	var f=FileAccess.open(path,FileAccess.WRITE);f.store_string(original);f.close()
	var s=State.new()
	if not s.load_case(path) or s.g.orientationDebrief!=null or not s.g.traversal.is_empty() or s.g.rheaCase.found:
		push_error("FAIL 0.11 state migration");quit(1);return
	if not s.save_case(path) or not FileAccess.file_exists(path+".pre-rhea-case") or FileAccess.get_file_as_string(path+".pre-rhea-case")!=original:
		push_error("FAIL exact existing 0.11 rollback backup");quit(1);return
	s.g.credits+=22
	if not s.save_case(path) or FileAccess.get_file_as_string(path+".pre-rhea-case")!=original:
		push_error("FAIL rollback backup must not be overwritten");quit(1);return
	print("PASS exact 0.11 save restored into 0.12 and protected byte-for-byte before first write")
	quit(0)
