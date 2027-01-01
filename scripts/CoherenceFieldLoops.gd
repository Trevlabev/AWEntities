extends Node2D
const Loop=preload("res://scripts/CoherenceLocalLoop.gd")
var state
var map_id:String
var reduced:bool
var spots:Dictionary={}
var bound_anchors:Dictionary={}
# Each location is linked to a real authored fixture or terrain mask.
func configure(world:Node2D,s,low:bool):
 name="CoherenceFieldLoops";state=s;map_id=str(s.g.map);reduced=low
 match map_id:
  "road":
   fixture(world,"lamp_moths","FloorDetails/ArtDirection/Dressing_01",Vector2(0,-26),42,.58,true)
   # The road portal owns the actual Twelve Pines facade. Sample the painted
   # roof-sign location, not the lobby, door label or unrelated floor.
   var lodge=world.get_node_or_null("Objects/Door_motel") as Sprite2D
   if lodge!=null and lodge.texture!=null and lodge.has_meta("physical_threshold") and lodge.get_meta("physical_threshold").get("landmark")=="landmark-motor-lodge-v2":
    var texel=lodge.offset+lodge.texture.get_size()*Vector2(.785,.12)
    if lodge.centered:texel-=lodge.texture.get_size()*.5
    add_loop("motel_neon",to_local(lodge.to_global(texel)),32,.26)
    bound_anchors["motel_neon"]=lodge
  "reception":fixture(world,"desk_dust","Objects/Obstacle_0",Vector2(0,-22),55,.35,true)
  "lab":fixture(world,"desk_dust","Objects/Obstacle_3",Vector2(0,-18),52,.32,true)
  "astral":fixture(world,"astral_stones","Objects/Point_astral-terminus",Vector2(0,-30),59,.67)
  "dark_street":fixture(world,"puddle","Objects/Point_dark-loop-marker",Vector2(5,7),41,.62)
  "dark_underpass":
   # The authored bridge spans x16–20/y14–15; darkness remains
   # confined to the blocked gap and yields to either committed light.
   add_loop("dark_seep",Vector2(16.5,15.0)*24,58,.72)
  "dark_station":fixture(world,"station_glass","Objects/Point_dark-ticket-window",Vector2(0,-26),30,.42)
  "relay":fixture(world,"relay_meter","Objects/Point_relay-calibration",Vector2(0,-19),24,.82)
  "relay_archive":
   var recorder=world.get_node_or_null("Objects/Point_chapter2-voice-archive-a") as Sprite2D
   if recorder!=null:
    var reels=preload("res://scripts/CanonicalReelMotion.gd").new()
    reels.name="CanonicalReels"
    if reels.configure(recorder,reduced):recorder.add_child(reels);spots["canonical_reels"]=reels
    else:reels.free()
  "relay_gorge":
   var rec=world.get_node_or_null("Objects/Point_chapter2-relay-recorder") as Sprite2D
   if rec!=null:
    var reels=preload("res://scripts/CanonicalReelMotion.gd").new()
    reels.name="CanonicalReels"
    if reels.configure(rec,reduced):rec.add_child(reels);spots["relay_core_reels"]=reels
    else:reels.free()
   var terminal=world.get_node_or_null("Objects/Point_chapter2-relay-route") as Sprite2D
   if terminal!=null:
    var art=load("res://assets/world/dressing/vox-receiver-rack.png") as Texture2D
    if art!=null:
     var meter=preload("res://scripts/RelayWarningMeter.gd").new()
     terminal.add_child(meter);meter.configure(art,reduced);spots["relay_warning_meter"]=meter
  "relay_chamber":
   fixture(world,"twin_voices","Objects/Point_chapter2-voice-chamber-a",Vector2(0,-24),32,.78)
  "motel":
   var event=preload("res://scripts/Interference.gd").by_id("INT-04")
   if not event.is_empty():add_loop("reverse_puddle",preload("res://scripts/InterferenceField.gd").anchor(event)+Vector2(0,9),44,.66)
  "alder_habitat":
   var m=state.map_data()
   var count=0
   for i in range(m.tiles.size()):
    if not "water" in str(m.tiles[i]) or (i*7)%17!=0:continue
    add_loop("basin_current",Vector2((i%int(m.width))*24+12,floori(float(i)/float(m.width))*24+12),24,.38,str(count))
    count+=1
    if count>=3:break
 refresh()
func fixture(world:Node2D,key:String,path:String,offset:Vector2,extent:float,alpha:float,follow_visibility:bool=false):
 var anchor=world.get_node_or_null(path) as Node2D
 if not is_instance_valid(anchor):return
 add_loop(key,to_local(anchor.global_position)+offset,extent,alpha)
 if follow_visibility:bound_anchors[key]=anchor
func add_loop(key:String,at:Vector2,extent:float,alpha:float,suffix:String=""):
 var n=Loop.new();n.name="Loop_"+key+suffix
 if not n.configure(key,extent,reduced):n.free();return
 n.position=at;n.modulate.a=alpha
 add_child(n);spots[key+suffix]=n
func refresh():
 for k in spots:
  var n=spots[k]
  if not is_instance_valid(n):continue
  if bound_anchors.has(k):
   var anchor=bound_anchors[k]
   n.visible=is_instance_valid(anchor) and anchor.is_visible_in_tree()
  match k:
   "dark_seep":n.visible=state.dark_expanded() and state.g.darkTopology.get("light")==null
   "relay_meter":n.visible=bool(state.g.relayArray.get("solved",false))
   "twin_voices":n.visible=state.g.observations.has("memetic_trial_chamber_0")
   "canonical_reels":
    var domain=preload("res://scripts/MemeticDomain.gd")
    n.visible=state.g.observations.has("memetic_trial_archive_0") and not domain.completed(state.g,domain.spec_for_map(map_id))
   "relay_core_reels":n.visible=state.g.deadAirChapter.relay.phase=="verified"
   "relay_warning_meter":n.visible=state.g.deadAirChapter.relay.route=="preserve"
   "reverse_puddle":n.visible=state.g.interference.committed.has("INT-04")
func set_reduced(value:bool):
 reduced=value
 for n in spots.values():
  if is_instance_valid(n):n.set_reduced(value)
