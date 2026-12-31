extends RefCounted
# Physical aftermath of the two actual Alder Basin witnesses. These are
# visually displaced pieces of the observed address/habitat, never extra clues.
const ROOT="res://assets/world/dressing/"
const CONFIG={
 "INT-07":[["alder-address-mailbox","AlderDuplicatePost",Vector2(22*24+12,6*24+21),Vector2(19*24+12,8*24+21),28],["alder-foundation","AlderResidualFoundation",Vector2(23*24,7*24),Vector2(20*24,8*24),66]],
 "INT-08":[["forest-fallen-cedar","AlderDisplacedRoot",Vector2(19*24,13*24+18),Vector2(18*24,14*24+19),57],["forest-fungal-stump","AlderSecondEdge",Vector2(20*24+12,12*24+21),Vector2(19*24+12,12*24+19),42]]
}
static func texture(k:String)->Texture2D:
 for p in [ROOT+k+".png", "res://assets/world/"+k+".png"]:
  if ResourceLoader.exists(p):return load(p)
 return null
static func items(world:Node,id:String)->Array:
 var out=[]
 for r in CONFIG.get(id,[]):
  var parent=world.get_node("Objects")
  var n=parent.get_node_or_null(str(r[1])) as Sprite2D
  if not n:
   var t=texture(str(r[0]))
   if t==null:continue
   n=Sprite2D.new();n.name=r[1];n.texture=t;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;n.position=r[3]
   n.scale=Vector2.ONE*float(r[4])/t.get_width();n.offset=Vector2(0,-t.get_height()*.5);parent.add_child(n)
  out.append([n,r])
 return out
static func restore(world:Node,state,active_id:String=""):
 var id="INT-07" if state.g.map=="alder_town" else "INT-08" if state.g.map=="alder_habitat" else ""
 if id.is_empty() or not state.g.interference.committed.has(id):return
 for pair in items(world,id):
  var n=pair[0]
  if id!=active_id:n.position=pair[1][3];n.modulate.a=1.0;n.rotation=0.0
static func unfold(world:Node,id:String,tween:Tween):
 if not CONFIG.has(id):return
 for pair in items(world,id):
  var n:Sprite2D=pair[0];var r=pair[1]
  n.position=r[2];n.modulate.a=0.0;n.rotation=.13
  tween.parallel().tween_property(n,"position",r[3],1.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
  tween.parallel().tween_property(n,"rotation",0.0,1.7)
  tween.parallel().tween_property(n,"modulate:a",1.0,1.65)
