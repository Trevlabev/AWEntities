extends SceneTree
# Reproducible cutout rig from the project's original AWE-110 front artwork.
# Shoulder overlap keeps seams covered as each wing pivots.
const SRC = "res://assets/sprites/AWE-110-front.png"
const OUT = "res://assets/sprites/phantaxis-rig/"
var LEFT = PackedVector2Array([Vector2(0,72),Vector2(82,72),Vector2(108,83),Vector2(113,96),Vector2(109,110),Vector2(94,132),Vector2(88,160),Vector2(26,210),Vector2(0,210)])
var CUT = PackedVector2Array([Vector2(0,72),Vector2(78,72),Vector2(100,83),Vector2(104,96),Vector2(101,108),Vector2(87,130),Vector2(82,156),Vector2(26,210),Vector2(0,210)])
var HALO_L = PackedVector2Array([Vector2(48,84),Vector2(48,62),Vector2(56,43),Vector2(70,28),Vector2(81,23),Vector2(91,23),Vector2(96,28),Vector2(116,24),Vector2(119,31),Vector2(100,35),Vector2(98,42),Vector2(86,43),Vector2(78,49),Vector2(71,58),Vector2(66,69),Vector2(63,84)])
var HALO_R = PackedVector2Array([Vector2(164,37),Vector2(183,39),Vector2(193,49),Vector2(199,62),Vector2(200,79),Vector2(192,79),Vector2(190,64),Vector2(183,52),Vector2(170,44),Vector2(164,43)])
func inside(p: Vector2, poly: PackedVector2Array) -> bool:
    return Geometry2D.is_point_in_polygon(p, poly)
func _initialize():
    var src = Image.load_from_file(ProjectSettings.globalize_path(SRC))
    if src == null or src.get_size() != Vector2i(256,256):
        push_error("Expected 256x256 AWE-110 front")
        quit(1)
        return
    var parts = {}
    for name in ["body", "wing-left", "wing-right", "halo"]:
        parts[name] = Image.create_empty(256,256,false,Image.FORMAT_RGBA8)
    for y in range(256):
        for x in range(256):
            var p=Vector2(x+0.5,y+0.5)
            var mirror=Vector2(256.0-p.x,p.y)
            var c=src.get_pixel(x,y)
            var halo=inside(p,HALO_L) or inside(p,HALO_R)
            if halo:
                parts.halo.set_pixel(x,y,c)
            else:
                if inside(p,LEFT): parts["wing-left"].set_pixel(x,y,c)
                if inside(mirror,LEFT): parts["wing-right"].set_pixel(x,y,c)
                if not inside(p,CUT) and not inside(mirror,CUT): parts.body.set_pixel(x,y,c)
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
    for name in parts:
        var err=parts[name].save_png(ProjectSettings.globalize_path(OUT+name+".png"))
        if err != OK:
            push_error("Could not save "+name)
            quit(1)
            return
    print("Phantaxis cutouts saved")
    quit()
