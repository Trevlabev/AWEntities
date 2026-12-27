extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new()
	var added=s.data.environmentStories.keys().filter(func(id):return str(id).begins_with("story-quality-"))
	check(added.size()>=12,"at least 12 new optional authored inspectable environmental stories")
	for id in added:
		var spec=s.data.environmentStories[id];s.visit(spec.map)
		var p=s.map_data().points.filter(func(row):return row.id==id)
		check(p.size()==1,id+" exact native point")
		if p.size()!=1:continue
		var found=false
		for v in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var pos=Vector2i(p[0].x,p[0].y)+v
			if s.valid_cell(pos,s.map_data()) and s.point_at(pos).is_empty() and s.door_at(pos).is_empty():
				s.g.x=pos.x;s.g.y=pos.y;found=true;break
		check(found,id+" actual reachable approach")
		if not found:continue
		var before=s.g.evidence.duplicate(true);var result=s.interact(id)
		check(result.has("observation") and result.observation.first and s.g.observations.has(id),id+" actual optional observation")
		check(s.g.evidence==before,id+" no critical clue granted")
		var repeat=s.interact(id)
		check(repeat.has("observation") and not repeat.observation.first and s.g.observations.count(id)==1,id+" repeat does not duplicate")
	check(s.save_case("user://quality-story.json"),"actual native story save")
	var restored=State.new();check(restored.load_case("user://quality-story.json") and restored.g.observations==s.g.observations,"native reload preserves optional story record exactly")
	quit(1 if failures else 0)
