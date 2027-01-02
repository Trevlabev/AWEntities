extends SceneTree
const State=preload("res://scripts/State.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func snap(name):
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+name+".png")
func ids(g):return g.party.map(func(u):return u.specimen_id)
func btn(a,name):return a.layer.get_node_or_null(name)
func push(a,name):
 var b=btn(a,name)
 if b==null or b.disabled:
  ck(false,"enabled "+name);return
 b.pressed.emit()
 await process_frame
func run():
 var s=State.new()
 ck(s.load_case("user://195-echolet-two-habitats.json"),"earned field party")
 var initial=ids(s.g)
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.start_case();app.cancel_cast_intro();await process_frame
 app.show_party();await process_frame
 ck(btn(app,"PartyOrder")!=null and not btn(app,"PartyOrder").disabled,"actual roster exposes ordering")
 await snap("01-party")
 await push(app,"PartyOrder")
 ck(app.layer.name=="PartyOrderRoster","actual order surface")
 await snap("02-order")
 await push(app,"PartyOrderSlot_2")
 ck(btn(app,"PartyOrderSlot_2").text=="SELECTED" and btn(app,"PartyOrderSlot_1").text=="MOVE HERE","selection and destination labels")
 ck(ids(s.g)==initial,"selection is nonmutating")
 await snap("03-source")
 await push(app,"PartyOrderSlot_1")
 ck(ids(s.g)==[initial[0],initial[2],initial[1]],"actual roster reorder committed")
 ck(btn(app,"PartyOrderReceipt")!=null,"visible confirmation")
 await snap("04-ordered")
 await push(app,"PartyOrderBack")
 ck(app.layer.name=="PartyRoster","back returns to party")
 await push(app,"PartySetLead_2")
 ck(ids(s.g)==[initial[1],initial[0],initial[2]],"quick lead uses same committed ordering")
 await snap("05-lead")
 var restored=State.new()
 ck(restored.load_case() and ids(restored.g)==ids(s.g),"default native save reopens actual UI changes")
 await push(app,"PartyOrder");await push(app,"PartyOrderSlot_1")
 var prior=ids(s.g)
 await push(app,"PartyOrderBack")
 ck(ids(s.g)==prior and btn(app,"PartyOrderSlot_1").text=="SELECT","cancel selection unchanged")
 app.close_panel();app.queue_free();await process_frame
 print("PARTY VISUAL ",n," checks ",f," failures")
 quit(0 if f==0 else 1)
