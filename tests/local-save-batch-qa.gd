extends SceneTree
const State=preload("res://scripts/State.gd")
const Shelf=preload("res://scripts/LocalSaveShelf.gd")
var count=0
var failed=0
func _initialize():call_deferred("run")
func check(ok:bool,description:String):
 count+=1
 if ok:print("PASS ",description)
 else:failed+=1;push_error(description)
func run():
 var names=["01-Directorate-Rhea-Training","02-Twelve-Pines-Room-XIII","03-Channel-Zero-Climax","04-Astral-Fold","05-Phantaxis-Tribunal","06-Dark-Place-Platform-Three","07-Episode-Zero-Final-Debrief","08-Alder-Basin-Guardian","09-Dead-Air-Independent-Receiver","10-Dead-Air-Completed"]
 var s=State.new()
 check(s.load_case("user://"+names[0]+".json") and s.save_case(),"earned initial active autosave")
 var active=FileAccess.get_file_as_bytes(State.SAVE_PATH)
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 for n in names:
  check(app.shelf_batch_store(FileAccess.get_file_as_bytes("user://"+n+".json"),n),"batch admits "+n)
 check(Shelf.first_empty()==11,"ten distinct checkpoints use slots 1 to 10")
 for i in range(1,11):
  var v=Shelf.validated(s,i);check(v.get("ok",false) and Shelf.summary(i).label==names[i-1],"slot %02d independently reloads exact checkpoint"%i)
 check(FileAccess.get_file_as_bytes(State.SAVE_PATH)==active,"batch never changes active autosave")
 check(not app.shelf_batch_store("broken".to_utf8_buffer(),"Broken") and Shelf.first_empty()==11,"invalid batch file leaves same next slot")
 for i in range(11,17):check(app.shelf_batch_store(active,"Extra "+str(i)),"fill slot "+str(i))
 check(Shelf.first_empty()==0,"all sixteen occupied")
 check(not app.shelf_batch_store(active,"Overflow"),"overflow cannot overwrite any slot")
 app.archive_and_begin_new();await process_frame
 check(FileAccess.get_file_as_bytes(State.SAVE_PATH)==active,"new game with full shelf protects existing case")
 check(Shelf.summary(1).label==names[0],"full shelf retains beginning checkpoint")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("LOCAL SAVE BATCH ",count," checks / ",failed," failures");quit(1 if failed else 0)
