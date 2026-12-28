extends Node2D
# Reflect committed route and case truth, no independent gameplay authority.
const Contract=preload("res://scripts/LastCall.gd")
var state
var world:Node2D
var reduced=false
var elapsed=0.0
var shown_route=""
var shown_outcome=""
var bridge_nodes:Dictionary={}
func configure(s,w:Node2D,reduce:bool):
 name="LastCallField";state=s;world=w;reduced=reduce;z_index=0
 if state.g.map==Contract.GORGE:
  var deck=load("res://assets/world/dressing/routework-bridge.png") as Texture2D
  for mode in Contract.CELL_ROUTES:
   var cells=Contract.CELL_ROUTES[mode]
   var sprite=Sprite2D.new();sprite.name="Crossing_"+mode;sprite.texture=deck;sprite.centered=false
   sprite.position=Vector2(cells[0])*24;sprite.scale=Vector2(24.0/deck.get_width(),72.0/deck.get_height());sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;add_child(sprite);bridge_nodes[mode]=sprite
 refresh()
func set_reduced(v:bool):reduced=v;queue_redraw()
func refresh():
 if state==null:return
 var r=state.g.lastCall
 if state.g.map==Contract.GORGE:
  for mode in bridge_nodes:
   var active=r.route==mode;bridge_nodes[mode].modulate=Color.WHITE if active else Color("#85c2d33c")
  if world.has_node("CollisionFromReference"):
   for box in world.get_node("CollisionFromReference").get_children():
    if not box is CollisionShape2D:continue
    var q=Vector2i(floori(box.position.x/24),floori(box.position.y/24))
    for mode in Contract.CELL_ROUTES:
     if Contract.CELL_ROUTES[mode].has(q):box.set_deferred("disabled",r.route==mode)
 if state.g.map==Contract.VAULT:
  for id in ["lastcall-carrier","lastcall-record"]:
   var node=world.get_node_or_null("Objects/Point_"+id)
   if node:node.visible=state.point_available(id)
   var marker=world.get_node_or_null("Objects/Marker_"+id)
   if marker:marker.visible=state.point_available(id)
 queue_redraw()
func _process(dt):
 if not reduced:elapsed+=dt
 var r=state.g.lastCall
 if shown_route!=str(r.route) or shown_outcome!=str(r.outcome):
  shown_route=str(r.route);shown_outcome=str(r.outcome);refresh()
 queue_redraw()
func _draw():
 if state==null:return
 var r=state.g.lastCall
 if state.g.map==Contract.GORGE:
  for i in range(2):
   var mode=["ground","echo"][i];var at=Vector2([8,21][i]*24+12,12*24+8)
   var light=Color("#9ddcc4") if r.route==mode else Color("#b3825d") if r.route==null else Color("#586d72")
   draw_circle(at,5,Color(light.r,light.g,light.b,.16),true,-1,true)
   draw_circle(at,2.4,light,true,-1,true)
 else:
  var at=Vector2(13*24+12,5*24+15)
  var tint=Color("#a2dacc") if r.outcome!=null else Color("#dab57f")
  var phase=.5 if reduced else fposmod(elapsed*.55,1.0)
  for i in range(3):
   var rad=17+i*11+phase*6
   var alpha=.28 if r.outcome!=null else .65*(1.0-phase)
   draw_set_transform(at,0,Vector2(1,.48));draw_arc(Vector2.ZERO,rad,0,TAU,52,Color(tint.r,tint.g,tint.b,alpha),1.4,true);draw_set_transform(Vector2.ZERO)
  if r.outcome==null:draw_line(at-Vector2(0,23),at-Vector2(0,40+phase*8),Color("#e3c081b0"),1.3,true)
