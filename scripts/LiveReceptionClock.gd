extends Control
const PhysicalUI=preload("res://scripts/RitualPhysicalUI.gd")
## Physical evidence at the existing reception clock. The hands never move.
## One may listen to the mechanism or remove the retained card for comparison
## with the mail shelf. This UI emits only existing native actions on completion.
signal operated(choice:String)
signal dismissed
signal cue_changed(text:String)
const MATERIALS=preload("res://scripts/LiveObjectMaterials.gd")
var vp:SubViewport
var camera:Camera3D
var rig:Node3D
var dial:Node3D
var card:Node3D
var tray:Node3D
var punch:Node3D
var marker:Control
var audio:AudioStreamPlayer
var ready_model=false
var locked=false
var selected=0
var active=-1
var keyboard=false
var start=Vector2.ZERO
var grab_offset=Vector2.ZERO
var card_home:Vector3
var card_basis:Basis
var punch_home:Vector3
var progress=0.0
var ticks=0
var tick_time=0.0
var pulse_time=0.0
var low_motion=false
var sound_db=-12.0
var tick_sound:AudioStreamWAV
var punch_sound:AudioStreamWAV
func configure(reduce:bool,db:float):
 low_motion=reduce;sound_db=-80. if db<=-60. else db
func _ready():
 focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 accessibility_name="Reception / stopped clock"
 accessibility_description="Hold the clock face and count the ticks, or drag June's timecard into the felt tray to compare it later. Arrow keys select the object, Enter grips it; for the card, use arrows to move then Enter to release. Escape cancels."
 vp=SubViewport.new();vp.name="ReceptionClockViewport";vp.size=Vector2i(1000,420);vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#1c201a");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#bbb7a0");env.ambient_light_energy=.53
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 rig=MATERIALS.load_model("res://assets/ritual-live/reception-clock-live.glb")
 if rig==null:return
 vp.add_child(rig);MATERIALS.apply(rig);PhysicalUI.place_stage(rig,vp)
 dial=rig.find_child("CLK_Dial",true,false) as Node3D
 card=rig.find_child("CLK_Card",true,false) as Node3D
 tray=rig.find_child("CLK_Tray",true,false) as Node3D
 punch=rig.find_child("CLK_Punch",true,false) as Node3D
 if dial==null or card==null or tray==null or punch==null:return
 card_home=card.global_position;card_basis=card.basis;punch_home=punch.position
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3.55;camera.position=Vector3(.15,4.9,7.8);camera.look_at(Vector3(0,1.05,0),Vector3.UP);camera.current=true
 for spec in [[Vector3(-45,-32,0),1.05,Color("#ffe2b3")],[Vector3(-31,150,0),.48,Color("#b4c4c4")],[Vector3(-25,40,0),.23,Color("#cec28c")]]:
  var light=DirectionalLight3D.new();vp.add_child(light);light.rotation_degrees=spec[0];light.light_energy=spec[1];light.light_color=spec[2]
 var view=TextureRect.new();view.texture=vp.get_texture();view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;view.stretch_mode=TextureRect.STRETCH_SCALE;view.mouse_filter=Control.MOUSE_FILTER_IGNORE;view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(view)
 PhysicalUI.install_surface(view,self,vp)
 marker=Control.new();marker.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;marker.mouse_filter=Control.MOUSE_FILTER_IGNORE;marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(marker);marker.draw.connect(draw_focus)
 audio=AudioStreamPlayer.new();audio.volume_db=sound_db;add_child(audio)
 tick_sound=mechanical(false);punch_sound=mechanical(true)
 focus_entered.connect(redraw);focus_exited.connect(redraw)
 ready_model=true;set_process(false);redraw();call_deferred("grab_focus")
func mechanical(heavy:bool)->AudioStreamWAV:
 # Original short nonmusical mechanism sounds, at quiet field-SFX level.
 var w=AudioStreamWAV.new();w.mix_rate=22050;w.format=AudioStreamWAV.FORMAT_16_BITS
 var data=PackedByteArray();var n=1764 if heavy else 660;data.resize(n*2)
 for i in range(n):
  var t=float(i)/22050.;var a=exp(-t*(52. if heavy else 155.));var f=310. if heavy else 1300.
  var v=(sin(TAU*f*t)*.48+sin(TAU*f*2.37*t)*.31+sin(TAU*f*5.17*t)*.21)*a*.35
  data.encode_s16(i*2,int(clampf(v,-1.,1.)*32767.))
 w.data=data;return w
func screen(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func point(i:int)->Vector2:return screen(dial.global_position) if i==0 else screen(card.global_position)
func target()->Vector2:return screen(tray.global_position+Vector3(0,.14,0))
func nearest(p:Vector2)->int:
 var a=PhysicalUI.hit_score(dial,camera,vp,size,p,point(0));var b=PhysicalUI.hit_score(card,camera,vp,size,p,point(1))
 if a<INF and a<=b:return 0
 if b<INF:return 1
 return -1
func redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 if is_instance_valid(marker):marker.queue_redraw()
func draw_focus():
 if not ready_model or not has_focus() or locked:return
 marker.draw_rect(PhysicalUI.hit_bounds(dial if selected==0 else card,camera,vp,size),Color("#cfb98060"),false,1.2)
 if selected==0:PhysicalUI.tag(marker,point(0)+Vector2(0,-38),"HOLD TO LISTEN",Color("#cfb980"))
 if selected==1 or active==1:
  if progress<.82:PhysicalUI.tag(marker,point(1)+Vector2(0,-22),"JUNE'S CARD",Color("#cfb980"))
  PhysicalUI.tag(marker,target()+Vector2(0,16),"RELEASE TO FILE" if progress>=.82 else "FELT TRAY",Color("#8dc4a6"))
  PhysicalUI.arrow(marker,point(1),target(),Color("#8dc4a6"))
func begin(i:int,p:Vector2,key:bool):
 if i<0 or locked or active>=0:return
 selected=i;active=i;keyboard=key;start=p
 if i==0:
  ticks=0;tick_time=0.;pulse_time=0.;set_process(true)
  cue_changed.emit("Keep listening. Do the clock hands move?")
 else:
  progress=0.;grab_offset=p-point(1);cue_changed.emit("Drag June’s card onto the felt tray, then release. The mail shelf is a separate source.")
 redraw()
func set_card(p:float):
 progress=clampf(p,0.,1.);card.global_position=card_home.lerp(tray.global_position+Vector3(0,.15,0),progress)
 card.basis=Basis(Vector3.RIGHT,-progress*PI*.5)*card_basis;redraw()
func move(p:Vector2):
 if active==1 and not keyboard:
  var direction=target()-(start-grab_offset)
  if direction.length_squared()>1.:set_card((p-start).dot(direction)/direction.length_squared())
func stop():
 active=-1;keyboard=false;tick_time=0.;ticks=0;audio.stop();punch.position=punch_home;set_process(false);set_card(0.)
func finish(choice:String):
 locked=true;active=-1;keyboard=false;set_process(false);punch.position=punch_home;redraw();operated.emit(choice)
func release(p:Vector2):
 if active==0:
  stop();cue_changed.emit("The count was interrupted. No observation recorded.")
 elif active==1:
  if progress>=.72 and (keyboard or (p-grab_offset).distance_to(target())<=24.):set_card(1.);finish("compare")
  else:stop();cue_changed.emit("The card remains in its rack. Nothing was recorded.")
func _process(delta):
 if active!=0 or locked:return
 tick_time+=delta
 if pulse_time>0.:
  pulse_time=maxf(0.,pulse_time-delta)
  if not low_motion:punch.position=punch_home+Vector3(0,0,sin(pulse_time*PI/.22)*.075)
  redraw()
 while tick_time>=.46 and ticks<10:
  tick_time-=.46;ticks+=1
  var heavy=ticks in [3,8]
  audio.stream=punch_sound if heavy else tick_sound;audio.play()
  if heavy:pulse_time=.22
  cue_changed.emit(str(ticks)+" / 10 ticks. The hands remain still." if ticks<10 else "Ten ticks. Two punches. The hands never moved.")
  if ticks==10:
   locked=true;set_process(false)
   await get_tree().create_timer(.12).timeout
   if is_inside_tree():finish("listen")
   return
func _gui_input(e:InputEvent):
 if not ready_model or locked:return
 if e is InputEventMouseMotion:
  if active>=0:move(e.position)
  else:
   var i=nearest(e.position)
   if i>=0:selected=i;redraw()
  accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();begin(nearest(e.position),e.position,false)
  elif active>=0:move(e.position);release(e.position)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:grab_focus();begin(nearest(e.position),e.position,false)
  elif active>=0:move(e.position);release(e.position)
  accept_event();return
 if e is InputEventScreenDrag and active==1:move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B):
  if active>=0:stop()
  else:dismissed.emit()
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  if active==1 and keyboard:set_card(progress+.36)
  elif active<0:selected=1-selected;redraw()
  accept_event();return
 if e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  if active<0:begin(selected,point(selected),true)
  elif keyboard:release(target())
  accept_event()
