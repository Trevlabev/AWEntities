extends Control
# Original Directorate instrument frame. All glyphs are drawn locally.
# No active interaction or gameplay data is owned here.
const EDGE=Color("#60756e")
const BRASS=Color("#c9af7f")
const SIGNAL=Color("#b45142")
var accent=SIGNAL
var heading_height=35.0
func configure(color:Color,h:float=35.0):
	accent=color;heading_height=h;mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw():
	var w=size.x;var h=size.y
	var border=Rect2(Vector2.ZERO,size)
	draw_rect(border,Color("#101c24f9"))
	draw_rect(border,Color(EDGE,.75),false,1)
	draw_rect(Rect2(0,0,w,heading_height),Color("#19292d"))
	draw_rect(Rect2(0,0,4,heading_height),accent)
	draw_line(Vector2(0,heading_height),Vector2(w,heading_height),Color(EDGE,.8),1)
	draw_line(Vector2(9,h-6),Vector2(w-9,h-6),Color(EDGE,.38),1)
	for i in range(6):
		var x=w-40+i*5
		draw_line(Vector2(x,5),Vector2(x+4,12),Color(accent,.65),1.4,true)
	for p in [Vector2(1,1),Vector2(w-1,1),Vector2(1,h-1),Vector2(w-1,h-1)]:
		var sx=1.0 if p.x<w*.5 else -1.0;var sy=1.0 if p.y<h*.5 else -1.0
		draw_line(p,p+Vector2(sx*8,0),BRASS,1.3,true)
		draw_line(p,p+Vector2(0,sy*8),BRASS,1.3,true)
