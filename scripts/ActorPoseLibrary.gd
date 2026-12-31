extends RefCounted
# Original pose assets; no simulation or gameplay state.
const Motion=preload("res://scripts/KinesisActorBank.gd")
const ROLES=["rhea","vale","officer","mara","occupant","inez","cal","june","merrin","lena"]
const POSES=["idle","talk","step","concern"]
static func has(role:String)->bool:return role in ROLES
static func pose(role:String,key:String)->Texture2D:
	var file="res://assets/sprites/actors/"+role+"-"+("talk" if role=="lena" and key=="concern" else key)+".png"
	return load(file) if ResourceLoader.exists(file) else null
static func stop_world_motion(sprite:Sprite2D):
	if not is_instance_valid(sprite):return
	if sprite.has_meta("ActorMotion"):
		var tw=sprite.get_meta("ActorMotion")
		if tw is Tween and tw.is_valid():tw.kill()
		sprite.remove_meta("ActorMotion")
	if sprite.has_meta("ActorMotionKey"):sprite.remove_meta("ActorMotionKey")
static func set_world_pose(sprite:Sprite2D,role:String,key:String,height:float=38.0,reduced:bool=true):
	if not is_instance_valid(sprite):return
	var marker=role+"/"+key+"/"+str(reduced)
	if sprite.get_meta("ActorMotionKey","")==marker:return
	stop_world_motion(sprite)
	var atlas=Motion.npc_frame(role,key,0.0,reduced)
	if atlas!=null:
		sprite.texture=atlas;sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		var art_height=192.0 if role=="merrin" else 180.0 if role=="lena" else 176.0
		var soles=199.0 if role=="merrin" else 194.0 if role=="lena" else 191.0
		sprite.scale=Vector2.ONE*(height/art_height);sprite.offset=Vector2(0,104-soles)
		sprite.set_meta("ActorMotionKey",marker)
		if not reduced and sprite.is_inside_tree():
			var tween=sprite.create_tween().set_loops() if key=="idle" or key=="talk" else sprite.create_tween()
			var cycle=Motion.npc_cycle_seconds(role,key)
			tween.tween_method(func(t:float):
				if not is_instance_valid(sprite):return
				var f=Motion.npc_frame(role,key,t,false)
				if f!=null and sprite.texture!=f:sprite.texture=f
				,0.0,maxf(0.01,cycle-.001),cycle)
			sprite.set_meta("ActorMotion",tween)
		return
	var frame=pose(role,key)
	if frame==null or not is_instance_valid(sprite):return
	sprite.texture=frame;sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	fit_static_world(sprite,height)
# Normalize visible silhouettes, not the padded image rectangle. Foot anchors
# stay at the authoritative world position and never modify movement/collision.
static var bounds_cache:Dictionary={}
static func visible_bounds(tex:Texture2D)->Rect2:
	if tex==null:return Rect2()
	var id=tex.get_instance_id()
	if not bounds_cache.has(id):
		var im=tex.get_image()
		var bounds=Rect2(im.get_used_rect()) if im!=null and not im.is_empty() else Rect2(Vector2.ZERO,tex.get_size())
		if bounds.size.y<=0:bounds=Rect2(Vector2.ZERO,tex.get_size())
		if bounds_cache.size()>512:bounds_cache.clear()
		bounds_cache[id]=bounds
	return bounds_cache[id]
static func fit_static_world(sprite:Sprite2D,height:float=36.0):
	if sprite.texture==null:return
	var bounds=visible_bounds(sprite.texture)
	if bounds.size.y<=0:return
	sprite.scale=Vector2.ONE*(height/bounds.size.y)
	sprite.offset=sprite.texture.get_size()*.5-Vector2(bounds.get_center().x,bounds.end.y)

# Caller supplies the exact scene path; movement itself remains in the staged
# scene. A planted sole is kept at its path anchor in every keyframe.
static func set_world_walk(sprite:Sprite2D,role:String,travel:Vector2,distance:float,height:float=38.0,reduced:bool=false):
	if not is_instance_valid(sprite):return
	if reduced:
		set_world_pose(sprite,role,"idle",height,true);return
	var direction="right" if travel.x>=0.0 else "left"
	if absf(travel.y)>absf(travel.x):direction="down" if travel.y>=0.0 else "up"
	var marker=role+"/walk/"+direction
	if sprite.get_meta("ActorMotionKey","")!=marker:
		stop_world_motion(sprite);sprite.set_meta("ActorMotionKey",marker)
	var frame=Motion.npc_walk_frame(role,direction,distance,false)
	if frame==null:return
	sprite.texture=frame;sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var art_height=192.0 if role=="merrin" else 180.0 if role=="lena" else 176.0
	var soles=199.0 if role=="merrin" else 194.0 if role=="lena" else 191.0
	sprite.scale=Vector2.ONE*(height/art_height);sprite.offset=Vector2(0,104-soles)
	sprite.set_meta("ActorWalkDirection",direction);sprite.set_meta("ActorWalkDistance",distance)
