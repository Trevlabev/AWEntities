extends SceneTree
var fails=0
func ck(v:bool,msg):
	if v:print("PASS "+msg)
	else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.show_journal("entities");await process_frame
	var b=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="REGISTRY")
	ck(b.size()==1,"registry surfaced in entity dossier")
	if b.size()==1:b[0].pressed.emit();await process_frame
	ck(m.layer.name=="EntityRegistry","actual dedicated registry")
	var profile=m.layer.get_node("RegistryDetails")
	ck(profile.find_children("*","Label",true,false).any(func(n):return n.text=="MOTIF"),"actual known profile")
	var search=m.layer.get_node("RegistrySearch");search.text="notpresent";search.text_changed.emit(search.text);await process_frame
	ck(profile.find_children("*","Label",true,false).any(func(n):return n.text=="NO MATCHING RECORD"),"actual search updates detail without exposing unknowns")
	var all=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="ALL")
	search.text="AWE-007";search.text_changed.emit(search.text)
	if all.size()==1:all[0].pressed.emit();await process_frame
	ck(m.layer.get_node("RegistryDetails").find_children("*","Label",true,false).any(func(n):return n.text=="IDENTITY WITHHELD"),"unknown record redaction")
	m.close_panel()
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	await create_timer(.4).timeout;m.queue_free();await process_frame;quit(1 if fails else 0)
