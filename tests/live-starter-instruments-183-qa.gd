extends SceneTree
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func pause(t=.12):await create_timer(t).timeout
func _initialize():call_deferred("run")
func click_part(w,key:String):
 if not is_instance_valid(w):return
 var p=w.part_point(key)
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=p;w._gui_input(e)
 if not is_instance_valid(w):return
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=p;w._gui_input(e)
func press(w,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=p;w._gui_input(e)
func motion(w,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=p;w._gui_input(e)
func key(w,name:String):
 var e=InputEventAction.new();e.action=name;e.pressed=true;w._gui_input(e)
func has_legacy(panel)->bool:
 return panel.find_children("TrialNode_*","Button",true,false).size()>0 or panel.find_children("TrialAction_*","Button",true,false).size()>0 or panel.find_children("StarterGesture_*","Button",true,false).size()>0 or panel.has_node("TrialGeometry")
func surface(app):
 if not is_instance_valid(app.layer):return null
 return app.layer.get_node_or_null("PhysicalStarterInstrument")
func load_contact(app,id:String,low:bool=false)->bool:
 if not app.state.load_case("user://150-before-binding-"+id+".json"):return false
 app.reduced_scene_motion=low;app.start_case();await pause(.2);app.show_starter_contact(id);await pause(.17)
 var w=surface(app);return w!=null and w.ready_model
func check_choice(app,id:String,choice:String):
 ck(app.state.starter_contact_details(id).choice==choice,"native first-contact receipt "+id+" "+choice)
 ck(app.state.g.party.is_empty(),"observation does not bind "+choice)
 ck(app.state.g.research.has(id) and int(app.state.g.research[id].level)>=1,"actual research "+choice)
 ck(app.state.save_case("user://183-contact-"+choice+".json"),"saved choice "+choice)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await pause(.3)
 var s=app.state
 ck(await load_contact(app,"AWE-001"),"real modeled Memetic first-contact surface")
 var w=surface(app)
 if w==null:quit(1);return
 ck(not has_legacy(app.layer),"no starter gesture menu")
 ck(w.available.size()==4,"both diaphragms and two quiet selectors are real")
 click_part(w,"ST_PadR");await pause();w=surface(app)
 ck(w!=null and w.mode=="echo","touch a diaphragm to choose echo")
 if w==null:quit(1);return
 ck(not has_legacy(app.layer),"no numbered echo buttons")
 click_part(w,"ST_PadL");await pause(.06)
 ck(int(s.starter_trial.progress)==0 and s.starter_contact_details("AWE-001").choice.is_empty(),"wrong physical echo does not file")
 click_part(w,"ST_PadR");await pause(.05);click_part(w,"ST_PadL");await pause(.05);click_part(w,"ST_PadR");await pause(.16)
 check_choice(app,"AWE-001","echo")
 ck(await load_contact(app,"AWE-001",true),"reduced-motion Memetic surface")
 w=surface(app);click_part(w,"ST_Quiet");await pause(.14)
 ck(s.starter_trial.choice=="listen" and s.starter_contact_details("AWE-001").choice.is_empty(),"quiet switch begins native elapsed witness")
 await pause(2.7);check_choice(app,"AWE-001","listen")
 ck(await load_contact(app,"AWE-004"),"real modeled Patterned first-contact surface")
 w=surface(app);click_part(w,"ST_Node0");await pause();w=surface(app)
 ck(w!=null and w.mode=="trace" and not has_legacy(app.layer),"touch physical spiral to begin; no numbered command menu")
 if w==null:quit(1);return
 click_part(w,"ST_Node3");await pause(.05)
 ck(int(s.starter_trial.progress)==0,"wrong physical trace resets, no receipt")
 var pts=[]
 for i in range(5):pts.append(w.part_point("ST_Node"+str(i)))
 press(w,pts[0],true)
 for i in range(1,pts.size()):motion(w,pts[i]);await pause(.04)
 if is_instance_valid(w):press(w,pts[-1],false)
 await pause(.18);check_choice(app,"AWE-004","trace")
 ck(await load_contact(app,"AWE-004",true),"reduced-motion Patterned surface")
 w=surface(app);click_part(w,"ST_Quiet");await pause(.14)
 ck(s.starter_trial.choice=="wait","stillness lever initiates physical witness")
 await pause(2.7);check_choice(app,"AWE-004","wait")
 ck(await load_contact(app,"AWE-007"),"real modeled Astral first-contact surface")
 w=surface(app);click_part(w,"ST_Reflect");await pause();w=surface(app)
 ck(w!=null and w.mode=="reflect" and not has_legacy(app.layer),"real rotating reflector, no direction-command buttons")
 if w==null:quit(1);return
 click_part(w,"ST_Record");await pause(.05)
 ck(not s.starter_trial.complete and int(s.starter_trial.index)==0,"wrong angle won't validate")
 # Keyboard/controller equivalent acts on the selected physical dial and
 # the separate witness contact, not hidden left/right answer buttons.
 w.selected=w.available.find("ST_Reflect")
 key(w,"ui_accept");key(w,"ui_right");key(w,"ui_right")
 ck(int(s.starter_trial.index)==2,"two actual dial detents advance native angle")
 key(w,"ui_accept");key(w,"ui_right");key(w,"ui_accept");await pause(.18)
 check_choice(app,"AWE-007","reflect")
 ck(await load_contact(app,"AWE-007"),"Astral alternative path available")
 w=surface(app);click_part(w,"ST_Carriage");await pause();w=surface(app)
 ck(w!=null and w.mode=="angle" and not has_legacy(app.layer),"real movable observer carriage")
 if w==null:quit(1);return
 click_part(w,"ST_Record");await pause(.05)
 ck(int(s.starter_trial.index)==0 and not s.starter_trial.complete,"early independent contact rejects")
 var start=w.part_point("ST_Carriage");var finish=w.rail_point(2)
 press(w,start,true);motion(w,start.lerp(finish,.6));motion(w,finish);press(w,finish,false)
 ck(int(s.starter_trial.index)==2,"drag to last detent changes native viewpoint")
 click_part(w,"ST_Record");await pause(.18);check_choice(app,"AWE-007","angle")
 ck(await load_contact(app,"AWE-004"),"return to fresh contact to test cancellation")
 w=surface(app);click_part(w,"ST_Node0");await pause();w=surface(app);click_part(w,"ST_Node0");key(w,"ui_cancel");await pause()
 ck(s.starter_trial.is_empty() and s.starter_contact_details("AWE-004").choice.is_empty() and s.g.party.is_empty(),"cancel incomplete physical ritual preserves choice and party")
 ck(s.choose("AWE-004") and s.g.party.size()==1 and s.g.party[0].id=="AWE-004","explicit binding without optional contact remains valid")
 ck(s.save_case("user://183-bound-without-contact.json"),"ordinary binding and save unchanged")
 print("STARTER PHYSICAL CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
