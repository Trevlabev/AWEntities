extends Node2D
# Read-only visual projection of the existing route queue and adjacent point.
# Route feedback never submits an interaction or changes state.
var current=Vector2i.ZERO
var path:Array=[]
var destination=Vector2i(-1,-1)
var adjacent=Vector2i(-1,-1)
var notice=""
var notice_pos=Vector2.ZERO
var remain=0.0
var guide_steps:Array=[]
var guide_targets:Array=[]
# Visual marker only: never cache native admission for an actual interaction.
# Position, facing, map and explicit field refreshes update immediately; a
# bounded idle refresh handles any other changes while standing still.
const ADJACENCY_INTERVAL=.125
var _adjacency_valid=false
var _adjacency_age=0.0
var _adjacency_state_id=0
var _adjacency_map=""
var _adjacency_cell=Vector2i(-1,-1)
var _adjacency_dir=""
var _adjacency_target=Vector2i(-1,-1)
func invalidate_adjacency():
	_adjacency_valid=false
func preview_adjacent(state,delta:float)->Vector2i:
	_adjacency_age+=maxf(0.0,delta)
	var cell:Vector2i=state.position()
	var map:String=str(state.g.map)
	var facing:String=str(state.g.dir)
	var source_id:int=state.get_instance_id()
	if _adjacency_valid and _adjacency_age<ADJACENCY_INTERVAL and _adjacency_state_id==source_id and _adjacency_map==map and _adjacency_cell==cell and _adjacency_dir==facing:
		return _adjacency_target
	var point:Dictionary=state.adjacent_point()
	_adjacency_target=Vector2i(point.x,point.y) if not point.is_empty() else Vector2i(-1,-1)
	_adjacency_valid=true;_adjacency_age=0.0;_adjacency_state_id=source_id
	_adjacency_map=map;_adjacency_cell=cell;_adjacency_dir=facing
	return _adjacency_target
func _ready():z_index=6
func update_field(pos:Vector2i,steps:Array,point:Dictionary,target:Vector2i):
	var end=Vector2i(int(point.x),int(point.y)) if point.has("x") and point.has("y") else Vector2i(-1,-1)
	if current==pos and path==steps and destination==end and adjacent==target:return
	current=pos;path=steps.duplicate();destination=end;adjacent=target;queue_redraw()
func set_guidance(targets:Array,steps:Array):
	if guide_targets==targets and guide_steps==steps:return
	guide_targets=targets.duplicate(true);guide_steps=steps.duplicate();queue_redraw()
func notify_at(pos:Vector2,text:String):
	notice=text;notice_pos=pos;remain=1.4;queue_redraw()
func clear_notice():
	notice="";remain=0.0;queue_redraw()
func _process(delta:float):
	if remain>0:
		remain=maxf(0,remain-delta);queue_redraw()
func center(p:Vector2i)->Vector2:return Vector2(p)*24+Vector2(12,15)
func _draw():
	# Guide marks are separate from the player's committed click-to-walk queue.
	for row in guide_targets:
		var c=center(row.target)+Vector2(0,7);var ink=Color("#c9bb8b92") if row.optional else Color("#ddf3d5e0")
		draw_arc(c,10,0,TAU,24,ink,1.3,true)
		if not row.optional:
			var pin=PackedVector2Array([c+Vector2(-5,-14),c+Vector2(0,-9),c+Vector2(5,-14)])
			draw_polyline(pin,ink,1.6,true)
	if path.is_empty() and not guide_steps.is_empty():
		var cursor=current
		for i in range(mini(guide_steps.size(),24)):
			cursor+=Vector2i(guide_steps[i])
			var at=center(cursor)+Vector2(0,4)
			draw_circle(at,1.65,Color("#b1e0caad"),true,-1,true)
	if not path.is_empty():
		var cursor=current;var accent=Color("#e4d4a9b0")
		for i in range(mini(path.size(),35)):
			cursor+=Vector2i(path[i]);var c=center(cursor)
			draw_circle(c,1.9,accent,true,-1,true)
		var target=center(destination if destination.x>=0 else cursor)
		draw_arc(target,9,0,TAU,28,accent,1.5,true)
	if adjacent.x>=0:
		var c=center(adjacent)+Vector2(0,5)
		var col=Color("#ead5a6df")
		var pts=PackedVector2Array([c+Vector2(-8,-3),c+Vector2(-8,3),c+Vector2(0,7),c+Vector2(8,3),c+Vector2(8,-3)])
		draw_polyline(pts,col,1.3,true)
	if remain>0:
		var f=ThemeDB.fallback_font;var width=f.get_string_size(notice,HORIZONTAL_ALIGNMENT_LEFT,-1,8).x
		var at=notice_pos-Vector2(width*.5,28)
		draw_rect(Rect2(at-Vector2(4,11),Vector2(width+8,15)),Color("#192226eb"))
		draw_string(f,at,notice,HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color("#f1daaa"))
