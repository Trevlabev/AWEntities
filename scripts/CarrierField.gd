extends Node2D
# Presentation only: the committed phase controls the visible carrier.
# No gameplay values, damage or probability are read or written here.
var phase=1
var reduced=false
var clock=0.0
var separation=0.0
var separating=false
func configure(stage:int,reduce_motion:bool):
	phase=stage;reduced=reduce_motion;name="CarrierPreservationField";set_process(not reduced)
func _process(delta:float):
	clock+=delta;queue_redraw()
func separate(progress:float):
	separating=true;separation=clampf(progress,0.0,1.0);queue_redraw()
func _draw():
	var t=clock if not reduced else 0.0
	var center=Vector2(364,86)
	var tint=Color("#a4d6c8") if phase==1 else Color("#cf8b86")
	var alpha=(.26 if phase==1 else .40)*(1.0-separation)
	# Broadcast bands imply a bounded recorded space, not a generic glow.
	for j in range(4):
		var points=PackedVector2Array()
		var offset=float(j)*11.0-16.5
		for i in range(49):
			var u=float(i)/48.0
			var x=lerpf(-86,86,u)*(1+separation*.42)
			var y=offset+sin(u*TAU*(2.0+float(j)*.5)+t*(.55+float(j)*.1))*sin(u*PI)*(5.0 if phase==1 else 12.0)
			if separating:y+=float(j-2)*separation*16.0
			points.append(center+Vector2(x,y))
		draw_polyline(points,Color(tint.r,tint.g,tint.b,alpha),1.2,true)
	for j in range(3):
		var radius=Vector2(68.0+float(j)*7.0,28.0+float(j)*4.0)*(1.0+separation*.6)
		var arc=PackedVector2Array()
		for i in range(65):
			var a=float(i)*TAU/64.0+float(j)*.10
			arc.append(center+Vector2(cos(a)*radius.x,sin(a)*radius.y))
		draw_polyline(arc,Color(tint.r,tint.g,tint.b,alpha*.70),.8,true)
	if phase==2:
		for j in range(12):
			var x=center.x-75.0+float(j)*13.5
			var h=2.0+abs(sin(t*2.2+j*.72))*8.0
			draw_line(Vector2(x,center.y+38),Vector2(x,center.y+38+h),Color(tint.r,tint.g,tint.b,alpha),1.3,true)
