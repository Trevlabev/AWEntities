extends SceneTree
var count=0;var fail=0
func ck(v:bool,m:String):
 count+=1
 if v:print("PASS ",m)
 else:fail+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app);await process_frame
 app.text_speed="Instant"
 var p={"speaker":"VALE","role":"vale","text":"This is an independent measurement.","vitalityBeat":"delight"}
 var completed=[0]
 app.show_pages([p],func():
  completed[0]+=1
  app.show_panel("NEXT CHOICE","Decide what to do.",[["WAIT",app.close_panel]]))
 await process_frame
 var old=app.layer.get_node("DialogueContinue")
 old.pressed.emit()
 ck(completed[0]==1,"first explicit continue completes dialogue once")
 ck(app.layer!=old.get_parent(),"completion creates independent panel")
 old.pressed.emit()
 ck(completed[0]==1,"retired page cannot replay completed scene")
 await process_frame
 ck(completed[0]==1,"no further delayed completion")
 app.close_panel();await process_frame
 app.show_pages([p,p],func():app.close_panel())
 await process_frame
 var stale=app.layer.get_node("DialogueContinue")
 stale.pressed.emit()
 var current=app.layer.get_node("DialogueContinue")
 ck(stale!=current,"one page advances to another page")
 stale.pressed.emit()
 ck(app.modal and is_instance_valid(app.layer) and app.layer.get_node_or_null("DialogueContinue")==current,"retired page cannot consume next page")
 app.close_panel();await process_frame
 var choices=[0]
 app.show_panel("CHOICE","Confirm once.",[["CONFIRM",func():choices[0]+=1;app.show_panel("CONFIRMED","Done.",[["CLOSE",app.close_panel]])]])
 await process_frame
 var retired_choice=app.layer.find_children("*","Button",true,false)[0]
 retired_choice.pressed.emit()
 retired_choice.pressed.emit()
 ck(choices[0]==1,"retired choice cannot confirm twice")
 var active_close=app.layer.find_children("*","Button",true,false)[0]
 active_close.disabled=true;active_close.pressed.emit()
 ck(app.modal,"disabled active choice cannot run")
 active_close.disabled=false;active_close.pressed.emit()
 ck(not app.modal,"enabled current choice still works")
 await process_frame
 var nested=[0,0]
 app.show_pages([p],func():nested[0]+=1;app.show_pages([p],func():nested[1]+=1;app.close_panel()))
 await process_frame
 var initial=app.layer.get_node("DialogueContinue");initial.pressed.emit()
 var second=app.layer.get_node("DialogueContinue")
 initial.pressed.emit()
 ck(nested==[1,0],"first completion yields ownership to nested conversation")
 second.pressed.emit()
 ck(nested==[1,1] and not app.modal,"nested completion runs independently once")
 await process_frame
 print("STALE DIALOGUE ACTION ",count-fail,"/",count)
 app.queue_free();await process_frame;await process_frame
 quit(int(fail>0))
