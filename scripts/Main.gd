extends Node2D
const State=preload("res://scripts/State.gd")
var state=State.new()
var world:Node2D
var player:Sprite2D
var partner:Sprite2D
var camera:Camera2D
var ui:CanvasLayer
var screen:Control
var hud:Control
var layer:Control
var title_layer:Control
var opening_layer:Control
var opening_index=-1
var opening_epoch=0
var opening_motion:Tween
var field_stage=-1
var field_actor:Sprite2D
var opening_clock:Sprite2D
var field_signal:Node2D
var field_lines:Array=[]
var field_text:Label
var field_next:Button
var field_text_motion:Tween
const OPENING=[
	{"art":"bureau","tag":"DIRECTORATE CHARTER / 01","line":"Reality is a provisional agreement. Some things do not agree.","duration":5.4},
	{"art":"motel","tag":"FIELD RECORD / STILLWATER","line":"A place can remember someone who was never there. A record can precede an event.","duration":6.0},
	{"art":"bureau","tag":"EPISODE 0 / ORIENTATION","line":"Your assignment: understand the impossible. Report to Personnel & Training.","duration":5.6}]
var battle_layer:Control
var music:AudioStreamPlayer
var manifest:Array
var music_key=""
var music_positions={}
var music_loop_end=0.0
var music_loop_start=0.0
var motion:Tween
var busy=false
var shown_map=""
var running=false
var modal=false
var next_step=0.0
var queue:Array=[]
var wanted_point:Dictionary={}
var page_queue:Array=[]
var panel_done:Callable
var current_panel:Control
var hint:Label
var loc:Label
var log_line:Label
var action_button:Button
var walk_frame=0
var held=Vector2i.ZERO
var muted=false
var battle_animating=false
var enemy_view:TextureRect
var ally_view:TextureRect
const INK=Color("#121f26")
const PAPER=Color("#e6ddc7")
const GOLD=Color("#d5b984")
const RED=Color("#a42c39")
func _ready():
	get_viewport().canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	camera=Camera2D.new();camera.name="FieldCamera";add_child(camera);camera.enabled=true;camera.zoom=Vector2(2,2)
	ui=CanvasLayer.new();ui.name="Interface";add_child(ui)
	screen=Control.new();screen.size=Vector2(480,288);screen.scale=Vector2(2,2);screen.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;screen.mouse_filter=Control.MOUSE_FILTER_IGNORE;ui.add_child(screen)
	music=AudioStreamPlayer.new();music.name="MusicDirector";add_child(music);music.volume_db=-9;music.finished.connect(func():if music_key=="victory":refresh_music())
	manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/soundtrack-manifest.json"))
	show_title()
func clear(node):
	if is_instance_valid(node):
		node.queue_free()
func texture(key:String)->Texture2D:
	for path in ["res://assets/world/"+key+".png","res://assets/sprites/"+key+".png","res://assets/sprites/"+key+".webp"]:
		if ResourceLoader.exists(path):return load(path)
	return load("res://assets/sprites/map-console.png")
# Configure minimum-size-affecting properties before assigning authored
# rectangles. Godot never shrinks a Control just because its minimum shrinks.
func style(bg:Color,border:Color=Color("#506463"),radius=2)->StyleBoxFlat:
	var st=StyleBoxFlat.new();st.bg_color=bg;st.border_color=border;st.set_border_width_all(1);st.set_corner_radius_all(radius)
	st.content_margin_left=4;st.content_margin_right=4;st.content_margin_top=1;st.content_margin_bottom=1
	return st
func label(text:String,pos:Vector2,size_in:Vector2,font_size=12,color=PAPER)->Label:
	var l=Label.new()
	l.add_theme_font_size_override("font_size",mini(font_size,maxi(8,floori(size_in.y*.72))));l.add_theme_color_override("font_color",color)
	l.clip_text=true;l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.text=text;l.position=pos;l.size=size_in
	l.ready.connect(func():if not l.get_parent() is Container:l.set_deferred("size",size_in))
	return l
func button(text:String,pos:Vector2,size_in:Vector2,cb:Callable)->Button:
	var b=Button.new()
	b.add_theme_font_size_override("font_size",mini(11,maxi(9,floori((size_in.y-2)*.70))))
	b.add_theme_color_override("font_color",PAPER);b.add_theme_color_override("font_hover_color",PAPER);b.add_theme_color_override("font_pressed_color",PAPER);b.add_theme_color_override("font_disabled_color",Color("#87928f"))
	b.add_theme_stylebox_override("normal",style(Color("#293b43")))
	b.add_theme_stylebox_override("hover",style(Color("#47615c"),GOLD));b.add_theme_stylebox_override("pressed",style(RED,GOLD));b.add_theme_stylebox_override("disabled",style(Color("#18262c"),Color("#3b4b4c")))
	var focus=style(Color.TRANSPARENT,GOLD);focus.draw_center=false;b.add_theme_stylebox_override("focus",focus)
	b.clip_text=true;b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	b.text=text;b.tooltip_text=text;b.disabled=false;b.pressed.connect(cb)
	b.position=pos;b.size=size_in
	# Theme minimum sizes settle once the widget enters the tree. Reapply the
	# intended rect then; Containers still own their children’s layout.
	b.ready.connect(func():if not b.get_parent() is Container:b.set_deferred("size",size_in))
	return b
func rect(parent:Control,p:Vector2,s:Vector2,color:Color)->ColorRect:
	var c=ColorRect.new();c.color=color;c.mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(c);c.position=p;c.size=s;return c
func image(parent:Control,im:Texture2D,p:Vector2,s:Vector2,cover=false)->TextureRect:
	var node=TextureRect.new()
	node.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	node.texture=im;parent.add_child(node);node.position=p;node.size=s
	return node
func show_title():
	cancel_opening();running=false;modal=false;clear(world);clear(hud);clear(layer);clear(battle_layer);clear(title_layer)
	world=null;hud=null;layer=null;battle_layer=null;title_layer=null;loc=null;hint=null;log_line=null;action_button=null
	title_layer=Control.new();title_layer.name="TitleScreen";title_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);screen.add_child(title_layer)
	rect(title_layer,Vector2.ZERO,Vector2(480,288),Color("#100f1c"))
	var title_art=image(title_layer,load("res://assets/title.png"),Vector2.ZERO,Vector2(480,288))
	title_art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	rect(title_layer,Vector2(13,142),Vector2(181,132),Color("#101b24e8"))
	title_layer.add_child(label("EPISODE 0 / ORIENTATION",Vector2(23,148),Vector2(165,14),10,GOLD))
	title_layer.add_child(button("BEGIN ORIENTATION",Vector2(23,165),Vector2(161,23),begin_opening))
	var resume=button("CONTINUE CASE",Vector2(23,194),Vector2(161,23),func():if state.load_case():start_case())
	resume.disabled=not FileAccess.file_exists(state.SAVE_PATH);title_layer.add_child(resume)
	title_layer.add_child(button("QUIT",Vector2(23,223),Vector2(161,23),func():get_tree().quit()))
	title_layer.add_child(label("NATIVE EDITION  /  DEVELOPMENT",Vector2(23,251),Vector2(165,17),9,Color("#bfc1b2")))
	play_music("title")
func cancel_opening():
	opening_epoch+=1;opening_index=-1;field_stage=-1
	if is_instance_valid(camera):camera.zoom=Vector2(2,2)
	held=Vector2i.ZERO
	if opening_motion and opening_motion.is_valid():opening_motion.kill()
	if field_text_motion and field_text_motion.is_valid():field_text_motion.kill()
	field_text=null;field_next=null
	clear(opening_layer);opening_layer=null
	if is_instance_valid(field_actor):clear(field_actor);field_actor=null
	if is_instance_valid(field_signal):clear(field_signal);field_signal=null
	if is_instance_valid(opening_clock):opening_clock.modulate=Color.WHITE;opening_clock=null
func begin_opening():
	if opening_index>=0:return
	clear(title_layer);title_layer=null;running=false;state.new_case()
	opening_index=0;render_opening()
func render_opening():
	if opening_index<0:return
	opening_epoch+=1
	var epoch=opening_epoch
	if opening_motion and opening_motion.is_valid():opening_motion.kill()
	clear(opening_layer);opening_layer=Control.new();opening_layer.name="OpeningCinematic";opening_layer.size=Vector2(480,288);opening_layer.clip_contents=true;screen.add_child(opening_layer)
	var shot=OPENING[opening_index]
	var frame=image(opening_layer,load("res://assets/cinematic/"+shot.art+".png"),Vector2.ZERO,Vector2(480,288),true)
	frame.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	frame.pivot_offset=Vector2(240,144)
	rect(opening_layer,Vector2(0,0),Vector2(480,20),Color("#10171ccc"))
	rect(opening_layer,Vector2(0,202),Vector2(480,86),Color("#111b24f5"))
	rect(opening_layer,Vector2(13,209),Vector2(454,1),GOLD)
	opening_layer.add_child(label(shot.tag,Vector2(13,18),Vector2(448,17),11,GOLD))
	var subtitle=label(shot.line,Vector2(15,216),Vector2(450,41),14,PAPER);subtitle.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;opening_layer.add_child(subtitle)
	opening_layer.add_child(button("NEXT  /  "+str(opening_index+1)+"/3",Vector2(15,263),Vector2(114,20),advance_opening))
	opening_layer.add_child(button("SKIP INTRO",Vector2(355,263),Vector2(110,20),finish_opening))
	opening_motion=create_tween().set_parallel(true)
	opening_motion.tween_property(frame,"scale",Vector2(1.065,1.065),shot.duration).set_trans(Tween.TRANS_SINE)
	opening_motion.tween_property(frame,"modulate",Color.WHITE,.65).from(Color("#b6b6b6"))
	await get_tree().create_timer(shot.duration).timeout
	if epoch==opening_epoch and opening_index>=0:advance_opening()
func advance_opening():
	if opening_index<0:return
	if field_stage>=0:
		if field_stage+1>=field_lines.size():finish_opening();return
		field_stage+=1;render_field_stage();return
	if opening_index+1>=OPENING.size():begin_field_prologue();return
	opening_index+=1;render_opening()
# Stage presentation against the actual playable reception scene. Never commit
# cinematic movement, item discoveries, registration or quests to State.
func begin_field_prologue():
	opening_epoch+=1
	if opening_motion and opening_motion.is_valid():opening_motion.kill()
	clear(opening_layer);opening_layer=null
	opening_index=OPENING.size();field_stage=0
	field_lines=JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue.json"))
	load_map()
	play_music("hq")
	player.position=foot(Vector2i(1,8))
	set_opening_frame("right",0)
	var objects=world.get_node("Objects")
	field_actor=Sprite2D.new();field_actor.name="PrologueRhea";field_actor.texture=texture("map-rhea")
	field_actor.scale=Vector2.ONE*(38.0/field_actor.texture.get_height());field_actor.offset=Vector2(0,-field_actor.texture.get_height()/2.0)
	field_actor.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;objects.add_child(field_actor);field_actor.position=foot(Vector2i(17,7));field_actor.hide()
	opening_clock=objects.get_node("Point_story-punchclock")
	field_signal=Node2D.new();field_signal.name="PrologueSignal";field_signal.position=opening_clock.position+Vector2(0,-19);objects.add_child(field_signal)
	var ring=Line2D.new();ring.width=1.35;ring.default_color=Color("#f6ac91")
	var points=PackedVector2Array()
	for j in range(33):points.append(Vector2(cos(float(j)*TAU/32),sin(float(j)*TAU/32))*15.0)
	ring.points=points;field_signal.add_child(ring);field_signal.hide()
	camera.position=Vector2(196,160);camera.zoom=Vector2(2.5,2.5)
	render_field_stage()
func set_opening_frame(dir:String,frame:int):
	if not is_instance_valid(player):return
	player.texture=texture("agent-walk-"+dir+"-"+str(frame));player.scale=Vector2.ONE*(39.0/player.texture.get_height());player.offset=Vector2(0,-player.texture.get_height()/2.0)
func field_next_label()->String:
	return "TAKE CONTROL" if field_stage==field_lines.size()-1 else "NEXT  ·  "+str(field_stage+1)+"/"+str(field_lines.size())
func opening_next():
	if field_stage>=0 and is_instance_valid(field_text) and field_text.visible_ratio<1.0:
		if field_text_motion and field_text_motion.is_valid():field_text_motion.kill()
		field_text.visible_ratio=1.0
		if is_instance_valid(field_next):field_next.text=field_next_label()
		return
	advance_opening()
func render_field_stage():
	if field_stage<0:return
	opening_epoch+=1
	if opening_motion and opening_motion.is_valid():opening_motion.kill()
	if field_text_motion and field_text_motion.is_valid():field_text_motion.kill()
	clear(opening_layer)
	opening_layer=Control.new();opening_layer.name="ScriptedOpening";opening_layer.size=Vector2(480,288);opening_layer.clip_contents=true;screen.add_child(opening_layer)
	var line=field_lines[field_stage]
	rect(opening_layer,Vector2.ZERO,Vector2(480,21),Color("#101b24ed"))
	opening_layer.add_child(label(line.section,Vector2(12,4),Vector2(460,15),10,GOLD))
	rect(opening_layer,Vector2(0,205),Vector2(480,83),Color("#111b24f5"));rect(opening_layer,Vector2(10,208),Vector2(460,1),GOLD)
	image(opening_layer,texture(line.portrait),Vector2(10,216),Vector2(48,60))
	opening_layer.add_child(label(line.speaker,Vector2(68,215),Vector2(396,18),12,GOLD))
	field_text=label(line.text,Vector2(68,232),Vector2(397,34),12,PAPER);field_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;field_text.visible_ratio=0.0;opening_layer.add_child(field_text)
	opening_layer.add_child(button("SKIP",Vector2(12,267),Vector2(48,17),finish_opening))
	field_next=button("REVEAL TEXT",Vector2(347,267),Vector2(121,17),opening_next);opening_layer.add_child(field_next)
	field_text_motion=create_tween()
	field_text_motion.tween_property(field_text,"visible_ratio",1.0,maxf(.4,float(line.text.length())/56.0))
	field_text_motion.tween_callback(func():if is_instance_valid(field_next):field_next.text=field_next_label())
	opening_motion=create_tween().set_parallel(true)
	var target=Vector2(196,155)
	var duration=1.0
	match field_stage:
		0:
			var start=foot(Vector2i(1,8));var end=foot(state.position())
			player.position=start
			opening_motion.tween_method(func(t:float):player.position=start.lerp(end,t);set_opening_frame("right",int(t*16.0)%4),0.0,1.0,1.45)
			target=Vector2(201,171);duration=1.45
		1:
			player.position=foot(state.position());set_opening_frame("up",0)
			field_actor.show()
			var start=foot(Vector2i(17,7));var end=foot(Vector2i(10,7))
			field_actor.position=start
			opening_motion.tween_method(func(t:float):field_actor.position=start.lerp(end,t)+Vector2(0,-abs(sin(t*PI*15))*2.5),0.0,1.0,1.65)
			target=Vector2(277,171);duration=1.65
		2:
			player.position=foot(state.position());set_opening_frame("right",0)
			field_actor.show();field_actor.position=foot(Vector2i(10,7))
			field_signal.show();field_signal.scale=Vector2(.72,.72)
			opening_clock.modulate=Color("#ffb4a5")
			opening_motion.tween_property(field_signal,"scale",Vector2(1.35,1.35),.9).set_trans(Tween.TRANS_SINE)
			opening_motion.tween_property(field_signal,"modulate",Color(1,1,1,.18),.9).set_trans(Tween.TRANS_SINE)
			opening_motion.tween_property(opening_clock,"modulate",Color.WHITE,.95)
			target=Vector2(302,174);duration=.72
		3:
			player.position=foot(state.position());set_opening_frame("up",0)
			field_signal.hide();opening_clock.modulate=Color.WHITE
			var start=foot(Vector2i(10,7));var end=foot(Vector2i(18,6))
			field_actor.show();field_actor.position=start
			opening_motion.tween_method(func(t:float):field_actor.position=start.lerp(end,t)+Vector2(0,-abs(sin(t*PI*17))*2.0);field_actor.modulate.a=clampf((1.0-t)*5.0,0.0,1.0),0.0,1.0,1.6)
			target=Vector2(225,161);duration=1.6
	opening_motion.tween_property(camera,"position",target,duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	opening_motion.tween_property(camera,"zoom",Vector2(2.5,2.5),.6).set_trans(Tween.TRANS_SINE)
	var epoch=opening_epoch
	await opening_motion.finished
	if epoch==opening_epoch and field_stage>=0:
		if field_stage==0:set_opening_frame("up",0)
		if field_stage==3:field_actor.hide()
func finish_opening():
	if opening_index<0:return
	cancel_opening();start_case()
func start_case():
	cancel_opening();clear(title_layer);clear(battle_layer);clear(layer);running=true;modal=false;busy=false;shown_map="";queue.clear();wanted_point={};build_hud();load_map();refresh_music();state.save_case()
	if state.g.battle!=null:show_battle()
func build_hud():
	clear(hud);hud=Control.new();hud.name="HUD";hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);hud.mouse_filter=Control.MOUSE_FILTER_IGNORE;screen.add_child(hud)
	rect(hud,Vector2.ZERO,Vector2(480,28),Color("#12232ce0"));rect(hud,Vector2(0,27),Vector2(480,1),Color("#778b8055"))
	loc=label("",Vector2(7,2),Vector2(360,13),11,GOLD);hud.add_child(loc)
	hint=label("",Vector2(7,15),Vector2(410,12),10,PAPER);hud.add_child(hint)
	hud.add_child(button("MENU",Vector2(429,4),Vector2(44,19),show_menu))
	log_line=label("",Vector2(7,268),Vector2(350,17),10,PAPER);hud.add_child(log_line)
	action_button=button("E · INTERACT",Vector2(345,244),Vector2(128,31),func():use_near());action_button.visible=false;hud.add_child(action_button)
func load_map():
	if is_instance_valid(world):remove_child(world);world.queue_free()
	world=load("res://scenes/Map_"+state.g.map+".tscn").instantiate();add_child(world);move_child(world,0)
	shown_map=state.g.map
	var lights=Node2D.new();lights.name="AmbientLighting";world.add_child(lights);lights.z_index=3
	var theme=state.map_data().theme
	var tint=Color("#b09b67") if theme in ["motel","hall"] else Color("#629ca2") if theme in ["lab","hq"] else Color("#8c689d") if theme=="anomaly" else Color("#78967b")
	var gradient=Gradient.new();gradient.offsets=PackedFloat32Array([0.0,.4,1.0]);gradient.colors=PackedColorArray([Color(tint.r,tint.g,tint.b,.13),Color(tint.r,tint.g,tint.b,.06),Color(0,0,0,0)])
	var glow=GradientTexture2D.new();glow.gradient=gradient;glow.width=192;glow.height=192;glow.fill=GradientTexture2D.FILL_RADIAL;glow.fill_from=Vector2(.5,.5);glow.fill_to=Vector2(1,.5)
	for v in [Vector2(85,84),Vector2(238,167),Vector2(391,95)]:
		var pool=Sprite2D.new();pool.texture=glow;pool.position=v;pool.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;lights.add_child(pool)
	var objects=world.get_node("Objects")
	player=Sprite2D.new();player.name="Recruit";player.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;objects.add_child(player);player.position=foot(state.position());set_player_frame(0)
	partner=Sprite2D.new();partner.name="Partner";partner.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;objects.add_child(partner);partner.position=player.position+Vector2(-12,3);set_partner()
	for n in objects.get_children():
		if n.has_meta("portal"):
			var d=n.get_meta("portal")
			if d.has("gate") and state.flag(d.gate):n.texture=texture("map-open")
		if n.has_meta("portal_label"):
			var d=n.get_meta("portal_label")
			if d.to=="thirteen" and state.flag("roomAccess"):n.text="ROOM XIII"
		if n.has_meta("specimen") and not state.g.party.is_empty() and state.g.party[0].id==n.get_meta("specimen"):n.hide()
	# A real Camera2D follows committed world coordinates, with bounds.
	var m=state.map_data();camera.limit_left=0;camera.limit_top=0;camera.limit_right=int(m.width)*24;camera.limit_bottom=int(m.height)*24
	camera.position=Vector2(clampf(player.position.x,240,maxf(240,float(m.width)*24-240)),clampf(player.position.y,144,maxf(144,float(m.height)*24-144)))
	camera.reset_smoothing()
	refresh_hud();refresh_music()
func refresh_field_objects():
	if not is_instance_valid(world):return
	var objects=world.get_node("Objects")
	var relay=state.relay_status()
	for n in objects.get_children():
		if n.has_meta("portal"):
			var d=n.get_meta("portal")
			if d.has("gate"):n.texture=texture("map-open" if state.flag(d.gate) else "map-locked")
		if n.has_meta("portal_label"):
			var d=n.get_meta("portal_label")
			if d.to=="thirteen":n.text="ROOM XIII" if state.flag("roomAccess") else "UNNUMBERED"
			if d.to=="annex":n.text="ANNEX" if state.flag("annexAccess") else "SEALED"
		if n.has_meta("annex_shutter"):n.texture=texture("annex-shutter-open" if state.flag("annexSolved") else "annex-shutter-closed")
		if n.has_meta("relay_phase"):
			var i=int(n.get_meta("relay_phase"))
			n.text=["A","B","C"][i]+": "+str(int(relay.phases[i]))
			n.add_theme_color_override("font_color",Color("#b9e8b0") if int(relay.phases[i])==int(relay.target[i]) else GOLD)
	for n in world.get_node("FloorDetails").get_children():
		if n.has_meta("annex_seal"):
			var aligned=int(n.get_meta("annex_seal"))<int(state.g.annexProgress)
			n.modulate=Color("#d6ffc3") if aligned else Color("#b2a7b9")
		if n.has_meta("annex_seal_label"):
			var aligned=int(n.get_meta("annex_seal_label"))<int(state.g.annexProgress)
			n.add_theme_color_override("font_color",Color("#b9e8b0") if aligned else GOLD)
func foot(p:Vector2i)->Vector2:return Vector2(p.x*24+12,p.y*24+24)
func set_player_frame(i:int):
	if not is_instance_valid(player):return
	player.texture=texture("agent-walk-"+str(state.g.dir)+"-"+str(i));player.scale=Vector2.ONE*(39.0/player.texture.get_height());player.offset=Vector2(0,-player.texture.get_height()/2.0)
func set_partner():
	if not is_instance_valid(partner):return
	if state.g.party.is_empty():partner.hide();return
	partner.show();partner.texture=texture(state.g.party[0].id+"-icon");partner.scale=Vector2.ONE*(18.0/maxf(partner.texture.get_width(),partner.texture.get_height()));partner.offset=Vector2(0,-partner.texture.get_height()/2.0)
func refresh_hud():
	if not is_instance_valid(loc):return
	refresh_field_objects()
	loc.text=state.map_data().name
	var m=state.g
	var objective=state.map_data().objective
	if m.map=="reception" and state.flag("register"):objective="Proceed east to Personnel & Training."
	if m.map=="lab" and state.flag("training"):objective="Meet Agent Rhea."
	if m.map=="operations" and state.flag("deployed"):objective="Head east to Stillwater."
	if m.map=="thirteen" and state.flag("boss"):objective="Resolve the Room Anchor."
	if m.map=="annex":objective=state.annex_objective()
	if m.map=="relay" and state.relay_status().state!="unread":objective="ARRAY 06 / "+state.phase_text()
	hint.text=objective
	log_line.text="J · CASE FILE   ESC · MENU   "+str(m.credits)+" CR"
	var p=state.adjacent_point();action_button.visible=not p.is_empty() and not modal and state.g.battle==null
	if not p.is_empty():action_button.text="E · "+str(p.label).left(22)
func refresh_music():
	if not running:play_music("title");return
	if state.g.battle!=null:
		play_music("boss" if state.g.battle.kind=="boss" else "agent" if state.g.battle.trainer else "wild")
	else:play_music("hq" if state.g.map in ["reception","orientation","lab","operations"] else "restricted")
func play_music(key:String):
	if key==music_key:return
	if music.playing and music_key not in ["victory","manifestation"]:music_positions[music_key]=music.get_playback_position()
	music_key=key;music.stop();music_loop_start=0.0;music_loop_end=0.0
	var p="res://assets/music/"+key+".ogg"
	if not ResourceLoader.exists(p):return
	var stream=load(p)
	if stream is AudioStreamOggVorbis:
		stream=stream.duplicate();stream.loop=key not in ["victory","manifestation"]
		for row in manifest:
			if row.get("key")==key and row.get("loop") is Dictionary and row.loop.get("enabled",false):
				music_loop_start=float(row.loop.startSec);music_loop_end=float(row.loop.endSec);stream.loop_offset=music_loop_start;break
	music.stream=stream
	if not muted:music.play(float(music_positions.get(key,0.0)))
func _process(delta):
	if music.playing and music_loop_end>0 and music.get_playback_position()>=music_loop_end:music.seek(music_loop_start)
	if not running or modal or state.g.battle!=null:return
	if not is_instance_valid(player):return
	var m=state.map_data()
	camera.position=camera.position.lerp(Vector2(clampf(player.position.x,240,maxf(240,float(m.width)*24-240)),clampf(player.position.y,144,maxf(144,float(m.height)*24-144))),minf(1,delta*12))
	if busy:return
	next_step=maxf(0,next_step-delta)
	if next_step>0:return
	if not queue.is_empty():
		var v:Vector2i=queue.pop_front();do_step(v);return
	if not wanted_point.is_empty():
		var id=wanted_point.id;wanted_point={};handle(state.interact(id));return
	var d=Vector2i.ZERO
	if Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A):d=Vector2i.LEFT
	elif Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D):d=Vector2i.RIGHT
	elif Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W):d=Vector2i.UP
	elif Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S):d=Vector2i.DOWN
	else:d=held
	if d!=Vector2i.ZERO:do_step(d)
func do_step(d:Vector2i):
	if not running or busy or modal:return
	var prev=state.position();var prev_map=state.g.map;var prev_progress=int(state.g.annexProgress)
	if not state.step(d.x,d.y):queue.clear();wanted_point={};set_player_frame(0);return
	if prev_map!=state.g.map:queue.clear();wanted_point={};load_map();state.save_case();return
	busy=true;next_step=.025;walk_frame=1 if walk_frame==3 else 3;set_player_frame(walk_frame)
	var old=player.position;motion=create_tween().set_parallel(true)
	motion.tween_property(player,"position",foot(state.position()),.10)
	if partner.visible:motion.tween_property(partner,"position",old+Vector2(-5,3),.13)
	await motion.finished
	set_player_frame(0);busy=false;refresh_hud()
	if int(state.g.annexProgress)!=prev_progress:state.save_case()
func _unhandled_input(event:InputEvent):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode==KEY_F11:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN);return
		if opening_index>=0:
			if event.physical_keycode==KEY_ESCAPE:finish_opening()
			elif event.physical_keycode in [KEY_ENTER,KEY_SPACE,KEY_E]:opening_next()
			return
		if not running:return
		if modal:
			if event.physical_keycode in [KEY_ENTER,KEY_SPACE,KEY_E] and panel_done.is_valid():advance_page()
			elif event.physical_keycode==KEY_ESCAPE and state.g.battle==null:close_panel()
			return
		if event.physical_keycode==KEY_ESCAPE:show_menu()
		elif event.physical_keycode==KEY_J:show_journal()
		elif event.physical_keycode==KEY_P:show_party()
		elif event.physical_keycode in [KEY_E,KEY_SPACE,KEY_ENTER]:use_near()
	if event is InputEventJoypadButton and event.pressed:
		if opening_index>=0:
			if event.button_index==JOY_BUTTON_A:opening_next()
			elif event.button_index==JOY_BUTTON_START:finish_opening()
			return
		match event.button_index:
			JOY_BUTTON_DPAD_LEFT:held=Vector2i.LEFT
			JOY_BUTTON_DPAD_RIGHT:held=Vector2i.RIGHT
			JOY_BUTTON_DPAD_UP:held=Vector2i.UP
			JOY_BUTTON_DPAD_DOWN:held=Vector2i.DOWN
			JOY_BUTTON_A:use_near()
			JOY_BUTTON_START:show_menu()
	elif event is InputEventJoypadButton and not event.pressed and event.button_index in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN]:held=Vector2i.ZERO
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed and running and not modal and state.g.battle==null:
		var p=Vector2i(floor(get_global_mouse_position().x/24),floor(get_global_mouse_position().y/24))
		var r=state.route(p);if not r.is_empty():queue=r.steps;wanted_point=r.point
func use_near():
	if not running or modal or busy or state.g.battle!=null:return
	queue.clear();wanted_point={}
	var p=state.adjacent_point();if not p.is_empty():handle(state.interact(p.id))
func handle(r:Dictionary):
	if r.is_empty():return
	state.save_case()
	match r.kind:
		"starter":
			show_panel(data_name(r.entity),str(r.message),[["BIND PARTNER",func():state.choose(r.entity);state.save_case();close_panel();load_map()],["NOT YET",close_panel]],r.entity+"-front")
		"battle":
			if not r.get("pages",[]).is_empty():show_pages(r.pages,show_battle)
			else:show_battle()
		"relayTune":
			var choices=[["TURN COUPLED",func():turn_dial(r.id,false)]]
			if not state.relay_assist().is_empty():choices.append(["PARTNER ISOLATE",func():turn_dial(r.id,true)])
			choices.append(["RETURN",close_panel])
			show_panel("ARRAY 06 / PHASE",r.message,choices)
		"annexChoice":show_panel("WITNESS RECORD",r.message,[["FILE ANONYMOUSLY",func():choose_annex("file")],["SEAL FOR WITNESSES",func():choose_annex("protect")],["RETURN",close_panel]],"annex-record")
		"resolve":show_panel("ROOM THIRTEEN",r.message,[["PROTECT SANCTUARY",func():state.resolve("protect");state.save_case();close_panel();load_map()],["VOLUNTARY MONITORING",func():state.resolve("monitor");state.save_case();close_panel();load_map()]])
		_:
			if not r.get("pages",[]).is_empty():show_pages(r.pages,close_panel)
			elif r.has("observation"):show_panel(r.observation.title,str(r.message),[["CONTINUE",close_panel]],r.observation.asset)
			else:show_panel("FIELD RECORD",str(r.get("message","")),[["CONTINUE",close_panel]])
	refresh_hud()
func turn_dial(id:String,assist:bool):
	if state.tune_relay(id,assist):
		state.save_case();refresh_field_objects()
		show_panel("ARRAY 06 / "+state.relay_status().state.to_upper(),state.last_message,[["CONTINUE",close_panel]])
func choose_annex(choice:String):
	if state.resolve_annex(choice):
		state.save_case();refresh_field_objects()
		show_panel("WITNESS RECORD / CLOSED",state.last_message,[["CONTINUE",close_panel]],"annex-record")
func data_name(id:String)->String:return state.data.entities[id].name
func new_layer()->Control:
	clear(layer);layer=Control.new();layer.name="Dialogue";layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);screen.add_child(layer);return layer
func show_panel(title:String,body:String,buttons:Array,asset=""):
	modal=true;queue.clear();wanted_point={};new_layer()
	var width=384 if not asset.is_empty() else 460
	var rows=maxi(1,ceili(float(body.length())/(52.0 if not asset.is_empty() else 66.0)))
	var h=clampf(62+rows*16,104,200);var top=288-h
	rect(layer,Vector2(0,top),Vector2(480,h),Color("#14222cf7"));rect(layer,Vector2(0,top),Vector2(480,2),GOLD)
	layer.add_child(label(title.to_upper(),Vector2(9,top+5),Vector2(450,20),14,GOLD))
	var start=Vector2(10,top+27)
	if not asset.is_empty():image(layer,texture(asset),Vector2(10,top+27),Vector2(68,64));start.x=86
	var sc=ScrollContainer.new();sc.position=start;sc.size=Vector2(width,h-54);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var t=Label.new();t.text=body;t.custom_minimum_size.x=width-8;t.size_flags_horizontal=Control.SIZE_EXPAND_FILL;t.add_theme_font_size_override("font_size",12);t.add_theme_color_override("font_color",PAPER);t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;sc.add_child(t)
	for i in range(buttons.size()):
		var w=460.0/buttons.size();layer.add_child(button(buttons[i][0],Vector2(10+i*w,262),Vector2(w-4,22),buttons[i][1]))
func show_pages(pages:Array,done:Callable):
	page_queue=pages.duplicate(true);panel_done=done;advance_page()
func advance_page():
	if page_queue.is_empty():
		if panel_done.is_valid():panel_done.call()
		else:close_panel()
		return
	var p=page_queue.pop_front()
	var role=str(p.get("role",""))
	var portrait="map-"+role
	if not ResourceLoader.exists("res://assets/sprites/"+portrait+".png"):portrait=""
	show_panel(p.speaker,p.text,[["CONTINUE",advance_page]],portrait)
func close_panel():
	clear(layer);layer=null;modal=false;page_queue.clear();panel_done=Callable();refresh_hud()
func show_menu():
	if not running or state.g.battle!=null:return
	show_panel("FIELD TERMINAL","Save the native case, review records, or return to the title.",[["SAVE",func():state.save_case();show_panel("FIELD TERMINAL","Native case saved.",[["RETURN",close_panel]])],["CASE FILE",show_journal],["PARTY",show_party],["TITLE",func():state.save_case();show_title()],["RETURN",close_panel]])
func show_party():
	if not running or state.g.battle!=null:return
	modal=true;new_layer();rect(layer,Vector2(18,14),Vector2(444,260),Color("#132129fa"))
	layer.add_child(label("PARTY / FIELD LEAD",Vector2(28,20),Vector2(420,20),15,GOLD))
	var sc=ScrollContainer.new();sc.position=Vector2(28,49);sc.size=Vector2(424,182);layer.add_child(sc)
	var list=VBoxContainer.new();list.custom_minimum_size.x=406;list.add_theme_constant_override("separation",6);sc.add_child(list)
	for i in range(state.g.party.size()):
		var u=state.g.party[i];var row=HBoxContainer.new();row.custom_minimum_size.y=40;list.add_child(row)
		var im=TextureRect.new();im.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;im.texture=texture(u.id+"-icon");im.custom_minimum_size=Vector2(36,36);im.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;im.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;row.add_child(im)
		var t=Label.new();t.text=data_name(u.id)+" · LV "+str(int(u.level))+" · HP "+str(int(u.hp))+"/"+str(int(u.maxHp));t.size_flags_horizontal=Control.SIZE_EXPAND_FILL;t.add_theme_font_size_override("font_size",11);row.add_child(t)
		var index=i
		var b=button("FIELD LEAD" if i==0 else "SET LEAD",Vector2.ZERO,Vector2(102,30),func():
			if state.set_field_lead(index):
				state.save_case();set_partner();show_party())
		b.custom_minimum_size=Vector2(102,30);b.disabled=i==0 or u.hp<=0;row.add_child(b)
	layer.add_child(button("RETURN",Vector2(28,239),Vector2(424,26),close_panel))
func show_battle_switch():
	if state.g.battle==null or battle_animating:return
	new_layer();rect(layer,Vector2(35,26),Vector2(410,232),Color("#132129fa"))
	layer.add_child(label("SWITCH PARTNER",Vector2(45,34),Vector2(390,18),14,GOLD))
	for i in range(state.g.party.size()):
		var u=state.g.party[i];var index=i
		var b=button(data_name(u.id)+"  /  HP "+str(int(u.hp))+"/"+str(int(u.maxHp))+( "   ACTIVE" if i==int(state.g.active) else ""),Vector2(45,58+i*26),Vector2(390,23),func():
			clear(layer);layer=null;modal=true;battle_use("switch",str(index)))
		b.disabled=i==int(state.g.active) or u.hp<=0;layer.add_child(b)
	layer.add_child(button("KEEP ACTIVE",Vector2(45,230),Vector2(390,21),func():clear(layer);layer=null;modal=true))
func show_journal():
	if not running or state.g.battle!=null:return
	modal=true;new_layer();rect(layer,Vector2(18,14),Vector2(444,260),Color("#132129fa"))
	layer.add_child(label("FIELD DOSSIER",Vector2(28,20),Vector2(420,20),15,GOLD))
	var sc=ScrollContainer.new();sc.position=Vector2(28,48);sc.size=Vector2(424,183);layer.add_child(sc)
	var v=VBoxContainer.new();v.custom_minimum_size.x=406;sc.add_child(v)
	for id in state.data.caseEvidence:
		var t=Label.new();t.text=id.to_upper()+" · "+(state.data.caseEvidence[id] if state.g.evidence.has(id) else "AWAITING EVIDENCE");t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;t.add_theme_font_size_override("font_size",11);v.add_child(t)
	for id in state.g.observations:
		var o=state.data.environmentStories[id]
		var row=HBoxContainer.new();v.add_child(row)
		var im=TextureRect.new();im.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;im.texture=texture(o.asset);im.custom_minimum_size=Vector2(40,40);im.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;im.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;row.add_child(im)
		var t=Label.new();t.text=o.title+" / "+o.text;t.size_flags_horizontal=Control.SIZE_EXPAND_FILL;t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;t.add_theme_font_size_override("font_size",11);row.add_child(t)
	for id in state.data.cases:
		var status=state.quest_status(id)
		if status=="unassigned":continue
		var q=state.data.cases[id];var t=Label.new();t.text=q.name+" · "+status.to_upper()+" / "+q.brief;t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;t.add_theme_font_size_override("font_size",11);v.add_child(t)
	if state.relay_status().state!="unread":
		var t=Label.new();t.text="ARRAY 06 · "+state.relay_status().state.to_upper()+" / "+state.phase_text();t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;v.add_child(t)
	if state.flag("annexAccess"):
		var t=Label.new();t.text="UNFILED ROOM · "+state.annex_objective();t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;v.add_child(t)
	layer.add_child(button("RETURN",Vector2(28,239),Vector2(424,26),close_panel))
func show_battle():
	clear(layer);layer=null;modal=true;refresh_music();build_battle()
func build_battle():
	clear(battle_layer);battle_layer=Control.new();battle_layer.name="NativeBattle";battle_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);screen.add_child(battle_layer)
	var b=state.g.battle
	if b==null:finish_battle();return
	var p=state.g.party[int(state.g.active)];var e=b.enemy
	image(battle_layer,texture("battle-"+state.map_data().theme),Vector2.ZERO,Vector2(480,288),true)
	enemy_view=image(battle_layer,texture(e.id+"-front"),Vector2(310,40),Vector2(126,122))
	ally_view=image(battle_layer,texture(p.id+"-back"),Vector2(41,100),Vector2(125,113))
	rect(battle_layer,Vector2(7,8),Vector2(210,42),Color("#12232ce8"));rect(battle_layer,Vector2(268,159),Vector2(205,36),Color("#12232ce8"))
	battle_layer.add_child(label(data_name(e.id)+" · LV "+str(e.level),Vector2(14,12),Vector2(205,14),12,GOLD))
	battle_layer.add_child(label(data_name(p.id)+" · LV "+str(p.level),Vector2(275,162),Vector2(180,14),12,GOLD))
	hp_bar(battle_layer,Vector2(14,29),Vector2(190,7),e.hp,e.maxHp)
	hp_bar(battle_layer,Vector2(275,177),Vector2(186,7),p.hp,p.maxHp)
	battle_layer.add_child(label(str(e.hp)+"/"+str(e.maxHp),Vector2(14,36),Vector2(190,12),9))
	battle_layer.add_child(label(str(p.hp)+"/"+str(p.maxHp),Vector2(275,185),Vector2(190,12),9))
	battle_layer.add_child(label(state.forecast(),Vector2(229,30),Vector2(245,18),11,GOLD))
	rect(battle_layer,Vector2(0,203),Vector2(480,85),Color("#12212bee"))
	var msg=label(state.last_message,Vector2(9,206),Vector2(462,24),10,PAPER);msg.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;battle_layer.add_child(msg)
	var actions=p.moves.duplicate()
	for x in ["Observe","Reconcile","Scan Field"]:
		if not actions.has(x):actions.append(x)
	for i in range(actions.size()):
		var name=actions[i];battle_layer.add_child(button(name,Vector2(8+(i%4)*116,232+(i/4 as int)*25),Vector2(112,22),func():battle_use("move",name)))
	var offset=actions.size()
	if state.g.party.size()>1:battle_layer.add_child(button("SWITCH",Vector2(271,7),Vector2(92,22),show_battle_switch))
	if not b.trainer:
		var anchor="Standard"
		for k in state.g.anchors:
			if state.g.anchors[k]>0 and state.bind_chance(k)>state.bind_chance(anchor):anchor=k
		var x=8+(offset%4)*116
		battle_layer.add_child(button("BIND "+str(roundi(state.bind_chance(anchor)*100))+"%",Vector2(x,232+floor(offset/4.0)*25),Vector2(112,22),func():battle_use("bind",anchor)))
		battle_layer.add_child(button("WITHDRAW",Vector2(370,7),Vector2(102,22),func():battle_use("retreat","")))
func hp_bar(parent:Control,p:Vector2,s:Vector2,h:float,maxhp:float):
	rect(parent,p,s,Color("#35444a"));rect(parent,p,Vector2(s.x*h/maxf(1,maxhp),s.y),Color("#a1c397") if h/maxf(1,maxhp)>.3 else RED)
func battle_use(kind:String,arg:String):
	if state.g.battle==null or battle_animating:return
	var r=state.action(kind,arg)
	if not r.get("ok",false):build_battle();return
	battle_animating=true
	for node in battle_layer.get_children():
		if node is Button:node.disabled=true
	if is_instance_valid(ally_view) and kind=="move":
		var origin=ally_view.position
		var anim=create_tween()
		anim.tween_property(ally_view,"position",origin+Vector2(17,-5),.13)
		anim.tween_property(ally_view,"position",origin,.18)
		anim.parallel().tween_property(enemy_view,"modulate",Color("#ffbcb0"),.08)
		anim.tween_property(enemy_view,"modulate",Color.WHITE,.17)
		await anim.finished
	elif is_instance_valid(enemy_view) and kind=="bind":
		var anim=create_tween()
		anim.tween_property(enemy_view,"modulate",Color("#ceedc8"),.25)
		anim.tween_property(enemy_view,"modulate",Color.WHITE,.20)
		await anim.finished
	battle_animating=false;state.save_case()
	if state.g.battle==null:
		finish_battle()
		if r.get("won",false) and not r.get("bound",false):play_music("victory")
	else:build_battle()
func finish_battle():
	clear(battle_layer);battle_layer=null;modal=false;if shown_map!=state.g.map:load_map()
	set_partner();refresh_music();show_panel("PROCEDURE",state.last_message,[["CONTINUE",close_panel]])
