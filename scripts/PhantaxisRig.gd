extends Sprite2D
# Presentation only: preserves the map point's metadata, transform and visibility.
# Cutouts come from the existing AWE-110 front art, with overlapping shoulders.
const DIR = "res://assets/sprites/phantaxis-rig/"
var host: Node
var clock := 0.0
var pieces: Array[Sprite2D] = []
var pivots := [Vector2(103,96), Vector2(153,96), Vector2(128,128), Vector2(128,72)]
func _ready() -> void:
    host = find_motion_host()
    var names = ["wing-left", "wing-right", "body", "halo"]
    for i in range(names.size()):
        var part = Sprite2D.new()
        part.name = "Rig_" + names[i]
        part.texture = load(DIR + names[i] + ".png")
        part.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
        part.modulate = Color(1.22,1.18,1.12,1.0)
        part.offset = Vector2(128,128) - pivots[i]
        part.z_index = i
        add_child(part)
        pieces.append(part)
    self_modulate = Color(1,1,1,0)
    pose(0.0)
func find_motion_host() -> Node:
    var n = get_parent()
    while n != null:
        for prop in n.get_property_list():
            if str(prop.name) == "reduced_scene_motion":
                return n
        n = n.get_parent()
    return null
func _process(delta: float) -> void:
    if is_instance_valid(host) and not bool(host.get("reduced_scene_motion")):
        clock += delta
    else:
        clock = 0.0
    pose(clock)
func pose(t: float) -> void:
    for i in range(pieces.size()):
        pieces[i].position = offset + pivots[i] - Vector2(128,128)
    pieces[0].rotation = sin(t * 1.15) * 0.045
    pieces[1].rotation = -sin(t * 1.15) * 0.045
    pieces[3].rotation = sin(t * 0.72) * 0.02
