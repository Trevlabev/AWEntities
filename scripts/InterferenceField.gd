extends RefCounted
const Ledger=preload("res://scripts/Interference.gd")
# MATERIALIS III: authored local residue layers, never new collisions or clues.
# Each entry is [asset, world offset, world extent, opacity, rotation]. The
# central incident remains the original Interference ledger-owned object.
const MATERIALIS_DIR="res://assets/materialis-iii/residues/"
const MATERIALIS_RECIPES={
 "INT-01":[["directorate_fracture_patch",Vector2(7,-11),Vector2(76,42),.78,0.0],["basalt_0",Vector2(27,-3),Vector2(10,7),.80,.12]],
 "INT-02":[["station_damp_patch",Vector2(6,-9),Vector2(73,44),.74,0.0],["paper_0",Vector2(-24,-5),Vector2(8,6),.80,.15]],
 "INT-03":[["twelve_pines_fracture_patch",Vector2(-3,-12),Vector2(65,37),.82,0.0],["timber_0",Vector2(19,-6),Vector2(11,8),.88,-.12]],
 "INT-04":[["station_damp_patch",Vector2(0,-11),Vector2(72,43),.70,.04]],
 "INT-05":[["astral_fracture_patch",Vector2(-4,-10),Vector2(70,43),.72,.08],["brass_0",Vector2(21,-4),Vector2(7,6),.78,.10]],
 "INT-07":[["twelve_pines_fracture_patch",Vector2(2,-12),Vector2(66,41),.72,0.0],["glass_0",Vector2(-18,-2),Vector2(8,5),.70,.20]],
 "INT-08":[["orchard_damp_patch",Vector2(-15,-12),Vector2(57,41),.78,-.05],["orchard_fracture_patch",Vector2(17,-12),Vector2(55,39),.74,.05]],
 "INT-10":[["astral_fracture_patch",Vector2(4,2),Vector2(68,29),.82,0.0],["station_damp_patch",Vector2(1,2),Vector2(58,25),.84,.02],["directorate_fracture_patch",Vector2(1,2),Vector2(67,29),.83,-.03]],
 "INT-11":[["orchard_damp_patch",Vector2(-9,-11),Vector2(69,40),.80,0.0],["station_damp_patch",Vector2(13,-9),Vector2(55,35),.79,.10]],
 "INT-12":[["station_fracture_patch",Vector2(5,-10),Vector2(70,43),.87,0.0],["basalt_0",Vector2(-23,-5),Vector2(11,7),.84,-.1],["basalt_1",Vector2(25,2),Vector2(9,6),.76,.17]],
 "INT-13":[["station_fracture_patch",Vector2(0,9),Vector2(54,28),.72,0.0],["brass_0",Vector2(-16,10),Vector2(8,6),.78,0.0]]
}
static func materialis_layers(world:Node,e:Dictionary)->Array:
 var result:Array=[]
 if not MATERIALIS_RECIPES.has(e.id):return result
 var parent=world.get_node("FloorDetails")
 var recipes:Array=MATERIALIS_RECIPES[e.id]
 for i in range(recipes.size()):
  var r:Array=recipes[i];var key="MaterialisResidue_"+e.id+"_"+str(i)
  var n=parent.get_node_or_null(key) as Sprite2D
  if n==null:
   var path=MATERIALIS_DIR+str(r[0])+".webp"
   if not ResourceLoader.exists(path):continue
   n=Sprite2D.new();n.name=key;n.texture=load(path);n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
   var origin=anchor(e)
   if e.id=="INT-10":
    var bank=world.get_node_or_null("Objects/"+["Obstacle_0","Obstacle_2","Obstacle_1"][i]) as Sprite2D
    if bank!=null:origin=bank.position
   n.position=origin+r[1];n.scale=r[2]/n.texture.get_size();n.rotation=float(r[4]);n.set_meta("rest_scale",n.scale);n.set_meta("rest_alpha",float(r[3]))
   parent.add_child(n)
  result.append(n)
 return result
static func settle_materialis(world:Node,e:Dictionary):
 for n in materialis_layers(world,e):
  n.scale=n.get_meta("rest_scale");n.modulate.a=n.get_meta("rest_alpha")
static func unfold_materialis(world:Node,e:Dictionary,tween:Tween):
 var layers=materialis_layers(world,e)
 for i in range(layers.size()):
  var n:Sprite2D=layers[i];var delay=[.42,2.67,4.92][i] if e.id=="INT-10" else minf(.10*i,.45)
  n.modulate.a=0.0;n.scale=Vector2(n.get_meta("rest_scale"))*.66
  tween.parallel().tween_property(n,"modulate:a",float(n.get_meta("rest_alpha")),1.15).set_delay(delay)
  tween.parallel().tween_property(n,"scale",Vector2(n.get_meta("rest_scale")),1.30).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

static func anchor(event:Dictionary)->Vector2:
 var v=Ledger.center(event);return Vector2(v.x*24+12,v.y*24+24)
static func sprite(parent:Node,id:String,kind:String,event:Dictionary)->Sprite2D:
 # Operations' actual three substituted banks carry their own localized
 # surface changes. Do not overlay the unrelated giant symbolic relief in
 # the middle of the room; preserve original asset files for production.
 if id=="INT-10" or (id in ["INT-01","INT-02","INT-05"] and kind=="relief"):return null
 var name="Interference_"+kind+"_"+id
 var n=parent.get_node_or_null(name) as Sprite2D
 if n:return n
 var path="res://assets/interference/"+id.to_lower()+"-"+kind+".webp"
 if not ResourceLoader.exists(path):return null
 n=Sprite2D.new();n.name=name;n.texture=load(path);n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var target=49.0 if kind=="floor" else 38.0
 if event.id=="INT-10":target=72.0 if kind=="floor" else 55.0
 if event.id=="INT-11" and kind=="relief":target=20.0
 n.scale=Vector2.ONE*target/maxf(n.texture.get_width(),n.texture.get_height())
 n.position=anchor(event)
 if kind=="floor":n.position.y-=11
 else:n.offset=Vector2(0,-n.texture.get_height()*.42)
 n.set_meta("rest_scale",n.scale);n.set_meta("rest_position",n.position);parent.add_child(n)
 return n
static func restore(world:Node,state,active_id:String="")->void:
 for e in Ledger.events():
  if e.map!=state.g.map or not state.g.interference.committed.has(e.id):continue
  materialis_layers(world,e)
  var floor=sprite(world.get_node("FloorDetails"),e.id,"floor",e)
  var relief=sprite(world.get_node("Objects"),e.id,"relief",e)
  if e.id!=active_id:
   settle_materialis(world,e)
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
  var effect=Sprite2D.new();effect.name="Interference_fx_"+event.id;effect.texture=load(fx_path);effect.hframes=6;effect.vframes=4;effect.scale=Vector2(.75,.60) if event.id=="INT-10" else Vector2(.52,.46);effect.position=anchor(event)-Vector2(0,17);effect.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;effect.modulate.a=.65
  world.get_node("FloorDetails").add_child(effect)
  tween.tween_method(func(progress:float):
   if is_instance_valid(effect):
    effect.frame=mini(23,int(progress*24.0));effect.modulate.a=.70*sin(progress*PI)
  ,0.0,1.0,1.5)
 if event.domain=="convergence" and ResourceLoader.exists("res://assets/vitality/dark_absorption.webp"):
  var bleed=Sprite2D.new();bleed.name="Interference_fx2_"+event.id;bleed.texture=load("res://assets/vitality/dark_absorption.webp");bleed.hframes=6;bleed.vframes=4
  bleed.scale=Vector2(.80,.62) if event.id=="INT-10" else Vector2(.57,.48);bleed.position=anchor(event)-Vector2(0,8);bleed.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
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

 unfold_materialis(world,event,tween)

