extends Node2D
## Presentation-only, location-owned layer. Each anchor is tied to actual
## existing scenery. No global distortion; no game-state or randomness.
var app:Node
var reduced=false
var tracks:Array=[]
var elapsed=0.0
func configure(main:Node,world:Node2D,map_id:String,low_motion:bool):
 app=main;reduced=low_motion;name="VitalityField"
 var obj=world.get_node("Objects")
 var scenery=world.get_node_or_null("FloorDetails/ArtDirection")
 if map_id=="reception":
  var lamp=scenery.get_node_or_null("Dressing_02") if scenery else null
  if lamp:
   var light=add_track(lamp,"fluorescent",Vector2(0,-44),Vector2(162,162),6,.32)
   if light:light.modulate=Color(1.0,.76,.45,.32)
   var dust=add_track(self,"dust",lamp.position+Vector2(0,17),Vector2(55,55),6,.58)
   if dust:dust.z_index=1
   # Existing generic dust is replaced only in this room.
   var atmo=world.get_node_or_null("LivingAtmosphere")
   if atmo:
    for n in atmo.get_children():
     if str(n.name).begins_with("Mote_"):n.hide()
  var terminal=obj.get_node_or_null("Obstacle_1") as Sprite2D
  if terminal and terminal.texture and not terminal.has_meta("materialis_damage"):
   var size=terminal.texture.get_size()
   var monitor=add_track(terminal,"monitor",terminal.offset+Vector2(0,-size.y*.17),size*Vector2(.25,.25),12,.88)
   if monitor:monitor.z_index=1
 elif map_id=="alder_habitat":
  var tree=obj.get_node_or_null("Tree_0_1")
  if tree:
   var shrub=add_track(self,"wind",tree.position+Vector2(5,-8),Vector2(34,38),8,.84)
   if shrub:shrub.z_index=0
 elif map_id=="lab":
  var desk=obj.get_node_or_null("Obstacle_0") as Sprite2D
  if desk and desk.texture:
   var paper=add_track(desk,"paper",desk.offset+Vector2(0,-desk.texture.get_height()*.22),desk.texture.get_size()*.31,8,.80,true)
   if paper:paper.hide()
 set_reduced(low_motion)
func add_track(parent:Node,name_key:String,pos:Vector2,extent:Vector2,fps:float,opacity:float,one_shot:bool=false)->Sprite2D:
 var path="res://assets/vitality/"+name_key+".webp"
 if not ResourceLoader.exists(path):return null
 var sprite=Sprite2D.new();sprite.name="Vitality_"+name_key;sprite.texture=load(path);sprite.hframes=6;sprite.vframes=4;sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;sprite.position=pos;sprite.scale=extent/128.0;sprite.modulate.a=opacity;parent.add_child(sprite)
 tracks.append({"node":sprite,"fps":fps,"shot":one_shot,"started":-1.0})
 return sprite
func cue_paper():
 if reduced:return
 for t in tracks:
  if t.shot and is_instance_valid(t.node):t.started=elapsed;t.node.show()
func set_reduced(value:bool):
 reduced=value
 for t in tracks:
  if not is_instance_valid(t.node):continue
  t.node.frame=0
  if t.shot:t.node.hide();t.started=-1.0
 set_process(not value)
func _process(delta:float):
 if reduced or not is_instance_valid(app) or app.audio_suspended:return
 elapsed+=delta
 for t in tracks:
  if not is_instance_valid(t.node):continue
  if t.shot:
   if t.started<0.0:continue
   var f=int((elapsed-t.started)*t.fps)
   if f>=24:t.node.hide();t.started=-1.0
   else:t.node.frame=f
  else:t.node.frame=int(elapsed*t.fps)%24
