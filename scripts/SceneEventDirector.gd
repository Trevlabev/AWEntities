extends Node2D
# Presentation-only actor blocking, light and camera. State supplies authored
# event beats and independently commits all facts and gameplay consequences.
const Poses=preload("res://scripts/ActorPoseLibrary.gd")
const PlaceNarrative=preload("res://scripts/NarrativeEnvironment.gd")
var camera:Camera2D
var objects:Node
var rhea:Sprite2D
# Rhea may already exist as a real authored field actor. Borrow that
# sprite for a scripted performance instead of rendering a second Rhea.
# All movement/visibility here is presentation-only and restored at cleanup.
const RHEA_NATIVE_POINTS=["Point_rhea-reception","Point_rival","Point_rhea-field","Point_rhea-closing","Point_rhea-midpoint","Point_rhea-thirteen"]
var rhea_native_snapshot:Dictionary={}
var suppressed_native_rhea:Array[Sprite2D]=[]
var vale:Sprite2D
var saved_vale:Dictionary={}
var field_actor:Sprite2D
var field_original:Dictionary={}
var light:CanvasModulate
var motion:Tween
var doorway_overlay:Sprite2D
var running=false
var reunion:Dictionary={}
var reduce_motion=false
var return_zoom=Vector2(2,2)
func configure(owner_camera:Camera2D,object_root:Node,reduced:bool=false):
	reduce_motion=reduced
	name="SceneEventDirector";camera=owner_camera;objects=object_root;return_zoom=camera.zoom
	vale=objects.get_node_or_null("Point_briefing") as Sprite2D
	if is_instance_valid(vale):saved_vale={"texture":vale.texture,"scale":vale.scale,"offset":vale.offset}
	light=CanvasModulate.new();light.name="SceneLight";light.color=Color.WHITE;add_child(light)
func foot(x:float,y:float)->Vector2:return Vector2(x*24+12,y*24+24)
func native_rhea_actors()->Array[Sprite2D]:
	var result:Array[Sprite2D]=[]
	if not is_instance_valid(objects):return result
	for id in RHEA_NATIVE_POINTS:
		var candidate=objects.get_node_or_null(id) as Sprite2D
		if is_instance_valid(candidate) and candidate.visible and not candidate.get_meta("evaluation_terminal",false):
			result.append(candidate)
	return result
func ensure_rhea()->Sprite2D:
	if is_instance_valid(rhea):return rhea
	var actors=native_rhea_actors()
	if not actors.is_empty():
		rhea=actors[0]
		rhea_native_snapshot={"texture":rhea.texture,"scale":rhea.scale,"offset":rhea.offset,"position":rhea.position,"visible":rhea.visible,"modulate":rhea.modulate,"z_index":rhea.z_index,"markers":[]}
		for child in rhea.get_children():
			if child is CanvasItem and str(child.name) in ["MidpointSignal","ClockInvitation","ObjectiveSignal"]:
				rhea_native_snapshot.markers.append({"node":child,"visible":child.visible});child.hide()
		# Keep the field actor in ordinary object ordering; it already has
		# a correct foot anchor and current native sprite identity.
		return rhea
	rhea=Sprite2D.new();rhea.name="CinematicRhea";rhea.z_index=7;add_child(rhea)
	perform_pose(rhea,"rhea","idle");rhea.position=foot(17.5,6)
	return rhea
func _process(_delta:float):
	# An authored point can become admitted during a scene (e.g. the third
	# motel clue opens the midpoint). Ensure a single visible performer even
	# if an existing field projection appears after cinematic staging.
	if not running or not is_instance_valid(rhea):return
	for actor in native_rhea_actors():
		if actor==rhea:continue
		if actor not in suppressed_native_rhea:suppressed_native_rhea.append(actor)
		actor.hide()
func perform_pose(actor:Sprite2D,role:String,key:String):
	Poses.set_world_pose(actor,role,key,38.0,reduce_motion)
# The actors are the real visible June and Rhea nodes in Operations.
# Move them temporarily within their existing adjacent cell marks while the
# dialogue owns control; state position and collision remain untouched.
func reunion_actors()->bool:
	if not reunion.is_empty():return true
	var j=objects.get_node_or_null("Point_return-june") as Sprite2D
	var r=objects.get_node_or_null("Point_rhea-closing") as Sprite2D
	if not is_instance_valid(j) or not is_instance_valid(r) or not j.visible or not r.visible:return false
	if j.position.distance_to(r.position)>25.0:return false
	for row in [["june",j],["rhea",r]]:
		var actor:Sprite2D=row[1]
		reunion[row[0]]={"actor":actor,"position":actor.position,"texture":actor.texture,"offset":actor.offset,"scale":actor.scale}
	return true
func settle_reunion(relief:bool):
	if not reunion_actors():return
	var j:Sprite2D=reunion.june.actor;var r:Sprite2D=reunion.rhea.actor
	var start:Vector2=reunion.rhea.position;var toward:Vector2=(reunion.june.position-start).normalized()
	r.position=start+toward*7.0
	perform_pose(r,"rhea","relieved" if relief else "concern")
	perform_pose(j,"june","relieved" if relief else "concern")
func restore_reunion():
	for row in reunion.values():
		var actor:Sprite2D=row.actor
		if not is_instance_valid(actor):continue
		Poses.stop_world_motion(actor);actor.texture=row.texture;actor.offset=row.offset;actor.scale=row.scale;actor.position=row.position
	reunion.clear()
func focus(target:Vector2,zoom:float):
	if reduce_motion:return
	motion.tween_property(camera,"position",target,.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	motion.tween_property(camera,"zoom",Vector2.ONE*zoom,.42).set_trans(Tween.TRANS_SINE)
func play(action:String):
	if not is_instance_valid(camera) or not is_instance_valid(objects):return
	running=true
	if motion and motion.is_valid():motion.kill()
	motion=create_tween().set_parallel(true)
	# A reduced-motion pose-only beat still needs a valid completed tween.
	motion.tween_interval(.01)
	var phone=objects.get_node_or_null("Point_call") as Node2D
	match action:
		"vestigia_held","vestigia_home","vestigia_motel","vestigia_archive":
			var key={"vestigia_held":"held","vestigia_home":"home","vestigia_motel":"motel","vestigia_archive":"archive"}[action]
			var target=objects.get_node_or_null("Point_vestigia-witness-"+key) as Node2D
			if is_instance_valid(target):focus(target.position+Vector2(0,14),2.22)
		"return_june_approach":
			if not reunion_actors():return
			var j:Sprite2D=reunion.june.actor;var r:Sprite2D=reunion.rhea.actor
			var start:Vector2=reunion.rhea.position;var target:Vector2=start+(reunion.june.position-start).normalized()*7.0
			perform_pose(j,"june","relieved")
			if reduce_motion:settle_reunion(false)
			else:
				motion.tween_method(func(v:float):
					if is_instance_valid(r):
						r.position=start.lerp(target,v);Poses.set_world_walk(r,"rhea",target-start,start.distance_to(r.position),36.0,false)
					,0.0,1.0,.60).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				motion.chain().tween_callback(func():settle_reunion(false))
				focus((j.position+target)*.5+Vector2(0,12),2.25)
		"return_june_hold":settle_reunion(false)
		"return_june_relief":settle_reunion(true)
		"june_depart_walk":
			# A009 is already the voluntary exit beat. This walks the actual
			# platform actor along the canonical open horizontal station lane.
			var actor=objects.get_node_or_null("Point_dark-june-platform") as Sprite2D
			var door=objects.get_node_or_null("Point_dark-exit-note") as Node2D
			if not is_instance_valid(actor) or not is_instance_valid(door) or not actor.visible:return
			if field_original.is_empty():field_actor=actor;field_original={"texture":actor.texture,"scale":actor.scale,"offset":actor.offset,"position":actor.position}
			var start:Vector2=field_original.position
			var travel=door.position-start
			if absf(travel.y)>24.0 or absf(travel.x)<24.0:return
			var target=start+Vector2(signf(travel.x)*minf(absf(travel.x)-12.0,120.0),0.0)
			if reduce_motion:perform_pose(actor,"june","relieved")
			else:
				motion.tween_method(func(v:float):
					if is_instance_valid(actor):
						actor.position=start.lerp(target,v);Poses.set_world_walk(actor,"june",target-start,start.distance_to(actor.position),38.0,false)
					,0.0,1.0,1.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				motion.chain().tween_callback(func():perform_pose(actor,"june","relieved"))
				focus((start+target)*.5+Vector2(0,2),1.85)
		"june_realm":
			for id in ["astral-guide","astral-june","dark-june-street","dark-june","dark-june-platform","realm-june-return"]:
				var actor=objects.get_node_or_null("Point_"+id) as Sprite2D
				if is_instance_valid(actor):
					if field_original.is_empty():field_actor=actor;field_original={"texture":actor.texture,"scale":actor.scale,"offset":actor.offset,"position":actor.position}
					perform_pose(actor,"june","talk");focus(actor.position+Vector2(-10,9),2.25);break
		"rhea_field":
			var actor=objects.get_node_or_null("FieldRhea") as Sprite2D
			if not is_instance_valid(actor):actor=objects.get_node_or_null("Point_rhea-field") as Sprite2D
			if is_instance_valid(actor):
				if field_original.is_empty():field_actor=actor;field_original={"texture":actor.texture,"scale":actor.scale,"offset":actor.offset,"position":actor.position}
				perform_pose(actor,"rhea","concern");focus(actor.position+Vector2(0,12),2.05)
		"rhea_midpoint","rhea_refuge":
			var actor=objects.get_node_or_null("Point_rhea-midpoint" if action=="rhea_midpoint" else "Point_rhea-thirteen") as Sprite2D
			if is_instance_valid(actor):
				if field_original.is_empty():field_actor=actor;field_original={"texture":actor.texture,"scale":actor.scale,"offset":actor.offset,"position":actor.position}
				perform_pose(actor,"rhea","concern");focus(actor.position+Vector2(-11,13),2.3)
		"lab_overview":
			focus(foot(9.5,5),2.06)
		"lab_memetic","lab_patterned","lab_astral":
			var target_name={"lab_memetic":"starter1","lab_patterned":"starter4","lab_astral":"starter7"}[action]
			var pod=objects.get_node_or_null("Point_"+target_name) as Sprite2D
			if is_instance_valid(pod):focus(pod.position+Vector2(0,18),2.75)
		"lab_rhea":
			var actor=objects.get_node_or_null("Point_rival") as Sprite2D
			if is_instance_valid(actor):
				if field_original.is_empty():field_actor=actor;field_original={"texture":actor.texture,"scale":actor.scale,"offset":actor.offset,"position":actor.position}
				perform_pose(actor,"rhea","talk");focus(actor.position+Vector2(-14,-7),2.3)
		"inez_interview","cal_interview":
			var role="inez" if action.begins_with("inez") else "cal"
			var actor=objects.get_node_or_null("Point_"+role) as Sprite2D
			if is_instance_valid(actor):
				if field_original.is_empty():field_actor=actor;field_original={"texture":actor.texture,"scale":actor.scale,"offset":actor.offset,"position":actor.position}
				perform_pose(actor,role,"concern");focus(actor.position+Vector2(0,16),2.18)
		"officer_registration","officer_paperwork","officer_dispatch","officer_safety":
			var actor=objects.get_node_or_null("Point_register") as Sprite2D
			if not is_instance_valid(actor):actor=objects.get_node_or_null("Point_deploy") as Sprite2D
			if is_instance_valid(actor):
				if field_original.is_empty():field_actor=actor;field_original={"texture":actor.texture,"scale":actor.scale,"offset":actor.offset,"position":actor.position}
				var performance="paperwork" if action=="officer_paperwork" else "safety" if action=="officer_safety" else "talk"
				perform_pose(actor,"officer",performance);focus(actor.position+Vector2(0,11),2.15)
		"mara_resolve":
			var actor=objects.get_node_or_null("Point_clerk") as Sprite2D
			if is_instance_valid(actor):
				if field_original.is_empty():field_actor=actor;field_original={"texture":actor.texture,"scale":actor.scale,"offset":actor.offset,"position":actor.position}
				perform_pose(actor,"mara","resolve");focus(actor.position+Vector2(0,12),2.18)
		"mara_desk","mara_key","noor_first","noor_concern":
			var is_mara=action.begins_with("mara")
			var actor=objects.get_node_or_null("Point_clerk" if is_mara else "Point_occupant") as Sprite2D
			if is_instance_valid(actor):
				if field_original.is_empty():field_actor=actor;field_original={"texture":actor.texture,"scale":actor.scale,"offset":actor.offset,"position":actor.position}
				var role="mara" if is_mara else "occupant"
				if action=="mara_key":
					var start=actor.position;var end=field_original.position+Vector2(26,10)
					motion.tween_method(func(t:float):
						if is_instance_valid(actor):
							actor.position=start.lerp(end,t);Poses.set_world_walk(actor,role,end-start,start.distance_to(actor.position),38.0,reduce_motion)
						,0.0,1.0,.85)
					motion.chain().tween_callback(func():if is_instance_valid(actor):perform_pose(actor,role,"concern"))
					motion.tween_property(light,"color",Color("#b9a18f"),.7)
					focus(end+Vector2(0,15),2.30)
				else:
					perform_pose(actor,role,"concern" if action=="noor_concern" else "talk");focus(actor.position+Vector2(13,18),2.22)
					if action=="noor_concern":motion.tween_property(light,"color",Color("#9fa6bf"),.65)
		"rhea_arrives":
			var actor=ensure_rhea()
			var origin=foot(1.4,6);var end=foot(12.5,6)
			actor.position=end if reduce_motion else origin
			if not reduce_motion:
				motion.tween_method(func(p:float):
					if is_instance_valid(actor):
						actor.position=origin.lerp(end,p);Poses.set_world_walk(actor,"rhea",end-origin,origin.distance_to(actor.position),38.0,reduce_motion)
					,0.0,1.0,1.7).set_trans(Tween.TRANS_SINE)
				motion.chain().tween_callback(func():if is_instance_valid(actor):perform_pose(actor,"rhea","concern"))
			focus(end+Vector2(0,12),2.15)
		"rhea_carrier","rhea_anchor":
			var actor=ensure_rhea();var obj=objects.get_node_or_null("Point_benediction" if action=="rhea_carrier" else "Point_resolve") as Node2D
			if is_instance_valid(obj) and action=="rhea_anchor":actor.position=obj.position+Vector2(-28,22)
			elif is_instance_valid(obj):
				var from=actor.position;var to=foot(14,6)
				if reduce_motion:actor.position=to
				else:
					motion.tween_method(func(t:float):
						if is_instance_valid(actor):
							actor.position=from.lerp(to,t);Poses.set_world_walk(actor,"rhea",to-from,from.distance_to(actor.position),38.0,reduce_motion)
						,0.0,1.0,.55).set_trans(Tween.TRANS_SINE)
					motion.chain().tween_callback(func():if is_instance_valid(actor):perform_pose(actor,"rhea","concern"))
			perform_pose(actor,"rhea","concern");focus(actor.position+Vector2(18,8),2.3)
			motion.tween_property(light,"color",Color("#c8b6a4") if action=="rhea_carrier" else Color("#e0ddd0"),.65)
		"room_reveal":
			# The gameplay threshold is already unlocked by the actual third clue.
			# Present that physical doorway, not a fabricated location or cutscene flag.
			for obj in objects.get_children():
				if obj is Node2D and obj.has_meta("portal") and obj.get_meta("portal").to=="thirteen":
					focus(obj.position+Vector2(-28,18),2.2)
					if obj is Sprite2D and not reduce_motion:
						doorway_overlay=PlaceNarrative.doorway_before(obj)
						if is_instance_valid(doorway_overlay):
							var reveal=doorway_overlay.create_tween();reveal.tween_property(doorway_overlay,"modulate:a",0.0,.74);reveal.tween_callback(func():if is_instance_valid(doorway_overlay):doorway_overlay.queue_free();doorway_overlay=null)
					break
			if not reduce_motion:motion.tween_property(light,"color",Color("#e4d5c2"),.4).from(Color("#9b8b9f"))
		"carrier_signal":
			var obj=objects.get_node_or_null("Point_benediction") as Node2D
			if is_instance_valid(obj):focus(obj.position+Vector2(0,12),2.65)
			motion.tween_property(light,"color",Color("#9b8b9f"),.45)
		"episode_record":
			var board=objects.get_node_or_null("Point_story-caseboard") as Node2D
			if is_instance_valid(board):focus(board.position+Vector2(0,-8),2.25)
		"episode_june":
			var june=objects.get_node_or_null("Point_return-june") as Node2D
			if is_instance_valid(june):focus(june.position+Vector2(0,10),2.28)
		"rhea_closing":
			var actor=objects.get_node_or_null("Point_rhea-closing") as Sprite2D
			if is_instance_valid(actor):
				if field_original.is_empty():field_actor=actor;field_original={"texture":actor.texture,"scale":actor.scale,"offset":actor.offset,"position":actor.position}
				perform_pose(actor,"rhea","talk");focus(actor.position+Vector2(-14,10),2.3)
		"rhea_motel","rhea_hall","rhea_refuge_intro":
			var actor=ensure_rhea()
			var key="Point_clerk" if action=="rhea_motel" else "Point_broadcastClue" if action=="rhea_hall" else "Point_occupant"
			var ref=objects.get_node_or_null(key) as Node2D
			if is_instance_valid(ref):actor.position=ref.position+Vector2(38,20)
			perform_pose(actor,"rhea","talk");focus(actor.position+Vector2(-8,10),2.12)
		"rhea_dispatch":
			var actor=ensure_rhea();var desk=objects.get_node_or_null("Point_deploy") as Node2D
			if rhea_native_snapshot.is_empty() and is_instance_valid(desk):actor.position=desk.position+Vector2(38,22)
			perform_pose(actor,"rhea","talk");focus(actor.position+Vector2(-12,12),2.22)
		"rhea_recording":
			var actor=ensure_rhea();var tape=objects.get_node_or_null("Point_story-guest-eight-tape") as Node2D
			if is_instance_valid(tape):actor.position=tape.position+Vector2(18,24)
			perform_pose(actor,"rhea","concern");focus(actor.position+Vector2(12,18),2.24)
		"rhea_guest":
			var actor=ensure_rhea();var card=objects.get_node_or_null("Point_story-guest-four-card") as Node2D
			if is_instance_valid(card):actor.position=card.position+Vector2(-18,24)
			perform_pose(actor,"rhea","concern");focus(actor.position+Vector2(12,18),2.25)
		"vale_briefing":
			if is_instance_valid(vale):perform_pose(vale,"vale","talk");focus(vale.position+Vector2(0,21),2.26)
		"phone_ring":
			if is_instance_valid(vale):perform_pose(vale,"vale","concern")
			motion.tween_property(light,"color",Color("#7792aa"),.24).from(Color("#f2eee1"))
			if is_instance_valid(phone):focus(phone.position+Vector2(0,18),2.35)
		"vale_concern":
			if is_instance_valid(vale):perform_pose(vale,"vale","concern");focus(vale.position+Vector2(12,22),2.26)
			motion.tween_property(light,"color",Color("#a2b1bd"),.55)
		"rhea_enter":
			var actor=ensure_rhea();var origin=foot(17.5,6)
			var end=foot(12,6);actor.position=end if reduce_motion else origin
			if not reduce_motion:
				motion.tween_method(func(p:float):
					if is_instance_valid(actor):
						actor.position=origin.lerp(end,p);Poses.set_world_walk(actor,"rhea",end-origin,origin.distance_to(actor.position),38.0,reduce_motion)
				,0.0,1.0,1.3).set_trans(Tween.TRANS_LINEAR)
			focus(foot(13,6),2.30)
			motion.chain().tween_callback(func():if is_instance_valid(actor):perform_pose(actor,"rhea","concern"))
		"rhea_concern":
			var actor=ensure_rhea();actor.position=foot(12,6);perform_pose(actor,"rhea","concern");focus(actor.position+Vector2(-9,5),2.3)
		"rhea_depart":
			var actor=ensure_rhea()
			var origin=foot(12,6);var destination=foot(18.75,7)
			actor.position=destination if reduce_motion else origin
			perform_pose(actor,"rhea","idle")
			if not reduce_motion:
				motion.tween_method(func(t:float):
					if is_instance_valid(actor):
						actor.position=origin.lerp(destination,t)
						Poses.set_world_walk(actor,"rhea",destination-origin,origin.distance_to(actor.position),38.0,reduce_motion)
					,0.0,1.0,1.2).set_trans(Tween.TRANS_SINE)
				motion.chain().tween_property(actor,"modulate:a",0.0,.35)
			else:actor.hide()
			focus(destination+Vector2(-36,5),2.12)
		"vale_relief":
			if is_instance_valid(vale):perform_pose(vale,"vale","talk");focus(vale.position+Vector2(15,23),2.23)
			motion.tween_property(light,"color",Color.WHITE,.6)
func reset():
	if motion and motion.is_valid():motion.kill()
	if is_instance_valid(doorway_overlay):doorway_overlay.queue_free();doorway_overlay=null
	restore_reunion()
	if is_instance_valid(vale) and not saved_vale.is_empty():
		Poses.stop_world_motion(vale);vale.texture=saved_vale.texture;vale.scale=saved_vale.scale;vale.offset=saved_vale.offset
	if is_instance_valid(field_actor) and not field_original.is_empty():
		Poses.stop_world_motion(field_actor);field_actor.texture=field_original.texture;field_actor.scale=field_original.scale;field_actor.offset=field_original.offset;field_actor.position=field_original.position
	if is_instance_valid(rhea):
		if rhea_native_snapshot.is_empty():rhea.queue_free()
		else:
			Poses.stop_world_motion(rhea);rhea.texture=rhea_native_snapshot.texture;rhea.scale=rhea_native_snapshot.scale;rhea.offset=rhea_native_snapshot.offset;rhea.position=rhea_native_snapshot.position
			rhea.visible=rhea_native_snapshot.visible;rhea.modulate=rhea_native_snapshot.modulate;rhea.z_index=rhea_native_snapshot.z_index
			for marker in rhea_native_snapshot.markers:
				if is_instance_valid(marker.node):marker.node.visible=marker.visible
	for actor in suppressed_native_rhea:
		if is_instance_valid(actor):actor.show()
	suppressed_native_rhea.clear();rhea_native_snapshot.clear();rhea=null
	if is_instance_valid(light):light.color=Color.WHITE
	if is_instance_valid(camera):camera.zoom=return_zoom;camera.reset_smoothing()
	running=false
	queue_free()
