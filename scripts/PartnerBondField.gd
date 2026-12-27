extends Node2D
# Original relation animation, presentation-only.
var affinity="Patterned"
var time=0.0
var tint=Color("#cbb883")
func configure(kind:String):
	affinity=kind;tint=Color("#b8a1df") if affinity=="Memetic" else Color("#95d8db") if affinity=="Astral" else Color("#d0b77b")
	z_index=5
func _process(delta:float):time+=delta;queue_redraw()
func _draw():
	var p=clampf(time/1.45,0,1)
	var alpha=sin(p*PI)
	for j in range(3):
		var radius=5.5+j*5+15*p
		if affinity=="Patterned":
			var points=PackedVector2Array()
			for i in range(7):points.append(Vector2.from_angle(i*TAU/6+time*(.7+j*.2))*radius)
			draw_polyline(points,Color(tint,.58*alpha),1.2,true)
		else:
			draw_arc(Vector2.ZERO,radius,time*(1.0+j*.2),time*(1.0+j*.2)+TAU*.75,32,Color(tint,.55*alpha),1.1,true)
	for i in range(9):
		var position_in=Vector2.from_angle(i*TAU/9+time)*lerpf(22,4,p)
		draw_circle(position_in,1.2,Color(tint,alpha))
