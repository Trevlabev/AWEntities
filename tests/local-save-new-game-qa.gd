extends SceneTree
const State=preload("res://scripts/State.gd")
const Shelf=preload("res://scripts/LocalSaveShelf.gd")
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var source=State.new();var valid=source.load_case()
 if not valid:push_error("actual fixture failed");quit(1);return
 var snapshot=source.g.duplicate(true)
 app.archive_and_begin_new();await process_frame
 var stored=Shelf.validated(source,1)
 var ok=stored.get("ok",false) and stored.case.map==snapshot.map and stored.case.party==snapshot.party and Shelf.summary(1).status=="stored"
 print("ARCHIVE BEFORE NEW GAME ",ok," / ",Shelf.summary(1))
 app.queue_free();await process_frame;quit(0 if ok else 1)
