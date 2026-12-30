extends RefCounted
# The existing committed INT-04 ledger alone determines the real motel desk.
# No extra authoritative save, object collision change, damage to the register,
# or remote reception callback is introduced.
const DIR="res://assets/materialis-iii/"
static func admitted(state)->bool:
 return state.g.map=="motel" and state.g.interference.committed.has("INT-04")
static func desk(world:Node)->Sprite2D:return world.get_node_or_null("Objects/Obstacle_0") as Sprite2D
static func near_desk(state)->bool:
 if not admitted(state):return false
 var p=state.position()
 return p.y in [2,4] and p.x in [3,4,5]
static func patch(world:Node)->Sprite2D:
 var floor=world.get_node("FloorDetails")
 var art=floor.get_node_or_null("MaterialisRainDeskPatch") as Sprite2D
 if art:return art
 if not ResourceLoader.exists(DIR+"desk-damp-floor.webp"):return null
 art=Sprite2D.new();art.name="MaterialisRainDeskPatch";art.texture=load(DIR+"desk-damp-floor.webp")
 art.position=desk(world).position+Vector2(0,3);art.scale=Vector2(70,24)/art.texture.get_size();art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;art.modulate.a=.58;floor.add_child(art);return art
static func terminal_admitted(state)->bool:
 return state.g.map=="reception" and state.g.interference.committed.has("INT-09")
static func terminal(world:Node)->Sprite2D:return world.get_node_or_null("Objects/Obstacle_1") as Sprite2D
static func settle_terminal(world:Node):
 var n=terminal(world)
 if not is_instance_valid(n) or not ResourceLoader.exists(DIR+"terminal-astral.webp"):return
 n.frame=0;n.hframes=1;n.vframes=1;n.texture=load(DIR+"terminal-astral.webp");n.set_meta("materialis_damage","astral")
 var monitor=n.get_node_or_null("Vitality_monitor")
 if monitor:monitor.hide()
static func restore(world:Node,state,active_id:String=""):
 if terminal_admitted(state) and active_id!="INT-09":settle_terminal(world)
 if not admitted(state) or active_id=="INT-04":return
 var d=desk(world)
 if not is_instance_valid(d) or not ResourceLoader.exists(DIR+"desk-damp.webp"):return
 d.frame=0;d.hframes=1;d.vframes=1;d.texture=load(DIR+"desk-damp.webp")
 d.set_meta("materialis_damage","damp")
 var art=patch(world)
 if art:art.modulate.a=.58
static func unfold(world:Node,state,tween:Tween):
 if not admitted(state):return
 var d=desk(world)
 if not is_instance_valid(d) or not ResourceLoader.exists(DIR+"desk-damp-motion.webp"):return
 d.texture=load(DIR+"desk-damp-motion.webp");d.hframes=6;d.vframes=4;d.frame=0
 var art=patch(world)
 if art:art.modulate.a=0.0;tween.parallel().tween_property(art,"modulate:a",.58,1.5)
 tween.parallel().tween_method(func(t:float):
  if is_instance_valid(d):d.frame=mini(23,int(t*24))
 ,0.0,1.0,1.5)


static func unfold_terminal(world:Node,state,tween:Tween):
 if not terminal_admitted(state):return
 var n=terminal(world)
 if not is_instance_valid(n) or not ResourceLoader.exists(DIR+"terminal-astral-motion.webp"):return
 var monitor=n.get_node_or_null("Vitality_monitor")
 if monitor:monitor.hide()
 n.texture=load(DIR+"terminal-astral-motion.webp");n.hframes=6;n.vframes=4;n.frame=0
 tween.parallel().tween_method(func(t:float):
  if is_instance_valid(n):n.frame=mini(23,int(t*24))
 ,0.0,1.0,1.5)
