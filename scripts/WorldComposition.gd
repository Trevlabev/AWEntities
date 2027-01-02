extends Node2D
# Spatial presentation consumes the existing authored reference map. It owns no
# collision, story flags, discoveries, routing or durable campaign state.
const CELL=24.0
const EnvironmentFinish=preload("res://scripts/EnvironmentFinish.gd")
const ROOT="res://assets/world/dressing/"
const INTERIOR_PLATES=["reception","orientation","lab","operations","motel","hall","office","service","relay","reservoir","archive","annex"]
const EXTERNAL={"road":{"operations":"county-transfer","motel":"motel-access","clearing":"logging-trail"},"clearing":{"road":"county-return","relay":"relay-trail"},"relay":{"listening_gorge":"lastcall-gorge"},"listening_gorge":{"relay":"lastcall-relay","listening_vault":"relay-trail"}}
var area:Dictionary={}
var region=""
var accent=Color("#958469")
var theme_family="bureau"
var thresholds:Array=[]
var finish_border:Texture2D
static func family(id:String)->String:
	return "motel" if id in ["motel","hall","office","thirteen","guest04","guest08","guest12"] else "bureau"
static func route_key(id:String,dest:String)->String:
	return str(EXTERNAL.get(id,{}).get(dest,""))
static func orientation_for(id:String,d:Dictionary,m:Dictionary)->String:
	var membrane_maps=["relay_approach","relay_woods","relay_studio","relay_archive","relay_chamber","relay_assembly","relay06_threshold","relay_interior","relay_gorge"]
	if id in membrane_maps and str(d.to) in membrane_maps:return "memetic"
	if id in ["relay_archive","relay_chamber","relay_assembly","relay06_threshold","relay_interior","relay_gorge"]:return "memetic"
	if id.begins_with("astral"):return "astral"
	if id.begins_with("dark_"):return "dark"
	if not route_key(id,str(d.to)).is_empty():return "outdoor"
	if int(d.y)<=2:return "north"
	if int(d.y)>=int(m.height)-2:return "south"
	return "west" if int(d.x)<int(m.width)/2 else "east"
static func threshold_texture(meta:Dictionary,open:bool)->Texture2D:
	if bool(meta.get("county_lane",false)):return load(ROOT+"forest-road-reflector.png")
	if str(meta.direction)=="outdoor":
		if meta.has("landmark"):return load(ROOT+str(meta.landmark)+".png")
		return load(ROOT+"route-"+str(meta.route)+"-v2.png")
	if meta.get("astral_heart_gate",false):return load(ROOT+"astral-threshold-painterly.png")
	if str(meta.direction)=="memetic":return load(ROOT+("memetic-portal.png" if open else "vox-fold-dormant.png"))
	if str(meta.direction)=="astral":return load(ROOT+"astral-threshold-painterly.png") if open else load(ROOT+"astral-beacon-real.png")
	if str(meta.direction)=="dark":
		if meta.get("dark_arch",false):return load(ROOT+"dark-underpass-arch.png")
		if meta.get("dark_destination","")=="dark_station":return EnvironmentFinish.styled_texture("dark-station-entry")
		return EnvironmentFinish.styled_texture("dark-alley-door")
	if meta.get("recessed",false):return EnvironmentFinish.styled_texture("recessed-"+str(meta.family)+"-"+str(meta.direction)+"-"+("open" if open else "secured"))
	if meta.get("cutaway",false):return EnvironmentFinish.styled_texture("cutaway-"+str(meta.family)+"-"+str(meta.direction)+"-"+("open" if open else "secured"))
	return EnvironmentFinish.styled_texture("threshold-"+str(meta.family)+"-"+str(meta.direction)+"-"+("open" if open else "secured"))
static func refresh_portal(s:Sprite2D,open:bool):
	if not s.has_meta("physical_threshold"):return
	var met=s.get_meta("physical_threshold")
	var tex=threshold_texture(met,open)
	if tex==null:return
	if s.texture!=tex:s.texture=tex
	# Each authored resource has fixed source dimensions; preserve its foot anchor.
	var h=31.0 if met.get("county_lane",false) else 42.0 if met.direction=="outdoor" else 38.0 if met.direction=="astral" else 50.0 if met.get("recessed",false) and met.direction=="north" else 48.0 if met.get("recessed",false) else 41.0
	if met.get("astral_heart_gate",false):
		s.scale=Vector2.ONE*minf(70.0/tex.get_width(),57.0/tex.get_height());s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;s.modulate=Color.WHITE if open else Color("#858b88")
	elif met.get("dark_arch",false):
		s.scale=Vector2.ONE*minf(94.0/tex.get_width(),70.0/tex.get_height());s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;s.modulate=Color.WHITE if open else Color("#858b88")
	elif met.direction=="memetic":
		s.scale=Vector2.ONE*minf(68.0/tex.get_width(),65.0/tex.get_height());s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		s.modulate=Color.WHITE if open else Color("#9d8c86")
	elif met.direction=="dark":
		var extent=Vector2(79,70) if met.get("dark_destination","")=="dark_station" else Vector2(40,55)
		s.scale=Vector2.ONE*minf(extent.x/tex.get_width(),extent.y/tex.get_height());s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;s.modulate=Color.WHITE if open else Color("#767a78")
	elif met.has("landmark"):
		var extent=Vector2(140,86) if met.landmark=="landmark-motor-lodge-v2" else Vector2(156,104) if met.landmark=="lastcall-house" else Vector2(91,88)
		s.scale=Vector2.ONE*minf(extent.x/tex.get_width(),extent.y/tex.get_height())
	else:s.scale=Vector2.ONE*h/tex.get_height()
	if met.get("county_lane",false):
		s.modulate=Color.WHITE if open else Color("#91806e")
		s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		var tag=s.get_parent().get_node_or_null("PortalLabel_"+str(s.get_meta("portal",{}).get("to","")))
		if is_instance_valid(tag):
			tag.text=str(met.get("county_label",""))+("" if open else " / CLOSED")
			tag.add_theme_color_override("font_color",Color("#dbd3b3") if open else Color("#ebb69a"))
	s.offset=Vector2.ZERO if met.get("recessed",false) and met.direction=="south" else Vector2(0,-tex.get_height()/2.0)
func configure(world:Node2D,m:Dictionary,id:String,profile:Dictionary):
	name="SpatialComposition";area=m;region=id;theme_family=family(id);accent=Color(profile.get("ink","#958469"));thresholds=m.doors
	finish_border=EnvironmentFinish.styled_texture("motel-border" if theme_family=="motel" else "bureau-border")
	# The original collision map and editor-native floor are retained. New art
	# is layered between the floor and y-sorted actors. Replaces debug stencils.
	var floor=world.get_node("FloorDetails")
	if id in INTERIOR_PLATES:
		var surface=world.get_node("ContinuousFloor") as Sprite2D
		surface.texture=load(ROOT+"interior-"+id+".webp")
		# The new woven mats are integrated into the floor plan. Hide only the
		# old stretched instances, not unrelated furniture or interactive props.
		if id=="motel":
			for n in floor.get_children():
				if n is Sprite2D and n.texture and n.texture.resource_path.ends_with("material-motel-rug.png"):n.hide()
	if id in ["guest04","guest08","guest12"]:
		var surface=world.get_node("ContinuousFloor") as Sprite2D
		var chapter_floor=load(ROOT+"chapter-"+id+".webp") as Texture2D
		if chapter_floor!=null:surface.texture=chapter_floor
	var deco=floor.get_node_or_null("ArtDirection")
	if deco:
		for n in deco.get_children():
			if str(n.name).begins_with("Mark_") or str(n.name).begins_with("Zone_") or str(n.name).begins_with("Wayfinding_") or n.name in ["RoomInsignia","RoomDesignation"]:n.hide()
	if id in ["road","clearing"]:
		var terrain=world.get_node_or_null("OutdoorTerrain") as Sprite2D
		if terrain:terrain.texture=load(ROOT+"county-layout-"+id+".webp");terrain.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var objects=world.get_node("Objects")
	# Remove obsolete serialized shortcuts. Reference data alone defines portals.
	var actual=m.doors.map(func(d):return str(d.to))
	for n in objects.get_children():
		if n.has_meta("portal") and not actual.has(str(n.get_meta("portal").to)) or n.has_meta("portal_label") and not actual.has(str(n.get_meta("portal_label").to)):
			objects.remove_child(n);n.queue_free()
	for d in m.doors:
		var portal=objects.get_node_or_null("Door_"+str(d.to)) as Sprite2D
		if portal==null and d.get("created_with","") in ["convergence-022","convergence-023"]:
			portal=Sprite2D.new();portal.name="Door_"+str(d.to);portal.position=Vector2(d.x*CELL+12,d.y*CELL+24);portal.set_meta("portal",d);portal.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;objects.add_child(portal)
			var n=Label.new();n.name="PortalLabel_"+str(d.to);n.text=str(d.get("label","STAFF"));n.position=portal.position+Vector2(-33,-47);n.size=Vector2(66,15);n.clip_text=true;n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;n.add_theme_font_size_override("font_size",7);n.add_theme_color_override("font_color",Color("#d5cbb3"));n.z_index=6;n.set_meta("portal_label",d);objects.add_child(n)
		if portal==null:continue
		var direction="north" if d.get("created_with","")=="convergence-022" and id=="office" else orientation_for(id,d,m)
		var integrated=direction in ["west","east"] and int(d.x) in [1,int(m.width)-2] and not id in ["road","clearing","expedition"]
		var recessed=(direction=="north" and int(d.y)==2 or direction=="south" and int(d.y)==int(m.height)-2) and not id in ["road","clearing","expedition"]
		portal.set_meta("physical_threshold",{"direction":direction,"route":route_key(id,str(d.to)),"family":theme_family,"cutaway":integrated,"recessed":recessed,"astral_heart_gate":(id=="astral" and d.to=="astral_vault") or d.get("created_with","")=="liminal-ii-astral","dark_arch":id=="dark_underpass" or d.to=="dark_underpass","dark_destination":str(d.to)})
		if (id=="road" and d.to=="motel") or (id=="clearing" and d.to=="relay") or (id=="listening_gorge" and d.to=="listening_vault"):
			var mark=portal.get_meta("physical_threshold");mark.landmark="landmark-motor-lodge-v2" if id=="road" else "lastcall-house" if id=="listening_gorge" else "landmark-relay-station-v2";portal.set_meta("physical_threshold",mark)
		if id=="switchback_village":
			var county=portal.get_meta("physical_threshold")
			county.county_lane=true
			county.county_label="BROADCAST RIDGE" if d.to=="broadcast_ridge" else "LISTENING GORGE"
			county.cutaway=false
			portal.set_meta("physical_threshold",county)
		refresh_portal(portal,not d.has("gate"))
		var caption=objects.get_node_or_null("PortalLabel_"+str(d.to)) as Label
		if caption and integrated:
			caption.clip_text=true
			caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			caption.position=Vector2(7 if direction=="west" else float(m.width)*CELL-123,portal.position.y+2)
			caption.size=Vector2(116,14)
			caption.z_index=3
			caption.add_theme_font_size_override("font_size",8)
		if caption and direction=="memetic":
			caption.clip_text=true;caption.position=Vector2(10 if int(d.x)<int(m.width)/2 else float(m.width)*CELL-126,portal.position.y+2);caption.size=Vector2(116,14);caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;caption.z_index=3
		if caption and direction=="outdoor":caption.hide() # wordmark printed on the roadside sign itself
		if caption and recessed and direction=="south" and not id.begins_with("guest"):
			caption.position=portal.position+Vector2(-43,-31);caption.clip_text=true;caption.size=Vector2(86,14);caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;caption.z_index=3
		if caption and not integrated and not recessed and direction not in ["outdoor","astral","dark","memetic"] and id!="hall" and not id.begins_with("guest"):
			caption.position=portal.position+Vector2(-42,2);caption.clip_text=true;caption.size=Vector2(84,14)
	if id=="guest04":
		chapter_prop(objects,"ClueTable_story-guest-four-card","writing-bureau",49)
		var postcard=objects.get_node_or_null("Point_story-guest-four-card") as Sprite2D
		if postcard!=null:
			postcard.scale=Vector2.ONE*18.0/postcard.texture.get_width()
			postcard.offset=Vector2(3,-26)/postcard.scale
		chapter_prop(objects,"Obstacle_1","tea-table",32)
		chapter_prop(objects,"Point_story-guest-four-case","open-suitcase",39)
	if id=="guest08":
		chapter_prop(objects,"Point_story-guest-eight-tape","cassette-recorder",31)
		chapter_prop(objects,"Point_story-guest-eight-screen","disconnected-tv",43)
	if id=="guest12":
		chapter_prop(objects,"Obstacle_1","tea-table",32)
	if id=="thirteen":
		# The new woven areas belong to the floor plan; remove the old
		# floating rectangular overlays, and preserve the west motel facade.
		for n in floor.get_children():
			if n is Sprite2D and n.texture and n.texture.resource_path.ends_with("material-ornamental-rug.png"):n.hide()
		for i in range(5):
			var w=floor.get_node_or_null("Wall_"+str(i)) as Sprite2D
			if w:
				var material=load("res://assets/world/wall-motel.png") as Texture2D
				w.texture=material;w.scale=Vector2.ONE*46.0/material.get_height();w.offset=Vector2(0,-material.get_height()*.5)
		chapter_prop(objects,"Obstacle_2","carrier-radio",65)
		chapter_prop(objects,"Point_story-coats","coat-bench",44)
		chapter_prop(objects,"Point_story-mugs","shelter-table",48)
		chapter_prop(objects,"Point_resolve","shelter-anchor",53)
	if id=="lab":refine_lab_signage(world,objects)
	if id=="orientation":
		var caption=objects.get_node_or_null("PortalLabel_lab") as Label
		if caption:
			caption.text="LAB";caption.position=Vector2(410,174);caption.size=Vector2(62,15);caption.z_index=7;caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;caption.add_theme_stylebox_override("normal",lab_plate())
	if id in ["road","clearing"]:
		install_landmarks(objects,id,m)
		install_routework(objects,id,m)
	if not m.get("reconstruction",[]).is_empty():install_partitions(world,objects,m)
	install_narrative_props(objects,m)
	install_realm_restoration(floor,objects,id,m)
	EnvironmentFinish.configure(world,m,id)
func install_realm_restoration(floor:Node2D,objects:Node2D,id:String,m:Dictionary):
	var layouts={
		"dark_underpass":[["dark-signal-facade",4,6,126],["dark-signal-facade",32,3,126],["expedition-brick-shop",8,14,115],["expedition-railcar",30,19,130]],
		"dark_signal_house":[["dark-signal-facade",7,4,145],["dark-signal-facade",25,4,145],["dark-switchgear-bank",12,6,86],["dark-switchgear-bank",20,9,86]],
		"dark_lost_property":[["dark-lost-counter",9,2,144]]}
	# Reuse established black-stone artwork on the remaining schematic
	# Astral reference and reflected doorway. These remain identical points.
	if id in ["astral_archive","astral_gallery"]:
		for row in [["archive-repeat","astral-position-archive",36],["gallery-extra","astral-threshold-painterly",52]]:
			var actor=objects.get_node_or_null("Point_"+row[0]) as Sprite2D
			if actor:
				var art=load(ROOT+row[1]+".png") as Texture2D
				actor.texture=art;actor.scale=Vector2.ONE*float(row[2])/art.get_height();actor.offset=Vector2(0,-art.get_height()*.5);actor.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	if not layouts.has(id):return
	if id=="dark_signal_house":
		var patch=objects.get_node_or_null("Point_signal-patchboard") as Sprite2D
		if patch:
			var asset=load(ROOT+"dark-switchgear-bank.png") as Texture2D;patch.texture=asset;patch.scale=Vector2.ONE*51.0/asset.get_height();patch.offset=Vector2(0,-asset.get_height()*.5);patch.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var deco=floor.get_node_or_null("ArtDirection")
	if deco and id=="dark_signal_house":
		for i in [0,3]:
			var old=deco.get_node_or_null("Dressing_%02d"%i)
			if old:old.hide()
	for row in layouts[id]:
		if m.walk[int(row[2])*int(m.width)+int(row[1])]:continue
		var tex=load(ROOT+row[0]+".png") as Texture2D
		if tex==null:continue
		var s=Sprite2D.new();s.name="RealmRestoration_"+row[0]+"_"+str(row[1]);s.texture=tex;s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		s.position=Vector2(row[1]*CELL+12,row[2]*CELL+23);s.scale=Vector2.ONE*float(row[3])/tex.get_width();s.offset=Vector2(0,-tex.get_height()*.5);floor.add_child(s)
func install_routework(objects:Node2D,id:String,m:Dictionary):
	# Every replacement is anchored to an existing authoritative interactable.
	# The wagon is the sole new point; its position is defined by reference.json.
	var art={"mile-zero":["ledger",37.0],"mile-receiver":["receiver",51.0],"mile-culvert":["monument",36.0],"mile-survey":["survey",43.0]}
	for p in m.points:
		if p.id=="field-wagon":
			var wagon=objects.get_node_or_null("LandmarkArchitecture/landmark-bureau-wagon") as Sprite2D
			if wagon:
				var at=wagon.position
				wagon.reparent(objects,false);wagon.position=at;wagon.name="Point_field-wagon";wagon.set_meta("point",p)
			continue
		if not art.has(p.id):continue
		var prop=objects.get_node_or_null("Point_"+str(p.id)) as Sprite2D
		if prop==null:continue
		var spec=art[p.id]
		var tex=load(ROOT+"routework-"+str(spec[0])+".png") as Texture2D
		if tex==null:continue
		prop.texture=tex;prop.scale=Vector2.ONE*float(spec[1])/tex.get_height()
		prop.offset=Vector2(0,-tex.get_height()*.5)
		prop.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		prop.set_meta("routework_asset",spec[0])
func chapter_prop(objects:Node2D,node_name:String,key:String,height:float):
	var prop=objects.get_node_or_null(node_name) as Sprite2D
	if prop==null:return
	var tex=load(ROOT+"chapter-"+key+".png") as Texture2D
	if tex==null:return
	prop.texture=tex;prop.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	prop.scale=Vector2.ONE*height/float(tex.get_height())
	prop.offset=Vector2(0,-tex.get_height()*.5)
	prop.set_meta("chapter_art",key)
func refine_lab_signage(world:Node2D,objects:Node2D):
	var bays=world.get_node_or_null("FloorDetails/CompatibilityArchitecture")
	if bays:
		for n in bays.get_children():
			if not str(n.name).begins_with("Bay_"):continue
			var title=n.get_node_or_null("BayNumber") as Label
			if title:
				title.hide() # occluded by authored chamber glass
			var plate=n.get_node_or_null("SpecimenStatus") as Label
			if not plate:continue
			plate.z_index=0 # Nameplates belong to the architecture, behind walking actors.
			plate.add_theme_font_size_override("font_size",9)
			plate.add_theme_stylebox_override("normal",lab_plate())
			plate.position.y=125
			plate.size.y=13
			plate.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	if bays:
		for station in ["heal","training","rival"]:
			var mark=bays.get_node_or_null("Zone_"+station) as Label
			if not mark:continue
			mark.text={"heal":"RECOVERY","training":"VALE / PRACTICE","rival":"RHEA / MATCH"}[station]
			mark.position.y=244;mark.size=Vector2(72,14);mark.z_index=7;mark.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
			mark.add_theme_font_size_override("font_size",8);mark.add_theme_stylebox_override("normal",lab_plate())
	for id in ["orientation","operations"]:
		var caption=objects.get_node_or_null("PortalLabel_"+id) as Label
		var door=objects.get_node_or_null("Door_"+id)
		if not caption or not door:continue
		caption.text="BRIEFING" if id=="orientation" else "FIELD OPS"
		caption.position=Vector2(8 if id=="orientation" else 400,door.position.y+6)
		caption.size=Vector2(72,15)
		caption.z_index=7
		caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		caption.add_theme_stylebox_override("normal",lab_plate())
func lab_plate()->StyleBoxFlat:
	var surface=StyleBoxFlat.new()
	surface.bg_color=Color("#19272cf2");surface.border_color=Color("#86958a");surface.set_border_width_all(1)
	return surface
func install_narrative_props(objects:Node2D,m:Dictionary):
	for p in m.points:
		if p.get("created_with","") not in ["convergence-021","convergence-022"] or objects.has_node("Point_"+str(p.id)):continue
		var path=ROOT+str(p.asset)+".svg"
		if not ResourceLoader.exists(path):continue
		var s=Sprite2D.new();s.name="Point_"+str(p.id);s.texture=load(path);s.position=Vector2(p.x*CELL+12,p.y*CELL+24);s.scale=Vector2.ONE*minf(25.0/s.texture.get_width(),20.0/s.texture.get_height());s.offset=Vector2(0,-s.texture.get_height()/2.0);s.set_meta("point",p);s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;objects.add_child(s)
func install_partitions(world:Node2D,objects:Node2D,m:Dictionary):
	var partition_root=Node2D.new();partition_root.name="AuthoredPartitions";partition_root.y_sort_enabled=true;objects.add_child(partition_root)
	var collision=world.get_node("CollisionFromReference")
	for row in m.reconstruction:
		for index in range(row.cells.size()):
			var q=Vector2i(row.cells[index][0],row.cells[index][1]);var tile=Vector2(q)*CELL
			# Solid pieces exist only at the newly authored blocked reference cells.
			assert(not m.walk[q.y*int(m.width)+q.x])
			var horizontal=row.cells.size()>1 and int(row.cells[0][1])==int(row.cells[1][1])
			var key="partition-"+theme_family+"-"+("horizontal-body" if horizontal else "end" if index==row.cells.size()-1 else "vertical-body")
			var dim=Vector2(29,40) if key.ends_with("end") else Vector2(24,24)
			var sprite=world_sprite(partition_root,key,tile+Vector2(12,24),dim)
			sprite.name=str(row.id).validate_node_name()+"_"+str(index);sprite.set_meta("layout_cell",q)
			var shape=RectangleShape2D.new();shape.size=Vector2(CELL,CELL)
			var block=CollisionShape2D.new();block.position=tile+Vector2(12,12);block.shape=shape;block.name="Layout_%d_%d"%[q.x,q.y];collision.add_child(block)
func world_sprite(parent:Node2D,key:String,at:Vector2,size:Vector2)->Sprite2D:
	var tex:Texture2D=EnvironmentFinish.styled_texture(key)
	var s=Sprite2D.new();s.name=key.validate_node_name();s.texture=tex;s.position=at;s.scale=Vector2.ONE*minf(size.x/tex.get_width(),size.y/tex.get_height());s.offset=Vector2(0,-tex.get_height()/2.0);s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;parent.add_child(s);return s
func install_landmarks(objects:Node2D,id:String,m:Dictionary):
	# Landmarks use authored, already blocked footprints. No phantom barrier or
	# interactable. They explain the geographic destination of the portal.
	var root=Node2D.new();root.name="LandmarkArchitecture";root.y_sort_enabled=true;objects.add_child(root)
	if id=="road":
		for n in objects.get_children():
			if str(n.name).begins_with("Tree_4_"):n.hide()
		# Building itself now owns the actual portal. A small wayfinding sign at
		# the road shoulder is decorative only, not a disconnected teleport.
		world_sprite(root,"route-motel-access-v2",Vector2(18.0*CELL,5.2*CELL),Vector2(29,31))
		for n in objects.get_children():
			if str(n.name).begins_with("Tree_1_"):n.hide()
		var car=world_sprite(root,"landmark-bureau-wagon",Vector2(6.5*CELL,5*CELL),Vector2(76,39));car.set_meta("blocked_footprint",Rect2i(5,4,3,1))
	else:
		var cabin=objects.get_node_or_null("Obstacle_6")
		if cabin:cabin.hide()
		world_sprite(root,"route-relay-trail-v2",Vector2(18.4*CELL,6.4*CELL),Vector2(27,29))
func gap(y:int,x:int)->bool:
	for d in thresholds:
		if orientation_for(region,d,area)=="west" and x==0 and absi(y-int(d.y))==0:return true
		if orientation_for(region,d,area)=="east" and x==int(area.width)-1 and absi(y-int(d.y))==0:return true
	return false
func _draw():
	if area.is_empty() or region.begins_with("astral") or region.begins_with("dark_") or region=="expedition" or region in ["road","clearing","listening_gorge","alder_town","alder_habitat","alder_square","alder_trail","broadcast_ridge","switchback_village","relay_approach","relay_woods","relay_studio","relay_archive","relay_chamber","relay_assembly","relay06_threshold","relay_interior","relay_gorge"]:return
	var w=float(area.width)*CELL;var h=float(area.height)*CELL
	var warm=theme_family=="motel"
	var dark=Color("#1a1e1e") if warm else Color("#151e22")
	var trim=Color("#947d5c") if warm else Color("#75817c")
	var wall=Color("#4b3d34") if warm else Color("#304046")
	# Static, tile-local pieces occupy the same non-overlapping footprints.
	# Build the visible wall cell list once and submit the shared border texture
	# in a contiguous run, rather than alternating materials for every tile.
	# This preserves every authored notch, crop, trim, shadow and seam.
	var cells:Array[Vector2]=[]
	for x in [0,int(area.width)-1]:
		for y in range(2,int(area.height)-1):
			if not gap(y,x):cells.append(Vector2(x,y)*CELL)
	# Merge only touching cells on the same side. The border texture and
	# every horizontal seam retain their per-cell placement and source crop.
	var runs:Array[Rect2]=[]
	for cell in cells:
		if not runs.is_empty() and runs[-1].position.x==cell.x and runs[-1].end.y==cell.y:
			var run=runs[-1];run.size.y+=CELL;runs[-1]=run
		else:runs.append(Rect2(cell,Vector2(CELL,CELL)))
	# Opaque base, textured face, trim and shadow/seam passes. Within each
	# pass adjacent tiles share the same texture/material. The flat solid
	# strips are merged, further reducing static geometry without resizing
	# or merging the authored texture tiles.
	for run in runs:draw_rect(run,dark)
	for cell in cells:
		var left=cell.x if cell.x==0.0 else cell.x+6
		if finish_border:draw_texture_rect(finish_border,Rect2(left,cell.y,18,CELL),false)
		else:draw_rect(Rect2(left,cell.y,18,CELL),wall)
	for run in runs:
		var edge=run.position.x+18 if run.position.x==0.0 else run.position.x+6
		draw_line(Vector2(edge,run.position.y),Vector2(edge,run.end.y),trim,2.0)
	for run in runs:
		draw_rect(Rect2(run.position.x+18 if run.position.x==0.0 else run.position.x,run.position.y,6,run.size.y),Color("#151c21b0"))
	for cell in cells:
		var left=cell.x if cell.x==0.0 else cell.x+6
		draw_line(Vector2(left,cell.y+CELL-1),Vector2(left+18,cell.y+CELL-1),dark,1.0)
	# Service plinth and cutaway front border; room portals keep their exact tile open.
	draw_rect(Rect2(0,0,w,12),dark)
	draw_line(Vector2(0,14),Vector2(w,14),trim,2.0)
	draw_line(Vector2(24,47),Vector2(w-24,47),Color("#161e23ab"),4.0)
	var south_runs:Array[Rect2]=[]
	for x in range(1,int(area.width)-1):
		var has_south=false
		for d in thresholds:
			if orientation_for(region,d,area)=="south" and absi(int(d.x)-x)<=1:has_south=true
		if has_south:continue
		var x0=float(x)*CELL
		if not south_runs.is_empty() and south_runs[-1].end.x==x0:
			var run=south_runs[-1];run.size.x+=CELL;south_runs[-1]=run
		else:south_runs.append(Rect2(x0,h-12,CELL,12))
	for run in south_runs:
		draw_rect(run,dark)
		draw_rect(Rect2(run.position,Vector2(run.size.x,3)),trim)
	# Plan-led materials rather than repeated debug bounding boxes.
	if region not in INTERIOR_PLATES and region in ["reception","orientation","lab","operations","service","relay","reservoir","archive","annex"]:
		var muted=Color(accent.r,accent.g,accent.b,.22)
		var transverse=Rect2(24,6*CELL-4,w-48,24)
		draw_rect(transverse,Color("#1823274c"));draw_line(transverse.position,transverse.position+Vector2(transverse.size.x,0),muted,1.8)
		draw_line(transverse.end-Vector2(transverse.size.x,0),transverse.end,muted,1.8)
		for x in range(30,int(w)-25,38):draw_line(Vector2(x,6*CELL+8),Vector2(x+8,6*CELL+8),muted,1.2)
	if region=="hall" and region not in INTERIOR_PLATES:
		# The hallway runner reads as a contiguous physical passage between guest rooms.
		var r=Rect2(41,5*CELL+7,w-82,44);draw_rect(r,Color("#352d2ba8"));draw_rect(r.grow(-3),Color("#ae8b5b5e"),false,1.1)
		for x in range(46,int(w)-46,25):draw_line(Vector2(x,r.position.y+7),Vector2(x+8,r.position.y+7),Color("#a98d5e6b"),1.3)
