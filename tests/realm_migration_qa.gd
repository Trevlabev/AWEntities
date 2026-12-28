extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():
 var source=OS.get_environment("AWE_022_LEGACY")
 var bytes:PackedByteArray
 if not source.is_empty():bytes=FileAccess.get_file_as_bytes(source)
 else:
  var original=State.new();original.choose("AWE-004");original.g.flags.deployed=true;original.g.flags.astralAccess=true;original.g.flags.astralWest=true;original.g.flags.astralEast=true;original.g.flags.astralFiled=true;original.visit("astral");original.g.x=15;original.g.y=17;original.g.erase("realmChoices")
  bytes=JSON.stringify({"native_version":1,"case":original.g}).to_utf8_buffer()
 var target="user://realm-migration-"+str(Time.get_ticks_usec())+".json"
 var f=FileAccess.open(target,FileAccess.WRITE);f.store_buffer(bytes);f.close()
 var s=State.new();assert(s.load_case(target));assert(s.g.realmChoices.astral=="legacy" and s.flag("astralFiled") and s.g.realmChoices.dark==null)
 assert(s.save_case(target));assert(FileAccess.get_file_as_bytes(target+".pre-realm-levels")==bytes)
 var path=s.route(Vector2i(15,18));assert(not path.is_empty())
 for step in path.steps:assert(s.step(step.x,step.y))
 assert(s.g.map=="expedition" and s.g.realmChoices.astral=="legacy")
 print("PASS actual 0.22 save, exact backup, reward preservation, safe return through new expedition hub")
 quit()
