extends Control
const PhysicalUI=preload("res://scripts/RitualPhysicalUI.gd")
## Real separate railway feeds. Every accepted action still goes through
## State.dark_puzzle_action; local lever motion alone never mutates the case.
signal operated(choice:String)
signal exit_requested
var kind=""
var phase=0
var low_motion=false
var vp:SubViewport
var rig:Node3D
var camera:Camera3D
var parts:Array[Node3D]=[]
var base:Array[Transform3D]=[]
var face:TextureRect
var witness:Control
var caption:Label
var allowed:Array=[]
var selected=0
var hovered=-1
var active=-1
var start=Vector2.ZERO
var value=0.0
var keyboard=false
var ready_model=false
var committed=false
var amber_powered=true
var exit_powered=true
func configure(k:String,step:int,low:bool=false):
 kind=k;phase=step;low_motion=low;allowed=[0,1] if phase==0 else [0,2]
 selected=allowed[0] if phase==0 else 2
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=Control.FOCUS_ALL
 accessibility_name="Separate railway circuit closeup"
 accessibility_description="Drag a physical lever down to isolate that feed. In the verification stage inspect the independent white exit battery test. Arrows pick a physical part, Enter manipulates it, Escape cancels or exits."
 vp=SubViewport.new();vp.size=Vector2i(840,380);vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#101719");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#a4b8c5");env.ambient_light_energy=.45
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 var model="res://assets/ritual-live/dark-platform-circuit-live.glb" if kind=="intervention" else "res://assets/ritual-live/dark-signal-circuit-live.glb"
 rig=preload("res://scripts/LiveObjectMaterials.gd").load_model(model)
 if rig==null:_fault("The independent circuit model could not be opened.");return
 vp.add_child(rig);preload("res://scripts/LiveObjectMaterials.gd").apply(rig);PhysicalUI.place_stage(rig,vp)
 for n in ["CIRCUIT_AmberLever","CIRCUIT_ExitLever","CIRCUIT_TestExit"]:
  var node=rig.find_child(n,true,false) as Node3D
  if node==null:_fault("A circuit component is unavailable.");return
  parts.append(node);base.append(node.transform)
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=2.86 if kind=="intervention" else 2.45;camera.position=Vector3(1.0,3.3,7.1);camera.look_at(Vector3(-.1,1.22 if kind=="intervention" else .86,0),Vector3.UP);camera.current=true
 for d in [[Vector3(-40,-31,0),.92,Color("#ffe2b8")],[Vector3(-23,134,0),.38,Color("#a6cedf")],[Vector3(-18,50,0),.28,Color("#ffbd84")]]:
  var l=DirectionalLight3D.new();vp.add_child(l);l.rotation_degrees=d[0];l.light_energy=d[1];l.light_color=d[2]
 face=TextureRect.new();face.texture=vp.get_texture();face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;face.stretch_mode=TextureRect.STRETCH_SCALE;face.mouse_filter=Control.MOUSE_FILTER_IGNORE;face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(face)
 PhysicalUI.install_surface(face,self,vp)
 witness=Control.new();witness.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;witness.mouse_filter=Control.MOUSE_FILTER_IGNORE;witness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(witness);witness.draw.connect(_draw_witness)
 caption=Label.new();caption.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;caption.position=Vector2(8,5);caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;caption.add_theme_font_size_override("font_size",10);caption.add_theme_color_override("font_color",Color("#ead6ae"));add_child(caption)
 ready_model=true
 if phase>0:
  amber_powered=false
  _pose(0,1)
  var amber=rig.find_child("CIRCUIT_AmberLens",true,false) as MeshInstance3D
  if amber:
   var dark=StandardMaterial3D.new();dark.albedo_color=Color("#423322");dark.roughness=.36;dark.metallic=.15;amber.material_override=dark
   for n in rig.find_children("*","MeshInstance3D",true,false):
    if str(n.name).begins_with("ANNOUNCE glass rib"):n.material_override=dark
 _caption();call_deferred("grab_focus")
func _fault(msg:String):
 var l=Label.new();l.text=msg;l.position=Vector2(15,60);add_child(l)
func _pose(i:int,n:float):
 parts[i].transform=base[i]
 if i<2:parts[i].rotate_x(-1.28*n)
 else:parts[i].translate(Vector3(0,0,-.04*n))
 vp.render_target_update_mode=SubViewport.UPDATE_ONCE
func screen_from_world(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func point_for(i:int)->Vector2:
 var local=Vector3(0,.31,.04) if i<2 else Vector3.ZERO
 return screen_from_world(parts[i].to_global(local))
func drag_target(i:int)->Vector2:return start+Vector2(0,-32 if i==0 and phase>0 else 32) if i<2 else point_for(i)
func _nearest(p:Vector2)->int:
 var best=-1;var distance=INF
 for i in allowed:
  var dist=PhysicalUI.hit_score(parts[i],camera,vp,size,p,point_for(i))
  if dist<distance:best=i;distance=dist
 return best
func _caption():
 if caption==null:return
 var p=active if active>=0 else hovered if hovered>=0 else selected
 caption.text=[("ANNOUNCE / pull lever up to reconnect horn" if phase>0 else "ANNOUNCE / pull lever down to isolate horn"),"EXIT / pull down to disconnect separate battery","EXIT / press independent battery test"][p]
 if witness:witness.queue_redraw()
func _draw_witness():
 if not ready_model:return
 var p=active if active>=0 else hovered if hovered>=0 else selected if has_focus() else -1
 if p>=0:
  witness.draw_rect(PhysicalUI.hit_bounds(parts[p],camera,vp,size),Color("#ddc28b60"),false,1.2)
  if p<2:
   var delta=Vector2(0,-32 if p==0 and phase>0 else 32)
   var from=start if active==p else point_for(p)
   PhysicalUI.arrow(witness,from,from+delta,Color("#ddc28b"))
  else:PhysicalUI.tag(witness,point_for(2)+Vector2(0,20),"PRESS BATTERY TEST",Color("#b7d9d0"))
func _begin(p:int,k:bool,grab:Vector2=Vector2.ZERO):
 if p<0 or not p in allowed:return
 selected=p;active=p;keyboard=k;value=0;start=point_for(p) if k else grab;_caption()
func _move(p:Vector2):
 if active not in [0,1]:return
 value=clampf((p.y-start.y)*(-1 if active==0 and phase>0 else 1)/32,0,1);_pose(active,1-value if active==0 and phase>0 else value)
func _cancel():
 if active>=0:_pose(active,1 if active==0 and phase>0 else 0)
 active=-1;keyboard=false;_caption()
func _finish(p:Vector2,k:bool):
 if active<0:return
 var i=active
 if i<2 and value<.82:_cancel();return
 if i==2 and not k and PhysicalUI.hit_score(parts[i],camera,vp,size,p,point_for(i))==INF:_cancel();return
 var choice=""
 if phase==0:
  choice=("isolate" if kind=="circuit" else "disconnect") if i==0 else ("both" if kind=="circuit" else "exit")
 else:
  choice=("verify" if kind=="circuit" else "keep_exit") if i==2 else ("joined" if kind=="circuit" else "answer")
 _pose(i,0 if i==0 and phase>0 else 1);committed=true;active=-1;keyboard=false
 if low_motion:operated.emit(choice)
 else:
  var tw=create_tween();tw.tween_interval(.13);tw.tween_callback(func():operated.emit(choice))
func _gui_input(e:InputEvent):
 if not ready_model or committed:return
 if e is InputEventMouseMotion:
  hovered=_nearest(e.position)
  if active>=0 and not keyboard:_move(e.position)
  _caption();accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();_begin(_nearest(e.position),false,e.position)
  elif active>=0:_move(e.position);_finish(e.position,false)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(_nearest(e.position),false,e.position)
  else:_move(e.position);_finish(e.position,false)
  accept_event();return
 if e is InputEventScreenDrag and active>=0:_move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B):
  if active>=0:_cancel()
  else:exit_requested.emit()
  accept_event();return
 if e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  if active<0:_begin(selected,true)
  else:_finish(point_for(active),true)
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var d=1 if e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") else -1
  if active<0:selected=allowed[posmod(maxi(0,allowed.find(selected))+d,allowed.size())]
  elif keyboard and active<2:value=clampf(value+d*.25,0,1);_pose(active,1-value if active==0 and phase>0 else value)
  _caption();accept_event()
