extends SceneTree
const State=preload("res://scripts/State.gd")
const Progress=preload("res://scripts/EntityProgression.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var s=State.new()
 var path="user://vox-old-dead-air.json"
 ck(s.load_case(path),"exact pre-expansion chapter record loads")
 ck(s.g.deadAirChapter.phase=="closed","prior chapter closed")
 ck(s.data.entities.size()==151,"canonical IDs unchanged")
 var species=func():return s.active_habitat_profile("broadcast_ridge").entries.map(func(e):return e.species)
 ck(not "AWE-099" in species.call() and not "AWE-100" in species.call(),"no speculative pre-Relay releases")
 s.visit("broadcast_ridge")
 ck(not s.field_points().any(func(p):return p.id=="research-packet-broadcast-fam-040"),"folio stays hidden before Relay closes")
 # Isolated post-closure branch fixture, not a claimed earned chapter playthrough.
 s.g.deadAirChapter.relay={"phase":"closed","consent":true,"records":["flood_log","rain_gauge","retained_phrase"],"route":"quiet","delivered":true}
 ck("AWE-099" in species.call() and "AWE-100" in species.call(),"native post-Relay habitat entries")
 ck(s.field_points().any(func(p):return p.id=="research-packet-broadcast-fam-040"),"walkable optional folio after closure")
 var u=s.owned_unit("AWE-099",16)
 ck(u.moves.has("Mimetic Pulse") and u.moves.has("Borrowed Syllable"),"actual unit learns filtration techniques")
 ck(not Progress.manifestation(s.data,u,s.g).ready,"level alone not enough")
 var proof={"research":{"AWE-099":{"proof":{"ics_signal-filter-study":true}}}}
 ck(not Progress.manifestation(s.data,u,proof).ready,"species-wide evidence not enough")
 u.ics.discoveries=["signal-filter-study"]
 ck(Progress.manifestation(s.data,u,proof).ready,"exact individual and native proof")
 var evolved=Progress.manifested(s.data,u,proof)
 ck(evolved.to=="AWE-100" and evolved.unit.specimen_id==u.specimen_id,"canonical manifestation retains identity")
 ck(evolved.unit.moves.has("Harmonic Shelter") and evolved.unit.moves.has("Dissonant Resolution"),"mature learnset")
 var bank=JSON.parse_string(FileAccess.get_file_as_string("res://data/kinesis-iii-anima.json")).species
 for id in ["AWE-099","AWE-100"]:
  for view in ["front","back"]:
   var asset="res://assets/sprites/"+id+"-"+view+".png"
   ck(ResourceLoader.exists(asset),"sprite "+asset)
   var actions=bank[id].views[view].actions
   ck(actions.size()==11,"eleven canonical motion actions")
   for action in actions:
    var m=str(actions[action].path)
    ck(ResourceLoader.exists(m) and load(m)!=null,"imported motion "+m)
 print("VOX NATIVE ",checks," checks / ",fails," failures")
 quit(int(fails>0))
