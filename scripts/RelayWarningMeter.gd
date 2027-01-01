extends Node2D
# Reuse the illuminated analog face from the exact canonical receiver rack.
# No new field object, no simulation or gameplay authority.
var reduced=false
var on_screen=false
var face:Sprite2D
var elapsed=0.0
func configure(art:Texture2D,low:bool):
 name="RelayWarningMeter";reduced=low
 var origin=Vector2(-art.get_width()*.5,-art.get_height())
 var crop=Rect2(115,70,70,44)
 var atlas=AtlasTexture.new();atlas.atlas=art;atlas.region=crop
 face=Sprite2D.new();face.texture=atlas;face.position=origin+crop.get_center()
 face.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var mat=CanvasItemMaterial.new();mat.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD;face.material=mat;face.modulate=Color(0.85,.65,.32,.27);add_child(face)
 var notification=VisibleOnScreenNotifier2D.new();notification.rect=Rect2(origin,art.get_size());add_child(notification)
 notification.screen_entered.connect(func():on_screen=true;sync())
 notification.screen_exited.connect(func():on_screen=false;sync())
 visibility_changed.connect(sync);sync()
func set_reduced(value:bool):reduced=value;sync()
func sync():
 set_process(on_screen and is_visible_in_tree() and not reduced)
 if is_instance_valid(face):face.modulate.a=.27
func _process(delta:float):
 elapsed+=delta
 face.modulate.a=.28+.09*sin(elapsed*1.7)
