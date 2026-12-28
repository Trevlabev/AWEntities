extends Node2D
# Read-only atmospheric presentation. All inputs are authored visual profile
# descriptors; no gameplay state or random source is read or modified.
var profile:Dictionary
var extent:Vector2
var elapsed=0.0
var reduced=false
var samples:Array=[]
func configure(spec:Dictionary,world_extent:Vector2,reduce:bool=false):
	profile=spec;extent=world_extent;reduced=reduce;set_process(not reduced)
func _ready():
	name="LivingAtmosphere";z_index=3
	var tint=Color(profile.get("tint","#78967b"))
	var atmosphere=str(profile.get("atmosphere","dust"))
	var gradient=Gradient.new()
	gradient.offsets=PackedFloat32Array([0.0,.43,1.0])
	gradient.colors=PackedColorArray([Color(tint.r,tint.g,tint.b,.19),Color(tint.r,tint.g,tint.b,.065),Color(0,0,0,0)])
	var pool_tex=GradientTexture2D.new();pool_tex.gradient=gradient;pool_tex.width=192;pool_tex.height=192;pool_tex.fill=GradientTexture2D.FILL_RADIAL;pool_tex.fill_from=Vector2(.5,.5);pool_tex.fill_to=Vector2(1,.5)
	for i in range(profile.get("lights",[]).size()):
		var pos=profile.lights[i]
		var pool=Sprite2D.new();pool.name="LightPool_%d"%i;pool.texture=pool_tex;pool.position=Vector2(float(pos[0])*24+12,float(pos[1])*24+12);pool.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		pool.scale=Vector2(1.0,.70) if atmosphere=="mist" else Vector2.ONE
		add_child(pool)
		samples.append({"node":pool,"origin":pool.position,"phase":float(i)*1.7+.4,"pool":true})
	var dot=Image.create(9,9,false,Image.FORMAT_RGBA8)
	for y in range(9):
		for x in range(9):
			var r=Vector2(x-4,y-4).length()/4.0
			dot.set_pixel(x,y,Color(tint.r,tint.g,tint.b,clampf(1.0-r,0.0,1.0)*.52))
	var tex=ImageTexture.create_from_image(dot)
	var count=18 if atmosphere=="mist" else 8 if atmosphere=="astral" else 12
	if atmosphere=="astral":
		# Distant suspended debris drifts only within authored void coordinates.
		# It has no collision or interaction data, and does not alter the map.
		for i in range(6):
			var block=Node2D.new();block.name="SuspendedFacet_%d"%i
			var center=[Vector2(7,2),Vector2(21,2),Vector2(8,13),Vector2(21,14),Vector2(3,14),Vector2(26,14)][i]*24+Vector2(12,12)
			block.position=center
			var top=Polygon2D.new();top.polygon=PackedVector2Array([Vector2(-9,-6),Vector2(5,-10),Vector2(11,-4),Vector2(-3,1)]);top.color=Color("#9ca4a0");block.add_child(top)
			var front=Polygon2D.new();front.polygon=PackedVector2Array([Vector2(-9,-6),Vector2(-3,1),Vector2(-3,14),Vector2(-9,8)]);front.color=Color("#657170");block.add_child(front)
			var side=Polygon2D.new();side.polygon=PackedVector2Array([Vector2(-3,1),Vector2(11,-4),Vector2(11,9),Vector2(-3,14)]);side.color=Color("#85908e");block.add_child(side)
			block.modulate.a=.74;add_child(block);samples.append({"node":block,"origin":center,"phase":float(i)*1.4,"pool":false,"facet":true})
	for i in range(count):
		var p=Sprite2D.new();p.name="Mote_%02d"%i;p.texture=tex;p.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		var pos=Vector2(fposmod(37.7+float(i)*83.91,extent.x-48.0)+24.0,fposmod(29.3+float(i)*51.27,extent.y-66.0)+30.0)
		p.position=pos;p.scale=Vector2(1.8,.65) if atmosphere=="mist" else Vector2(.32,.32)
		add_child(p);samples.append({"node":p,"origin":pos,"phase":float(i)*.83,"pool":false})
func _process(delta):
	elapsed+=delta
	var atmosphere=str(profile.get("atmosphere","dust"))
	for row in samples:
		var n:Node2D=row.node;var phase=float(row.phase)
		if row.get("facet",false):
			n.position=row.origin+Vector2(sin(elapsed*.32+phase)*4.5,cos(elapsed*.47+phase)*3.5);n.rotation=sin(elapsed*.29+phase)*.08;continue
		if row.pool:
			n.position=row.origin+Vector2(sin(elapsed*.65+phase)*2.2,cos(elapsed*.5+phase)*1.2)
			n.modulate.a=.90+sin(elapsed*.82+phase)*.10
		else:
			var dx=sin(elapsed*.65+phase)*(15.0 if atmosphere=="mist" else 5.0)
			var dy=cos(elapsed*.46+phase)*(3.0 if atmosphere=="mist" else 6.0)
			n.position=row.origin+Vector2(dx,dy)
			n.modulate.a=.38+.20*sin(elapsed*.72+phase)

func set_reduced(value:bool):
	reduced=value;set_process(not value)
	if value:
		for row in samples:
			row.node.position=row.origin;row.node.rotation=0.0
