extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
var checks=0
func ck(ok:bool,msg:String):
	if ok:checks+=1;print("PASS "+msg)
	else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
	var route=s.route(target)
	if route.is_empty():ck(false,"route "+str(target)+" "+s.g.map);return false
	for d in route.steps:
		if not s.step(d.x,d.y):ck(false,"committed step "+s.g.map);return false
	return true
func look(s,id:String)->Dictionary:
	for p in s.map_data().points:
		if p.id==id:
			if go(s,Vector2i(p.x,p.y)):return s.interact(id)
			break
	ck(false,"point "+id);return {}
func door(s,to:String):
	for d in s.map_data().doors:
		if d.to==to:
			ck(go(s,Vector2i(d.x,d.y)) and s.g.map==to,"actual doorway "+to);return
	ck(false,"door "+to)
func attack(s)->Dictionary:
	var p=s.g.party[int(s.g.active)]
	var options=s.battle_techniques(p).filter(func(n):return s.data.moves[n].get("power",0)>0 and s.move_details(n).allowed)
	if options.is_empty():return {}
	options.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
	return s.action("move",options[0])
func fight(s,kind:String)->bool:
	for i in range(35):
		if s.g.battle==null:break
		var r=attack(s)
		if r.is_empty() or not r.get("ok",false):break
	ck(s.flag(kind) and s.g.battle==null,"actual "+kind+" victory")
	return s.flag(kind)

func near_extra(s,id:String)->bool:
	var points=s.field_points().filter(func(p):return p.id==id)
	return points.size()==1 and go(s,Vector2i(points[0].x,points[0].y))
func available_topic(s,point:String,id:String)->bool:
	return s.personhood_topics(point).any(func(r):return r.id==id)
func test_topic(s,point:String,id:String,expect:bool,once:bool=false):
	ck(near_extra(s,point),"actual contact "+point)
	var before=s.g.duplicate(true);var offers=s.personhood_topics(point);var item=offers.filter(func(row):return row.id==id)
	ck((item.size()==1)==expect,"FABULA correct admission "+id)
	ck(s.g==before,"menu inspection read-only "+id)
	if not expect or item.is_empty():return
	ck(item[0].pages.size()>0 and item[0].pages.all(func(p):return p.text.length()<=180),"authored conversational pages "+id)
	ck(not s.personhood_complete(point,id,"invalid-receipt","user://fabula-context.json") and s.g==before,"reject wrong completion token "+id)
	ck(s.personhood_complete(point,id,item[0].token,"user://fabula-context.json"),"actual displayed topic completion "+id)
	var old=before.duplicate(true);var next=s.g.duplicate(true);old.erase("personhood");next.erase("personhood")
	ck(old==next,"topic has no mechanical mutation "+id)
	ck(available_topic(s,point,id)!=once,"repetition rule "+id)
	if once:
		var reload=State.new();ck(reload.load_case("user://fabula-context.json") and reload.g.personhood.seen.has(id) and not available_topic(reload,point,id),"durable receipt, no repeated once topic "+id)
func recover_extra(s,id:String,key:String):
	ck(near_extra(s,id),"actual record point "+id)
	var r=s.interact(id);ck(r.get("kind","")=="dialogue" and s.g.observations.has(key),"actual optional record recovered "+key)
func staff(s,point:String,words:String):
	ck(near_extra(s,point),"actual personnel contact "+point)
	var before=s.g.duplicate(true);var r=s.interact(point)
	ck(r.get("kind","")=="dialogue" and r.get("pages",[]).any(func(p):return words in str(p.text)),"physical contextual staff exchange "+point+" / "+words)
	ck(s.g==before,"personnel dialogue read-only "+point)

func unit_xp(u:Dictionary)->int:return int(u.level)*14+int(u.xp)
func run():
	var s=State.new();s.set_ecology_enabled(false);look(s,"register");ck(s.register_recruit("Marlow").ok,"actual registration")
	staff(s,"personnel-staff-one","timesheet")
	recover_extra(s,"vestigia-packet-appointments","vestigia-vst-r01");staff(s,"personnel-staff-two","unfinished identity review")
	look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");door(s,"orientation");ck(s.complete_elevator(),"elevator");look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"choose grounding");look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"file June search");door(s,"lab")
	ck(s.lab_intro_pending(),"actual lab entry without completing introduction")
	var bytes=s.portable_record()
	var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
	ck(app.shelf_batch_store(bytes,"Pending lab introduction"),"store genuinely pending lab as checkpoint")
	app.confirm_shelf_load(1,false);await process_frame
	var buttons=app.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="LOAD")
	ck(buttons.size()==1,"actual checkpoint load confirmation")
	if buttons.size()==1:buttons[0].pressed.emit();await process_frame
	ck(app.state.lab_intro_pending() and app.layer.name=="BureauSpeakerDialogue","resume recreates pending introduction; no story advance")
	app.queue_free();await process_frame
	print("PENDING LAB CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
