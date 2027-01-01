extends Sprite2D
# Presentation only: preserves the map point's metadata, transform and visibility.
# Cutouts come from the existing AWE-110 front art, with overlapping shoulders.
const DIR = "res://assets/sprites/phantaxis-rig/"
var host: Node
var clock := 0.0
var withdrawing := false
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
    visibility_changed.connect(_sync_motion)
    _sync_motion()
func _sync_motion() -> void:
    set_process(is_visible_in_tree() and not withdrawing)
func animate_withdrawal(duration:float) -> Tween:
    # Fold the actual independently articulated mineral plates around the
    # body's axis; the entire manifestation retreats as the halo closes.
    withdrawing=true
    set_process(false)
    pose(0.0)
    var initial_position=position
    var initial_scale=scale
    var motion=create_tween()
    motion.tween_method(func(t:float):
        if pieces.size()!=4:return
        var fold=smoothstep(0.0,0.70,t)
        var leave=smoothstep(0.28,1.0,t)
        pieces[0].rotation=1.10*fold
        pieces[1].rotation=-1.10*fold
        pieces[0].scale.x=1.0-.52*fold
        pieces[1].scale.x=1.0-.52*fold
        pieces[0].position=offset+pivots[0]-Vector2(128,128)+Vector2(18*fold,-12*fold)
        pieces[1].position=offset+pivots[1]-Vector2(128,128)+Vector2(-18*fold,-12*fold)
        pieces[3].rotation=-.37*fold
        pieces[3].scale=Vector2.ONE*(1.0-.66*fold)
        position=initial_position+Vector2(0,-47*leave)
        scale=initial_scale*(1.0-.56*leave)
        modulate.a=1.0-smoothstep(.53,1.0,t)
    ,0.0,1.0,maxf(.03,duration)).set_trans(Tween.TRANS_SINE)
    return motion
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
