extends SceneTree
var failures=0
var checks=0
func ck(v:bool,msg:String):
 checks+=1
 if not v:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 if not ResourceLoader.exists("res://scripts/KinesisActorBank.gd"):
  ck(false,"missing synchronized actor motion bank");quit(1);return
 var bank=load("res://scripts/KinesisActorBank.gd")
 var appearance=load("res://scripts/RecruitAppearance.gd")
 for b in range(8):
  var p=appearance.default();p.base=b;p.skin=3;p.hair=4;p.eyes=4;p.jacket=3;p.shirt=2;p.accessory=2
  for action in ["idle","walk","run","interact","brace","stagger","project"]:
   var mat=appearance.motion_material(p,action)
   ck(mat!=null,"all seven same-state layers admitted base "+str(b)+" "+action)
   if mat==null:continue
   for side in ["down","left","right","up"]:
    var t=bank.recruit_frame(b,side,action,0)
    var moved=bank.recruit_frame(b,side,action,5)
    ck(t!=null and moved!=null and t.region!=moved.region and t.get_size()==Vector2(160,208),"synchronized direction frame")
    if t==null:continue
    for k in ["region_mask","detail_mask","accessory_layer"]:
     var mask=mat.get_shader_parameter(k)
     ck(mask!=null and mask.get_size()==t.atlas.get_size(),"same source grid "+k)
   ck(bank.cached_sheets()<=12,"bounded live actor cache")
 for role in ["rhea","vale","mara","occupant","inez","cal","june","merrin","lena"]:
  for pose in bank.data().npc[role]:
   var t=bank.npc_frame(role,pose,0.0,false);var m=bank.npc_frame(role,pose,.6,false)
   ck(t!=null and m!=null and t.region!=m.region and t.get_size()==Vector2(160,208),"native NPC pose "+role+" "+pose)
   if t!=null:ck(bank.npc_frame(role,pose,.6,true).region==t.region,"reduced motion freezes NPC frame")
 ck(bank.npc_frame("lena","step",.6,false)==null,"unprovided pose falls back")
 print("VITALIS ",checks," checks; ",failures," failures");quit(1 if failures else 0)
