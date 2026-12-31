extends Node2D
# Presentation only. Rotating masks are extracted from the same recorder art
# as the physical fixture. Its cabinet, collision, progress and receipt remain native.
var reduced=false
var on_screen=false
var spools:Array[Sprite2D]=[]
func configure(anchor:Sprite2D,low:bool)->bool:
 if anchor==null or anchor.texture==null:return false
 # The source art's sprite-local offset is part of the authored map layout.
 var origin=anchor.offset-(anchor.texture.get_size()*.5 if anchor.centered else Vector2.ZERO)
 for row in [["left",Vector2(143,116.5),Vector2(76.0/84.0,83.0/84.0)],["right",Vector2(226,101),Vector2(76.0/84.0,80.0/84.0)]]:
  var tex=load("res://assets/world/motion/reel-"+row[0]+".png") as Texture2D
  if tex==null:return false
  var axis=Node2D.new();axis.position=origin+row[1];axis.scale=row[2];add_child(axis)
  var sp=Sprite2D.new();sp.texture=tex;sp.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;axis.add_child(sp);spools.append(sp)
 var notifier=VisibleOnScreenNotifier2D.new()
 notifier.rect=Rect2(origin,anchor.texture.get_size())
 notifier.screen_entered.connect(func():on_screen=true;sync())
 notifier.screen_exited.connect(func():on_screen=false;sync())
 add_child(notifier)
 reduced=low;visibility_changed.connect(sync);sync();return true
func set_reduced(value:bool):
 reduced=value;sync()
func sync():
 set_process(on_screen and is_visible_in_tree() and not reduced)
 if reduced:
  for s in spools:s.rotation=0
func _process(delta:float):
 if spools.size()!=2:return
 spools[0].rotation=fposmod(spools[0].rotation+delta*.9,TAU)
 spools[1].rotation=fposmod(spools[1].rotation+delta*1.55,TAU)
