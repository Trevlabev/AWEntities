extends RefCounted
# Original MATERIALIS III matched motion families. The native interference
# ledger alone commits the state. Prop placement remains presentation-only:
# no service, clue, collision, doorway, or reward is disabled by a graphic.
const ROOT="res://assets/materialis-iii/crisis/"
const BINDINGS={
 "operations":[
  {"node":"Obstacle_0","family":"terminals","size":Vector2(80,48),"states":[["INT-10","astral"]]},
  {"node":"Obstacle_2","family":"terminals","size":Vector2(55,37),"states":[["INT-10","damp"]]},
  {"node":"Obstacle_1","family":"terminals","size":Vector2(80,48),"states":[["INT-10","broken"]]},
  {"node":"CrisisEvidenceShelf","family":"files","size":Vector2(51,66),"at":Vector2(8*24+12,3*24+5),"states":[["INT-02","damp"],["INT-10","astral"]]}],
 "hall":[
  {"node":"CrisisSideFrame","family":"jamb","size":Vector2(41,52),"at":Vector2(8*24+12,2*24+10),"states":[["INT-03","astral"]]},
  {"node":"CrisisHallWindow","family":"window","size":Vector2(40,43),"at":Vector2(15*24+12,3*24+5),"states":[["INT-03","astral"]]}],
 "motel":[{"node":"CrisisLobbyWindow","family":"window","size":Vector2(59,44),"at":Vector2(12*24+12,2*24+12),"states":[["INT-04","damp"]]}]
}
static func tex(family:String,state:String,motion:bool=false)->Texture2D:
 var path=ROOT+family+"-"+state+("-motion" if motion else "")+".webp"
 if not ResourceLoader.exists(path):return null
 return load(path)
static func state_for(state,b:Dictionary)->String:
 var result="base"
 for pair in b.states:
  if state.g.interference.committed.has(pair[0]):result=pair[1]
 return result
static func node_for(world:Node,b:Dictionary)->Sprite2D:
 var objects=world.get_node("Objects")
 var n=objects.get_node_or_null(str(b.node)) as Sprite2D
 if n==null and b.has("at"):
  n=Sprite2D.new();n.name=b.node;n.position=b.at;objects.add_child(n)
  if b.family=="jamb":
   # Nonfunctional exhibit: clearly distinguish it from actual doors.
   var label_n=Label.new();label_n.name="InertFrameNotice";label_n.text="SEALED FRAME";label_n.position=Vector2(-24,3);label_n.size=Vector2(48,8);label_n.add_theme_color_override("font_color",Color("#d9c999"));label_n.add_theme_font_size_override("font_size",6);label_n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;n.add_child(label_n)
 if n and not n.has_meta("crisis_prop"):
  var t=tex(b.family,"base")
  if t==null:return null
  n.texture=t;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  n.scale=Vector2.ONE*minf(float(b.size.x)/t.get_width(),float(b.size.y)/t.get_height())
  n.offset=Vector2(0,-t.get_height()*.5)
  n.set_meta("crisis_prop",true);n.set_meta("crisis_prop_state","base")
 return n
static func settle(n:Sprite2D,b:Dictionary,target:String):
 if n==null:return
 var t=tex(b.family,target)
 if t==null:return
 n.hframes=1;n.vframes=1;n.frame=0;n.texture=t;n.modulate.a=1.0;n.set_meta("crisis_prop_state",target)
static func restore(world:Node,state,active_id:String=""):
 for b in BINDINGS.get(str(state.g.map),[]):
  var n=node_for(world,b)
  if n==null:continue
  var active=b.states.any(func(pair):return pair[0]==active_id)
  if active:continue # animate from the actual already-rendered physical state
  var target=state_for(state,b)
  if str(n.get_meta("crisis_prop_state",""))!=target or n.hframes!=1:settle(n,b,target)
static func unfold(world:Node,state,event_id:String,tween:Tween):
 var idx=0
 for b in BINDINGS.get(str(state.g.map),[]):
  if not b.states.any(func(pair):return pair[0]==event_id):continue
  var n=node_for(world,b)
  if n==null:continue
  var target=state_for(state,b);var prior=str(n.get_meta("crisis_prop_state","base"))
  if target==prior:continue
  var t=tex(b.family,target,true);var delay=.22*idx
  if t and prior=="base":
   n.texture=t;n.hframes=6;n.vframes=4;n.frame=0
   tween.parallel().tween_method(func(tick:float):
    if is_instance_valid(n):n.frame=mini(23,int(tick*24))
   ,0.0,1.0,2.0).set_delay(delay)
  else:
   # A later different manifestation cannot pretend the object was intact.
   # Continue from the current actual art, then reveal the new settled state.
   tween.parallel().tween_property(n,"modulate:a",.07,.45).set_delay(delay)
   tween.parallel().tween_callback(func():settle(n,b,target)).set_delay(delay+.46)
  idx+=1
