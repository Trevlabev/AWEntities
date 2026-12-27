extends Node2D
# Cosmetic instrument response only. No references to State, RNG or inventory.
var anchor="Standard"
var elapsed=0.0
var accepted=false
var resolved=false
var phenotype="Neutral"
var reduced=false
const BRASS=Color("#d6bf8a")
const SIGNAL=Color("#89e1cf")
const REJECTION=Color("#e49a89")
func configure(id:String,affinity:String="Neutral",reduce_motion:bool=false):
	anchor=id;phenotype=affinity;reduced=reduce_motion;name="BindingField";z_index=5
func resolve_success(value:bool):
	accepted=value;resolved=true;elapsed=0.0;queue_redraw()
func _process(delta:float):
	elapsed+=delta;queue_redraw()
func outline(r:float,angle:float,count:int,ratio:float,color:Color):
	var points=PackedVector2Array()
	for i in range(count+1):
		var a=angle+float(i)*TAU/count
		points.append(Vector2(cos(a)*r,sin(a)*r*ratio))
	draw_polyline(points,color,1.6,true)
func _draw():
	var progress=clampf(elapsed/(.16 if reduced else .68),0,1)
	var phase=progress if not resolved else 1.0
	var col=SIGNAL if not resolved or accepted else REJECTION
	var radius=lerpf(65.0,38.0,phase) if not resolved else lerpf(38.0,16.0,progress) if accepted else lerpf(38.0,76.0,progress)
	var opacity=1.0 if not resolved else 1.0-progress*.85
	draw_circle(Vector2.ZERO,radius,Color(col,.055*opacity))
	var clock=0.0 if reduced else elapsed
	# Phenomenon-specific projection layered inside the selected hardware field.
	match phenotype:
		"Patterned":
			for i in range(3):outline(radius*(.36+i*.19),clock*(.55+i*.3),6,.8,Color(BRASS,.48*opacity))
		"Memetic","Broadcast":
			for row in range(3):
				var points=PackedVector2Array()
				for j in range(30):
					var v=float(j)/29.0;points.append(Vector2((v-.5)*radius*1.5,sin(v*TAU*4+clock*3+row)*radius*.13+(row-1)*11))
				draw_polyline(points,Color(col,.48*opacity),1.3,true)
		"Astral","Threshold":
			for i in range(3):outline(radius*(.42+i*.18),clock*(.4+i*.5)+i*.62,3+i,.78,Color(col,.48*opacity))
		"Mold":
			for i in range(8):
				var angle=float(i)*TAU/8;var r=radius*(.2+.45*phase);var a=Vector2.from_angle(angle+clock*.3)
				draw_line(a*r*.35,a*r,Color(col,.5*opacity),1.2,true);draw_circle(a*r,2.5,Color(col,.6*opacity))
		"Darkness":
			for i in range(3):draw_arc(Vector2.ZERO,radius*(.38+i*.19),clock*.5+i,clock*.5+i+PI,24,Color(col,.46*opacity),1.7,true)
	# Distinct serialized instrument configurations: resonance harmonics,
	# quarantine polygon, aperture folds, or grounded material clamps.
	match anchor:
		"Harmonic":
			for i in range(3):outline(radius+i*8,elapsed*(1.2+i*.3)*(-1 if i==1 else 1),6,0.65,Color(col,.7*opacity))
		"Isolation":
			outline(radius,PI/4,4,1.0,Color(col,.9*opacity));outline(radius+9,PI/4,4,1.0,Color(BRASS,.65*opacity))
		"Dimensional":
			for i in range(3):outline(radius+i*6,elapsed*(.9+i*.4),4,.48+i*.22,Color(col,.65*opacity))
		"Material":
			for i in range(4):
				var axis=Vector2.from_angle(PI/4+i*PI/2);var cross=axis.orthogonal()
				draw_polyline(PackedVector2Array([axis*radius+cross*14,axis*(radius-11)+cross*14,axis*(radius-11)-cross*14,axis*radius-cross*14]),Color(BRASS,.9*opacity),2.2,true)
		_:
			draw_arc(Vector2.ZERO,radius,elapsed*1.2,elapsed*1.2+TAU*(.65+.35*phase),48,Color(col,.8*opacity),1.8,true)
			draw_arc(Vector2.ZERO,radius+8,-elapsed*1.1,-elapsed*1.1+TAU*.72,48,Color(BRASS,.7*opacity),1.3,true)
	for i in range(16):
		var a=float(i)*TAU/16
		var start=Vector2.from_angle(a)*radius
		draw_line(start,start+Vector2.from_angle(a)*((8 if i%4==0 else 3)*opacity),Color(BRASS,.6*opacity),1.0,true)
	var width=radius*1.6
	if not resolved:
		var y=lerpf(-radius,radius,progress)
		draw_line(Vector2(-width*.5,y),Vector2(width*.5,y),Color(col,.85),1.4,true)
		for i in range(9):
			var angle=i*TAU/9-elapsed*(1.6+i*.1)
			var r=lerpf(radius+21,radius*.48,phase)
			draw_circle(Vector2.from_angle(angle)*r,1.5,Color(col,.6+.3*phase))
	elif accepted:
		# A final radial closure and central seal, rather than a generic explosion.
		draw_line(Vector2(-radius*.5,0),Vector2(-radius*.1,radius*.3),Color(col,opacity),2.4,true)
		draw_line(Vector2(-radius*.1,radius*.3),Vector2(radius*.6,-radius*.4),Color(col,opacity),2.4,true)
	else:
		for i in range(7):
			var direction=Vector2.from_angle(float(i)*TAU/7+.18)
			draw_line(direction*(radius-10),direction*(radius+10),Color(col,opacity),2.2,true)
