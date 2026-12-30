extends RefCounted
const Ledger=preload("res://scripts/Interference.gd")
static func anchor(event:Dictionary)->Vector2:
 var v=Ledger.center(event);return Vector2(v.x*24+12,v.y*24+24)
static func sprite(parent:Node,id:String,kind:String,event:Dictionary)->Sprite2D:
 var name="Interference_"+kind+"_"+id
 var n=parent.get_node_or_null(name) as Sprite2D
 if n:return n
 var path="res://assets/interference/"+id.to_lower()+"-"+kind+".webp"
 if not ResourceLoader.exists(path):return null
 n=Sprite2D.new();n.name=name;n.texture=load(path);n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var target=49.0 if kind=="floor" else 38.0
 n.scale=Vector2.ONE*target/maxf(n.texture.get_width(),n.texture.get_height())
 n.position=anchor(event)
 if kind=="floor":n.position.y-=11
 else:n.offset=Vector2(0,-n.texture.get_height()*.42)
 n.set_meta("rest_scale",n.scale);n.set_meta("rest_position",n.position);parent.add_child(n)
 return n
static func restore(world:Node,state,active_id:String="")->void:
 for e in Ledger.events():
  if e.map!=state.g.map or not state.g.interference.committed.has(e.id):continue
  var floor=sprite(world.get_node("FloorDetails"),e.id,"floor",e)
  var relief=sprite(world.get_node("Objects"),e.id,"relief",e)
  if e.id!=active_id:
   var effect=world.get_node_or_null("FloorDetails/Interference_fx_"+e.id)
   if effect:effect.hide();effect.queue_free()
   var second=world.get_node_or_null("FloorDetails/Interference_fx2_"+e.id)
   if second:second.hide();second.queue_free()
   for n in [floor,relief]:
    if n:n.modulate.a=1.0;n.scale=n.get_meta("rest_scale");n.position=n.get_meta("rest_position");n.rotation=0.0
static func unfold(world:Node,event:Dictionary,tween:Tween)->void:
 var floor=sprite(world.get_node("FloorDetails"),event.id,"floor",event)
 var relief=sprite(world.get_node("Objects"),event.id,"relief",event)
 # A. Geometry hangs above the floor; darkness pools, and other relations
 # displace only local shadows/material. No screen-wide distortion.
 var fx_name={"astral":"astral","dark":"dark_absorption","pattern":"gravity","threshold":"displacement","displaced":"detached_shadow","convergence":"astral"}.get(event.domain,"")
 var fx_path="res://assets/vitality/"+str(fx_name)+".webp"
 if not str(fx_name).is_empty() and ResourceLoader.exists(fx_path):
  var effect=Sprite2D.new();effect.name="Interference_fx_"+event.id;effect.texture=load(fx_path);effect.hframes=6;effect.vframes=4;effect.scale=Vector2(.52,.46);effect.position=anchor(event)-Vector2(0,17);effect.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;effect.modulate.a=.65
  world.get_node("FloorDetails").add_child(effect)
  tween.tween_method(func(progress:float):
   if is_instance_valid(effect):
    effect.frame=mini(23,int(progress*24.0));effect.modulate.a=.70*sin(progress*PI)
  ,0.0,1.0,1.5)
 if event.domain=="convergence" and ResourceLoader.exists("res://assets/vitality/dark_absorption.webp"):
  var bleed=Sprite2D.new();bleed.name="Interference_fx2_"+event.id;bleed.texture=load("res://assets/vitality/dark_absorption.webp");bleed.hframes=6;bleed.vframes=4
  bleed.scale=Vector2(.57,.48);bleed.position=anchor(event)-Vector2(0,8);bleed.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  world.get_node("FloorDetails").add_child(bleed)
  tween.parallel().tween_method(func(progress:float):
   if is_instance_valid(bleed):bleed.frame=mini(23,int(progress*24.0));bleed.modulate.a=.64*sin(progress*PI)
  ,0.0,1.0,1.65)
 if floor:
  floor.modulate.a=.0;floor.scale*=Vector2(.48,.90)
  tween.parallel().tween_property(floor,"modulate:a",1.0,1.2)
  tween.parallel().tween_property(floor,"scale",floor.get_meta("rest_scale"),1.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
 if relief:
  var from:Vector2=relief.position
  relief.modulate.a=0.0;relief.position=from+Vector2(-8,-13) if event.domain=="astral" else from+Vector2(0,-4)
  relief.rotation=.23 if event.domain=="astral" else -.07
  tween.parallel().tween_property(relief,"position",from,1.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
  tween.parallel().tween_property(relief,"rotation",0.0,1.4)
  tween.parallel().tween_property(relief,"modulate:a",1.0,1.3)
