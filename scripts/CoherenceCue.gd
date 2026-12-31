extends Sprite2D
# One externally driven cue. Parent owns timing, cancellation and lifetime.
var still:=false
func configure(id:String,reduced:bool)->bool:
 visible=false
 texture=null
 if not id.is_valid_identifier():return false
 var path="res://assets/coherence-wave1/motion/"+id.to_lower()+".webp"
 if not ResourceLoader.exists(path):return false
 texture=load(path) as Texture2D
 if texture==null or texture.get_size()!=Vector2(960,768):return false
 still=reduced
 region_enabled=true
 region_filter_clip_enabled=true
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 scale=Vector2.ONE*(110.0/192.0)
 set_progress(0)
 return true
func set_progress(p:float):
 visible=texture!=null and p>=0 and p<1
 var f=11 if still else clampi(floori(p*20),0,19)
 region_rect=Rect2(f%5*192,floori(f/5.0)*192,192,192)
