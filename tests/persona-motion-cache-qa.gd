extends SceneTree
const Motion=preload("res://scripts/synthesis/PersonaMotion.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func run():
 var p=Control.new();root.add_child(p)
 var a=TextureRect.new();a.texture=load("res://assets/cinematic/portraits/expressions/mara-concern.webp");p.add_child(a)
 var first=Motion.attach(a,"mara",false)
 ck(first!=null,"actual cropped Mara animation")
 var pixels=first.sheet_pixels
 first.seek(.61);var sample=a.texture.get_image().get_data()
 var b=TextureRect.new();b.texture=load("res://assets/cinematic/portraits/expressions/vale-concern.webp");p.add_child(b)
 var second=Motion.attach(b,"vale",false)
 ck(second!=null and Motion.sheet_cache.size()==2,"two authored expression sheets cached")
 ck(first.sheet_pixels!=second.sheet_pixels,"unrelated portraits use independent source pixels")
 var again=TextureRect.new();again.texture=load("res://assets/cinematic/portraits/expressions/mara-concern.webp");p.add_child(again)
 var repeated=Motion.attach(again,"mara",false);repeated.seek(.61)
 ck(repeated.sheet_pixels==pixels and again.texture.get_image().get_data()==sample,"same exact idle source/frame reused with no artwork change")
 ck(a.texture!=again.texture,"live frame textures remain independent")
 repeated.seek(.93);ck(a.texture.get_image().get_data()==sample,"advancing second portrait cannot change first")
 var c=TextureRect.new();c.texture=load("res://assets/cinematic/portraits/expressions/rhea-concern.webp");p.add_child(c)
 var third=Motion.attach(c,"rhea",false)
 ck(third!=null and Motion.sheet_cache.size()==2 and Motion.sheet_lru.size()==2,"third resource evicts least-recent sheet")
 ck(not Motion.sheet_cache.has("res://assets/synthesis/persona/expressions/vale-concern-life.webp"),"correct least-recent sheet evicted")
 ck(is_instance_valid(second) and second.sheet_pixels!=null,"active portrait remains valid after its cache entry evicts")
 second.seek(.4);ck(b.get_meta("PortraitFrame",-1)==4,"evicted live portrait still advances")
 var d=TextureRect.new();d.texture=load("res://assets/cinematic/portraits/expressions/mara-focused.webp");p.add_child(d)
 var no_motion=Motion.attach(d,"mara",true)
 ck(no_motion==null and Motion.sheet_cache.size()==2 and d.texture is AtlasTexture,"reduced motion creates no new decoded sheet")
 p.queue_free();await process_frame
 print("PERSONA MOTION CACHE ",checks," checks / ",failures," failures");quit(int(failures>0))
