extends SceneTree
var fails=0
func ck(v:bool,msg:String):
	if v:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func at(m,map,id):
	m.state.visit(map)
	for p in m.state.map_data().points:
		if p.id==id:
			for d in [Vector2i.LEFT,Vector2i.DOWN,Vector2i.RIGHT,Vector2i.UP]:
				var cell=Vector2i(p.x,p.y)+d
				if m.state.valid_cell(cell,m.state.map_data()) and m.state.point_at(cell).is_empty():
					m.state.g.x=cell.x;m.state.g.y=cell.y
					m.state.g.dir="right" if d.x<0 else "left" if d.x>0 else "up" if d.y>0 else "down"
					m.load_map();return
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.start_case()
	m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.evidence("clerk");m.state.evidence("register");m.state.evidence("broadcast")
	at(m,"thirteen","occupant");m.state.interact("occupant")
	m.state.g.flags.boss=true;m.state.resolve("protect")
	at(m,"thirteen","inez")
	m.use_near();await process_frame;ck(m.layer.find_child("ConversationPortrait",true,false)!=null,"Inez speaks using established portrait")
	m.close_panel();at(m,"thirteen","cal");m.use_near();m.close_panel()
	at(m,"thirteen","occupant");m.use_near();m.close_panel()
	at(m,"guest04","story-guest-four-card")
	ck(m.action_button.text.contains("TAKE"),"direct touch/keyboard action says TAKE")
	ck(m.hint.text.contains("postcard"),"actual map HUD points to requested item")
	m.show_journal();await process_frame
	var first=m.layer.find_child("Aftercare_inez",true,false)
	ck(first!=null,"active return task visible in actual dossier")
	ck(first!=null and first.get_index()==0,"locally relevant request appears first among all three tasks")
	m.close_panel();m.use_near();await process_frame;m.close_panel()
	var obj=m.world.get_node("Objects/Point_story-guest-four-card")
	ck(obj.texture.resource_path.ends_with("aftercare-empty-sleeve.svg"),"postcard physically removed; empty sleeve remains")
	at(m,"thirteen","inez");m.use_near();await process_frame;m.close_panel()
	ck(m.world.has_node("Objects/AftercareInezPostcard") and m.world.get_node_or_null("Objects/AftercareInezPostcard").visible,"Inez now holds her own returned postcard")
	at(m,"thirteen","cal");m.use_near();m.close_panel()
	at(m,"guest08","story-guest-eight-tape")
	ck(m.action_button.text.contains("REWIND"),"actual interaction identifies rewind")
	m.use_near();m.close_panel()
	ck(m.world.get_node("Objects/Point_story-guest-eight-tape").texture.resource_path.ends_with("chapter-cassette-recorder.png"),"original physical recorder stays in place")
	var closed=m.world.get_node_or_null("Objects/QuietCassetteCase")
	ck(is_instance_valid(closed) and closed.texture.resource_path.ends_with("aftercare-cassette-case.svg") and closed.texture.get_width()*closed.scale.x<=17.1,"cassette visibly cased at plausible scale")
	ck(m.hint.text.contains("Cal"),"room-specific follow-up after the cassette action")
	ck(not m.world.get_node("Objects/Point_story-guest-eight-screen/RetainedVoice").visible,"unpowered receiver stays silent")
	at(m,"thirteen","cal");m.use_near();m.close_panel()
	at(m,"thirteen","occupant");m.use_near()
	if m.state.g.witnessCase.offered:m.close_panel();m.state.choose_witness("anonymous");m.use_near()
	m.close_panel();at(m,"guest12","story-guest-twelve-bird");m.use_near();m.close_panel()
	ck(m.world.get_node("Objects/Point_story-guest-twelve-bird").texture.resource_path.ends_with("aftercare-folded-note.svg"),"paper bird is actually gone")
	at(m,"motel","clerk");m.use_near();m.close_panel()
	var bird=m.world.get_node_or_null("Objects/AftercareMaraBird")
	ck(is_instance_valid(bird) and bird.visible,"bird now present on Mara's desk")
	m.state.visit("guest04");m.state.g.x=10;m.state.g.y=9;m.state.g.dir="down";m.load_map()
	ck(m.action_button.visible and m.action_button.text.contains("ENTER") and m.action_button.text.contains("CORRIDOR"),"ordinary guest-room exit exposes touch control")
	m.action_button.pressed.emit();await create_timer(.4).timeout
	ck(m.state.g.map=="hall","ordinary touch exit uses canonical door transition")
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	m.queue_free();await process_frame;quit(1 if fails else 0)
