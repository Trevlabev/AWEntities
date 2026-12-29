extends Sprite2D
# Presentation-only: frame selection driven by the existing committed impact tween.
const Cell=192
const Frames=20
func configure(affinity:String,reduced:bool)->bool:
 var path="res://assets/encounter/kinesis-affinities/"+affinity.to_lower()+".webp"
 if not ResourceLoader.exists(path):return false
 var tex=load(path)
 if not tex is Texture2D or tex.get_width()!=960 or tex.get_height()!=768:return false
 texture=tex;name="KinesisAffinityImpact";region_enabled=true;region_filter_clip_enabled=true
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;scale=Vector2.ONE*(110.0/Cell)
 set_meta("AffinityId",affinity);set_meta("ReducedMotion",reduced)
 set_progress(.56 if reduced else 0.0)
 return true
func set_progress(progress:float):
 var frame=11 if get_meta("ReducedMotion",false) else clampi(floori(progress*Frames),0,Frames-1)
 region_rect=Rect2((frame%5)*Cell,floori(float(frame)/5)*Cell,Cell,Cell)
