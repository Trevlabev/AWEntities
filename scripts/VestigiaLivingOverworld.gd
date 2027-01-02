extends Node2D
## Source-anchored, additive material motion. This node never writes State,
## modifies collision, starts a quest, replaces a host texture/material or
## creates interactive points. Assets fail closed if fixture identity drifts.
const REGISTRY = "res://assets/vestigia/living/bindings.json"
const CHILD_PREFIX = "VestigiaMotion_"
const CHECK_INTERVAL = 0.12
const VIEW_RADIUS = 200.0
var state
var world: Node2D
var reduced := false
var registry: Dictionary = {}
var rows: Array = []
var effects: Dictionary = {}
var resident_atlases: Dictionary = {}
var elapsed := 0.0
var check_clock := 0.0
var television: Sprite2D
var reception_cards: Sprite2D
var scene_map := ""

func configure(w: Node2D, s, low: bool) -> void:
	name = "VestigiaLivingOverworld"
	world = w
	state = s
	scene_map = str(state.g.get("map",""))
	reduced = low
	if FileAccess.file_exists(REGISTRY):
		var loaded: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGISTRY))
		if loaded is Dictionary:
			registry = loaded
	if registry.get("schema", 0) != 1:
		set_process(false)
		return
	for row in registry.get("bindings", []):
		if row.get("map", "") == str(state.g.get("map", "")):
			rows.append(row)
	install_county_lane()
	refresh()
	set_process((not rows.is_empty() or scene_map in ["hall","guest08","reception"]) and not reduced)

# A more legible residential road and its actual footpaths. The native
# OutdoorTerrain remains the fallback; collision/doors/map dimensions are not
# touched. Same original painted plate, only ground colors and shoulders.
func install_county_lane() -> void:
	if scene_map!="switchback_village":return
	var floor=world.get_node_or_null("OutdoorTerrain") as Sprite2D
	if not is_instance_valid(floor) or floor.texture==null or floor.texture.resource_path!="res://assets/world/dressing/outdoor-switchback_village.webp" or floor.texture.get_size()!=Vector2(1728,1200):return
	var path="res://assets/vestigia/living/switchback-county-lane.webp"
	var tex:Texture2D
	if ResourceLoader.exists(path):tex=load(path) as Texture2D
	elif FileAccess.file_exists(path):
		var im=Image.new()
		if im.load_webp_from_buffer(FileAccess.get_file_as_bytes(path))==OK:tex=ImageTexture.create_from_image(im)
	if tex==null or tex.get_size()!=floor.texture.get_size():return
	floor.texture=tex
	floor.set_meta("vestigia_county_lane",true)

func at_path(g: Dictionary, key: String) -> Variant:
	var v: Variant = g
	for part in key.split("."):
		if not v is Dictionary or not v.has(part):
			return null
		v = v[part]
	return v

func eligible(row: Dictionary, host: Sprite2D) -> bool:
	var g: Dictionary = state.g
	if g.get("map", "") != row.get("map", "") or g.get("battle") != null:
		return false
	if not is_instance_valid(host) or not host.is_visible_in_tree() or host.texture == null:
		return false
	if host.hframes != 1 or host.vframes != 1 or host.region_enabled or host.flip_h or host.flip_v:
		return false
	if host.get_meta("crisis_bank_animating", false) or host.get_meta("meridian_cabin_animating", false) or host.get_meta("meridian_cabin_pending", false):
		return false
	var obs: Array = g.get("observations", [])
	var events: Variant = g.get("interference", {}).get("committed", {})
	if not events is Dictionary and not events is Array: return false
	for v in row.get("requires_observations", []):
		if not obs.has(v): return false
	for v in row.get("excludes_observations", []):
		if obs.has(v): return false
	for v in row.get("requires_events", []):
		if not events.has(v): return false
	for v in row.get("excludes_events", []):
		if events.has(v): return false
	for v in row.get("requires_flags", []):
		if not state.flag(str(v)): return false
	for key in row.get("equals", {}):
		if at_path(g, key) != row.equals[key]: return false
	for key in row.get("requires_meta", {}):
		if not host.has_meta(key) or host.get_meta(key) != row.requires_meta[key]: return false
	var asset: Dictionary = registry.assets.get(row.effect, {})
	if asset.is_empty(): return false
	var size: Array = asset.base_size
	# Only the verified visual identity/dimensions. An empty path (raw-image
	# fallback) is intentionally not guessed. Native prop stays unaffected.
	if host.texture.get_size() != Vector2(size[0], size[1]):return false
	if host.texture.resource_path.get_file() == asset.base:return true
	# The exact shipped pack stores these canonical high-fidelity PNGs raw.
	# Native producers decode and cache ImageTextures with empty resource paths.
	# Reconcile by identity with the *same canonical producer*, never by size,
	# guessed path or arbitrary art. Existing receipt and metadata guards above
	# still apply. Do not recognize anonymous replacements.
	if not host.texture.resource_path.is_empty():return false
	match str(row.effect):
		"bank_fold":return host.texture == preload("res://scripts/CrisisPhysicalProps.gd").tex("terminals","astral")
		"bank_fractured":return host.texture == preload("res://scripts/CrisisPhysicalProps.gd").tex("terminals","broken")
		"bank_wet":return host.texture == preload("res://scripts/CrisisPhysicalProps.gd").tex("terminals","damp")
		"notice_weather":return host.texture == preload("res://scripts/MeridianEscalationField.gd").notice_texture()
		"cabin_dew":return host.texture == preload("res://scripts/MeridianEscalationField.gd").altered()
	return false

func dismiss(id: String) -> void:
	var item: Variant = effects.get(id)
	if item is Sprite2D and is_instance_valid(item):
		item.hide()
		if item.get_parent() != null: item.get_parent().remove_child(item)
		item.queue_free()
	effects.erase(id)

func refresh() -> void:
	if not is_instance_valid(world) or state == null: return
	refresh_witness_fixtures()
	for row in rows:
		var id: String = str(row.id)
		var host := world.get_node_or_null(str(row.host)) as Sprite2D
		if not eligible(row, host):
			dismiss(id)
			continue
		var a: Dictionary = registry.assets[row.effect]
		var obj: Variant = effects.get(id)
		if not is_instance_valid(obj) or obj.get_parent() != host:
			dismiss(id)
			var tex: Texture2D = resident_atlases.get(a.texture)
			if tex == null and ResourceLoader.exists(a.texture):
				tex = ResourceLoader.load(a.texture, "Texture2D", ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
			elif tex == null and FileAccess.file_exists(a.texture):
				# Exact raw WebP in the native/title pack; lazy load only for this scene.
				var atlas_image = Image.new()
				if atlas_image.load_webp_from_buffer(FileAccess.get_file_as_bytes(a.texture)) == OK:
					tex = ImageTexture.create_from_image(atlas_image)
			if tex == null: continue
			var frame_size := Vector2(a.frame_size[0], a.frame_size[1])
			if tex.get_size() != frame_size * Vector2(a.columns, a.rows): continue
			resident_atlases[a.texture] = tex
			var s := Sprite2D.new()
			s.name = CHILD_PREFIX + id
			s.texture = tex
			s.hframes = int(a.columns)
			s.vframes = int(a.rows)
			s.centered = false
			s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			s.use_parent_material = false
			s.set_meta("decorative_only", true)
			s.set_meta("vestigia_effect", id)
			host.add_child(s)
			effects[id] = s
			obj = s
		# Same local rect as the current host; position follows the native
		# actor/prop, inherited scale and visibility. No host mutation.
		var rect := host.get_rect()
		obj.position = rect.position
		obj.scale = rect.size / Vector2(a.frame_size[0], a.frame_size[1])
		obj.show()
		if reduced:
			obj.frame = int(a.reduced_frame)

# Existing narrative facts visibly affect their original fixtures. No
# interaction, state change, collision or additional discovery is authored.
func refresh_witness_fixtures() -> void:
	if scene_map == "reception":
		var clock_field=world.get_node_or_null("Objects/ReceptionClockField")
		var clock=world.get_node_or_null("Objects/Point_story-punchclock") as Sprite2D
		var stage=str(state.reception_clock_stage())
		var show_cards=is_instance_valid(clock_field) and is_instance_valid(clock) and clock.is_visible_in_tree() and stage in ["listened","compared","told"]
		if not show_cards:
			if is_instance_valid(clock_field):clock_field.show()
			if is_instance_valid(reception_cards):reception_cards.hide()
		else:
			if not is_instance_valid(reception_cards):
				var source=load("res://assets/ui/evidence/record-punchcards.png") as Texture2D
				if source==null or source.get_size()!=Vector2(340,340):return
				var art=AtlasTexture.new()
				art.atlas=source
				art.region=Rect2(0,70,140,210)
				art.filter_clip=true
				reception_cards=Sprite2D.new()
				reception_cards.name="WitnessAttendanceCards"
				reception_cards.texture=art
				reception_cards.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
				reception_cards.scale=Vector2.ONE*(13.0/210.0)
				reception_cards.z_index=clock_field.z_index
				world.get_node("Objects").add_child(reception_cards)
			reception_cards.position=clock_field.position+Vector2(10,9)
			reception_cards.show()
			clock_field.hide()
	if scene_map not in ["hall","guest08"]:return
	var key="story-television" if scene_map=="hall" else "story-guest-eight-screen"
	var host=world.get_node_or_null("Objects/Point_"+key) as Sprite2D
	var calm=state.flag("boss") or state.flag("resolved")
	var seen=state.g.observations.has(key)
	var active=seen and not calm and (scene_map=="hall" or state.recording_status() in ["armed","observed"])
	if not is_instance_valid(host) or not host.is_visible_in_tree() or host.texture==null or host.texture.resource_path!="res://assets/world/motel-television.png" or host.texture.get_size()!=Vector2(234,256) or state.g.get("battle")!=null or (not active and not calm):
		if is_instance_valid(television):television.hide()
		return
	if not is_instance_valid(television):
		var material=ShaderMaterial.new()
		var shader=Shader.new()
		shader.code="""shader_type canvas_item;
uniform float phase=0.0;
uniform bool settled=false;
uniform bool low_motion=false;
void fragment(){
	vec2 xy=UV*vec2(234.0,256.0);
	// Rounded glass boundary measured from the exact canonical authored CRT.
	vec2 q=abs(xy-vec2(102.0,83.0))-vec2(57.0,43.0);
	float sd=length(max(q,vec2(0.0)))+min(max(q.x,q.y),0.0)-8.0;
	float mask=1.0-smoothstep(-1.2,2.0,sd);
	vec4 base=texture(TEXTURE,UV);
	float band=exp(-pow((xy.y-mix(37.0,129.0,phase))/5.0,2.0));
	float wave=(0.37+0.23*cos(xy.x*0.19+phase*6.0));
	float quiet=0.28+0.10*exp(-pow((xy.x-56.0)/25.0,2.0));
	vec3 live_mix=mix(base.rgb,vec3(0.72,0.68,0.57),band*wave*0.57);
	vec3 result=settled ? base.rgb*quiet : live_mix;
	COLOR=vec4(result,mask*base.a*(settled?0.82:0.92));
}"""
		material.shader=shader
		television=Sprite2D.new()
		television.name="WitnessCRTGlass"
		television.texture=host.texture
		television.centered=false
		television.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		television.material=material
		host.add_child(television)
	television.position=host.get_rect().position
	television.scale=host.get_rect().size/host.texture.get_size()
	television.material.set_shader_parameter("settled",calm)
	television.material.set_shader_parameter("low_motion",reduced)
	television.material.set_shader_parameter("phase",0.42 if reduced else fposmod(elapsed/3.8,1.0))
	television.show()

func set_reduced(value: bool) -> void:
	reduced = value
	refresh()
	set_process((not rows.is_empty() or scene_map in ["hall","guest08","reception"]) and not reduced)

func _process(delta: float) -> void:
	elapsed += delta
	check_clock += delta
	if check_clock >= CHECK_INTERVAL:
		check_clock = fmod(check_clock, CHECK_INTERVAL)
		refresh()
	var player := world.get_node_or_null("Objects/Recruit") as Node2D
	if is_instance_valid(television) and television.visible and (not is_instance_valid(player) or player.global_position.distance_to(television.global_position)<=VIEW_RADIUS):
		television.material.set_shader_parameter("phase",fposmod(elapsed/3.8,1.0))
	for row in rows:
		var s: Variant = effects.get(str(row.id))
		if not is_instance_valid(s): continue
		var a: Dictionary = registry.assets[row.effect]
		if state.g.get("battle") != null:
			s.hide()
			continue
		if is_instance_valid(player) and player.global_position.distance_to(s.global_position) > VIEW_RADIUS:
			s.frame = int(a.reduced_frame)
			continue
		var offset := float(abs(str(row.id).hash()) % 1000) / 1000.0
		var phase := fposmod(elapsed / float(a.period) + offset, 1.0)
		s.frame = mini(int(a.frames) - 1, floori(phase * float(a.frames)))

func _exit_tree() -> void:
	for id in effects.keys():
		dismiss(id)
