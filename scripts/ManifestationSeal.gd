extends Control
# A presentation-only Bureau resonance visualization. It never mutates a unit.
var elapsed=0.0
var settled=false
var affinity="Memetic"
var duration=4.08
const GOLD=Color("#cdb789")
const TEAL=Color("#5e9d92")
func configure(theme:String,seconds:float):
	affinity=theme;duration=maxf(.1,seconds);mouse_filter=Control.MOUSE_FILTER_IGNORE
func finish():
	settled=true;queue_redraw()
func _process(delta):
	if not settled:elapsed+=delta;queue_redraw()
func _draw():
	var center=size*.5
	var p=1.0 if settled else clampf(elapsed/duration,0.0,1.0)
	var rings=3 if affinity=="Memetic" else 4
	var radius=8.0+2.0*sin(elapsed*3.0) if not settled else 14.0
	for i in range(rings):
		var r=radius+i*4.0
		var start=elapsed*(.7+.33*i)*(-1 if i%2 else 1)
		var color=Color(GOLD if i%2==0 else TEAL,.22+.6*p)
		if affinity=="Patterned":
			var points=PackedVector2Array()
			for j in range(7):
				var angle=start+TAU*j/6.0;points.append(center+Vector2(cos(angle),sin(angle))*r)
			draw_polyline(points,color,1.0,true)
		else:
			draw_arc(center,r,start,start+TAU*(.42+.56*p),28,color,1.1,true)
	if settled:
		draw_line(center+Vector2(-7,0),center+Vector2(7,0),GOLD,1.8,true)
		draw_line(center+Vector2(7,0),center+Vector2(2,-4),GOLD,1.8,true)
		draw_line(center+Vector2(7,0),center+Vector2(2,4),GOLD,1.8,true)
	else:
		var n=3 if affinity=="Memetic" else 6
		for i in range(n):
			var angle=elapsed*(1.4+i*.08)+TAU*i/n
			var point=center+Vector2(cos(angle),sin(angle))*(radius+11+3*sin(elapsed*2+i))
			draw_circle(point,1.2+p*.8,Color(TEAL,.35+.5*p))
