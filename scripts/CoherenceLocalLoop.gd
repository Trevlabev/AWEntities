extends Sprite2D
# Camera-local presentation; no gameplay or collision authority.
var reduced:=false
var elapsed:=0.0
var on_screen:=false
var fps:=10.0
var phase:=0
func configure(key:String,extent:float,low_motion:bool)->bool:
 var path="res://assets/coherence-wave1/loops/"+key+".webp"
 if not ResourceLoader.exists(path):return false
 texture=load(path) as Texture2D
 if texture==null or texture.get_size()!=Vector2(768,384):return false
 hframes=6;vframes=4
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 scale=Vector2.ONE*(extent/128.0)
 reduced=low_motion;phase=posmod(key.hash(),24);frame=phase
 var notifier=VisibleOnScreenNotifier2D.new()
 notifier.rect=Rect2(-64,-48,128,96)
 notifier.screen_entered.connect(func():on_screen=true;sync())
 notifier.screen_exited.connect(func():on_screen=false;sync())
 add_child(notifier);visibility_changed.connect(sync);sync()
 return true
func _ready():sync()
func set_reduced(value:bool):
 reduced=value;sync()
func sync():
 set_process(on_screen and is_visible_in_tree() and not reduced)
 if reduced:frame=phase
func _process(delta:float):
 elapsed=fmod(elapsed+delta,24.0/fps)
 var next=posmod(floori(elapsed*fps)+phase,24)
 if next!=frame:frame=next
