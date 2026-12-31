extends SceneTree
var checks=0
var failed=0
func _initialize():
	call_deferred("run")
func check(condition:bool,label:String):
	checks+=1
	if not condition:
		failed+=1;printerr("FAIL: ",label)
func expected(s)->Vector2i:
	var p=s.adjacent_point()
	return Vector2i(p.x,p.y) if not p.is_empty() else Vector2i(-1,-1)
func run():
	var script=load("res://scripts/FieldWayfinding.gd")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--overlay="):script=load(arg.trim_prefix("--overlay="))
	var w=script.new()
	var s=load("res://scripts/State.gd").new()
	if not w.has_method("preview_adjacent") or not w.has_method("invalidate_adjacency"):
		check(false,"field projection has a bounded idle cadence without changing authoritative interactions")
		w.free();quit(1);return
	for map in ["reception","lab","operations","motel","astral","dark_station","alder_habitat","broadcast_ridge"]:
		if not s.data.maps.has(map):continue
		s.new_case();s.g.map=map
		var points=s.field_points()
		for p in points:
			for delta in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
				var at=Vector2i(p.x,p.y)-delta
				if not s.valid_cell(at,s.map_data()):continue
				s.g.x=at.x;s.g.y=at.y
				s.g.dir="right" if delta==Vector2i.RIGHT else "left" if delta==Vector2i.LEFT else "up" if delta==Vector2i.UP else "down"
				check(w.preview_adjacent(s,1.0/60)==expected(s),"move/facing "+map+" "+str(at))
		w.invalidate_adjacency()
		var result=expected(s)
		var before=JSON.stringify(s.g)
		for i in 20:check(w.preview_adjacent(s,1.0/60)==result,"idle parity "+map)
		check(JSON.stringify(s.g)==before,"preview does not mutate durable state "+map)
		check(w.preview_adjacent(s,1.0)==expected(s),"idle fallback refresh "+map)
	# Same tile/facing; native removal of a point while we stand beside it.
	# Exercise both the explicit refresh and bounded-idle fallback.
	s.new_case()
	var tested=0
	for point in s.map_data().points:
		s.g.x=int(point.x)-1;s.g.y=int(point.y);s.g.dir="right"
		w.invalidate_adjacency()
		var native=s.adjacent_point()
		if native.get("id","")!=point.id:continue
		var previous=w.preview_adjacent(s,0)
		var site=s.Population.site(str(s.g.map),point)
		s.g.fieldPopulation.resolved[site]=true
		var after=expected(s)
		if after==previous:
			s.g.fieldPopulation.resolved.erase(site);continue
		check(w.preview_adjacent(s,.126)==after,"same-cell availability changes at bounded idle cadence")
		s.g.fieldPopulation.resolved.erase(site)
		w.invalidate_adjacency()
		check(w.preview_adjacent(s,0)==previous,"native point restoration on explicit HUD refresh")
		tested+=1;break
	check(tested==1,"same-cell state change exercised against native point")
	s.new_case();s.g.map="lab";s.g.x=10;s.g.y=6
	w.invalidate_adjacency()
	var before=Time.get_ticks_usec()
	for i in 1000:expected(s)
	var full=Time.get_ticks_usec()-before
	before=Time.get_ticks_usec()
	for i in 1000:w.preview_adjacent(s,1.0/60)
	var preview=Time.get_ticks_usec()-before
	print("1000 native lab marker ticks baseline_usec=",full," candidate_usec=",preview)
	check(preview<full*.65,"idle native marker compute drops at least 35%")
	w.invalidate_adjacency()
	check(w.preview_adjacent(s,0)==expected(s),"refresh invalidation forces exact projection")
	w.free()
	print("CHECKS ",checks-failed,"/",checks)
	quit(1 if failed else 0)
