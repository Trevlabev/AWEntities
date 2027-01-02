extends Control
## Live 3D observation instruments: actual movable parts, local draft only.
## Existing State.astral_puzzle_action / dark_puzzle_action own every receipt.
signal operated(choice:String,draft:Array)
signal exit_requested
signal draft_changed(text:String)
const CORRECT={"archive":"substituted","gallery":"convergent","tribunal":"both","lamp":"aim","switch":"align"}
const WRONG={"archive":"two","gallery":"apart","tribunal":"erase","lamp":"platform","switch":"announcement"}
const DESCRIPTIONS={
 "archive":["Lab tablet · slide into the left correlation seat","Platform III tablet · slide into the right seat","Witness lens · compare the two preserved records"],
 "gallery":["Near lens · swivel inward","Far lens · swivel inward","Witness lens · verify the common image"],
 "tribunal":["Origin marker · seat in its cradle","Destination marker · seat in its cradle","Witness lens · retain both observations"],
 "lamp":["Independent work lamp · turn toward the walkway","Battery contact · press to test the beam"],
 "switch":["Far threshold · rotate parallel to the near rail","Return Switch · throw the recovered toggle"]}
const CUES={
 "archive":"Read both J-00 destinations. Slide the two tablets into their separate seats on the same correlation desk, then press the witness lens.",
 "gallery":"Swivel both lenses toward the centre where the two edges meet. Press the witness lens to test the common view.",
 "tribunal":"Keep the origin and destination intact. Seat both markers in the paired witness cradles, then test the relation.",
 "lamp":"Turn the independent lamp toward the missing walkway boards. Press its battery contact to test the route.",
 "switch":"Turn the far threshold until its rail runs parallel to the near one. Throw the recovered Return Switch to test the passage."}
var kind=""
var drafts:Array=[]
var low_motion=false
var vp:SubViewport
var rig:Node3D
var camera:Camera3D
var parts:Array[Node3D]=[]
var baseline:Array[Transform3D]=[]
var face:TextureRect
var witness:Control
var caption:Label
var selected=0
var hovered=-1
var active=-1
var origin_value=0.0
var value=0.0
var start=Vector2.ZERO
var end=Vector2.ZERO
var keyboard=false
var ready_model=false
var committed=false
var lamp:SpotLight3D
func configure(k:String,d:Array=[],low:bool=false):
 kind=k;low_motion=low
 var n=2 if k in ["archive","gallery","tribunal"] else 1
 drafts=[]
 for i in range(n):drafts.append(clampf(float(d[i]),0,1) if i<d.size() else 0.0)
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=Control.FOCUS_ALL
 accessibility_name="Physical relation / "+kind
 accessibility_description=CUES.get(kind,"Inspect the instrument.")+" Arrow keys select the actual parts; Enter begins manipulation, arrows move, Enter releases. Escape cancels or steps back."
 vp=SubViewport.new();vp.name="LiveRouteViewport";vp.size=Vector2i(840,380);vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#10171b");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#a8c4cd");env.ambient_light_energy=.46
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 rig=preload("res://scripts/LiveObjectMaterials.gd").load_model("res://assets/ritual-live/"+kind+"-relation-live.glb")
 if rig==null:_fault("The physical observation instrument could not be opened.");return
 vp.add_child(rig);preload("res://scripts/LiveObjectMaterials.gd").apply(rig)
 var names=["REL_Left","REL_Right","REL_Confirm"] if drafts.size()==2 else ["REL_Left","RIT_Seal" if kind=="switch" else "REL_Confirm"]
 for name in names:
  var part=rig.find_child(name,true,false) as Node3D
  if part==null:_fault("A required physical component is unavailable.");return
  parts.append(part);baseline.append(part.transform)
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3.35 if kind!="tribunal" else 3.60
 camera.position=Vector3(.45,7.6,5.6);camera.look_at(Vector3(0,.36,0),Vector3.UP);camera.current=true
 for d in [[Vector3(-53,-32,0),.95,Color("#ffe7ba")],[Vector3(-32,137,0),.43,Color("#a2c8d8")],[Vector3(-20,48,0),.28,Color("#e5bb80")]]:
  var l=DirectionalLight3D.new();vp.add_child(l);l.rotation_degrees=d[0];l.light_energy=d[1];l.light_color=d[2]
 if kind=="lamp":
  lamp=SpotLight3D.new();parts[0].add_child(lamp);lamp.position=Vector3(0,.35,.30);lamp.rotation=Vector3(-.23,PI,0);lamp.light_color=Color("#fff0ba");lamp.light_energy=3.4;lamp.spot_range=4.2;lamp.spot_angle=27;lamp.spot_angle_attenuation=.7
 face=TextureRect.new();face.texture=vp.get_texture();face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;face.stretch_mode=TextureRect.STRETCH_SCALE;face.mouse_filter=Control.MOUSE_FILTER_IGNORE;face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(face)
 witness=Control.new();witness.mouse_filter=Control.MOUSE_FILTER_IGNORE;witness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(witness);witness.draw.connect(_draw_witness)
 caption=Label.new();caption.position=Vector2(8,5);caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;caption.add_theme_font_size_override("font_size",10);caption.add_theme_color_override("font_color",Color("#ead6ae"));add_child(caption)
 ready_model=true
 for i in range(drafts.size()):_pose(i,drafts[i])
 _caption();call_deferred("grab_focus")
func _fault(t:String):
 var l=Label.new();l.text=t;l.position=Vector2(10,45);add_child(l)
func redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
func _pose(p:int,v:float):
 var part=parts[p];part.transform=baseline[p]
 if p==drafts.size():
  if kind=="switch":part.rotate_x(.95*v)
  else:part.translate(Vector3(0,-.04*v,0))
 elif kind in ["archive","tribunal"]:part.position.z+= (.82 if kind=="archive" else .86)*v
 elif kind=="gallery":part.rotate_y(deg_to_rad((84.0 if p==0 else -84.0)*v))
 elif kind=="lamp":part.rotate_y(deg_to_rad(115.0*v))
 elif kind=="switch":part.rotate_y(deg_to_rad(-32.0*v))
 redraw()
func screen_from_world(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func point_for(i:int)->Vector2:
 var offset=Vector3(0,.20,0)
 if i<drafts.size() and kind in ["gallery","lamp"]:offset=Vector3(0,.50 if kind=="gallery" else .35,0)
 elif i<drafts.size() and kind=="tribunal":offset=Vector3(0,.42,0)
 elif i<drafts.size() and kind=="switch":offset=Vector3(0,.10,0)
 elif i==drafts.size() and kind=="switch":offset=Vector3(0,.05,0)
 return screen_from_world(parts[i].global_position+offset)
func target_for(i:int)->Vector2:
 var p=point_for(i)
 if i==drafts.size():return p+Vector2(0,-34) if kind=="switch" else p
 if kind in ["archive","tribunal"]:
  var delta=Vector3(0,0,(.82 if kind=="archive" else .86)*(1.0-float(drafts[i])))
  return screen_from_world(parts[i].global_position+Vector3(0,.42 if kind=="tribunal" else .20,0)+delta)
 if kind=="gallery":return p+Vector2(44 if i==0 else -44,0)
 if kind=="lamp":return p+Vector2(55,0)
 return p+Vector2(-44,0)
func _nearest(p:Vector2)->int:
 var best=-1;var distance=INF
 for i in range(parts.size()):
  var dist=p.distance_to(point_for(i))
  var limit=41.0 if i<drafts.size() else 25.0
  if dist<limit and dist<distance:best=i;distance=dist
 return best
func _caption():
 if not is_instance_valid(caption):return
 var p=active if active>=0 else hovered if hovered>=0 else selected
 caption.text=DESCRIPTIONS[kind][p]
 if active>=0 and active<drafts.size() and kind not in ["archive","tribunal"]:
  caption.text+=" / "+str(roundi(value*100))+"%"
 if witness:witness.queue_redraw()
func _draw_witness():
 if not ready_model:return
 var p=active if active>=0 else hovered if hovered>=0 else selected if has_focus() else -1
 if p<0:return
 witness.draw_arc(point_for(p),27 if p<drafts.size() else 13,-PI*.95,PI*.95,44,Color("#dcc08c"),1.1,true)
 if active>=0 and active<drafts.size() and start.distance_to(end)>2:
  witness.draw_dashed_line(start,end,Color("#cfbb84ad"),1.0,5.0,true)
func _begin(i:int,k:bool):
 if i<0 or committed:return
 active=i;selected=i;keyboard=k
 origin_value=float(drafts[i]) if i<drafts.size() else 0.0
 value=origin_value;start=point_for(i);end=target_for(i)
 # A seated tablet can be picked up and returned to its observation bench.
 if i<drafts.size() and kind in ["archive","tribunal"] and origin_value>.9:
  end=screen_from_world(parts[i].global_position+Vector3(0,.42 if kind=="tribunal" else .20,-(.82 if kind=="archive" else .86)))
 elif i<drafts.size() and origin_value>.9:
  end=start-(end-start)
 _caption()
func _move(p:Vector2):
 if active<0:return
 if active==drafts.size() and kind!="switch":return
 var direction=end-start
 var motion=clampf((p-start).dot(direction)/maxf(direction.length_squared(),.01),0,1)
 value=(1.0-motion if origin_value>.9 else origin_value+(1.0-origin_value)*motion)
 _pose(active,value);_caption()
func _cancel():
 if active>=0:_pose(active,origin_value)
 active=-1;keyboard=false;_caption()
func _finish(p:Vector2,k:bool):
 if active<0:return
 var i=active
 if i<drafts.size():
  # The draft snaps only near a usable endpoint; partial movements restore the prior position.
  var v=1.0 if value>=.83 else 0.0 if value<=.17 else origin_value
  drafts[i]=v;_pose(i,v);active=-1;keyboard=false
  draft_changed.emit(CUES[kind]);_caption();return
 if kind=="switch" and value<.83:_cancel();return
 if kind!="switch" and not k and p.distance_to(point_for(i))>24:_cancel();return
 _pose(i,1);committed=true;active=-1;keyboard=false
 var correct=drafts.all(func(v):return float(v)>.9)
 var choice=CORRECT[kind] if correct else WRONG[kind]
 if low_motion:operated.emit(choice,drafts.duplicate())
 else:
  var tw=create_tween();tw.tween_interval(.12);tw.tween_callback(func():operated.emit(choice,drafts.duplicate()))
func _gui_input(e:InputEvent):
 if not ready_model or committed:return
 if e is InputEventMouseMotion:
  hovered=_nearest(e.position)
  if active>=0 and not keyboard:_move(e.position)
  _caption();accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();_begin(_nearest(e.position),false)
  elif active>=0:_move(e.position);_finish(e.position,false)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(_nearest(e.position),false)
  else:_move(e.position);_finish(e.position,false)
  accept_event();return
 if e is InputEventScreenDrag and active>=0:_move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel"):
  if active>=0:_cancel()
  else:exit_requested.emit()
  accept_event();return
 if e.is_action_pressed("ui_accept"):
  if active<0:_begin(selected,true)
  else:_finish(point_for(active),true)
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var dir=1 if e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") else -1
  if active<0:selected=posmod(selected+dir,parts.size())
  elif keyboard and (active<drafts.size() or kind=="switch"):
   value=clampf(value+dir*.25,0,1);_pose(active,value)
  _caption();accept_event()
