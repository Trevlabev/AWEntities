extends Node2D
# Presentation only: broadcast distortion exists while the real carrier is active.
var elapsed=0.0
var quiet=false
var reduced=false
func configure(parent_scale:Vector2,texture_height:float,reduce_motion:bool):
	name="RadioInterference"
	scale=Vector2.ONE/parent_scale
	position=Vector2(0,-texture_height*.65)
	z_index=3
	reduced=reduce_motion
	set_process(not reduced)
func set_quiet(value:bool):
	quiet=value
	set_process(not quiet and not reduced)
	queue_redraw()
func _process(delta:float):
	elapsed+=delta
	queue_redraw()
func _draw():
	if quiet:return
	var t=elapsed if not reduced else 0.0
	# Signal projects into the empty air ABOVE the console; never covers controls.
	for j in range(3):
		var pts=PackedVector2Array()
		for i in range(45):
			var u=float(i)/44.0
			pts.append(Vector2(lerpf(-27,27,u),-8.0-j*7.0+sin(u*TAU*2.5+t*1.1+j)*sin(u*PI)*(2.0+j*1.5)))
		draw_polyline(pts,Color(.84,.49,.34,.21-float(j)*.04),.85,true)
