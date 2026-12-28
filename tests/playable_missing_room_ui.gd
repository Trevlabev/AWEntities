extends SceneTree
var fails=0
func check(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.state.choose("AWE-004");m.state.g.flags.merge({"register":true,"orientation":true,"training":true,"deployed":true},true)
 m.state.visit("hall");m.state.evidence("clerk");m.state.evidence("register")
 var p=m.state.map_data().points.filter(func(a):return a.id=="broadcastClue")[0]
 m.state.g.x=p.x;m.state.g.y=p.y;m.load_map();m.handle(m.state.interact("broadcastClue"));await process_frame
 var buttons=m.layer.find_children("*","Button",true,false)
 var board=buttons.filter(func(b):return b.text=="OPEN CASE BOARD")
 check(board.size()==1 and not board[0].disabled,"radio shows actual direct case board button")
 if board.size()==1:board[0].pressed.emit();await process_frame
 check(m.layer.name=="CaseTheory" or m.layer.find_children("*","Label",true,false).any(func(n):return "CASE 00-13" in n.text),"opens case board using real gameplay control")
 m.close_panel();m.show_journal();await process_frame
 var row=m.layer.find_child("MissingRoomJourney",true,false)
 check(row!=null,"first case stays in journal after hidden door appears")
 if row:
  check(row.get_index()==0,"current local main case pinned above unrelated assignments")
  check(row.find_children("*","Label",true,false).any(func(n):return "Room XIII" in n.text and "Optional" in n.text),"current exact route and optional work visible")
 for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
 m.queue_free();await create_timer(.65).timeout;await process_frame;print("MISSING ROOM UI failures ",fails);quit(1 if fails else 0)
