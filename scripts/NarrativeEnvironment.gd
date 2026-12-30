extends RefCounted
# Diegetic environment presentation. No new map, collision, case flag,
# inventory item or narrative authority. State selects every visible variant.
const ROOT="res://assets/world/dressing/"
const TRAYS={"protect":"pines-protect-tray","monitor":"pines-monitor-tray","secure":"pines-secure-tray"}
static func art(key:String)->Texture2D:
	var path=ROOT+key+".png"
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
static func tray_art(choice:String)->Texture2D:
	return art(str(TRAYS.get(choice,""))) if TRAYS.has(choice) else null
static func apply_room_door(portal:Sprite2D,opened:bool):
	var tex=art("roomxiii-open" if opened else "roomxiii-closed")
	if tex==null:return
	portal.texture=tex;portal.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	portal.scale=Vector2.ONE*minf(42.0/tex.get_width(),68.0/tex.get_height())
	portal.offset=Vector2(0,-tex.get_height()/2.0+5.0)
	portal.modulate=Color.WHITE;portal.set_meta("RoomXIIIRichThreshold",true)
static func doorway_before(portal:Sprite2D)->Sprite2D:
	if not is_instance_valid(portal) or not portal.get_meta("RoomXIIIRichThreshold",false):return null
	var tex=art("roomxiii-closed")
	if tex==null:return null
	var overlay=Sprite2D.new();overlay.name="RoomXIIIRevealClosed";overlay.texture=tex;overlay.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	overlay.offset=Vector2(0,-tex.get_height()/2.0+5.0);overlay.z_index=1;portal.add_child(overlay);return overlay
static func project(objects:Node,state,reduced:bool):
	if state.g.map=="hall":
		var door=objects.get_node_or_null("Door_thirteen") as Sprite2D
		if is_instance_valid(door) and door.has_meta("portal"):
			var d=door.get_meta("portal");apply_room_door(door,state.door_open(d))
	if state.g.map=="thirteen":
		var quiet=state.flag("boss");var desired="roomxiii-quiet-wall" if quiet else "roomxiii-signal-wall"
		var tex=art(desired)
		if tex!=null:
			var wall=objects.get_node_or_null("RefugeArchitecture") as Sprite2D
			if not is_instance_valid(wall):
				wall=Sprite2D.new();wall.name="RefugeArchitecture";wall.position=Vector2(324,68);wall.z_index=0;wall.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;wall.texture=tex;objects.add_child(wall)
				wall.scale=Vector2.ONE*minf(143.0/tex.get_width(),75.0/tex.get_height());wall.offset=Vector2(0,-tex.get_height()/2.0+5.0)
				wall.set_meta("RefugePhase",desired)
			elif str(wall.get_meta("RefugePhase",""))!=desired:
				var prior=wall.texture;wall.texture=tex;wall.set_meta("RefugePhase",desired)
				if not reduced and prior!=null:
					var echo=Sprite2D.new();echo.name="DissolvingCarrierWall";echo.texture=prior;echo.offset=wall.offset;echo.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;echo.z_index=1;wall.add_child(echo)
					var fade=echo.create_tween();fade.tween_property(echo,"modulate:a",0.0,.85);fade.tween_callback(func():if is_instance_valid(echo):echo.queue_free())
	if state.g.map=="motel":
		var tray=objects.get_node_or_null("DispositionKeyTray") as Sprite2D
		var choice=str(state.g.decision)
		var show_tray=state.flag("resolved") and bool(state.g.liminalChapter.mara) and TRAYS.has(choice)
		if not show_tray:
			if is_instance_valid(tray):tray.hide()
			return
		var tex=tray_art(choice)
		var desk=objects.get_node_or_null("Obstacle_0") as Sprite2D
		if tex==null or not is_instance_valid(desk):return
		if not is_instance_valid(tray):
			tray=Sprite2D.new();tray.name="DispositionKeyTray";tray.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;tray.z_index=5;objects.add_child(tray)
		tray.texture=tex;tray.position=desk.position+Vector2(13,-17);tray.scale=Vector2.ONE*minf(27.0/tex.get_width(),17.5/tex.get_height());tray.offset=Vector2.ZERO;tray.visible=true;tray.set_meta("ActualDisposition",choice)
