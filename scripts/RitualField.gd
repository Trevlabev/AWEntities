extends Control
# The relation diagram is a direct-manipulation surface, not a new simulation.
# Every accepted connection calls the same native command as accessible focus.
signal operated(command:String)
const GOLD=Color("#d6bc87")
const PALE=Color("#e1e7e1")
const STABLE=Color("#8ed6ae")
const RISK=Color("#e6a17f")
const INK=Color("#101419e8")
# Nodes correspond to actual physical roles, not order/answer numbers.
const NODES={"self":Vector2(16,54),"source":Vector2(113,54),"earth":Vector2(16,92),"origin":Vector2(113,92),"witness":Vector2(67,13),"ward":Vector2(67,54)}
const LINKS={"self:earth":"ground","source:origin":"anchor","self:source":"attune","self:ward":"shield","source:witness":"inscribe","origin:witness":"seal"}
var details:Dictionary
var picked:String=""
var cursor_at:Vector2
var notice:String=""
func configure(d:Dictionary):
	details=d;mouse_filter=MOUSE_FILTER_STOP
	tooltip_text="Drag connections between the nodes. The observer and ground steady you; the source and origin anchor the entity. Read the witness before interpreting it."
func _ink(p:Vector2,value:String,color:Color=PALE,sz:int=8):
	draw_string(ThemeDB.fallback_font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,color)
func _node(at:Vector2,text_value:String,color:Color):
	draw_circle(at,8,INK)
	draw_arc(at,8,0,TAU,32,color,1.5,true)
	var width=ThemeDB.fallback_font.get_string_size(text_value,HORIZONTAL_ALIGNMENT_LEFT,-1,8).x
	_ink(Vector2(clampf(at.x-width/2,2,132-width),at.y+17),text_value,color)
func _path(a:String,b:String,command:String):
	var v:Vector2=NODES[a];var w:Vector2=NODES[b]
	var done:bool=details.get("relations",[]).has(command)
	draw_line(v,w,STABLE if done else Color("#7e8b8f86"),2.0 if done else 1.,true)
	if done:draw_circle((v+w)/2,2.7,STABLE)
func _draw():
	draw_rect(Rect2(0,0,134,114),INK)
	draw_rect(Rect2(0,0,134,114),Color("#53616a"),false,1.)
	_path("self","earth","ground");_path("source","origin","anchor")
	_path("self","source","attune");_path("self","ward","shield")
	_path("origin","witness","seal")
	if details.get("inscribe",false):_path("source","witness","inscribe")
	var source_label="SWITCH" if details.get("artifact",false) else "APERTURE" if details.get("visual","")=="threshold" else "VACANCY" if details.get("visual","")=="void" else "SIGNAL"
	_node(NODES.self,"SELF",PALE);_node(NODES.source,source_label,GOLD)
	_node(NODES.earth,"GROUND",PALE);_node(NODES.origin,"ORIGIN",GOLD)
	_node(NODES.witness,"WITNESS",STABLE if details.get("evidence",false) else PALE)
	_node(NODES.ward,"WARD",RISK)
	if details.get("evidence",false):
		draw_arc(NODES.witness,11,0,TAU,32,STABLE,1,true)
	if picked!="":
		draw_line(NODES[picked],cursor_at,GOLD,2.,true)
		draw_circle(cursor_at,3,GOLD)
func node_at(point:Vector2)->String:
	for id in NODES:
		if point.distance_to(NODES[id])<=12:return id
	return ""
func connection(from:String,to:String)->String:
	if from==to:
		if from=="witness":return "observe" if not details.get("evidence",false) or not details.get("inscribe",false) else "inscribe"
		if from=="self":return "stabilize"
		return ""
	var action=LINKS.get(from+":"+to,LINKS.get(to+":"+from,""))
	if action=="inscribe" and not details.get("inscribe",false):return "observe"
	return str(action)
func _gui_input(event):
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			picked=node_at(event.position);cursor_at=event.position;queue_redraw();accept_event()
		elif picked!="":
			var from=picked;var to=node_at(event.position);picked="";queue_redraw();accept_event()
			var command=connection(from,to)
			if not command.is_empty():operated.emit(command)
	elif event is InputEventMouseMotion and picked!="":
		cursor_at=event.position;queue_redraw();accept_event()
