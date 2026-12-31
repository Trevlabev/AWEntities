extends Control
## Four physical interventions in the existing Memetic Domain. Native
## memetic_commit / memetic_wrong resolves every actual relationship.
signal operated(action:String)
signal ready_changed(ready:bool)
signal request_attestation_focus
signal request_audition_focus
const BG=Color("#151e23")
const PANEL=Color("#253039")
const PAPER=Color("#e5d9be")
const GOLD=Color("#d2ad70")
const COOL=Color("#a3dbc8")
const RIM=Color("#71818a")
const WARN=Color("#d9a49a")
var mode:String
var images:Array[Texture2D]=[]
var selected:int=-1
var focus:int=0
var aligned:=false
var gain:float=1.0
var dragging:=false
var carry:=false
var cursor:Vector2
var locked:=false
var reference_ready:=false
var chorus_player:AudioStreamPlayer
var witness_player:AudioStreamPlayer
var base_gain:float=-60.0
var suspended:=false
const LEFT=Rect2(10,27,204,91)
const RIGHT=Rect2(228,27,204,91)
const TOKEN=Rect2(103,126,236,30)
const FADER=Rect2(205,67,211,22)
func configure(kind:String,art:Array[Texture2D]):
 mode=kind;images=art;focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
 tooltip_text="Manipulate the instrument, then explicitly confirm. Arrow keys and A/Enter provide equivalent placement and focus."
func configure_audio(effects_db:float,paused:bool):
 if mode!="assembly":return
 base_gain=effects_db-6.0 if effects_db>-60 else -80.0;suspended=paused
 chorus_player=AudioStreamPlayer.new();chorus_player.name="CollectiveVocalSample"
 witness_player=AudioStreamPlayer.new();witness_player.name="IndependentVocalSample"
 # Existing user-supplied nonverbal vocal effects, not new music or spoken
 # dialogue. The fader independently changes the collective signal level.
 chorus_player.stream=load("res://assets/sfx/morrowcall-polyphonic-swell.wav")
 witness_player.stream=load("res://assets/sfx/acoustica-vox-replication.wav")
 add_child(chorus_player);add_child(witness_player);sync_audio()
func sync_audio():
 if not is_instance_valid(chorus_player) or not is_instance_valid(witness_player):return
 chorus_player.volume_db=maxf(-80.,base_gain+linear_to_db(maxf(.001,gain)))
 witness_player.volume_db=maxf(-80.,base_gain-13.)
func audition():
 if base_gain<=-80 or locked or suspended:return
 if is_instance_valid(chorus_player) and is_instance_valid(witness_player):
  sync_audio();chorus_player.play();witness_player.play()
func _notification(what:int):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_FOCUS_IN:
  suspended=what==NOTIFICATION_APPLICATION_FOCUS_OUT
  if is_instance_valid(chorus_player):chorus_player.stream_paused=suspended
  if is_instance_valid(witness_player):witness_player.stream_paused=suspended
func label_at(p:Vector2,s:String,c:Color=PAPER,px:int=10):
 draw_string(ThemeDB.fallback_font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)
func panel(r:Rect2,active:bool=false,selected_now:bool=false):
 draw_rect(r,PANEL);draw_rect(r,COOL if selected_now else GOLD if active else RIM,false,2 if active or selected_now else 1)
func fit_art(t:Texture2D,r:Rect2):
 if t==null:return
 var sz=t.get_size()*minf(r.size.x/t.get_width(),r.size.y/t.get_height())
 draw_texture_rect(t,Rect2(r.get_center()-sz*.5,sz),false)
func plate(r:Rect2,i:int,title:String,detail:String,active:bool=false):
 panel(r,active,selected==i)
 fit_art(images[i],Rect2(r.position+Vector2(7,17),Vector2(76,67)))
 label_at(r.position+Vector2(86,20),title,GOLD,10)
 label_at(r.position+Vector2(86,43),detail,PAPER,11)
func token_label(s:String):
 panel(TOKEN,has_focus() and (not reference_ready or selected<0))
 label_at(TOKEN.position+Vector2(8,19),s,GOLD,10)
 if carry:
  draw_circle(cursor,8,GOLD);draw_circle(cursor,4,BG)
func waveform(origin:Vector2,width:float,amplitude:float,ink:Color,variant:int):
 var pts=PackedVector2Array()
 for i in range(81):
  var x=float(i)/80
  var wave=sin(x*TAU*(4.0+float(variant)))*(.6+.4*sin(x*17.1+variant))
  pts.append(origin+Vector2(x*width,wave*amplitude))
 draw_polyline(pts,ink,1.8,true)
func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),BG)
 draw_rect(Rect2(Vector2.ZERO,size),GOLD if has_focus() else RIM,false,1)
 if images.size()!=2:return
 match mode:
  "approach":
   label_at(Vector2(12,17),"MILEAGE PLATES / COMPARE THE WEATHERING, NOT THE NUMBER",GOLD,10)
   plate(LEFT,0,"ORIGINAL","TWO MILES",has_focus() and focus==0)
   plate(RIGHT,1,"COPIED PLATE","ZERO",has_focus() and focus==1)
   if not aligned:
    token_label("DRAG OVERLAY FROM COPY ONTO ORIGINAL")
    if carry:fit_art(images[1],Rect2(cursor-Vector2(38,32),Vector2(76,64)))
   else:
    draw_line(Vector2(90,86),Vector2(308,86),COOL,1.5,true)
    label_at(Vector2(94,105),"SAME RUST PATTERN",COOL,9)
    token_label("PLACE THE ROUTE PIN ON THE VALID REFERENCE")
  "assembly":
   label_at(Vector2(12,17),"ROOM RECORDING / DO NOT OVERWRITE THE ORIGINAL",GOLD,10)
   panel(Rect2(10,27,422,58),has_focus() and focus==0)
   fit_art(images[0],Rect2(15,34,54,47))
   label_at(Vector2(75,45),"COLLECTIVE RESPONSE",GOLD,10)
   label_at(Vector2(75,62),"“WE WERE THERE.”",PAPER,11)
   waveform(Vector2(205,47),210,12*gain,WARN,1)
   draw_rect(Rect2(FADER.position+Vector2(0,9),Vector2(FADER.size.x,3)),RIM)
   var knob=Vector2(FADER.position.x+gain*FADER.size.x,FADER.position.y+10)
   draw_rect(Rect2(knob-Vector2(7,9),Vector2(14,18)),GOLD)
   panel(Rect2(10,94,422,60),has_focus() and focus==1)
   fit_art(images[1],Rect2(15,101,54,44))
   label_at(Vector2(75,110),"SEPARATE WITNESS",COOL,10)
   waveform(Vector2(205,124),210,8,COOL,0)
   label_at(Vector2(75,138),"“I WAS NOT THERE.”" if gain<=.25 else "MASKED BY CHORUS",COOL if gain<=.25 else RIM,10)
  "threshold":
   label_at(Vector2(12,17),"SOURCE POWER AND MEASUREMENT ARE DIFFERENT CIRCUITS",GOLD,10)
   plate(LEFT,0,"COPPER FEED","NO CURRENT",has_focus() and focus==0)
   plate(RIGHT,1,"BATTERY MONITOR","STILL RECEIVES",has_focus() and focus==1)
   if selected>=0:
    var dst=LEFT.get_center() if selected==0 else RIGHT.get_center()
    draw_polyline(PackedVector2Array([TOKEN.get_center(),Vector2(221,122),dst]),GOLD,2,true)
   token_label("DRAG PROBE TO THE INDEPENDENT MEASUREMENT")
  "interior":
   label_at(Vector2(12,17),"SPATIAL RESPONSE / TEST THE ROUTE BEFORE CROSSING",GOLD,10)
   plate(LEFT,0,"LEFT MEMBRANE","CONSTRICTS",has_focus() and focus==0)
   plate(RIGHT,1,"RIGHT MEMBRANE","SLACKENS",has_focus() and focus==1)
   if selected>=0:
    var dst=LEFT.get_center() if selected==0 else RIGHT.get_center()
    draw_polyline(PackedVector2Array([TOKEN.get_center(),Vector2(221,122),dst]),GOLD,2,true)
   token_label("DRAG YOUR TRANSIT MARKER THROUGH AN OPENING")
func can_confirm()->bool:
 return reference_ready if mode=="assembly" else (selected>=0 and (aligned or mode!="approach"))
func update_gain(p:Vector2):
 gain=clampf((p.x-FADER.position.x)/FADER.size.x,0.,1.);sync_audio();reference_ready=true;ready_changed.emit(can_confirm());queue_redraw()
func choose(i:int):
 selected=i;ready_changed.emit(can_confirm());queue_redraw()
func confirm():
 if not can_confirm() or locked:return
 locked=true
 var valid=(gain<=.25 if mode=="assembly" else selected==0 if mode=="approach" else selected==1)
 operated.emit("memetic_commit" if valid else "memetic_wrong")
func _gui_input(e:InputEvent):
 if locked:return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  cursor=e.position
  if e.pressed:
   grab_focus()
   if mode=="assembly" and FADER.grow(6).has_point(cursor):dragging=true;focus=0;update_gain(cursor)
   elif mode=="approach" and not aligned and (RIGHT.has_point(cursor) or TOKEN.has_point(cursor)):carry=true
   elif mode!="assembly" and TOKEN.has_point(cursor):carry=true
  else:
   if mode=="assembly" and dragging:update_gain(cursor)
   elif carry:
    if mode=="approach" and not aligned:
     if LEFT.has_point(cursor):aligned=true;focus=0
    else:
     if LEFT.has_point(cursor):choose(0)
     if RIGHT.has_point(cursor):choose(1)
   carry=false;dragging=false
  queue_redraw();accept_event()
 elif e is InputEventMouseMotion:
  cursor=e.position
  if dragging:update_gain(cursor);accept_event()
  elif carry:queue_redraw();accept_event()
 elif e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var dir=-1 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_up") else 1
  if mode=="assembly":
   gain=clampf(gain+dir*.2,0.,1.);sync_audio();reference_ready=true;ready_changed.emit(can_confirm())
  else:focus=posmod(focus+dir,2)
  queue_redraw();accept_event()
 elif e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  if mode=="assembly":
   if can_confirm():request_attestation_focus.emit()
   else:reference_ready=true;ready_changed.emit(true)
  elif mode=="approach" and not aligned:aligned=true;queue_redraw()
  elif can_confirm() and selected==focus:request_attestation_focus.emit()
  else:choose(focus)
  accept_event()
