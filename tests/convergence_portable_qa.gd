extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new()
	s.g.name="Portable Recruit";s.choose("AWE-004")
	var bytes=s.portable_record()
	var before=JSON.stringify(s.g)
	ck(not s.stage_portable_record("not json".to_utf8_buffer()).ok,"malformed input refused")
	ck(JSON.stringify(s.g)==before,"validation does not mutate current case")
	var p=s.stage_portable_record(bytes);ck(p.ok and p.case.name=="Portable Recruit","valid portable record")
	var target=State.new();target.g.name="Existing";var path="user://portable-import-test.json"
	target.save_case(path);var original=FileAccess.get_file_as_string(path)
	ck(target.commit_portable_record(p,path),"confirmed import")
	ck(target.g.name=="Portable Recruit" and target.g.party[0].id=="AWE-004","import exact identity")
	ck(FileAccess.get_file_as_string(path+".pre-portable-import")==original,"prior case backed up byte-for-byte")
	var new=State.new();ck(new.load_case(path) and new.g.name=="Portable Recruit","import persists normally")
	var bad=p.duplicate(true);bad.case.map="not-a-map"
	ck(not target.commit_portable_record(bad,path),"mutated staged record revalidated")
	ck(target.g.name=="Portable Recruit","failed import preserves current state")
	quit(1 if failures else 0)
