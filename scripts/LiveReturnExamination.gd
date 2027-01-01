extends "res://scripts/LiveReturnSwitch.gd"
## The same fully authored 3D switch bench, before and after direct exposure.
## Individual observations are local drafts: only a complete physical test,
## seating, or independent tether verification invokes the canonical state.
signal witness_changed(text:String)
var stage=""
var allowed:Array=[]
var switch_body:Node3D
var lamp_control:Node3D
var seat_pose:Transform3D
var lifted_pose:Transform3D
var toggle_tested=false
var optical_tested=false
var ticket_seated=false
var switch_seated=false
var stage_note=""
const BODY=9
const LAMP=10
func configure_phase(r:Dictionary,low:bool=false):
 stage=str(r.get("stage",""))
 allowed=([4,LAMP] if stage=="test" else [0,BODY] if stage=="socket" else [5,LAMP])
 var f:Array=[] if stage!="prepare" else ["inscribe","anchor","attune","seal"]
 super.configure({"relations":f},low)
func _ready():
 super._ready()
 if not ready_model:return
 switch_body=rig.find_child("CanonicalSwitchBody",true,false) as Node3D
 lamp_control=rig.find_child("Independent test lamp control",true,false) as Node3D
 if switch_body==null or lamp_control==null:
  ready_model=false;_fault("The physical switch or independent lamp control is unavailable.");return
 seat_pose=switch_body.transform
 lifted_pose=seat_pose;lifted_pose.origin+=Vector3(-.06,.48,.23)
 if stage in ["test","socket"]:switch_body.transform=lifted_pose
 parts.append(switch_body);base.append(switch_body.transform)
 parts.append(lamp_control);base.append(lamp_control.transform)
 focus_part=allowed[0]
 accessibility_name="Return Switch / "+stage+" physical examination"
 accessibility_description="Select or drag the physical object; arrow keys select components, Enter picks or operates them, and Escape cancels the draft or steps back."
 _redraw();_update_caption()
func _redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
func _note(t:String):
 stage_note=t;witness_changed.emit(t);_update_caption();_redraw()
func _update_caption():
 if not is_instance_valid(status):return
 var p=active if active>=0 else hovered if hovered>=0 else focus_part
 if stage=="test":
  status.text="Return toggle / throw lever" if p==4 else "Independent lamp / press test control"
 elif stage=="socket":
  status.text="June’s ticket / slide into reader" if p==0 else "Recovered switch / seat in socket"
 else:
  status.text="Optical collar / verify return reflection" if p==5 else "Independent lamp / verify tether"
 if is_instance_valid(witness):witness.queue_redraw()
func world_for(p:int)->Vector3:
 if p==BODY:return switch_body.global_position+Vector3(0,.33,0)
 if p==LAMP:return lamp_control.global_position+Vector3(0,.06,0)
 return super.world_for(p)
func _draw_witness():
 if not ready_model or parts.size()<11:return
 var c=Color("#f3d59a")
 for p in allowed:
  if _is_done(p):continue
  var at=point_for(p)
  witness.draw_arc(at,12,0,TAU,35,c,1.5,true)
  if p in [0,4,BODY]:
   PhysicalUI.arrow(witness,at,_target(p,at),Color("#a5e0c1"))
  else:PhysicalUI.tag(witness,at+Vector2(0,10),"PRESS",Color("#a5e0c1"))
func _nearest(pointer:Vector2)->int:
 var best=-1;var dist=INF
 for p in allowed:
  var d=PhysicalUI.hit_score(parts[p],cam,vp,size,pointer,point_for(p))
  if d<dist:dist=d;best=p
 return best
func _target(p:int,origin:Vector2)->Vector2:
 if p==BODY:
  var parent=switch_body.get_parent() as Node3D
  return screen_from_world(parent.to_global(seat_pose.origin)+Vector3(0,.33,0))
 return super._target(p,origin)
func _is_done(p:int)->bool:
 return (p==4 and toggle_tested) or (p==0 and ticket_seated) or (p==BODY and switch_seated) or (p==5 and optical_tested)
func _pose(p:int,v:float):
 if p==BODY:
  if is_instance_valid(switch_body):switch_body.transform=lifted_pose.interpolate_with(seat_pose,v)
  _redraw();return
 if p==LAMP:
  lamp_control.transform=base[LAMP];lamp_control.translate(Vector3(0,-.055*v,0));_redraw();return
 super._pose(p,v)
func _begin(p:int,keyboard:bool=false,pointer:Vector2=Vector2.INF):
 if not p in allowed or _is_done(p):return
 super._begin(p,keyboard,pointer)
func _move(pointer:Vector2):
 if active==BODY:
  var direction=end_pos-start_pos
  drag_value=clampf((pointer-start_pos).dot(direction)/maxf(direction.length_squared(),.01),0,1)
  _pose(BODY,drag_value);return
 super._move(pointer)
func _clear_draft():
 active=-1;active_keyboard=false;_update_caption()
func _finish(pointer:Vector2,keyboard:bool=false):
 if active<0:return
 var p=active
 if p in [0,4,BODY]:
  if drag_value<.72:_cancel();return
  _pose(p,1);_clear_draft()
  if stage=="test" and p==4:
   toggle_tested=true
   # The optical witness changes, never the independent lamp.
   var glass=rig.find_child("Optical glass",true,false) as MeshInstance3D
   if glass!=null:
    var m=StandardMaterial3D.new();m.albedo_color=Color("#246e7d");m.roughness=.22;glass.material_override=m
   _note("The reflection shifts. The separate lamp remains dark. Press its test control.")
   return
  if stage=="socket":
   if p==0:ticket_seated=true
   if p==BODY:switch_seated=true
   if ticket_seated and switch_seated:_commit("socket")
   else:_note("Address recorded; seat the recovered switch." if ticket_seated else "Switch seated; place June’s 11:17 ticket in the reader.")
  return
 if not keyboard and pointer.distance_to(start_pos)>18:_cancel();return
 if stage=="prepare" and p==5:
  optical_tested=true;_pose(p,1);_clear_draft();_note("Return reflection verified. Press the separate lamp control to test the tether.");return
 if p==LAMP:
  _pose(p,1)
  if stage=="test" and toggle_tested:_commit("test");return
  if stage=="prepare" and optical_tested:_commit("prepare");return
  _pose(p,0);_clear_draft()
  _note("Operate the recovered toggle first; the lamp is an independent observation." if stage=="test" else "Inspect the return reflection first; do not rely on the station.")
func _gui_input(event:InputEvent):
 if not ready_model or committed:return
 var dir_action=event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down")
 if dir_action:
  var direction=1 if event.is_action_pressed("ui_right") or event.is_action_pressed("ui_up") else -1
  if active<0:
   focus_part=allowed[posmod(maxi(0,allowed.find(focus_part))+direction,allowed.size())]
   _update_caption();accept_event();return
  if active==BODY and active_keyboard:
   drag_value=clampf(drag_value+direction*.25,0,1);_pose(BODY,drag_value);_update_caption();accept_event();return
 super._gui_input(event)
