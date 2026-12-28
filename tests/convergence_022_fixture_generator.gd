extends SceneTree
const State=preload("res://scripts/State.gd")
func near(s,id):
 var p=s.map_data().points.filter(func(q):return q.id==id)[0]
 for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP]:
  var c=Vector2i(p.x,p.y)+d
  if s.valid_cell(c,s.map_data()) and s.point_at(c).is_empty() and s.door_at(c).is_empty():s.g.x=c.x;s.g.y=c.y;return
func _initialize():
 var out=OS.get_environment("AWE_022_FIXTURES")
 var s=State.new();s.choose("AWE-004");s.g.name="Field Recruit";s.g.flags.training=true;s.g.flags.rival=true;s.g.flags.deployed=true;s.visit("motel")
 near(s,"clerk");s.interact("clerk")
 near(s,"registerClue");s.interact("registerClue")
 near(s,"story-keyrack");assert(s.save_case(out+"/key-start.json"))
 s=State.new();s.choose("AWE-004");s.g.name="Field Recruit";s.g.flags.training=true;s.visit("lab");s.g.x=15;s.g.y=8
 s.interact("rival");s.g.party[0].hp=1;assert(s.save_case(out+"/rhea-eval.json"))
 s=State.new();s.choose("AWE-001");s.g.name="Field Recruit";s.g.flags.training=true;s.g.flags.rival=true;s.g.flags.deployed=true;s.visit("road");s.g.x=9;s.g.y=4;assert(s.save_case(out+"/field-start.json"))
 s=State.new();s.choose("AWE-004");s.g.name="Field Recruit";s.g.flags.training=true;s.g.flags.rival=true;s.g.flags.deployed=true;s.visit("road");s.g.x=15;s.g.y=9;assert(s.save_case(out+"/cut-priority.json"))
 print("Actual candidate fixture records generated");quit()
