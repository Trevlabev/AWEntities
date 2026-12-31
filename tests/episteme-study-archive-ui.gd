extends SceneTree
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func texts(app)->Array:
 return app.layer.find_children("*","Label",true,false).map(func(n):return n.text)
func includes(t:Array,needle:String)->bool:return t.any(func(s):return needle in s)
func open_case(app,path:String):
 ck(app.state.load_case("user://"+path),"actual record restored "+path)
 app.start_case();await process_frame
func study_tab(app):
 var tab=app.layer.find_child("ArchiveStudyTab",true,false) as Button
 ck(tab!=null and not tab.disabled,"real Research Log tab")
 if tab!=null:
  tab.pressed.emit();await process_frame;await process_frame
  var next=app.layer.find_child("ArchiveStudyTab",true,false) as Button
  ck(next!=null and next.has_focus(),"keyboard/controller focus retained across tab recreation")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 await open_case(app,"earned-broadcast-ridge.json")
 var a=app.state.data.interstice_experiments["AWE-099"]
 var r=app.state.data.interstice_experiments["AWE-100"]
 var before=app.state.g.duplicate(true)
 app.show_research_archive("all","","AWE-100");await process_frame
 ck(includes(texts(app),"Recovered from:"),"real physical source visible for recovered report")
 await study_tab(app)
 var t=texts(app)
 ck(includes(t,"CONTROLLED STUDY · AVAILABLE") and includes(t,r.action) and not includes(t,r.response),"Relaygon method reachable without unearned response")
 ck(includes(t,"FIELD OBSERVATION · FILED"),"actual field record separately visible")
 ck(app.state.g==before,"archive inspection did not mutate case")
 app.show_research_archive("studied","","AWE-099");await process_frame
 t=texts(app)
 ck(includes(t,"CONTROLLED STUDY · FILED") and includes(t,a.response),"study filter opens real completed observation")
 ck(includes(t,"Witness "+str(app.state.g.party[2].specimen_id)),"individual study identity visible")
 ck(app.layer.find_child("ArchiveFileTab",true,false)!=null,"can return to original report")
 app.show_research_archive("all","","AWE-010");await process_frame
 ck(includes(texts(app),"FILE NOT RECOVERED") and not includes(texts(app),"Recovered from:"),"registered-first case doesn't invent physical source")
 await study_tab(app)
 ck(includes(texts(app),"FIELD OBSERVATION · FILED"),"personal study before recovering authored document")
 await open_case(app,"episteme-study-filed.json")
 app.show_research_archive("studied","","AWE-100");await process_frame
 ck(includes(texts(app),r.response) and includes(texts(app),"CONTROLLED STUDY · FILED"),"new actual controlled study displayed after reload")
 await open_case(app,"episteme-before-bound.json")
 app.show_research_archive("recovered","","AWE-001");await process_frame
 ck(includes(texts(app),"Registration required for declassification."),"existing redaction retained")
 await study_tab(app)
 var unknown=app.state.data.interstice_experiments["AWE-001"]
 ck(includes(texts(app),"RESEARCH LOG RESTRICTED") and not includes(texts(app),unknown.response) and not includes(texts(app),unknown.action),"unregistered log leaks no authored study method or outcome")
 for audio in app.find_children("*","AudioStreamPlayer",true,false):audio.stop()
 app.queue_free();await process_frame
 print("EPISTEME ARCHIVE UI ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
