extends SceneTree
const CELL=24
var data:Dictionary
var atlas_coords:Dictionary
var tileset:TileSet
var profiles:Dictionary
func attach(root:Node,parent:Node,node:Node):
	parent.add_child(node);node.owner=root
func texture(key:String)->Texture2D:
	for f in ["res://assets/world/dressing/"+key+".svg","res://assets/world/dressing/"+key+".png","res://assets/world/"+key+".png","res://assets/sprites/"+key+".png","res://assets/sprites/"+key+".webp"]:
		if ResourceLoader.exists(f):return load(f)
	return load("res://assets/sprites/map-console.png")
func prop(root:Node,parent:Node,key:String,foot:Vector2,size:Vector2,name_in:String="Prop")->Sprite2D:
	var im=texture(key);var s=Sprite2D.new()
	s.name=name_in.validate_node_name();s.texture=im;s.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	s.position=foot
	var ratio=minf(size.x/im.get_width(),size.y/im.get_height())
	s.scale=Vector2.ONE*ratio;s.offset=Vector2(0,-im.get_height()/2.0)
	attach(root,parent,s);return s
func rug(root:Node,parent:Node,area:Rect2,key:String):
	var s=Sprite2D.new();s.name="Rug";s.texture=texture(key);s.centered=false;s.position=area.position;s.scale=area.size/s.texture.get_size();s.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	attach(root,parent,s)
# Presentation-only architecture. Coordinates deliberately follow the
# existing authored cell layout; none of these nodes adds collisions.
func floor_shape(root:Node,parent:Node,name_in:String,points:Array,tint:Color)->Polygon2D:
	var poly=Polygon2D.new();poly.name=name_in;poly.polygon=PackedVector2Array(points);poly.color=tint;attach(root,parent,poly);return poly
func trace(root:Node,parent:Node,name_in:String,points:Array,tint:Color,width:float=1.0)->Line2D:
	var line=Line2D.new();line.name=name_in;line.points=PackedVector2Array(points);line.default_color=tint;line.width=width;attach(root,parent,line);return line
func stencil(root:Node,parent:Node,name_in:String,text_in:String,pos:Vector2,extent:Vector2,color:Color,fs:int=8)->Label:
	var l=Label.new();l.name=name_in;l.add_theme_font_size_override("font_size",fs);l.add_theme_color_override("font_color",color);l.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;l.clip_text=true;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.mouse_filter=Control.MOUSE_FILTER_IGNORE;l.text=text_in
	attach(root,parent,l);l.position=pos;l.size=extent;return l
func art_direction(root:Node,deco:Node,m:Dictionary,id:String):
	var spec=profiles[id]
	var a=Node2D.new();a.name="ArtDirection";a.set_meta("art_profile",id);attach(root,deco,a)
	var ink=Color(spec.ink)
	# The authored floor changes are paint and texture, never collision.
	for i in range(spec.zones.size()):
		var z=spec.zones[i];var start=Vector2(z[1]*CELL+3,z[2]*CELL+3);var end=Vector2((z[1]+z[3])*CELL-3,(z[2]+z[4])*CELL-3)
		var points=[start,Vector2(end.x,start.y),end,Vector2(start.x,end.y)]
		floor_shape(root,a,"Zone_%02d"%i,points,Color(ink.r,ink.g,ink.b,.065))
		var segment=minf(13.0,(end.x-start.x)/4.0)
		for sx in [-1,1]:
			for sy in [-1,1]:
				var q=Vector2(start.x if sx==1 else end.x,start.y if sy==1 else end.y)
				trace(root,a,"Mark_%d_%d_%d"%[i,sx,sy],[q+Vector2(segment*sx,0),q,q+Vector2(0,segment*sy)],Color(ink.r,ink.g,ink.b,.58),1.45)
		if not str(z[0]).is_empty():
			stencil(root,a,"Wayfinding_%02d"%i,str(z[0]),Vector2(start.x+3,start.y+4),Vector2(end.x-start.x-6,11),Color(ink.r,ink.g,ink.b,.72),7)
	# Place genuine decorative hardware only on already blocked floor cells.
	for i in range(spec.dressing.size()):
		var item=spec.dressing[i];var x=int(item[1]);var y=int(item[2]);var size=float(item[3])
		assert(x>=0 and y>=0 and x<int(m.width) and y<int(m.height) and not m.walk[y*int(m.width)+x])
		var sprite=prop(root,a,str(item[0]),Vector2(x*CELL+12,y*CELL+23),Vector2(size,size),"Dressing_%02d"%i)
		sprite.set_meta("decorative_cell",Vector2i(x,y));sprite.set_meta("decorative_only",true)
	# Doorway and room lettering is meant as navigation context, not an
	# interactable or a discovered fact. Large outdoor maps have no wall sign.
	if not spec.walls.is_empty():
		var cx=float(m.width)*CELL/2.0
		if not str(spec.label).is_empty():
			floor_shape(root,a,"RoomInsignia",[Vector2(cx-91,45),Vector2(cx+91,45),Vector2(cx+91,58),Vector2(cx-91,58)],Color("#13232be0"))
			stencil(root,a,"RoomDesignation",str(spec.label),Vector2(cx-88,46),Vector2(176,11),ink,8)

# Natural understory uses only existing blocked cells. Deterministic spread
# supplies sparse edge detail without inventing an interactable or a collision.
func forest_understory(root:Node,objects:Node,m:Dictionary,id:String):
	var group=Node2D.new();group.name="ForestUnderstory";group.y_sort_enabled=true;attach(root,objects,group)
	var choices=["forest-fern-patch","forest-moss-boulder","forest-berry-shrub","forest-fungal-stump","forest-basalt-outcrop","forest-fallen-cedar","forest-survey-stake","forest-road-reflector","forest-cable-reel"]
	var used={}
	var occupied={}
	for o in m.obstacles:
		for y in range(int(o.y),int(o.y+o.h)):
			for x in range(int(o.x),int(o.x+o.w)):occupied[Vector2i(x,y)]=true
	for y in range(1,int(m.height)-1):
		for x in range(1,int(m.width)-1):
			var q=Vector2i(x,y)
			if m.walk[y*int(m.width)+x] or occupied.has(q):continue
			var tile=str(m.tiles[y*int(m.width)+x])
			if "water" in tile or "wood" in tile:continue
			var near_path=false
			for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var n=q+d
				if m.walk[n.y*int(m.width)+n.x]:near_path=true
			if not near_path or (x*13+y*31+(0 if id=="road" else 17))%5>=3:continue
			var separate=true
			for p in m.points+m.doors:
				if absi(x-int(p.x))+absi(y-int(p.y))<=1:separate=false
			if not separate:continue
			var key=choices[(x*17+y*11)%choices.size()]
			var extent=Vector2(31,31) if key not in ["forest-fallen-cedar","forest-basalt-outcrop"] else Vector2(42,30)
			var sprite=prop(root,group,key,Vector2(x*CELL+9+(x*7+y*3)%7,y*CELL+21),extent,"Understory_%d_%d"%[x,y])
			sprite.set_meta("decorative_cell",q);sprite.set_meta("decorative_only",true)
			used[q]=true
	# Dense boundary forest behind world props; all placements stay inside
	# blocked land, away from exits (no expansion of the movement mask).
	for y in range(1,int(m.height)-1):
		for x in range(1,int(m.width)-1):
			var q=Vector2i(x,y)
			if group.get_child_count()>=32:break
			if used.has(q) or occupied.has(q) or m.walk[y*int(m.width)+x]:continue
			if "pine" not in str(m.tiles[y*int(m.width)+x]) or (x*11+y*7)%9!=0:continue
			var separate=true
			for p in m.points+m.doors:
				if absi(x-int(p.x))+absi(y-int(p.y))<=2:separate=false
			if not separate:continue
			var sprite=prop(root,group,["forest-hemlock","forest-cedar","forest-dead-snag"][(x+y)%3],Vector2(x*CELL+12,y*CELL+23),Vector2(38,55),"Border_%d_%d"%[x,y])
			sprite.set_meta("decorative_cell",q);sprite.set_meta("decorative_only",true)
			used[q]=true

	# Low vegetation is layered around the bases of existing trees, so the
	# woodland feels lush even where the authored obstacle is a single grid row.
	for o in m.obstacles:
		if o.asset!="fir":continue
		for j in range(int(o.w)):
			if (j+int(o.x)+int(o.y))%2!=0:continue
			var q=Vector2i(int(o.x)+j,int(o.y+o.h)-1)
			if m.walk[q.y*int(m.width)+q.x] or used.has(q):continue
			var sprite=prop(root,group,["forest-fern-patch","forest-berry-shrub","forest-fungal-stump"][(q.x+q.y)%3],Vector2(q.x*CELL+12,q.y*CELL+24),Vector2(30,19),"TreeBase_%d_%d"%[q.x,q.y])
			sprite.set_meta("decorative_cell",q);sprite.set_meta("decorative_only",true);used[q]=true


# Individual 2.5D landmarks anchor each vocal space. All architecture is
# presentation-only, behind the actors; walk masks and interaction points stay exact.
func memetic_scene_art(root:Node,deco:Node,id:String):
	var composition:Dictionary={
		"relay_studio":[["memetic-reel-archive",14,4,150,140],["memetic-floor-slab",14,11,176,80],["memetic-wall-bank",23,5,144,120]],
		"relay_archive":[["memetic-reel-archive",15,7,210,192],["memetic-reel-archive",23,19,144,135],["memetic-escarpment",5,14,162,131]],
		"relay_chamber":[["memetic-wall-bank",7,7,180,150],["memetic-wall-bank",23,8,210,185],["memetic-floor-slab",16,13,180,95]],
		"relay_assembly":[["memetic-choir-monument",19,8,300,255],["memetic-escarpment",7,11,170,140],["memetic-floor-slab",19,16,220,102]],
		"relay06_threshold":[["memetic-portal",21,8,174,183],["memetic-wall-bank",6,8,170,155],["memetic-floor-slab",19,12,190,86]],
		"relay_interior":[["memetic-wall-bank",7,8,185,158],["memetic-escarpment",27,8,180,148],["memetic-portal",29,15,152,150]],
		"relay_gorge":[["memetic-choir-monument",27,8,265,228],["memetic-floor-slab",27,11,230,120],["memetic-wall-bank",16,10,175,154],["memetic-escarpment",31,18,160,140]]
	}
	if not composition.has(id):return
	var a=Node2D.new();a.name="MemeticArchitecturalLandmarks";attach(root,deco,a)
	for i in range(composition[id].size()):
		var r=composition[id][i]
		var sprite=prop(root,a,r[0],Vector2(r[1]*CELL+CELL/2,r[2]*CELL),Vector2(r[3],r[4]),"Landmark_%02d"%i)
		sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		sprite.set_meta("presentation_only",true)

func compatibility_architecture(root:Node,deco:Node,m:Dictionary):
	var a=Node2D.new();a.name="CompatibilityArchitecture";attach(root,deco,a)
	# Dark polished service-wall apron, continuous trim, three bespoke bays.
	floor_shape(root,a,"ServiceApron",[Vector2(24,48),Vector2(456,48),Vector2(456,144),Vector2(24,144)],Color("#14252bbb"))
	trace(root,a,"ApronSeam",[Vector2(24,144),Vector2(456,144)],Color("#748e89"),1.6)
	trace(root,a,"LeftThreshold",[Vector2(24,57),Vector2(24,263)],Color("#869e9366"),1.4)
	trace(root,a,"RightThreshold",[Vector2(456,57),Vector2(456,263)],Color("#869e9366"),1.4)
	trace(root,a,"PeripheralTrim",[Vector2(24,263),Vector2(456,263)],Color("#738c8855"),1.5)
	var bay_num=0
	for p in m.points:
		if p.kind!="pod":continue
		bay_num+=1
		var x=float(p.x*CELL+12);var left=x-48;var right=x+48
		var bay=Node2D.new();bay.name="Bay_"+p.id;bay.set_meta("bay_entity",p.entity);attach(root,a,bay)
		var slab=[Vector2(left+7,59),Vector2(right-7,59),Vector2(right,66),Vector2(right,127),Vector2(right-7,134),Vector2(left+7,134),Vector2(left,127),Vector2(left,66)]
		floor_shape(root,bay,"BaySurface",slab,Color("#314b4bc9"))
		var edge=slab.duplicate();edge.append(slab[0]);trace(root,bay,"MachinedEdge",edge,Color("#769e97"),1.4)
		for y in [67,126]:
			for sign_in in [-1,1]:
				var x0=x+sign_in*39
				trace(root,bay,"HazardCorner",[Vector2(x0,y),Vector2(x0-sign_in*9,y),Vector2(x0-sign_in*9,y+(4 if y<100 else -4))],Color("#be9a62"),2)
		trace(root,bay,"ConduitShadow",[Vector2(x-37,82),Vector2(x-37,106),Vector2(x-20,106)],Color("#0e232a"),5)
		trace(root,bay,"Conduit",[Vector2(x-37,82),Vector2(x-37,106),Vector2(x-20,106)],Color("#78b6a0"),1.5)
		stencil(root,bay,"BayNumber","COMPATIBILITY 0"+str(bay_num),Vector2(x-46,62),Vector2(92,10),Color("#b9c7b7"),7)
		floor_shape(root,bay,"NameplateBacking",[Vector2(x-42,119),Vector2(x+42,119),Vector2(x+42,132),Vector2(x-42,132)],Color("#14252def"))
		var plate=stencil(root,bay,"SpecimenStatus",p.label,Vector2(x-42,120),Vector2(84,12),Color("#e3d6ac"),8);plate.set_meta("specimen_status",p.entity);plate.set_meta("specimen_name",p.label)
	# A legible uninterrupted transit aisle separates bays from training stations.
	floor_shape(root,a,"TransitAisle",[Vector2(27,153),Vector2(453,153),Vector2(453,186),Vector2(27,186)],Color("#15252b65"))
	trace(root,a,"TransitUpper",[Vector2(27,153),Vector2(453,153)],Color("#8da19a55"),1)
	trace(root,a,"TransitLower",[Vector2(27,186),Vector2(453,186)],Color("#8da19a55"),1)
	for x in [36,444]:
		for y in [156,177]:
			trace(root,a,"Clearance",[Vector2(x-4,y),Vector2(x+4,y+4)],Color("#ccab68"),2)
	stencil(root,a,"AisleMark","KEEP TRANSIT AISLE CLEAR",Vector2(174,159),Vector2(132,12),Color("#7c9a92"),7)
	# Staff stations remain truly walkable; paint and signage only.
	for point in m.points:
		if point.id not in ["heal","training","rival"]:continue
		var x=float(point.x*CELL+12)
		floor_shape(root,a,"Station_"+point.id,[Vector2(x-35,196),Vector2(x+35,196),Vector2(x+35,244),Vector2(x-35,244)],Color("#263d3d85"))
		trace(root,a,"StationEdge",[Vector2(x-35,244),Vector2(x+35,244)],Color("#b39d6c88"),1.5)
		stencil(root,a,"Zone_"+point.id,point.label,Vector2(x-36,245),Vector2(72,12),Color("#b9c7b7"),7)
func insert_specimen(root:Node,pod:Sprite2D,p:Dictionary):
	# Pod texture has a 77x95 clear glass aperture (117x192 source).
	# The true authored alpha bounds are used instead of the full sprite canvas.
	var key=p.entity+"-front"
	var im=Image.load_from_file("res://assets/sprites/"+key+".png")
	var used=im.get_used_rect()
	assert(used.size.x>0 and used.size.y>0)
	var ent=Sprite2D.new();ent.name="Specimen_"+p.id;ent.texture=texture(key);ent.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	ent.region_enabled=true;ent.region_rect=Rect2(used);ent.region_filter_clip_enabled=true
	var ratio=minf(64.0/used.size.x,73.0/used.size.y);ent.scale=Vector2.ONE*ratio
	ent.position=Vector2(0,-92);ent.modulate=Color("#f1f8f2");ent.set_meta("specimen",p.entity);ent.set_meta("idle_y",-92.0);ent.set_meta("idle_phase",float(p.x)*.47)
	attach(root,pod,ent)
	# Draw the actual glass tint and rim IN FRONT of the creature, not behind
	# the entire tank sprite. This produces a true layered transparent chamber.
	var veil=floor_shape(root,pod,"GlassVeil",[Vector2(-37,-139),Vector2(37,-139),Vector2(37,-57),Vector2(27,-48),Vector2(-27,-48),Vector2(-37,-57)],Color("#7fc9aa24"))
	veil.set_meta("glass_overlay",true)
	trace(root,pod,"GlassLeftReflection",[Vector2(-32,-135),Vector2(-32,-63)],Color("#e3fff778"),2.5)
	trace(root,pod,"GlassRightReflection",[Vector2(31,-131),Vector2(31,-61)],Color("#d7ffe44a"),1.6)
	var sensor=floor_shape(root,pod,"SpecimenSensor",[Vector2(-4,-37),Vector2(4,-37),Vector2(4,-31),Vector2(-4,-31)],Color("#a0e7ad"));sensor.set_meta("pod_sensor",p.entity)
func _initialize():
	data=JSON.parse_string(FileAccess.get_file_as_string("res://data/reference.json"))
	profiles=JSON.parse_string(FileAccess.get_file_as_string("res://data/world-art-direction.json"))
	atlas_coords=JSON.parse_string(FileAccess.get_file_as_string("res://data/tiles.json"))
	tileset=TileSet.new();tileset.tile_size=Vector2i(CELL*2,CELL*2)
	var src=TileSetAtlasSource.new();src.texture=load("res://assets/terrain_atlas.png");src.texture_region_size=Vector2i(CELL*2,CELL*2)
	for k in atlas_coords:src.create_tile(Vector2i(atlas_coords[k][0],atlas_coords[k][1]))
	tileset.add_source(src,0);ResourceSaver.save(tileset,"res://scenes/Terrain.tres");tileset.take_over_path("res://scenes/Terrain.tres")
	var only=OS.get_cmdline_user_args()
	for id in data.maps:
		if not only.is_empty() and not only.has(id):continue
		var m=data.maps[id]
		var root=Node2D.new();root.name="Map_"+id;root.set_meta("sector_id",id)
		var floor=TileMapLayer.new();floor.name="Ground";floor.tile_set=tileset;floor.scale=Vector2(.5,.5);floor.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;attach(root,root,floor)
		for y in range(int(m.height)):
			for x in range(int(m.width)):
				var tile=m.tiles[y*int(m.width)+x];var xy=atlas_coords[tile]
				floor.set_cell(Vector2i(x,y),0,Vector2i(xy[0],xy[1]))
		# Keep the original native TileMapLayer and exact collision mask.
		# A high-resolution continuous indoor material avoids a repetitive
		# checkerboard while leaving outdoor tile transitions untouched.
		var material=str(profiles[id].get("floor",""))
		if not material.is_empty():
			var plate=Sprite2D.new();plate.name="ContinuousFloor";plate.texture=load("res://assets/world/dressing/floor-"+material+".webp");plate.centered=false
			plate.scale=Vector2(float(m.width)*CELL/plate.texture.get_width(),float(m.height)*CELL/plate.texture.get_height());plate.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;attach(root,root,plate)
		if id in ["road","clearing","listening_gorge","alder_town","alder_habitat","broadcast_ridge","switchback_village","alder_square","alder_trail"]:
			var terrain=Sprite2D.new();terrain.name="OutdoorTerrain";terrain.texture=load("res://assets/world/dressing/lastcall-gorge.webp" if id=="listening_gorge" else "res://assets/world/dressing/outdoor-"+id+".webp");terrain.centered=false;terrain.scale=Vector2(.5,.5);terrain.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;attach(root,root,terrain)
		var deco=Node2D.new();deco.name="FloorDetails";attach(root,root,deco)
		if id=="lab":compatibility_architecture(root,deco,m)
		if not profiles[id].walls.is_empty():
			for j in range(profiles[id].walls.size()):prop(root,deco,profiles[id].walls[j],Vector2(j*60+30,45),Vector2(60,46),"Wall_%d"%j)
			if id=="motel":
				rug(root,deco,Rect2(44,129,109,51),"material-motel-rug");rug(root,deco,Rect2(180,118,249,66),"material-motel-rug")
			elif id=="hall":pass # corridor floor plate includes its bespoke runner
			elif id.begins_with("guest"):
				# Rooms use distinct actual furniture and a bounded bedroom/work rug.
				# The original room-specific floor plate includes furniture-scale rug.
				pass
				var sill_color=Color("#334b50") if id=="guest08" else Color("#5b4637")
				floor_shape(root,deco,"Baseboard",[Vector2(24,47),Vector2(456,47),Vector2(456,52),Vector2(24,52)],sill_color)
				trace(root,deco,"RoomEdge",[Vector2(24,52),Vector2(24,264),Vector2(456,264),Vector2(456,52)],Color("#1b2b31"),3.0)
			elif id=="thirteen":
				rug(root,deco,Rect2(45,174,103,70),"material-ornamental-rug");rug(root,deco,Rect2(190,124,135,69),"material-ornamental-rug");rug(root,deco,Rect2(362,173,88,60),"material-ornamental-rug")
		art_direction(root,deco,m,id)
		memetic_scene_art(root,deco,id)
		# Native world collision layer derived from the exact same reference mask.
		var blocked=StaticBody2D.new();blocked.name="CollisionFromReference";attach(root,root,blocked)
		for y in range(int(m.height)):
			for x in range(int(m.width)):
				if m.walk[y*int(m.width)+x]:continue
				var shape=RectangleShape2D.new();shape.size=Vector2(CELL,CELL)
				var cs=CollisionShape2D.new();cs.shape=shape;cs.position=Vector2(x*CELL+12,y*CELL+12);attach(root,blocked,cs)
		var objects=Node2D.new();objects.name="Objects";objects.y_sort_enabled=true;attach(root,root,objects)
		for i in range(m.obstacles.size()):
			var o=m.obstacles[i];var foot=Vector2((o.x+o.w/2.0)*CELL,(o.y+o.h)*CELL)
			if m.theme=="forest" and o.asset=="fir":
				for j in range(int(o.w)):
					var key=["forest-hemlock","pine","forest-cedar","forest-dead-snag","evergreen"][(i+j)%5]
					var extent=Vector2(52,67+maxf(0,o.h-1)*12)
					if o.get("county_authored",false):
						key=["forest-hemlock","forest-cedar","forest-moss-boulder","forest-hemlock","forest-basalt-outcrop","forest-dead-snag"][int(o.x+j*3+o.y*7)%6]
						extent=Vector2(43,32) if key in ["forest-moss-boulder","forest-basalt-outcrop"] else Vector2(47,62+(i+j)%4*5)
					prop(root,objects,key,Vector2((o.x+j+.5)*CELL,foot.y),extent,"Tree_%d_%d"%[i,j])
			else:
				prop(root,objects,o.asset,foot,Vector2(o.w*CELL+5,140.0 if o.asset=="broadcast-relay-mast" else maxf(34,o.h*CELL+24)),"Obstacle_%d"%i)
		if id in ["road","clearing","listening_gorge","alder_town","alder_habitat","broadcast_ridge","switchback_village","relay_approach","relay_woods","alder_square","alder_trail"]:forest_understory(root,objects,m,id)
		for d in m.doors:
			var key="map-open"
			if d.has("gate"):key="map-locked"
			elif m.theme in ["motel","hall"]:key="map-wooddoor"
			if id=="astral":key="astral-monolith"
			var s=prop(root,objects,key,Vector2(d.x*CELL+12,d.y*CELL+24),Vector2(29,43),"Door_"+d.to)
			s.set_meta("portal",d)
			var caption=Label.new();caption.name="PortalLabel_"+str(d.to);caption.text="UNNUMBERED" if d.to=="thirteen" else str(data.maps[d.to].name).get_slice(" / ",str(data.maps[d.to].name).get_slice_count(" / ")-1).to_upper()
			caption.add_theme_font_size_override("font_size",8);caption.add_theme_color_override("font_color",Color("#ebd9b0"));caption.add_theme_color_override("font_shadow_color",Color("#13212b"));caption.add_theme_constant_override("shadow_offset_x",1);caption.add_theme_constant_override("shadow_offset_y",1)
			caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;caption.position=Vector2(d.x*CELL-30,d.y*CELL+23);caption.size=Vector2(84,14)
			if id=="hall" and (str(d.to).begins_with("guest") or d.to=="service"):
				if d.to=="service":caption.text="SERVICE"
				caption.clip_text=true;caption.position=Vector2(d.x*CELL-18,d.y*CELL+23);caption.size=Vector2(60,14)
			if id.begins_with("guest"):
				caption.text="TO CORRIDOR";caption.clip_text=true;caption.position=Vector2(d.x*CELL-96,d.y*CELL+3);caption.size=Vector2(84,14)
			caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;caption.set_meta("portal_label",d);attach(root,objects,caption)
			# Actual authored destination, not a fabricated scene connection.
		for p in m.points:
			if id=="road" and p.id in ["field-wagon","rhea-field","rhea-form"]:continue # dynamic existing field projections
			var feet=Vector2(p.x*CELL+12,p.y*CELL+21)
			var size=Vector2(29,38) if p.kind=="npc" else Vector2(38,46) if p.kind=="pod" else Vector2(42,48) if p.kind=="story" else Vector2(33,37)
			var tabletop=id.begins_with("guest") and str(p.asset) in ["guest-postcard","guest-tape","guest-bird"]
			if tabletop:
				prop(root,objects,"guest-side-table",feet,Vector2(43,34),"ClueTable_"+p.id)
				size=Vector2(28,23)
			var key=str(p.asset)
			if key=="realm-astral-beacon":key="astral-beacon-real";size=Vector2(43,48)
			if key=="astral-plinth":key="astral-plinth-real";size=Vector2(37,38)
			if key=="realm-astral-heart":key="astral-heart-real";size=Vector2(64,64)
			if id=="astral" and p.id=="astral-witness-lens":key="astral-observation-lens-painterly";size=Vector2(72,66)
			if id=="astral" and p.id=="astral-fold-console":key="astral-relation-console-painterly";size=Vector2(44,40)
			if id in ["astral_archive","astral_gallery","astral_tribunal"]:
				if key in ["astral-position-archive","astral-lens-near","astral-lens-far","astral-witness-pillar"]:size=Vector2(58,66)
				if p.id=="tribunal-guardian":size=Vector2(72,78)
			if id in ["dark_underpass","dark_signal_house"] and key in ["underpass-service-lamp","underpass-chalk-mark","signal-house-speaker-relay","signal-house-exit-breaker","signal-house-patchboard"]:size=Vector2(51,54)
			if p.id=="return-switch":size=Vector2(45,41)
			if p.id=="dark-ticket":key="expedition-news-kiosk";size=Vector2(53,70)
			if p.has("width") and p.has("height"):size=Vector2(float(p.width),float(p.height))
			var sprite=prop(root,objects,key,feet,size,"Point_"+p.id)
			if tabletop:sprite.offset.y-=19.0/maxf(.01,sprite.scale.y)
			sprite.set_meta("point",p)
			if (id=="astral" and p.id=="wild110") or p.id=="tribunal-guardian":sprite.set_script(load("res://scripts/PhantaxisRig.gd"))
			if id in ["astral_archive","astral_gallery","astral_tribunal","alder_town","alder_habitat","broadcast_ridge","switchback_village"] or str(p.id).begins_with("alder-square-") or str(p.id).begins_with("alder-trail-") or str(p.id).begins_with("chapter2-voice-") or p.kind in ["npc","pod","wild"] or p.id in ["registerClue","broadcastClue","resolve"] or str(p.id).begins_with("story-guest-") or str(p.id).begins_with("astral-") or str(p.id).begins_with("dark-") or str(p.id).begins_with("realm-") or str(p.id).begins_with("return-"):
				var mark=Polygon2D.new();mark.name="Marker_"+p.id;mark.position=feet-Vector2(0,75 if p.id=="dark-ticket" else 46 if tabletop else 31 if str(p.id).begins_with("story-guest-") else 39);mark.polygon=PackedVector2Array([Vector2(0,-3),Vector2(3,0),Vector2(0,3),Vector2(-3,0)]);mark.color=Color("#c6b4e3") if p.kind=="wild" else Color("#a8d0c7") if str(p.id).begins_with("story-guest-") else Color("#d9c999");attach(root,objects,mark)
			if p.kind=="pod":
				insert_specimen(root,sprite,p)
		if id=="annex":
			# Real original seal/shutter assets, anchored to canonical grid cells.
			for i in range(data.annexPlates.size()):
				var spec=data.annexPlates[i]
				var plate=prop(root,deco,"annex-"+spec.id,Vector2(spec.x*CELL+12,spec.y*CELL+23),Vector2(23,23),"Seal_"+spec.id)
				plate.set_meta("annex_seal",i)
				var l=Label.new();l.name="SealLabel_"+spec.id;l.text=spec.label;l.add_theme_font_size_override("font_size",8);l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.position=Vector2(spec.x*CELL-22,spec.y*CELL+19);l.size=Vector2(68,13);l.mouse_filter=Control.MOUSE_FILTER_IGNORE;l.set_meta("annex_seal_label",i);attach(root,deco,l)
			var shutter=prop(root,objects,"annex-shutter-closed",Vector2(9*CELL+12,6*CELL+24),Vector2(28,46),"AnnexShutter");shutter.set_meta("annex_shutter",true)
		if id=="relay":
			for i in range(3):
				var code=["a","b","c"][i]
				for p in m.points:
					if p.id!="relay-tuner-"+code:continue
					var l=Label.new();l.name="Phase_"+code;l.add_theme_font_size_override("font_size",9);l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.position=Vector2(p.x*CELL-10,p.y*CELL-23);l.size=Vector2(44,15);l.mouse_filter=Control.MOUSE_FILTER_IGNORE;l.set_meta("relay_phase",i);attach(root,objects,l)
		if id=="road":
			for x in [11*CELL+2,14*CELL-2]:
				var rail=Line2D.new();rail.name="BridgeRailing";rail.points=PackedVector2Array([Vector2(x,13*CELL),Vector2(x,16*CELL)])
				rail.width=3;rail.default_color=Color("#b69667");attach(root,deco,rail)
				for y in range(13,16):
					var post=Polygon2D.new();post.name="BridgePost";post.position=Vector2(x,y*CELL+3);post.polygon=PackedVector2Array([Vector2(-3,-3),Vector2(3,-3),Vector2(3,3),Vector2(-3,3)]);post.color=Color("#6b5540");attach(root,deco,post)
		var scene=PackedScene.new();scene.pack(root);var err=ResourceSaver.save(scene,"res://scenes/Map_"+id+".tscn")
		if err!=OK:push_error("save failure "+id);quit(1);return
		root.free()
	print("Generated "+str(data.maps.size())+" editable native TileMapLayer scenes and collision nodes");quit(0)
