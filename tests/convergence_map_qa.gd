extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,msg):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new()
	var m=s.local_map_details()
	ck(m.id=="reception" and m.position==s.position(),"map starts at exact canonical position")
	ck(m.cells.size()==int(s.map_data().width*s.map_data().height),"all local floor cells projected")
	ck(m.exits.any(func(e):return e.label.contains("Training")),"ordinary visible signed destination is labeled before entering")
	ck(not m.points.any(func(p):return p.id=="call"),"unobserved foreign object absent")
	s.visit("hall");s.g.x=12;s.g.y=6
	m=s.local_map_details()
	ck(not m.exits.any(func(e):return e.label.contains("Thirteen")),"hidden locked room not revealed")
	s.evidence("clerk");s.evidence("register");s.evidence("broadcast")
	m=s.local_map_details()
	ck(m.exits.any(func(e):return e.target==Vector2i(18,6) and e.open),"resolved doorway represented")
	s.visit("guest12");s.g.x=10;s.g.y=8
	ck(not s.local_map_details().cells[3*20+14],"closed alcove is not walkable on map")
	ck(not s.local_map_details().points.any(func(p):return p.id=="guest12-memory"),"unrevealed alcove evidence stays hidden")
	s.g.flags.deployed=true;s.choose("AWE-004")
	s.g.observations.append_array(["story-guest-twelve-bird","story-guest-twelve-meal"])
	s.g.x=13;s.g.y=5;ck(s.open_antechamber("share"),"actual gate action")
	m=s.local_map_details()
	ck(m.cells[3*20+14],"newly valid traversal shown")
	ck(s.map_route(Vector2i(14,3)).steps.size()>0,"map routing delegates to actual movement")
	ck(s.map_route(Vector2i(0,0)).is_empty(),"blocked tile rejected")
	var revealed=s.map_route(Vector2i(15,3))
	ck(not revealed.is_empty() and revealed.point.is_empty() and s.g.antechamber=="open","revealed objective may be marked but never read or activated automatically")
	print("Map projection checks complete");quit(1 if fails else 0)
