extends Node2D
# One bounded, non-authoritative projection of the property case.
# Layers respond to committed case stage and already discovered anchors.
var stage=0
var outcome=""
var extent=Vector2.ZERO
var anchors:Array=[]
var reduced=false
var elapsed=0.0
func configure(world_extent:Vector2,reduce_motion:bool):
	name="PropertyCaseEnvironment";extent=world_extent;reduced=reduce_motion;z_index=2;set_process(not reduced)
func set_stage(value:int,choice:String,locations:Array):
	if stage==value and outcome==choice and anchors==locations:return
	stage=value;outcome=choice;anchors=locations.duplicate();queue_redraw()
func _process(delta):
	elapsed+=delta
	if stage in [1,2,3]:queue_redraw()
func _draw():
	if stage==0:return
	var tint=Color("#b6b998") if stage==1 else Color("#9aa7bc") if stage==2 else Color("#927998") if stage==3 else Color("#dfcaac") if outcome=="protect" else Color("#a5b9ba")
	var opacity=[0.0,.025,.07,.10,.045][stage]
	draw_rect(Rect2(Vector2.ZERO,extent),Color(tint.r,tint.g,tint.b,opacity))
	if stage==4:return
	var t=elapsed if not reduced else 0.0
	# The motifs are tied to previously inspected objects, not random clues.
	for i in range(mini(5,anchors.size())):
		var p:Vector2=anchors[i]
		var intensity=.15 if stage==1 else .30 if stage==2 else .40
		var radius=18.0+stage*5.0
		if stage>=2:
			for j in range(3):
				var y=p.y-8.0-j*4.0
				var trace=PackedVector2Array()
				for k in range(26):
					var u=float(k)/25.0
					trace.append(Vector2(p.x-18.0+36.0*u,y+sin(u*TAU*2.0+t*.8+float(i+j))*sin(u*PI)*(2.5 if stage==2 else 5.0)))
				draw_polyline(trace,Color(tint.r,tint.g,tint.b,intensity),.7,true)
		var arc=PackedVector2Array()
		for k in range(33):
			var a=TAU*k/32.0
			arc.append(p+Vector2(cos(a)*radius,sin(a)*radius*.34))
		draw_polyline(arc,Color(tint.r,tint.g,tint.b,intensity*.7),.8,true)
