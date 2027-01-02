extends RefCounted
# Original MATERIALIS III matched motion families. The native interference
# ledger alone commits the state. Prop placement remains presentation-only:
# no service, clue, collision, doorway, or reward is disabled by a graphic.
const ROOT="res://assets/materialis-iii/crisis/"
const BANK_BASE="res://assets/world/dressing/finish-terminal-bank.png"
const BANK_SHADER=preload("res://scripts/CrisisBankMaterial.gdshader")
const BANK_VARIANTS=["astral","damp","broken"]
static var bank_cache:Dictionary={}
const BINDINGS={
 "lab":[{"node":"CrossDomainMonitoringConsole","family":"cross-monitor","size":Vector2(48,34),"preserve_base":true,"states":[["INT-01","astral"]]}],
 "operations":[
  {"node":"Point_vestigia-witness-home","family":"waiting-bench","size":Vector2(38,24.2),"states":[["INT-02","damp"]]},
  {"node":"Obstacle_0","family":"terminals","size":Vector2(80,48),"states":[["INT-10","astral"]]},
  {"node":"Obstacle_2","family":"terminals","size":Vector2(55,37),"states":[["INT-10","damp"]]},
  {"node":"Obstacle_1","family":"terminals","size":Vector2(80,48),"states":[["INT-10","broken"]]},
  {"node":"Obstacle_3","family":"terminals","size":Vector2(48,56),"preserve_base":true,"states":[["INT-13","memetic"]]},
  {"node":"CrisisEvidenceShelf","family":"files","size":Vector2(51,66),"at":Vector2(8*24+12,3*24+5),"states":[["INT-02","damp"],["INT-10","astral"]]}],
 "road":[{"node":"Point_story-quality-false-distance","family":"survey-sign","size":Vector2(42,42),"preserve_base":true,"states":[["INT-05","astral"]]}],
 "hall":[
  {"node":"CrisisSideFrame","family":"jamb","size":Vector2(41,52),"at":Vector2(8*24+12,2*24+10),"states":[["INT-03","astral"]]},
  {"node":"CrisisHallWindow","family":"window","size":Vector2(40,43),"at":Vector2(15*24+12,3*24+5),"states":[["INT-03","astral"]]}],
 "motel":[{"node":"CrisisLobbyWindow","family":"window","size":Vector2(59,44),"at":Vector2(12*24+12,2*24+12),"states":[["INT-04","damp"]]}]
}
static func tex(family:String,state:String,motion:bool=false)->Texture2D:
 if family in ["cross-monitor","waiting-bench","survey-sign"]:
  if motion:return null
  if family in ["cross-monitor","survey-sign"] and state not in ["base","astral"] or family=="waiting-bench" and state not in ["base","damp"]:return null
  var monitor_path="res://assets/world/dressing/cross-domain-monitor"+("-astral" if state=="astral" else "")+".png" if family=="cross-monitor" else "res://assets/world/dressing/operations-waiting-bench-"+state+".png" if family=="waiting-bench" else "res://assets/world/dressing/decor-survey-sign"+("-astral" if state=="astral" else "")+".png"
  if bank_cache.has(monitor_path):return bank_cache[monitor_path]
  var monitor:Texture2D=null
  if ResourceLoader.exists(monitor_path):monitor=load(monitor_path) as Texture2D
  elif FileAccess.file_exists(monitor_path):
   var im=Image.new()
   if im.load_png_from_buffer(FileAccess.get_file_as_bytes(monitor_path))==OK:monitor=ImageTexture.create_from_image(im)
  if monitor!=null:bank_cache[monitor_path]=monitor
  return monitor
 if family=="terminals" and state=="memetic":
  return null if motion else load("res://assets/world/dressing/vox-receiver-rack.png") as Texture2D
 if family=="terminals" and (state=="base" or state in BANK_VARIANTS):
  # The same established original bank is preserved as the starting art;
  # the three authored weathered/high-fidelity derivatives are matched in
  # size and camera. Older generic motion sheets are preserved but not used
  # for this physical witness.
  if motion:return null
  if bank_cache.has(state):return bank_cache[state]
  var bank_path=BANK_BASE if state=="base" else "res://assets/world/dressing/operations-bank-"+state+".png"
  var t:Texture2D=null
  if ResourceLoader.exists(bank_path):t=load(bank_path) as Texture2D
  elif FileAccess.file_exists(bank_path):
   var im=Image.new()
   if im.load_png_from_buffer(FileAccess.get_file_as_bytes(bank_path))==OK:t=ImageTexture.create_from_image(im)
  if t!=null:bank_cache[state]=t
  return t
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
  if b.get("preserve_base",false) and n.texture!=null:
   n.set_meta("crisis_base_texture",n.texture);n.set_meta("crisis_base_scale",n.scale);n.set_meta("crisis_base_offset",n.offset)
   n.set_meta("crisis_prop",true);n.set_meta("crisis_prop_state","base");return n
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
 var old_echo=n.get_node_or_null("CrisisMemeticProjection")
 if old_echo!=null:n.remove_child(old_echo);old_echo.queue_free()
 n.self_modulate.a=1.0
 if n.get_meta("crisis_bank_animating",false):
  n.material=n.get_meta("crisis_bank_original_material") if n.has_meta("crisis_bank_original_material") else null
  n.set_meta("crisis_bank_animating",false)
 n.hframes=1;n.vframes=1;n.frame=0
 if target=="base" and n.has_meta("crisis_base_texture"):
  n.texture=n.get_meta("crisis_base_texture");n.scale=n.get_meta("crisis_base_scale");n.offset=n.get_meta("crisis_base_offset")
 else:
  n.texture=t
  if target=="memetic" or b.family=="waiting-bench":
   n.scale=Vector2.ONE*minf(float(b.size.x)/t.get_width(),float(b.size.y)/t.get_height());n.offset=Vector2(0,-t.get_height()*.5);n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 n.modulate.a=1.0;n.set_meta("crisis_prop_state",target)
static func restore(world:Node,state,active_id:String=""):
 for b in BINDINGS.get(str(state.g.map),[]):
  var n=node_for(world,b)
  if n==null:continue
  var active=b.states.any(func(pair):return pair[0]==active_id)
  if active:continue # animate from the actual already-rendered physical state
  var target=state_for(state,b)
  if str(n.get_meta("crisis_prop_state",""))!=target or n.hframes!=1 or (b.family in ["cross-monitor","waiting-bench","survey-sign"] and n.texture!=tex(b.family,target)):settle(n,b,target)
static func unfold(world:Node,state,event_id:String,tween:Tween):
 var idx=0
 for b in BINDINGS.get(str(state.g.map),[]):
  if not b.states.any(func(pair):return pair[0]==event_id):continue
  var n=node_for(world,b)
  if n==null:continue
  var target=state_for(state,b);var prior=str(n.get_meta("crisis_prop_state","base"))
  if target==prior:continue
  var t=tex(b.family,target,true);var delay=.22*idx
  # INT-10 is one continuous physical witness with three motivated camera
  # beats, not an indiscriminate simultaneous effect. The original shelf
  # traces the first disturbance in the same room.
  if event_id=="INT-10":delay=[.42,2.67,4.92,.72][mini(idx,3)]
  if event_id in ["INT-01","INT-02","INT-05"]:delay=.52
  if target=="memetic" and prior=="base":
   # The retained signal acquires the receiver's physical form at the
   # original bank's foot anchor. Child motion is transient and is
   # removed by settle(), including when the witness is skipped.
   var art=tex(b.family,target)
   var echo=Sprite2D.new();echo.name="CrisisMemeticProjection";echo.texture=art;echo.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
   echo.offset=Vector2(0,-art.get_height()*.5)
   var fit=Vector2.ONE*minf(float(b.size.x)/art.get_width(),float(b.size.y)/art.get_height())/n.scale
   echo.scale=fit*Vector2(.52,.83);echo.position=Vector2(0,-9)/n.scale;echo.modulate.a=0.0;n.add_child(echo)
   tween.parallel().tween_property(n,"self_modulate:a",0.0,.8).set_delay(.25)
   tween.parallel().tween_property(echo,"modulate:a",1.0,.9).set_delay(.34)
   tween.parallel().tween_property(echo,"scale",fit,1.3).set_delay(.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
   tween.parallel().tween_property(echo,"position",Vector2.ZERO,1.3).set_delay(.2)
   tween.parallel().tween_callback(func():settle(n,b,target)).set_delay(1.55)
  elif (event_id=="INT-10" and b.family=="terminals" or event_id=="INT-01" and b.family=="cross-monitor" or event_id=="INT-02" and b.family=="waiting-bench" or event_id=="INT-05" and b.family=="survey-sign") and target in BANK_VARIANTS:
   var changed=tex(b.family,target)
   if changed==null:continue
   if n.texture==null or n.texture.get_size()!=changed.get_size():
    settle(n,b,target);continue
   var mat=ShaderMaterial.new();mat.shader=BANK_SHADER;mat.set_shader_parameter("transformed",changed);mat.set_shader_parameter("mode",BANK_VARIANTS.find(target));mat.set_shader_parameter("progress",0.0)
   n.set_meta("crisis_bank_original_material",n.material)
   n.set_meta("crisis_bank_animating",true)
   n.material=mat
   tween.parallel().tween_method(func(tick:float):
    if is_instance_valid(n) and n.material==mat:mat.set_shader_parameter("progress",tick)
   ,0.0,1.0,2.0).set_delay(delay)
   tween.parallel().tween_callback(func():settle(n,b,target)).set_delay(delay+2.03)
  elif t and prior=="base":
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

# A settled change can be studied at its actual footprint, without inventing
# a second interaction point, route, reward, or save authority.
const INSPECTIONS=[
 {"id":"road-survey-sign","map":"road","node":"Point_story-quality-false-distance","event":"INT-05","cell":Vector2i(26,8),"family":"survey-sign","state":"astral","title":"THE MILE BETWEEN / MARKER","description":"The road marker has gained a solid diagonal fold, but both posts still occupy their original footprints. One circle now spans two different planes.","finding":"The road and its endpoints remain unchanged. The distance was not shortened."},
 {"id":"operations-seat","map":"operations","node":"Point_vestigia-witness-home","event":"INT-02","cell":Vector2i(13,4),"family":"waiting-bench","state":"damp","title":"THE EMPTY SEAT","description":"Only the middle cushion is damp. Its upholstery is indented as if someone had just stood up. Both outer cushions are dry. The bench has not moved.","finding":"Nobody has been identified or lost. Record the material, not a person."},
 {"id":"lab-monitor","map":"lab","node":"CrossDomainMonitoringConsole","event":"INT-01","cell":Vector2i(13,10),"family":"cross-monitor","state":"astral","title":"THE SECOND ANGLE / MONITOR","description":"The left meter still records the original baseline. On the right, glass and its brass edge have become a solid mineral fold. The controls, housing and separate Return Switch remain intact.","finding":"The fold is solid matter, not a second reading. Keep both originals."},
 {"id":"hall-frame","map":"hall","node":"CrisisSideFrame","event":"INT-03","cell":Vector2i(8,2),"family":"jamb","state":"astral","title":"THE THIRD FRAME","description":"The frame has divided along an angle that the wall cannot hold. There is still plaster behind it. The numbered guest doors have not moved.","finding":"A duplicated address is not a doorway. Mara can still use the corridor."},
 {"id":"hall-window","map":"hall","node":"CrisisHallWindow","event":"INT-03","cell":Vector2i(15,3),"family":"window","state":"astral","title":"DISPLACED WINDOW","description":"The window frame is intact at the wall, but the blind folds into a second plane. The incoming light no longer agrees with the position of the slats.","finding":"The distortion remains local. No new passage has opened."},
 {"id":"motel-window","map":"motel","node":"CrisisLobbyWindow","event":"INT-04","cell":Vector2i(12,2),"family":"window","state":"damp","title":"RAIN WITHOUT WEATHER / WINDOW","description":"Water clings to the altered frame while the neighbouring surfaces remain unchanged. The earlier rain left a material trace outside the station's own geometry.","finding":"The wet surface is real. It is not evidence that the station has returned."}]
static func inspect_near(state)->Dictionary:
 var best:Dictionary={}
 var shortest=99
 for d in INSPECTIONS:
  if d.map!=state.g.map or not state.g.interference.committed.has(d.event):continue
  var diff=state.position()-d.cell
  var distance=absi(diff.x)+absi(diff.y)
  if distance<=1 and distance<shortest:best=d;shortest=distance
 return best

