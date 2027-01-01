extends SceneTree
const A=preload("res://scripts/RecruitAppearance.gd")
const OLD_LIMITS={"base":8,"skin":8,"hair":10,"eyes":7,"jacket":8,"shirt":7,"accessory":5}
var checks=0
var fails=0
func check(result:bool,message:String):
 checks+=1
 if not result:
  fails+=1;push_error(message)
func _initialize():
 call_deferred("run")
func run():
 var added=0
 for region in A.IDS:
  var options:Array=A.OPTIONS[region]
  if A.PALETTE.has(region):
   check(options.size()==A.PALETTE[region].size(),region+" aligned labels and colors")
   added+=options.size()-OLD_LIMITS[region]
  for index in range(options.size()):
   var profile=A.default()
   profile[region]=index
   var saved=JSON.parse_string(JSON.stringify(profile))
   check(A.valid(saved) and A.normalize(saved)==profile,region+" stable index "+str(index))
   if not A.PALETTE.has(region) or index<OLD_LIMITS[region]:continue
   var expected=Color(A.PALETTE[region][index])
   check(A.swatch_color(profile,region,index)==expected,region+" swatch matches target")
   var portrait=A.material(profile,true)
   var field=A.material(profile,false)
   var lift=.058 if region=="skin" else .065 if region in ["hair","jacket"] else .047 if region=="shirt" else 0.0
   check(portrait.get_shader_parameter("to_"+region)==expected,region+" portrait keeps exact color")
   check(field.get_shader_parameter("to_"+region)==expected.lightened(lift),region+" field uses same choice with authored lift")
   for motion in ["walk","talk"]:
    var animated=A.motion_material(profile,motion)
    if animated!=null:
     check(animated.get_shader_parameter("to_"+region)==field.get_shader_parameter("to_"+region),region+" "+motion+" shares field palette exactly")
 check(added==29,"29 appended color choices")
 for base in range(A.OPTIONS.base.size()):
  var profile=A.default();profile.base=base
  for region in A.PALETTE:
   var original=Color(str(A.asset_data().bases[base].portrait[region]))
   check(A.swatch_color(profile,region,0)==original,"Original updates with base: "+str(base)+"/"+region)
 var player=A.default()
 player.hair=A.OPTIONS.hair.size()
 check(not A.valid(player),"out-of-range palette still rejected")
 for key in A.SHAPE_OPTIONS:
  for i in [1,2]:
   var shaped=A.default();shaped[key]=i
   check(A.valid(shaped) and A.normalize(shaped)==shaped,key+" new ID roundtrip")
   var param={"face":"face_shape","volume":"hair_volume","build":"body_shape"}[key]
   check(A.material(shaped,true).get_shader_parameter(param)==i,key+" portrait uniform")
   check(A.material(shaped,false).get_shader_parameter(param)==i,key+" field uniform")
  var invalid=A.default();invalid[key]=3
  check(not A.valid(invalid),key+" rejects invalid index")
 var zero=A.default();zero["face"]=0;zero["volume"]=0;zero["build"]=0
 check(A.normalize(zero)==A.default(),"old shape-free save representation preserved")
 var full_assets=ResourceLoader.exists("res://assets/recruit/portraits/0.webp")
 if full_assets:
  check(A.motion_material(A.default(),"walk")!=null,"full project has walk mask")
  check(A.motion_material(A.default(),"interact")!=null,"full project has authored interaction/speaking mask")
 else:print("Motion sheet comparisons skipped: this checkout omits binary art.")
 print("RECRUIT PALETTE: ",checks," checks / ",fails," failures")
 quit(1 if fails else 0)
