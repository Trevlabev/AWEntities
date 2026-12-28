extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func near(s,id):
 var p=s.map_data().points.filter(func(q):return q.id==id)[0]
 for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP]:
  var c=Vector2i(p.x,p.y)+d
  if s.valid_cell(c,s.map_data()) and s.point_at(c).is_empty() and s.door_at(c).is_empty():s.g.x=c.x;s.g.y=c.y;return
func door(s,target):
 var p=s.map_data().doors.filter(func(v):return v.to==target)[0]
 var route=s.route(Vector2i(p.x,p.y))
 if route.is_empty():return false
 for delta in route.steps:
  if not s.step(delta.x,delta.y):return false
 return s.g.map==target
func run():
 var s=State.new();s.choose("AWE-004");s.g.flags.training=true;s.g.flags.deployed=true;s.visit("motel");near(s,"story-keyrack")
 var original_party=s.g.party.duplicate(true);var original_anchors=s.g.anchors.duplicate(true);var credits=s.g.credits
 ck(not s.key_ritual_action("place").get("ok",false),"unobserved key cannot be displaced")
 var r=s.interact("story-keyrack")
 ck(not s.key_ritual_action("place").get("ok",false),"cannot displace without permission and documented register")
 near(s,"clerk");s.interact("clerk");near(s,"registerClue");s.interact("registerClue");near(s,"story-keyrack")
 ck(s.interact("story-keyrack").get("artifact","")=="key","observed object offers contextual physical procedure")
 ck(not s.ritual_choice("key",0).ok,"generic quiz API cannot bypass physical procedure")
 ck(s.key_ritual_action("place").get("ok",false) and s.g.rituals.key.step==1,"physically place key in tray")
 ck(not s.key_ritual_action("attest").get("ok",false),"cannot attest before independent threshold observation")
 ck(s.g.party==original_party and s.g.anchors==original_anchors and s.g.credits==credits,"no simulated combat or reward at placement")
 var p="user://key-placed.json";ck(s.save_case(p),"save placed key")
 var restored=State.new();ck(restored.load_case(p) and restored.g.rituals.key.step==1,"restore actual intermediate position")
 s=restored;original_party=s.g.party.duplicate(true);original_anchors=s.g.anchors.duplicate(true);ck(door(s,"hall"),"real door route into corridor")
 near(s,"key-staff-hatch");r=s.interact("key-staff-hatch")
 ck(s.g.rituals.key.step==2 and r.message.contains("latch"),"actual physical threshold contradicts the tray")
 ck(not s.use_artifact("key").ok and not s.key_ritual_action("attest").get("ok",false),"unbound key does not open shortcut or attain relation remotely")
 ck(door(s,"motel"),"real return to reception");near(s,"story-keyrack")
 ck(s.key_ritual_action("attest").get("bound",false),"attest returned relationship")
 ck(s.g.credits==credits+10 and s.g.anchors==original_anchors and s.g.party==original_party,"no anchor usage or creature enrollment; credit once")
 ck(not s.key_ritual_action("attest").get("ok",false),"no replay reward")
 ck(door(s,"hall"),"return to shutter");near(s,"key-staff-hatch")
 ck(s.interact("key-staff-hatch").get("artifact_use","")=="key","contextual use, not a generic equipment action")
 ck(s.use_artifact("key").ok and s.g.rituals.key.traced and s.g.traversal.has("staff-passage"),"exact trace establishes actual passage")
 ck(s.valid_cell(Vector2i(7,9),s.map_data()) and s.valid_cell(Vector2i(7,10),s.map_data()),"actual newly navigable cells")
 ck(not s.use_artifact("key").ok and s.g.credits==credits+18,"one-time research and credits")
 ck(door(s,"office"),"unlocked shortcut reaches real staff office")
 near(s,"key-staff-ledger");s.interact("key-staff-ledger")
 ck(s.g.observations.has("key-staff-ledger"),"optional authored departure record is discoverable")
 ck(door(s,"hall"),"return through shortcut")
 var z="user://key-final.json";ck(s.save_case(z),"save qualified relation")
 var x=State.new();ck(x.load_case(z) and x.g.rituals.key.traced and x.g.traversal.has("staff-passage"),"restore key and traversal together")
 var bad=s.g.duplicate(true);bad.traversal.erase("staff-passage");ck(not x.stage_portable_record(JSON.stringify({"native_version":1,"case":bad}).to_utf8_buffer()).ok,"reject contradictory trace and passage")
 quit(1 if fails else 0)
