extends RefCounted
# Physical changes are projected from the committed ledger; no second inventory.
static func attach_prop(objects:Node2D,node_name:String,art:Texture2D,at:Vector2,width:float,motion:bool):
	var prop=objects.get_node_or_null(node_name) as Sprite2D
	if is_instance_valid(prop):return
	prop=Sprite2D.new();prop.name=node_name;prop.texture=art;prop.scale=Vector2.ONE*width/art.get_width();prop.position=at;prop.z_index=6;prop.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;objects.add_child(prop)
	if motion:
		var t=prop.create_tween();t.tween_property(prop,"modulate:a",1.0,.32).from(0.0)
static func project(objects:Node2D,state,texture_lookup:Callable,reduce_motion:bool):
	if not state.flag("resolved"):return
	var current=str(state.g.map)
	for id in state.aftercare_definition:
		var d=state.aftercare_definition[id];var stage=state.aftercare_status(id)
		if current==d.room:
			var obj=objects.get_node_or_null("Point_"+d.point) as Sprite2D
			if is_instance_valid(obj) and stage>=2:
				var art=texture_lookup.call(d.action_asset) as Texture2D
				if art!=null and obj.texture!=art:
					if id=="cal" and obj.has_meta("chapter_art"):
						# Keep the original recorder in its physical location. A small
						# closed cassette case sits beside it rather than replacing it.
						if not objects.has_node("QuietCassetteCase"):attach_prop(objects,"QuietCassetteCase",art,obj.position+Vector2(15,-7),17,not reduce_motion)
						obj.modulate=Color("#bcb8ae")
					else:
						var height=minf(obj.texture.get_height()*obj.scale.y,14.0)
						obj.texture=art;obj.scale=Vector2.ONE*height/art.get_height();obj.offset=Vector2(0,-art.get_height()*.5);obj.visible=true
					if obj.has_meta("point"):
						var metadata=obj.get_meta("point").duplicate();metadata.label=d.action_label;obj.set_meta("point",metadata)
				if id=="inez":
					for child in ["DisplacedPostcard","RestoredPostcardSignal"]:
						var n=objects.get_node_or_null(child)
						if is_instance_valid(n):n.hide()
			var marker=objects.get_node_or_null("Marker_"+d.point)
			if is_instance_valid(marker):marker.visible=stage==1
		if current=="thirteen" and id=="inez" and stage==3:
			var actor=objects.get_node_or_null("Point_inez") as Sprite2D
			if is_instance_valid(actor):attach_prop(objects,"AftercareInezPostcard",texture_lookup.call("guest-postcard"),actor.position+Vector2(7,-15),11,not reduce_motion)
		if current=="motel" and id=="noor" and stage==3:
			var cups=objects.get_node_or_null("WaitingCups") as Sprite2D
			if is_instance_valid(cups):attach_prop(objects,"AftercareMaraBird",texture_lookup.call("guest-bird"),cups.position+Vector2(-11,-15),16,not reduce_motion)
	if current=="guest08":
		var tv=objects.get_node_or_null("Point_story-guest-eight-screen/RetainedVoice")
		if is_instance_valid(tv):tv.hide()
