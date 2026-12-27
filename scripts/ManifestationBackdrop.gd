extends Control
# Original procedural effects for three observed paranatural families.
# A presentation only: elapsed time and family identity are the only inputs.
var seconds=0.0
var reveal_at=4.08
var phase="Memetic"
var done=false
func configure(affinity:String,reveal:float=4.08):
	phase=affinity;reveal_at=maxf(.1,reveal);mouse_filter=Control.MOUSE_FILTER_IGNORE
func settle():
	done=true;seconds=reveal_at+.8;queue_redraw()
func _process(delta:float):
	if not done:seconds+=delta;queue_redraw()
func _draw():
	var center=Vector2(size.x*.5,size.y*.5+13.5)
	var progress=clampf(seconds/reveal_at,0.0,1.0)
	var alpha=.18+.5*progress
	if done:alpha=.18
	var hue=Color("#e0abcf") if phase=="Memetic" else Color("#d7bd80") if phase=="Patterned" else Color("#9ad8ef")
	var dark=Color(hue,.075 if done else .10+.055*progress)
	# Each silhouette is surrounded by its own mathematical phenomenon.
	if phase=="Memetic":
		for i in range(5):
			var offset=Vector2(sin(seconds*.6+i*TAU/5)*24,cos(seconds*.6+i*TAU/5)*15)*(1.0-progress*.55)
			var radius=34.0+i*13+sin(seconds*2.3+i)*4
			draw_arc(center+offset,radius,0,TAU,56,Color(hue,alpha*.35),1.0,true)
			draw_circle(center+offset+Vector2(radius,0).rotated(seconds*.75+i),2.0,Color(hue,alpha))
	elif phase=="Patterned":
		for i in range(4):
			var r=30.0+i*17+progress*12
			var points=PackedVector2Array()
			for j in range(7):
				var angle=TAU*j/6.0+seconds*(.12+.045*i)*(-1 if i%2 else 1)
				points.append(center+Vector2(cos(angle),sin(angle))*r)
			draw_polyline(points,Color(hue,alpha*.45),1.25,true)
			for j in range(6):
				draw_circle(points[j],1.4,Color(hue,alpha))
	else:
		for i in range(5):
			var r=30.0+i*15+progress*18;var tilt=seconds*.19+i*.53
			var line=PackedVector2Array()
			for j in range(46):
				var a=TAU*j/45.0
				line.append(center+Vector2(cos(a)*r,sin(a)*r*.38).rotated(tilt))
			draw_polyline(line,Color(hue,alpha*.42),1.0,true)
	# Drifting geometric motes, inward before, outward as the motif settles.
	for i in range(32):
		var a=TAU*i/32.0+sin(i*5.37)*.17
		var r=96.0-48.0*progress+sin(i*8.35+seconds*2.4)*18
		if done:r=96+sin(i*4.1)*20
		var point=center+Vector2(cos(a),sin(a))*r
		var o=1.0+float(i%3)*.65
		draw_circle(point,o,Color(hue,alpha*.63))
		if i%4==0:draw_line(point,point+Vector2(-sin(a),cos(a))*7,dark,1.0,true)
