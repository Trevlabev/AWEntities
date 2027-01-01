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
 var pages=[]
 for i in range(8):
  pages.append({"speaker":"VALE","role":"vale","vitalityBeat":"delight","text":"Dialogue page "+str(i)+" — wait, that is an independent reading!"})
 var completed=[0]
 for cycle in range(10):
  app.show_pages(pages.duplicate(true),func():completed[0]+=1;app.close_panel())
  for i in range(8):
   app.advance_page()
  await process_frame
  ck(completed[0]==cycle+1,"rapid callback once "+str(cycle))
  ck(app.page_queue.is_empty(),"queue empty "+str(cycle))
 for cycle in range(10):
  app.show_pages(pages.duplicate(true),func():completed[0]+=1;app.close_panel())
  app.close_panel()
  await process_frame
  ck(app.page_queue.is_empty(),"close clears pages "+str(cycle))
 ck(completed[0]==10,"cancellation did not run completion")
 print("RAPID DIALOGUE ",count-fail,"/",count)
 app.queue_free();await process_frame;await process_frame
 quit(int(fail>0))
