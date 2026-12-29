extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
 var dir=OS.get_environment("AWE_SWEEP_DIR");var output=OS.get_environment("AWE_SWEEP_OUT")
 var s=State.new();var answers={};var admitted=0
 for name in DirAccess.get_files_at(dir):
  if not name.ends_with(".json") and not ".json." in name:continue
  var path=dir.path_join(name);var raw=JSON.parse_string(FileAccess.get_file_as_string(path))
  if not raw is Dictionary or not raw.get("case") is Dictionary:continue
  var ok=s.load_case(path);var digest=""
  if ok:
   var c=s.g.duplicate(true);c.erase("coherence");digest=JSON.stringify(c).sha256_text();admitted+=1
  answers[name]={"accepted":ok,"core":digest}
 var f=FileAccess.open(output,FileAccess.WRITE);f.store_string(JSON.stringify(answers));f.close()
 print("SWEEP ",answers.size()," records / ",admitted," admitted");quit()
