extends Node2D
# Original authored semantic choreography: never owns damage, turn or PP.
const TECHNIQUES=["Pulse","Shared Signal","Feedback Loop","Tessellate","Pattern Lock","Resonant Lattice","Fold","Aperture","Impossible Angle","Chromatic Sweep","Hyphal Touch","Hinge Lock","Umbra Bite","Dead Air","Object Shift","Quiet Ruin","Doorway Slip","Inverse Flame","Hollow Mantle","Mass Shift","Gravity Fold","Cryptid Rush","Unseen Witness","Late Arrival","Second Before","Contradict","Exception Clause","Orbit Break","Premonition Pounce","Gravitational Collapse","Future Stampede","Borrowed Second","Interval Fracture","False Premise","Ontic Exception"]
var technique=""
var destination=Vector2.ZERO
var tint=Color.WHITE
var elapsed=0.0
var runtime=.82
var settled=false
var reduced=false
func configure(move:String,origin:Vector2,target:Vector2,color:Color,reduce_motion=false):
	technique=move;position=origin;destination=target-origin;tint=color
	reduced=reduce_motion;runtime=.26 if reduced else .82;elapsed=0.0;settled=false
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
	var life=clampf(elapsed/runtime,0.0,1.0)
	# Reduced motion shows the same semantic silhouette without travelling,
	# spinning or pulsing components, then fades the still indication.
	var p=.66 if reduced else life
	var motion_time=0.0 if reduced else elapsed
	var opacity=minf(1.0,life*7.0)*(1.0-smoothstep(.76,1.0,life))
	var col=Color(tint,.92*opacity);var dim=Color(tint,.32*opacity)
	var white=Color("#e9efdc",.86*opacity)
	var direction=destination.normalized();var normal=direction.orthogonal()
	match technique:
		"Borrowed Second":
			# A future imprint travels first; the delayed physical arc meets it.
			for i in range(5):
				var q=clampf(p*1.8-float(i)*.13,0.0,1.0)
				var center=destination*q+normal*float(i-2)*5.0*(1.0-q)
				draw_arc(center,12.0+float(i)*2.5,-PI*.70,PI*.55,24,dim if i>0 else col,2.0,true)
				draw_line(center,center+Vector2.from_angle(float(i)*.7+motion_time*2.0)*10.0,white,1.2,true)
			if p>.48:draw_arc(destination,16.0+16.0*smoothstep(.48,.84,p),0,TAU,36,white,1.5,true)
		"Interval Fracture":
			# Each interval is separated; when the last arrives the ring closes.
			var meet=smoothstep(.08,.70,p)
			var center=destination*meet
			for i in range(8):
				var a=float(i)*TAU/8.0
				var separation=(1.0-meet)*20.0
				var origin=center+Vector2.from_angle(a)*separation
				draw_arc(origin,29.0,a+motion_time*.5,a+motion_time*.5+TAU/8.0-.12,12,col,2.7,true)
				draw_line(origin+Vector2.from_angle(a)*24.0,origin+Vector2.from_angle(a)*34.0,dim,1.4,true)
			if meet>.8:draw_arc(destination,29.0,0,TAU,48,white,2.1,true)
		"False Premise":
			# Two incompatible trajectories converge, then damp the target's outline.
			var q=smoothstep(.04,.68,p)
			var center=destination*q
			for side in [-1,1]:
				var offset=normal*float(side)*22.0*(1.0-q)
				fold_plane(center+offset,direction.angle()+float(side)*(1.0-q)*PI/2.0,18.0,col if side>0 else dim)
				draw_line(offset,center+offset,dim,1.2,true)
			if q>.8:
				for j in range(3):draw_arc(destination,21.0-float(j)*5.0,PI*.15,PI*1.85,28,dim,2.0,true)
		"Ontic Exception":
			# Contradictory physical planes leave a deliberate aperture for the strike.
			var q=smoothstep(.08,.72,p)
			var center=destination*q
			for i in range(3):
				var angle=float(i)*TAU/3.0+motion_time
				var pos=center+Vector2.from_angle(angle)*lerpf(36.0,15.0,q)
				fold_plane(pos,angle+PI*.25,15.0,col)
				fold_plane(pos,-angle-PI*.3,11.0,dim)
			if q>.76:
				draw_line(center-direction*28.0,center+direction*18.0,white,3.0,true)
				draw_arc(center,14.0,0,TAU,32,white,1.6,true)
		"Gravitational Collapse":
			# Multiple concentric orbits contract into a piercing singularity, then release.
			var compression=smoothstep(.06,.68,p)
			var release=smoothstep(.69,.95,p)
			var center=destination*smoothstep(.02,.52,p)
			for i in range(5):
				var radius=(42.0+float(i)*7.0)*(1.0-compression*.88)+release*25.0
				polygon_ring(center,radius,float(i)*.48+motion_time*3.0,5,col if i%2==0 else dim,2.0)
				var a=float(i)*TAU/5.0+motion_time*2.0
				var tip=center+Vector2.from_angle(a)*radius
				draw_line(tip,center,dim,1.5,true)
			draw_circle(center,4.0+compression*4.0,white,true,-1,true)
			if release>0.0:draw_arc(destination,6.0+release*38.0,0,TAU,42,white,2.0,true)
		"Future Stampede":
			# A wave of predicted tracks crosses first; delayed charge silhouettes converge.
			for i in range(8):
				var q=float(i+1)/8.0
				if q>minf(p*2.8,1.0):continue
				var stamp=destination*q+normal*(8.0 if i%2==0 else -8.0)
				draw_circle(stamp,4.0,dim,true,-1,true)
				for toe in [-1,0,1]:draw_circle(stamp+direction*5.0+normal*float(toe)*3.0,1.5,col,true,-1,true)
			var travel=smoothstep(.22,.82,p)
			for i in range(4):
				var q=clampf(travel-float(i)*.12,0.0,1.0)
				var center=destination*q+normal*float(i-1)*6.0*(1.0-q)
				draw_arc(center,18.0+float(i)*5.0,direction.angle()-1.1,direction.angle()+1.1,28,col if i==0 else dim,3.0,true)
			if travel>.85:draw_arc(destination,8.0+22.0*smoothstep(.85,1.0,travel),0,TAU,36,white,2.2,true)
		"Orbit Break":
			# Six orbital fragments converge into a dense pressure point, then burst outward.
			var q=smoothstep(.05,.61,p);var release=smoothstep(.65,.92,p)
			var center=destination*q
			for i in range(6):
				var a=float(i)*TAU/6+motion_time*3.8
				var radius=lerpf(31.0,8.0,q)+release*25.0
				var point=center+Vector2.from_angle(a)*radius
				var trail=PackedVector2Array()
				for j in range(12):trail.append(center+Vector2.from_angle(a-float(j)*.10)*radius)
				draw_polyline(trail,dim,1.8,true)
				polygon_ring(point,5.0+float(i%3),a,5,col,2.2)
			draw_arc(center,9.0+release*36.0,0,TAU,36,white,1.8,true)
		"Premonition Pounce":
			# Anticipatory tracks arrive first; a second offset copy resolves at impact.
			for i in range(7):
				var q=float(i+1)/7.0;var stamp=destination*q+normal*(5.0 if i%2==0 else -5.0)
				if q>minf(p*2.5,1.0):continue
				var strength=clampf((p*2.5-q)*2.0,.1,1.0)
				draw_set_transform(stamp,direction.angle(),Vector2.ONE)
				draw_circle(Vector2.ZERO,4.4,Color(tint,.6*strength*opacity),true,-1,true)
				for toe in [-1,0,1]:draw_circle(Vector2(5.0,float(toe)*3.0),1.6,Color(white,strength*opacity),true,-1,true)
				draw_set_transform(Vector2.ZERO)
			var travel=smoothstep(.27,.82,p)
			for i in range(3):
				var a=destination*clampf(travel-float(i)*.12,0.0,1.0)
				draw_arc(a,9.0+float(i)*4.0,direction.angle()-1.0,direction.angle()+1.0,20,col if i==0 else dim,2.5,true)
			if travel>.85:draw_arc(destination,5.0+16.0*smoothstep(.85,1.0,travel),0,TAU,26,white,1.5,true)
		"Mass Shift","Gravity Fold":
			# Convergent momentum: weights rise and fall toward the target.
			for i in range(6):
				var q=clampf(p*1.5-float(i)*.064,0,1)
				var center=destination*q+normal*sin(float(i)*2.4+q*PI)*17*(1-q)
				var radius=5+float(i%3)*3
				polygon_ring(center,radius,float(i)*.7+q*2,5,col,2.1)
				draw_line(center-direction*(10+q*13),center,dim,2,true)
			draw_arc(destination,27*p,0,TAU,36,white,1.4,true)
		"Cryptid Rush","Unseen Witness":
			# The anticipatory marks appear before the visible charge reaches them.
			for i in range(6):
				var q=float(i+1)/6
				var center=destination*q+normal*(4 if i%2==0 else -4)
				if q<=minf(p*1.8,1.0):
					draw_circle(center,3.0,col,true,-1,true)
					for toe in [-1,0,1]:draw_circle(center+direction*4+normal*toe*2,1.1,white,true,-1,true)
			draw_line(destination*maxf(0,p-.21),destination*minf(p*1.24,1.0),white,2.2,true)
		"Late Arrival","Second Before":
			# Three offset copies of one instant occupy the same trajectory.
			for i in range(3):
				var q=clampf(p*1.3+float(i)*.14-.18,0,1)
				var center=destination*q+normal*float(i-1)*7
				draw_arc(center,12+float(i)*4,-PI*.73,PI*.82,26,Color(col,float(3-i)/3*opacity),1.8,true)
				draw_line(center,center+Vector2.from_angle(q*TAU)*10,white,1.2,true)
		"Contradict","Exception Clause":
			# Two incompatible outlines meet while the intervening space folds.
			var center=destination*smoothstep(.04,.59,p)
			for i in range(3):
				var q=float(i)*TAU/3
				fold_plane(center,q+p*2,13+float(i)*3,col)
				fold_plane(center,-q-p*2,10+float(i)*3,dim)
			draw_arc(center,24*p,0,TAU*.76,30,white,1.5,true)
		"Inverse Flame","Hollow Mantle":
			# Reflected motes collapse into a dark, expanding void at the target.
			var q=smoothstep(.04,.64,p)
			var center=destination*q
			var radius=lerpf(6.0,25.0,q) if technique=="Inverse Flame" else lerpf(10.0,33.0,q)
			var black=Color("#0d0c12",.93*opacity)
			draw_circle(center,radius,black,true,-1,true)
			draw_arc(center,radius,0,TAU,48,col,1.7,true)
			for i in range(8):
				var a=float(i)*TAU/8.0
				var r=lerpf(40.0,4.0,clampf(p*1.28,0,1))
				var tip=center+Vector2.from_angle(a)*r
				draw_line(tip+Vector2.from_angle(a)*7,tip,white,1.25,true)
				if technique=="Hollow Mantle":draw_arc(center,radius+5.0+float(i%2)*3,a,a+.45,8,dim,1.5,true)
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
					points.append(destination*q+normal*sin(q*PI*2+motion_time*7)*float(i)*12*sin(q*PI))
				draw_polyline(points,col,2.0,true)
			draw_circle(destination*minf(1.0,p*1.45),4,white)
		"Feedback Loop":
			for i in range(3):
				var q=clampf(p*1.6-i*.17,0,1);var center=destination*q
				draw_arc(center,16+5*i,motion_time*7+i*PI,motion_time*7+i*PI+TAU*.86,35,col,1.8,true)
				draw_arc(center,12+5*i,-motion_time*7-i*PI,-motion_time*7-i*PI+TAU*.65,35,dim,1.4,true)
			draw_line(destination*minf(1.0,p*1.6),Vector2.ZERO,white,1.1,true)
		"Tessellate":
			for i in range(7):
				var q=clampf(p*1.75-i*.095,0.0,1.0)
				var center=destination*q+normal*sin(float(i)*PI/3)*10*sin(q*PI)
				polygon_ring(center,9+4*q,motion_time*2+i*PI/3,6,col)
				if q>.3:draw_line(center,center+direction*13,dim,1.1,true)
		"Pattern Lock":
			for i in range(3):
				var q=clampf(p*1.4,0,1);var r=lerpf(38,18,q)
				polygon_ring(destination*q,r+i*7,motion_time*1.8+i*PI/3,6,col,1.6)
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
			fold_plane(center,direction.angle()+PI/2+motion_time*.9,lerpf(10,34,q),col)
			draw_line(Vector2.ZERO,center,white,1.6,true)
		"Aperture":
			var size_in=lerpf(5,36,smoothstep(.1,.7,p))
			for i in range(3):fold_plane(destination*p,direction.angle()+i*PI/3+motion_time*.7,size_in+i*4,col)
			draw_circle(destination*p,3,white)
		"Impossible Angle":
			for i in range(4):
				var q=clampf(p*1.6-i*.09,0,1)
				var center=destination*q+normal*sin(i*2.2)*21*sin(q*PI)
				fold_plane(center,direction.angle()+i*PI/3+motion_time*1.7,13+i*4,col)
				draw_line(center,destination*minf(1,q+.14),dim,1.3,true)
		"Chromatic Sweep":
			# Layered pigment strokes, from thin trajectory to a retained imprint.
			for i in range(4):
				var points=PackedVector2Array()
				var travel=clampf(p*1.55-i*.12,0.0,1.0)
				for j in range(24):
					var q=float(j)/23*travel
					points.append(destination*q+normal*(sin(q*PI)*float(i-1)*11+sin(q*PI*2+float(i)) * 6))
				var pigment=tint.lerp(Color("#e7c382"),float(i)/5)
				pigment.a=opacity*(.85-float(i)*.12)
				draw_polyline(points,pigment,5.0-float(i)*.8,true)
			if p>.5:
				var q=smoothstep(.5,.94,p)
				for i in range(5):draw_circle(destination+normal*float(i-2)*8+direction*float(i%2)*7,2.0+q*3.0,dim)
		"Hyphal Touch":
			# Branching filament and a visible return current, no shared geometry
			# with the outgoing color ribbon or ordinary radial battle effect.
			var reach=clampf(p*1.7,0.0,1.0)
			for i in range(5):
				var points=PackedVector2Array()
				for j in range(16):
					var q=float(j)/15*reach
					var branch=sin(q*PI)*float(i-2)*12+sin(q*PI*3+i)*5*sin(q*PI)
					points.append(destination*q+normal*branch)
				draw_polyline(points,col if i==2 else dim,1.65,true)
				for j in [5,10]:
					var node=points[j]
					var branch_end=node+normal*(8.0+float(i)*2.0)*(1.0 if i%2==0 else -1.0)+direction*8
					draw_line(node,branch_end,dim,1.1,true);draw_circle(branch_end,1.8,col)
			var return_phase=smoothstep(.55,.93,p)
			for i in range(5):
				var q=clampf(1.0-return_phase-float(i)*.06,0.0,1.0)
				draw_circle(destination*q+normal*sin(float(i))*5,2.1,white if p>.55 else dim)
		"Hinge Lock":
			# Two opposing hinged plates close around the impact axis.
			var q=smoothstep(.05,.62,p);var center=destination*q
			var radius=lerpf(26,16,smoothstep(.45,.82,p))
			for i in [-1,1]:
				var pivot=center+normal*float(i)*18
				var angle=direction.angle()+float(i)*lerpf(1.28,.13,smoothstep(.42,.78,p))
				fold_plane(pivot,angle,radius,col)
				draw_circle(pivot,3.3,white)
				draw_line(pivot,center,dim,1.6,true)
			if p>.56:polygon_ring(center,15,PI/4,4,white,1.7)
		"Umbra Bite":
			# Opposed shadow crescents converge, retaining a clear silhouette.
			var q=clampf(p*1.55,0.0,1.0)
			var center=destination*q
			var gap=lerpf(21,3,smoothstep(.42,.78,p))
			for i in [-1,1]:
				var point=center+normal*float(i)*gap
				var angle=direction.angle()+float(i)*PI*.5
				var dark=Color("#29253c",.85*opacity)
				draw_arc(point,19,angle-PI*.73,angle+PI*.73,32,dark,10,true)
				draw_arc(point,19,angle-PI*.73,angle+PI*.73,32,col,2,true)
				for j in range(3):
					var tooth=point+Vector2.from_angle(angle-.7+float(j)*.7)*18
					draw_line(tooth,center,dim,1.8,true)
		"Dead Air":
			# An abruptly interrupted radio trace leaves a central silent gap.
			var distance=destination.length()
			var head=clampf(p*1.65,0,1)
			for i in range(3):
				var segments=PackedVector2Array()
				for j in range(25):
					var q=float(j)/24*head
					var envelope=sin(q*PI)*12*(1.0 if q<.48 or q>.71 else 0.0)
					segments.append(direction*distance*q+normal*sin(q*TAU*(3+i)+motion_time*7)*envelope+normal*float(i-1)*6)
				draw_polyline(segments,dim if i!=1 else col,1.65,true)
			if p>.42:
				var center=destination*head
				for i in [-1,1]:
					draw_line(center+normal*float(i)*15-direction*8,center+normal*float(i)*15+direction*8,col,2,true)
				draw_line(center-normal*15,center+normal*15,white,1.2,true)
		"Object Shift":
			# Architectural offset plates translate between incompatible positions.
			for i in range(5):
				var q=clampf(p*1.7-float(i)*.12,0,1)
				var offset=normal*float(i%3-1)*20*sin(q*PI)
				var center=destination*q+offset
				var angle=direction.angle()+float(i%2)*PI*.5
				fold_plane(center,angle,8+float(i%3)*4,col if i%2==0 else dim)
				polygon_ring(center,7+float(i)*2,PI*.25+angle,4,dim,1.0)
				draw_line(center,destination*q,white,1,true)
		"Quiet Ruin":
			# Shrinking concentric ruins with broken, not filled, negative space.
			var q=clampf(p*1.6,0,1);var center=destination*q
			var r=lerpf(32,9,smoothstep(.36,.85,p))
			for i in range(7):
				var angle=float(i)*TAU/7+motion_time*.9
				var tip=center+Vector2.from_angle(angle)*r
				draw_arc(center,r,angle,angle+.39,9,col,1.9,true)
				draw_line(tip,tip+Vector2.from_angle(angle)*float(6+i%3),dim,1.7,true)
				draw_circle(tip,1.8,white)
			draw_arc(center,r*.5,.2,TAU-.75,22,dim,1.3,true)
		"Doorway Slip":
			# Incompatible threshold frames align briefly, then recede.
			for i in range(4):
				var q=clampf(p*1.7-float(i)*.11,0,1)
				var center=destination*q+normal*sin(float(i)*1.8)*12*sin(q*PI)
				var half_height=19.0-float(i)*2
				var half_width=7.0+float(i)*3
				var points=PackedVector2Array([center+normal*half_height-direction*half_width,center-normal*half_height-direction*half_width,center-normal*half_height+direction*half_width,center+normal*half_height+direction*half_width])
				draw_polyline(points,col if i==0 else dim,1.9,true)
				draw_line(points[1],points[3],dim,1.05,true)
			draw_line(destination*minf(1.0,p*1.4),Vector2.ZERO,white,1.0,true)
	for i in range(9):
		var q=clampf(p*1.5-float(i)*.06,0.0,1.0)
		var center=destination*q+normal*sin(i*3.2+motion_time*8)*9*(1.0-q)
		draw_circle(center,1.3+float(i%3)*.3,dim)
