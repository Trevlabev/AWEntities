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
func _ready():z_index=6
func update_field(pos:Vector2i,steps:Array,point:Dictionary,target:Vector2i):
	var end=Vector2i(int(point.x),int(point.y)) if point.has("x") and point.has("y") else Vector2i(-1,-1)
	if current==pos and path==steps and destination==end and adjacent==target:return
	current=pos;path=steps.duplicate();destination=end;adjacent=target;queue_redraw()
func notify_at(pos:Vector2,text:String):
	notice=text;notice_pos=pos;remain=1.4;queue_redraw()
func _process(delta:float):
	if remain>0:
		remain=maxf(0,remain-delta);queue_redraw()
func center(p:Vector2i)->Vector2:return Vector2(p)*24+Vector2(12,15)
func _draw():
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
