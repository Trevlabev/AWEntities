extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():
 var input=OS.get_environment("AWE_021_FIXTURE")
 var bytes:PackedByteArray
 if input.is_empty():
  var s=State.new();s.choose("AWE-004")
  for key in ["rheaEvaluation","rheaMotivation","fieldReadings"]:s.g.erase(key)
  bytes=JSON.stringify({"native_version":1,"case":s.g}).to_utf8_buffer()
 else:bytes=FileAccess.get_file_as_bytes(input)
 var path="user://migration-021-"+str(Time.get_ticks_usec())+".json"
 var f=FileAccess.open(path,FileAccess.WRITE);f.store_buffer(bytes);f.close()
 var old=JSON.parse_string(bytes.get_string_from_utf8()).case
 var s=State.new();assert(s.load_case(path))
 assert(s.g.rheaMotivation==null and s.g.fieldReadings.is_empty() and not s.g.rituals.has("key") and not s.flag("keyPassage"))
 assert(s.g.name==old.name and s.g.map==old.map and s.g.x==old.x and s.g.y==old.y and s.g.credits==old.credits and s.g.party[0].id==old.party[0].id and s.g.completed==old.completed and s.g.decision==old.decision)
 assert(s.save_case(path));assert(FileAccess.get_file_as_bytes(path+".pre-return-relation")==bytes)
 var x=State.new();assert(x.load_case(path));assert(x.g.credits==old.credits)
 print("PASS actual previous source record preserved byte-for-byte; no invented ritual, relationship or field observation")
 quit()
