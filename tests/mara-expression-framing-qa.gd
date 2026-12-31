extends SceneTree
const Motion=preload("res://scripts/synthesis/PersonaMotion.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,label:String):
 checks+=1
 if ok:print("PASS ",label)
 else:failures+=1;push_error(label)
func run():
 var parent=Control.new();root.add_child(parent)
 for e in ["concern","relieved","focused"]:
  var path="res://assets/cinematic/portraits/expressions/mara-"+e+".webp"
  var base=load(path) as Texture2D
  var t=TextureRect.new();t.texture=base;parent.add_child(t)
  Motion.frame_static(t)
  ck(t.texture is AtlasTexture and t.texture.atlas==base and t.texture.region==Rect2(25,0,350,350),"only defective expression framed against original "+e)
  ck(t.get_meta("AuthoredPortraitSource","")==path,"original art identity preserved "+e)
  var line=Label.new();line.text="Mara tests a line";parent.add_child(line)
  var motion=Motion.attach(t,"mara",false,"res://assets/synthesis/persona",line)
  ck(motion!=null,"authored expression animation still attached "+e)
  if motion!=null:
   for n in [0,5,16,31]:
    line.visible_ratio=1.0;motion.seek(float(n)/12+.001)
    ck(t.texture.get_size()==Vector2(224,224) and t.get_meta("PortraitFrame",-1)==n,"isolated corrected idle frame "+e+" "+str(n))
   line.visible_ratio=.25;motion.seek(.01)
   ck(t.texture.get_size()==Vector2(224,224) and t.get_meta("PortraitSpeaking",false),"still uses separate speaking frame "+e)
   motion.set_reduced(true)
   ck(t.texture is AtlasTexture and t.texture.region==Rect2(25,0,350,350),"reduced motion has same clean authored frame "+e)
   motion.set_reduced(false)
   ck(t.texture.get_size()==Vector2(224,224),"full animation resumes cleanly "+e)
 var neutral=TextureRect.new();neutral.texture=load("res://assets/cinematic/portraits/mara.webp");parent.add_child(neutral)
 var original=neutral.texture;Motion.frame_static(neutral)
 ck(neutral.texture==original,"good neutral portrait untouched")
 var e=Motion.attach(neutral,"mara",false);ck(e!=null and neutral.texture.get_size()==Vector2(256,256),"good neutral animation unchanged")
 parent.queue_free();await process_frame
 print("MARA EXPRESSION FRAMING ",checks," checks / ",failures," failures")
 quit(int(failures>0))
