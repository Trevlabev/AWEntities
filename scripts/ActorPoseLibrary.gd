extends RefCounted
# Original pose assets; no simulation or gameplay state.
const Motion=preload("res://scripts/KinesisActorBank.gd")
const ROLES=["rhea","vale","mara","occupant","inez","cal","june","merrin","lena"]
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
		sprite.scale=Vector2.ONE*(height/208.0);sprite.offset=Vector2(0,104-200)
		sprite.set_meta("ActorMotionKey",marker)
		if not reduced and sprite.is_inside_tree():
			var tween=sprite.create_tween().set_loops() if key=="idle" or key=="talk" else sprite.create_tween()
			tween.tween_method(func(t:float):
				if not is_instance_valid(sprite):return
				var f=Motion.npc_frame(role,key,t,false)
				if f!=null:sprite.texture=f
				,0.0,.999,1.0)
			sprite.set_meta("ActorMotion",tween)
		return
	var frame=pose(role,key)
	if frame==null or not is_instance_valid(sprite):return
	sprite.texture=frame;sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale=Vector2.ONE*(height/float(frame.get_height()))
	sprite.offset=Vector2(0,-frame.get_height()*.46)
