extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
 var rootdir=OS.get_environment("QA_PRIOR")
 var dir=DirAccess.open(rootdir)
 var checks=0;var bad=0
 for f in dir.get_files():
  if not f.ends_with(".json"):continue
  var s=State.new();var path=rootdir+"/"+f;var bytes=FileAccess.get_file_as_bytes(path)
  var ok=s.load_case(path)
  if not ok:bad+=1;push_error("restore failed "+f);continue
  var before=s.g.duplicate(true);var out="user://old-"+f
  var saved=s.save_case(out);var restored=State.new();var load_ok=restored.load_case(out)
  if not saved or not load_ok or JSON.stringify(before)!=JSON.stringify(restored.g):bad+=1;push_error("roundtrip changed "+f)
  elif FileAccess.get_file_as_bytes(path)!=bytes:bad+=1;push_error("changed original "+f)
  else:checks+=1;print("PASS ",f," ",s.g.map," party ",s.g.party.map(func(u):return u.id))
 print("OLD SWEEP ",checks," failures ",bad);quit(bad)
