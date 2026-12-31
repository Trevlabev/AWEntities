extends Node2D
const Loop=preload("res://scripts/CoherenceLocalLoop.gd")
var state
var map_id:String
var reduced:bool
var spots:Dictionary={}
# Each location is linked to a real authored fixture or terrain mask.
func configure(world:Node2D,s,low:bool):
 name="CoherenceFieldLoops";state=s;map_id=str(s.g.map);reduced=low
 match map_id:
  "road":fixture(world,"lamp_moths","FloorDetails/ArtDirection/Dressing_01",Vector2(0,-26),42,.58)
  "reception":fixture(world,"desk_dust","FloorDetails/ArtDirection/Dressing_02",Vector2(0,-12),55,.35)
  "lab":fixture(world,"desk_dust","FloorDetails/ArtDirection/Dressing_01",Vector2(0,-12),52,.32)
  "astral":fixture(world,"astral_stones","Objects/Point_astral-terminus",Vector2(0,-30),59,.67)
  "dark_street":fixture(world,"puddle","Objects/Point_dark-loop-marker",Vector2(5,7),41,.62)
  "dark_station":fixture(world,"station_glass","Objects/Point_dark-ticket-window",Vector2(0,-26),30,.42)
  "relay":fixture(world,"relay_meter","Objects/Point_relay-calibration",Vector2(0,-19),24,.82)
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
func fixture(world:Node2D,key:String,path:String,offset:Vector2,extent:float,alpha:float):
 var anchor=world.get_node_or_null(path) as Node2D
 if not is_instance_valid(anchor):return
 add_loop(key,to_local(anchor.global_position)+offset,extent,alpha)
func add_loop(key:String,at:Vector2,extent:float,alpha:float,suffix:String=""):
 var n=Loop.new();n.name="Loop_"+key+suffix
 if not n.configure(key,extent,reduced):n.free();return
 n.position=at;n.modulate.a=alpha
 add_child(n);spots[key+suffix]=n
func refresh():
 for k in spots:
  var n=spots[k]
  match k:
   "relay_meter":n.visible=bool(state.g.relayArray.get("solved",false))
   "twin_voices":n.visible=state.g.observations.has("memetic_trial_chamber_0")
   "reverse_puddle":n.visible=state.g.interference.committed.has("INT-04")
func set_reduced(value:bool):
 reduced=value
 for n in spots.values():n.set_reduced(value)
