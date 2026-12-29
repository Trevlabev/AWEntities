extends RefCounted
# Original pose assets; no simulation or gameplay state.
const ROLES=["rhea","vale","mara","occupant","inez","cal","june","merrin","lena"]
const POSES=["idle","talk","step","concern"]
static func has(role:String)->bool:return role in ROLES
static func pose(role:String,key:String)->Texture2D:
	var file="res://assets/sprites/actors/"+role+"-"+("talk" if role=="lena" and key=="concern" else key)+".png"
	return load(file) if ResourceLoader.exists(file) else null
static func set_world_pose(sprite:Sprite2D,role:String,key:String,height:float=38.0):
	var frame=pose(role,key)
	if frame==null or not is_instance_valid(sprite):return
	sprite.texture=frame;sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale=Vector2.ONE*(height/float(frame.get_height()))
	sprite.offset=Vector2(0,-frame.get_height()*.46)
