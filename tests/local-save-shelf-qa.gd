extends SceneTree
const State=preload("res://scripts/State.gd")
const Shelf=preload("res://scripts/LocalSaveShelf.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,text:String):
 checks+=1
 if ok:print("PASS ",text)
 else:failures+=1;push_error(text)
func run():
 var s=State.new()
 ck(s.load_case("user://fixture-training.json"),"genuine earned training record")
 ck(s.save_case(),"active autosave")
 var active=FileAccess.get_file_as_bytes(State.SAVE_PATH)
 var later=FileAccess.get_file_as_bytes("user://fixture-dead-air.json")
 ck(Shelf.CAPACITY==16,"sixteen supported checkpoint slots")
 ck(Shelf.first_empty()==1,"first empty slot")
 ck(Shelf.store(s,1,active,"Training checkpoint").ok,"first validated snapshot")
 ck(Shelf.summary(1).label=="Training checkpoint" and Shelf.summary(1).map=="lab","slot name and actual map metadata")
 ck(FileAccess.get_file_as_bytes(State.SAVE_PATH)==active,"saving checkpoint never changes autosave")
 ck(Shelf.store(s,2,later,"Dead Air receiver").ok,"import to a second independent slot")
 ck(Shelf.summary(2).map=="broadcast_station" and Shelf.first_empty()==3,"record metadata and next empty slot")
 ck(FileAccess.get_file_as_bytes(State.SAVE_PATH)==active,"import to shelf leaves current game intact")
 var original=Shelf.read_bytes(Shelf.path(1))
 ck(not Shelf.store(s,1,later,"Not authorized").ok and Shelf.read_bytes(Shelf.path(1))==original,"overwrite requires explicit intent")
 ck(not Shelf.store(s,1,"invalid record".to_utf8_buffer(),"Bad",true).ok and Shelf.read_bytes(Shelf.path(1))==original,"invalid source cannot replace slot")
 ck(Shelf.store(s,1,later,"Newer checkpoint",true).ok,"confirmed overwrite")
 ck(Shelf.read_bytes(Shelf.path(1)+".previous")==original,"byte-exact previous snapshot")
 ck(Shelf.validated(s,1,true).ok and Shelf.validated(s,1,true).case.map=="lab","prior checkpoint can be recovered")
 ck(Shelf.store(s,1,active,"Third snapshot",true).ok,"overwrite again safely rotates prior")
 ck(Shelf.validated(s,1,true).ok and Shelf.validated(s,1,true).case.map=="broadcast_station","rotated exact valid previous")
 ck(not Shelf.store(s,17,later,"Invalid slot").ok and Shelf.path(-1).is_empty(),"slot boundaries")
 ck(s.commit_portable_record(Shelf.validated(s,2)), "load named slot into active case using native import transaction")
 ck(s.g.map=="broadcast_station" and FileAccess.file_exists(State.SAVE_PATH+".pre-portable-import"),"loading updates active and preserves prior active")
 ck(FileAccess.get_file_as_bytes(State.SAVE_PATH+".pre-portable-import")==active,"prior active autosave byte-exact")
 ck(Shelf.summary(1).map=="lab" and Shelf.summary(2).map=="broadcast_station","loading does not mutate checkpoints")
 var again=State.new();ck(again.load_case(Shelf.path(2)) and again.g.deadAirChapter.phase=="verified","later session restores named record")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.show_save_shelf();await process_frame
 ck(app.layer.name=="LocalSaveShelf" and app.layer.get_node_or_null("ShelfOpen_01")!=null,"actual native title save manager")
 app.layer.get_node("ShelfOpen_02").pressed.emit();await process_frame
 ck(app.layer.find_children("*","Button",true,false).any(func(b):return b.text=="LOAD CHECKPOINT"),"actual slot load command")
 app.show_save_shelf(3);await process_frame
 ck(app.layer.get_node_or_null("ShelfOpen_16")!=null,"last page accessible")
 app.show_shelf_slot(4);await process_frame
 ck(app.layer.find_children("*","Button",true,false).any(func(b):return b.text=="IMPORT INTO THIS SLOT"),"empty slot import action")
 app.review_shelf_import(4,later);await process_frame
 var b=app.layer.find_children("*","Button",true,false).filter(func(q):return q.text=="STORE CHECKPOINT")
 ck(not b.is_empty(),"actual import confirmation")
 if not b.is_empty():b[0].pressed.emit();await process_frame
 ck(Shelf.summary(4).map=="broadcast_station","UI commits local import")
 var saved_active=FileAccess.get_file_as_bytes(State.SAVE_PATH)
 app.show_save_shelf()
 ck(FileAccess.get_file_as_bytes(State.SAVE_PATH)==saved_active,"viewing shelf changes no active case")
 for item in app.find_children("*","AudioStreamPlayer",true,false):item.stop()
 app.queue_free();await process_frame
 print("LOCAL SAVE SHELF ",checks," checks / ",failures," failures");quit(1 if failures else 0)
