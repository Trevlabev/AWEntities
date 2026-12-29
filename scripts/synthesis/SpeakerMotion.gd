extends Node
# A presentation-only speaker sprite consumes the same reveal timing as the
# dialogue portrait. Customized recruit masks are never replaced by default art.
const Actors=preload("res://scripts/KinesisActorBank.gd")
const Appearance=preload("res://scripts/RecruitAppearance.gd")
var icon:TextureRect
var speech:Label
var role=""
var expression="talk"
var profile:Dictionary={}
var elapsed=0.0
var active_action=""
var frame_index=-1
var reduced=false
static func attach(target:TextureRect,line:Label,speaker:String,pose:String,custom:Dictionary,reduce:bool)->Node:
 if not is_instance_valid(target) or not is_instance_valid(line):return null
 if speaker!="recruit" and Actors.npc_frame(speaker,pose,0.0,true)==null:return null
 if speaker=="recruit" and not Appearance.valid(custom):return null
 var n=load("res://scripts/synthesis/SpeakerMotion.gd").new()
 target.add_child(n);n.icon=target;n.speech=line;n.role=speaker;n.expression=pose;n.profile=custom.duplicate(true);n.reduced=reduce
 n.update_motion(0.0);n.set_process(not reduce);return n
func _process(delta:float):
 update_motion(delta)
func update_motion(delta:float):
 if not is_instance_valid(icon) or not is_instance_valid(speech):return
 var speaking=speech.visible_ratio<1.0
 var action=("interact" if speaking else "idle") if role=="recruit" else (expression if speaking else "idle")
 if reduced:action="idle" if role=="recruit" else expression
 if action!=active_action:
  active_action=action;elapsed=0.0;frame_index=-1
  if role=="recruit":
   var mat=Appearance.motion_material(profile,action)
   if mat==null:return
   icon.material=mat
  icon.set_meta("SpeakerAction",action)
 elapsed+=delta
 if role=="recruit":
  var i=Actors.recruit_index(int(profile.base),action,elapsed,reduced)
  if i==frame_index:return
  var t=Actors.recruit_frame(int(profile.base),"down",action,i)
  if t!=null:icon.texture=t;frame_index=i;icon.set_meta("SpeakerFrame",i)
 else:
  var record=Actors.data().get("npc",{}).get(role,{}).get(action,{})
  if record.is_empty():return
  var i=0 if reduced else maxi(0,floori(elapsed*float(record.fps)))
  i=i%8 if record.loop else mini(i,7)
  if i==frame_index:return
  var t=Actors.npc_frame(role,action,elapsed,reduced)
  if t!=null:icon.texture=t;frame_index=i;icon.set_meta("SpeakerFrame",i)
 icon.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
