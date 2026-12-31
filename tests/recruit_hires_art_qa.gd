extends SceneTree
const Art=preload("res://scripts/RecruitAppearance.gd")
var failures=0
func ck(ok:bool,msg:String):
 if not ok:failures+=1;push_error("FAIL "+msg)
 else:print("PASS "+msg)
func _initialize():call_deferred("run")
func run():
 for i in range(8):
  var p=Art.default();p.base=i
  for dir in Art.DIRECTIONS:
   var frames=[]
   for frame in range(4):
    var t=Art.sprite_texture(p,dir,frame)
    if t==null:ck(false,"texture missing");continue
    ck(t.get_size()==Vector2(128,192),"native 128x192 "+str(i)+"/"+dir+"/"+str(frame))
    var im=t.get_image();ck(im.get_used_rect().size.y>=150 and im.get_used_rect().size.y<=168,"actual full-body sprite")
    frames.append(im.get_data())
    if i==0:
     var original=load("res://assets/sprites/agent-walk-"+dir+"-"+str(frame)+".png").get_image()
     ck(im.get_data()!=original.get_data(),"painted default deliberately supersedes preserved legacy frame "+dir+"/"+str(frame))
   ck(frames[0]!=frames[1] and frames[1]!=frames[2],"distinct animation frames "+str(i)+"/"+dir)
  for suffix in ["-mask.png","-details.png","-accessory-1.png","-accessory-2.png","-accessory-3.png","-accessory-4.png"]:
   ck(Art.art_texture(Art.art_path(p,false)+suffix).get_size()==Vector2(512,768),"full-resolution customization layer "+str(i)+suffix)
 quit(1 if failures else 0)
