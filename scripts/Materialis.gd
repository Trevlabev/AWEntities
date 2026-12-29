extends RefCounted
## Presentation-only, curated MATERIALIS pass. Scene locations, collision and
## gameplay identifiers stay owned by the existing world and State.
const ROOT := "res://assets/materialis/"
const ITEMS := {
	"reception":[["Obstacle_1","terminals",76,46]],
	"motel":[["Obstacle_0","desk",73,51],["Point_registerClue","register",33,33]],
	"interstice":[]
}
static var textures: Dictionary = {}

static func art(key: String) -> Texture2D:
	if textures.has(key): return textures[key]
	var path := ROOT + key + ".png"
	if not ResourceLoader.exists(path): return null
	var value := load(path) as Texture2D
	if value != null: textures[key] = value
	return value

static func layer(parent: Node2D, key: String, at: Vector2, extent: Vector2) -> Sprite2D:
	var tex := art(key)
	if not is_instance_valid(parent) or tex == null or tex.get_size().x <= 0.0 or tex.get_size().y <= 0.0: return null
	var node := Sprite2D.new()
	node.name = "Materialis_" + key + "_" + str(parent.get_child_count())
	node.texture = tex
	node.position = at
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	node.scale = extent / tex.get_size()
	parent.add_child(node)
	return node

static func install(world: Node2D, id: String) -> void:
	if not is_instance_valid(world) or not ITEMS.has(id) or world.has_meta("materialis_curated"): return
	var floor := world.get_node_or_null("FloorDetails") as Node2D
	var objects := world.get_node_or_null("Objects") as Node2D
	if floor == null or objects == null: return
	world.set_meta("materialis_curated", true)
	for entry in ITEMS[id]:
		var sprite := objects.get_node_or_null(str(entry[0])) as Sprite2D
		var tex := art(str(entry[1]))
		if not is_instance_valid(sprite) or sprite.texture == null or tex == null: continue
		var size := tex.get_size()
		if size.x <= 0.0 or size.y <= 0.0: continue
		sprite.texture = tex
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sprite.scale = Vector2.ONE * minf(float(entry[2])/size.x, float(entry[3])/size.y)
		sprite.offset = Vector2(0, -size.y*.5)
		layer(floor,"contact",sprite.position-Vector2(0,3),Vector2(size.x*sprite.scale.x*1.22,15))
	if id == "interstice":
		var deco := floor.get_node_or_null("ArtDirection") as Node2D
		if deco == null: return
		var existing := deco.get_children()
		var bases := Node2D.new()
		bases.name = "MaterialisCollars"
		deco.add_child(bases)
		deco.move_child(bases, 0)
		for n in existing:
			if not (n is Sprite2D) or n.texture == null: continue
			if n.texture.resource_path.get_file() == "ics-column.png":
				layer(bases,"collar",n.position-Vector2(0,7),Vector2(53,27))
