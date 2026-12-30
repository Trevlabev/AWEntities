extends RefCounted
# Native training-record cutaway assembled from the same canonical environmental
# and articulated actor artwork used in actual gameplay. Presentation only.
const Actors=preload("res://scripts/KinesisActorBank.gd")
static func plate(parent:Control,name:String,path:String,at:Vector2,extent:Vector2,cover:bool=false)->TextureRect:
 var item=TextureRect.new();item.name=name;item.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 item.texture=load(path) as Texture2D if ResourceLoader.exists(path) else null
 item.position=at;item.size=extent;item.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 item.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;item.mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(item)
 return item
static func block(parent:Control,at:Vector2,extent:Vector2,color:Color):
 var r=ColorRect.new();r.position=at;r.size=extent;r.color=color;r.mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(r)
static func title(parent:Control,caption:String,at:Vector2,extent:Vector2,color:Color,align:=HORIZONTAL_ALIGNMENT_LEFT):
 var l=Label.new();l.text=caption;l.position=at;l.size=extent;l.horizontal_alignment=align
 l.add_theme_font_size_override("font_size",10);l.add_theme_color_override("font_color",color);l.mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(l)
static func actor(parent:Control,role:String,origin:Vector2,destination:Vector2,speaking:bool,reduced:bool)->TextureRect:
 var sprite=TextureRect.new();sprite.name="Recorded_"+role;sprite.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;sprite.size=Vector2(49,64)
 sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;sprite.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;sprite.mouse_filter=Control.MOUSE_FILTER_IGNORE
 sprite.position=destination if reduced else origin;parent.add_child(sprite);sprite.set_meta("RecordedActor",role)
 var action="talk" if speaking else "idle"
 var direction="right" if destination.x>=origin.x else "left"
 sprite.texture=Actors.npc_frame(role,action,0.0,reduced)
 if reduced:return sprite
 if origin.distance_to(destination)>0.1:
  var motion=sprite.create_tween()
  motion.tween_method(func(t:float):
   if is_instance_valid(sprite):
    sprite.position=origin.lerp(destination,t)
    var frame=Actors.npc_walk_frame(role,direction,origin.distance_to(sprite.position),false)
    if frame!=null:sprite.texture=frame
  ,0.0,1.0,.72)
  motion.tween_callback(func():if is_instance_valid(sprite):perform(sprite,role,action))
 else:perform(sprite,role,action)
 return sprite
static func perform(sprite:TextureRect,role:String,action:String):
 if not is_instance_valid(sprite):return
 var elapsed=0.0
 var cycle=maxf(.8,Actors.npc_cycle_seconds(role,action))
 var tween=sprite.create_tween().set_loops()
 tween.tween_method(func(t:float):
  if is_instance_valid(sprite):
   var frame=Actors.npc_frame(role,action,t,false)
   if frame!=null:sprite.texture=frame
 ,elapsed,cycle,cycle)
static func stage(owner:Control,phase:String,reduced:bool):
 var screen=Control.new();screen.name="TrainingRecordCutaway";screen.size=Vector2(480,142);screen.clip_contents=true;screen.mouse_filter=Control.MOUSE_FILTER_IGNORE;owner.add_child(screen)
 block(screen,Vector2.ZERO,screen.size,Color("#142127"))
 plate(screen,"RecordedFloor","res://assets/world/dressing/finish-orientation.webp",Vector2.ZERO,screen.size,true)
 for i in range(3):
  plate(screen,"RecordedWall"+str(i),"res://assets/world/dressing/finish-bureau-wall.png",Vector2(i*160,-8),Vector2(160,60),true)
 plate(screen,"RecordedSeat","res://assets/world/dressing/finish-waiting-bench.png",Vector2(166,37),Vector2(148,80))
 plate(screen,"RecordedDesk","res://assets/world/dressing/june-workstation.png",Vector2(340,39),Vector2(90,78))
 var j=actor(screen,"june",Vector2(213,56) if phase=="june" else Vector2(253,56),Vector2(253,56),phase=="june",reduced)
 var r=actor(screen,"rhea",Vector2(153,56) if phase=="rhea" else Vector2(193,56),Vector2(193,56),phase=="rhea",reduced)
 j.set_meta("RecordingPhase",phase);r.set_meta("RecordingPhase",phase)
 block(screen,Vector2.ZERO,Vector2(480,20),Color("#111c22ef"))
 title(screen,"DIRECTORATE TRAINING RECORD",Vector2(12,3),Vector2(300,18),Color("#e1d6bc"))
 title(screen,"YESTERDAY",Vector2(346,3),Vector2(122,17),Color("#d0b677"),HORIZONTAL_ALIGNMENT_RIGHT)
 block(screen,Vector2(0,138),Vector2(480,4),Color("#10191c"))
 if not reduced:screen.modulate.a=.0;screen.create_tween().tween_property(screen,"modulate:a",1.0,.18)
