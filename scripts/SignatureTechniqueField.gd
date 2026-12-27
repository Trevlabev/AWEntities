extends Node2D
# Original authored semantic choreography: never owns damage, turn or PP.
const TECHNIQUES=["Pulse","Shared Signal","Feedback Loop","Tessellate","Pattern Lock","Resonant Lattice","Fold","Aperture","Impossible Angle"]
var technique=""
var destination=Vector2.ZERO
var tint=Color.WHITE
var elapsed=0.0
var runtime=.82
var settled=false
func configure(move:String,origin:Vector2,target:Vector2,color:Color):
	technique=move;position=origin;destination=target-origin;tint=color
	name="SignatureTechnique";set_meta("technique",move);z_index=5
func _process(delta:float):
	elapsed+=delta
	if elapsed>=runtime:settled=true
	queue_redraw()
func polygon_ring(center:Vector2,radius:float,rotation_in:float,vertices:int,color:Color,width:float=1.15):
	var points=PackedVector2Array()
	for i in range(vertices+1):points.append(center+Vector2.from_angle(rotation_in+TAU*i/vertices)*radius)
	draw_polyline(points,color,width,true)
func fold_plane(center:Vector2,angle:float,r:float,color:Color):
	var x=Vector2.from_angle(angle)*r
	var y=x.orthogonal()*.35
	var points=PackedVector2Array([center-x-y,center+x-y,center+x+y,center-x+y,center-x-y])
	draw_polyline(points,color,1.7,true)
	draw_line(center-x-y,center+x+y,color,1.1,true)
func _draw():
	var p=clampf(elapsed/runtime,0.0,1.0)
	var opacity=minf(1.0,p*7.0)*(1.0-smoothstep(.76,1.0,p))
	var col=Color(tint,.92*opacity);var dim=Color(tint,.32*opacity)
	var white=Color("#e9efdc",.86*opacity)
	var direction=destination.normalized();var normal=direction.orthogonal()
	match technique:
		"Pulse":
			for i in range(4):
				var q=clampf(p*1.35-float(i)*.12,0.0,1.0);var center=destination*q
				var radius=9+q*13+float(i)*3
				draw_arc(center,radius,direction.angle()-PI*.58,direction.angle()+PI*.58,28,col,2.0,true)
			draw_line(Vector2.ZERO,destination*minf(1.0,p*1.4),dim,1.3,true)
		"Shared Signal":
			for i in [-1,1]:
				var points=PackedVector2Array()
				for j in range(30):
					var q=float(j)/29*minf(1.0,p*1.45)
					points.append(destination*q+normal*sin(q*PI*2+elapsed*7)*float(i)*12*sin(q*PI))
				draw_polyline(points,col,2.0,true)
			draw_circle(destination*minf(1.0,p*1.45),4,white)
		"Feedback Loop":
			for i in range(3):
				var q=clampf(p*1.6-i*.17,0,1);var center=destination*q
				draw_arc(center,16+5*i,elapsed*7+i*PI,elapsed*7+i*PI+TAU*.86,35,col,1.8,true)
				draw_arc(center,12+5*i,-elapsed*7-i*PI,-elapsed*7-i*PI+TAU*.65,35,dim,1.4,true)
			draw_line(destination*minf(1.0,p*1.6),Vector2.ZERO,white,1.1,true)
		"Tessellate":
			for i in range(7):
				var q=clampf(p*1.75-i*.095,0.0,1.0)
				var center=destination*q+normal*sin(float(i)*PI/3)*10*sin(q*PI)
				polygon_ring(center,9+4*q,elapsed*2+i*PI/3,6,col)
				if q>.3:draw_line(center,center+direction*13,dim,1.1,true)
		"Pattern Lock":
			for i in range(3):
				var q=clampf(p*1.4,0,1);var r=lerpf(38,18,q)
				polygon_ring(destination*q,r+i*7,elapsed*1.8+i*PI/3,6,col,1.6)
			draw_line(Vector2.ZERO,destination*p,dim,1.25,true)
		"Resonant Lattice":
			for i in range(6):
				var q=clampf(p*1.6-i*.07,0,1);var angle=i*TAU/6
				var from=Vector2.from_angle(angle)*15;var target=destination+Vector2.from_angle(angle)*24
				var center=from.lerp(target,q)
				polygon_ring(center,11,PI/6,6,col)
				draw_line(from,center,dim,1.2,true)
			polygon_ring(Vector2.ZERO,25,PI/6,6,white,1.7)
		"Fold":
			var q=smoothstep(0.0,.72,p)
			var center=destination*q
			fold_plane(Vector2.ZERO,direction.angle()+PI/2,lerpf(17,3,q),dim)
			fold_plane(center,direction.angle()+PI/2+elapsed*.9,lerpf(10,34,q),col)
			draw_line(Vector2.ZERO,center,white,1.6,true)
		"Aperture":
			var size_in=lerpf(5,36,smoothstep(.1,.7,p))
			for i in range(3):fold_plane(destination*p,direction.angle()+i*PI/3+elapsed*.7,size_in+i*4,col)
			draw_circle(destination*p,3,white)
		"Impossible Angle":
			for i in range(4):
				var q=clampf(p*1.6-i*.09,0,1)
				var center=destination*q+normal*sin(i*2.2)*21*sin(q*PI)
				fold_plane(center,direction.angle()+i*PI/3+elapsed*1.7,13+i*4,col)
				draw_line(center,destination*minf(1,q+.14),dim,1.3,true)
	for i in range(9):
		var q=clampf(p*1.5-float(i)*.06,0.0,1.0)
		var center=destination*q+normal*sin(i*3.2+elapsed*8)*9*(1.0-q)
		draw_circle(center,1.3+float(i%3)*.3,dim)
