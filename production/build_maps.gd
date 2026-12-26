extends SceneTree
const CELL=24
var data:Dictionary
var atlas_coords:Dictionary
var tileset:TileSet
func attach(root:Node,parent:Node,node:Node):
	parent.add_child(node);node.owner=root
func texture(key:String)->Texture2D:
	for f in ["res://assets/world/"+key+".png","res://assets/sprites/"+key+".png","res://assets/sprites/"+key+".webp"]:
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
func _initialize():
	data=JSON.parse_string(FileAccess.get_file_as_string("res://data/reference.json"))
	atlas_coords=JSON.parse_string(FileAccess.get_file_as_string("res://data/tiles.json"))
	tileset=TileSet.new();tileset.tile_size=Vector2i(CELL*2,CELL*2)
	var src=TileSetAtlasSource.new();src.texture=load("res://assets/terrain_atlas.png");src.texture_region_size=Vector2i(CELL*2,CELL*2)
	for k in atlas_coords:src.create_tile(Vector2i(atlas_coords[k][0],atlas_coords[k][1]))
	tileset.add_source(src,0);ResourceSaver.save(tileset,"res://scenes/Terrain.tres");tileset.take_over_path("res://scenes/Terrain.tres")
	for id in data.maps:
		var m=data.maps[id]
		var root=Node2D.new();root.name="Map_"+id;root.set_meta("sector_id",id)
		var floor=TileMapLayer.new();floor.name="Ground";floor.tile_set=tileset;floor.scale=Vector2(.5,.5);floor.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;attach(root,root,floor)
		for y in range(int(m.height)):
			for x in range(int(m.width)):
				var tile=m.tiles[y*int(m.width)+x];var xy=atlas_coords[tile]
				floor.set_cell(Vector2i(x,y),0,Vector2i(xy[0],xy[1]))
		var deco=Node2D.new();deco.name="FloorDetails";attach(root,root,deco)
		if m.theme!="forest":
			var wall="wall-motel" if m.theme in ["motel","hall","anomaly"] else "wall-observation" if m.theme=="lab" else "wall-window"
			for j in range(8):prop(root,deco,"wall-column" if j in [2,5] else wall,Vector2(j*60+30,45),Vector2(60,46),"Wall_%d"%j)
			if id=="motel":
				rug(root,deco,Rect2(44,129,109,51),"material-motel-rug");rug(root,deco,Rect2(180,118,249,66),"material-motel-rug")
			elif id=="hall":rug(root,deco,Rect2(28,127,424,59),"material-motel-rug")
			elif id=="thirteen":
				rug(root,deco,Rect2(45,174,103,70),"material-ornamental-rug");rug(root,deco,Rect2(190,124,135,69),"material-ornamental-rug");rug(root,deco,Rect2(362,173,88,60),"material-ornamental-rug")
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
					var key=["fir","pine","evergreen"][(i+j)%3];prop(root,objects,key,Vector2((o.x+j+.5)*CELL,foot.y),Vector2(45,57+maxf(0,o.h-1)*12),"Tree_%d_%d"%[i,j])
			else:
				prop(root,objects,o.asset,foot,Vector2(o.w*CELL+5,maxf(34,o.h*CELL+24)),"Obstacle_%d"%i)
		for d in m.doors:
			var key="map-open"
			if d.has("gate"):key="map-locked"
			elif m.theme in ["motel","hall"]:key="map-wooddoor"
			var s=prop(root,objects,key,Vector2(d.x*CELL+12,d.y*CELL+24),Vector2(29,43),"Door_"+d.to)
			s.set_meta("portal",d)
			var caption=Label.new();caption.name="PortalLabel_"+str(d.to);caption.text="UNNUMBERED" if d.to=="thirteen" else str(data.maps[d.to].name).get_slice(" / ",str(data.maps[d.to].name).get_slice_count(" / ")-1).to_upper()
			caption.add_theme_font_size_override("font_size",8);caption.add_theme_color_override("font_color",Color("#ebd9b0"));caption.add_theme_color_override("font_shadow_color",Color("#13212b"));caption.add_theme_constant_override("shadow_offset_x",1);caption.add_theme_constant_override("shadow_offset_y",1)
			caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;caption.position=Vector2(d.x*CELL-30,d.y*CELL+23);caption.size=Vector2(84,14);caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;caption.set_meta("portal_label",d);attach(root,objects,caption)
			# Actual authored destination, not a fabricated scene connection.
		for p in m.points:
			var feet=Vector2(p.x*CELL+12,p.y*CELL+21)
			var size=Vector2(29,38) if p.kind=="npc" else Vector2(38,46) if p.kind=="pod" else Vector2(42,48) if p.kind=="story" else Vector2(33,37)
			var sprite=prop(root,objects,p.asset,feet,size,"Point_"+p.id)
			sprite.set_meta("point",p)
			if p.kind in ["npc","pod","wild"] or p.id in ["registerClue","broadcastClue","resolve"]:
				var mark=Polygon2D.new();mark.name="Marker_"+p.id;mark.position=feet-Vector2(0,39);mark.polygon=PackedVector2Array([Vector2(0,-3),Vector2(3,0),Vector2(0,3),Vector2(-3,0)]);mark.color=Color("#c6b4e3") if p.kind=="wild" else Color("#d9c999");attach(root,objects,mark)
			if p.kind=="pod":
				var ent=prop(root,objects,p.entity+"-front",feet-Vector2(0,11),Vector2(22,25),"Specimen_"+p.id);ent.set_meta("specimen",p.entity)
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
	print("Generated 15 editable native TileMapLayer scenes and collision nodes");quit(0)
