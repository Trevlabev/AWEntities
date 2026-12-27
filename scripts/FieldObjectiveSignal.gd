extends Node2D
# Small diegetic attention indicator above the active investigation prop.
var clock=0.0
func _process(delta:float):
	if not visible:return
	clock+=delta;queue_redraw()
func _draw():
	var off=sin(clock*2.3)*2.5
	var a=Color("#e4c98c",.75+.2*sin(clock*2.3))
	var pos=Vector2(0,-5+off)
	draw_polyline(PackedVector2Array([pos+Vector2(-6,-5),pos, pos+Vector2(6,-5)]),a,1.6,true)
	draw_line(pos+Vector2(0,0),pos+Vector2(0,5),a,1.25,true)
