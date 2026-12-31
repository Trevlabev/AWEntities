extends Control
## Separate, non-authoritative menu transport. Only existing imported tracks
## are referenced; no music files, metadata duplicates, or persistence added.
var app
var tracks:Array[Dictionary]=[]
var selected:int=0
var transport:AudioStreamPlayer
var user_paused:bool=false
var suspended:bool=false
var active:bool=true
var track_title:Label
var track_info:Label
var elapsed:Label
var seek_bar:HSlider
var play_button:Button
var rows:Array[Button]=[]

static func catalog(manifest:Array, available:Array)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	var seen:Dictionary={}
	for item in manifest:
		if not item is Dictionary:continue
		var key:String=str(item.get("key",""))
		if key.is_empty() or seen.has(key) or not available.has(key):continue
		if not ResourceLoader.exists("res://assets/music/"+key+".ogg"):continue
		result.append({"key":key,"title":str(item.get("title",key)),"id":str(item.get("id",""))})
		seen[key]=true
	return result

func configure(host):
	app=host
	tracks=catalog(app.manifest,app.available_music)
	name="SoundtrackPlayer"
	position=Vector2.ZERO
	size=Vector2(480,288)
	transport=AudioStreamPlayer.new()
	transport.name="SoundtrackTransport"
	add_child(transport)
	transport.finished.connect(_finished)
	suspended=app.audio_suspended
	app.bureau_surface(self,Vector2(12,10),Vector2(456,268),Color("#b45142"),36)
	add_child(app.label("DIRECTORATE   /   AUDIO LIBRARY",Vector2(23,15),Vector2(400,13),9,Color("#cbb78c")))
	add_child(app.label("SOUNDTRACK",Vector2(23,28),Vector2(260,18),14))
	add_child(app.label("%d RECORDINGS  /  EXISTING GAME AUDIO"%tracks.size(),Vector2(23,48),Vector2(430,14),10,Color("#b8c2cc")))
	var scroll=ScrollContainer.new()
	scroll.name="SoundtrackTrackList"
	scroll.position=Vector2(23,66);scroll.size=Vector2(231,169)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus=true
	add_child(scroll)
	var list=VBoxContainer.new()
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",2)
	scroll.add_child(list)
	for i in range(tracks.size()):
		var row=tracks[i]
		var b:Button=app.button("%02d  %s"%[i+1,row.title],Vector2.ZERO,Vector2(210,24),func():select_track(i,true))
		b.name="Track_"+row.key
		b.custom_minimum_size=Vector2(210,24)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.tooltip_text=row.title
		b.accessibility_name="Play "+row.title
		b.set_meta("preferred_focus",i==0)
		list.add_child(b);rows.append(b)
	app.rect(self,Vector2(265,66),Vector2(193,169),Color("#222a33"))
	track_title=app.label("",Vector2(274,76),Vector2(176,40),14)
	track_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(track_title)
	track_info=app.label("",Vector2(274,119),Vector2(176,16),10,Color("#b8c2cc"))
	add_child(track_info)
	seek_bar=HSlider.new();seek_bar.name="SoundtrackSeek";seek_bar.position=Vector2(274,141);seek_bar.size=Vector2(175,20)
	seek_bar.min_value=0;seek_bar.max_value=1;seek_bar.step=0.1;seek_bar.editable=false
	seek_bar.accessibility_name="Playback position"
	seek_bar.value_changed.connect(_seek)
	add_child(seek_bar)
	elapsed=app.label("0:00 / 0:00",Vector2(274,163),Vector2(176,13),10,Color("#b8c2cc"))
	add_child(elapsed)
	var prev:Button=app.button("PREV",Vector2(274,184),Vector2(54,28),func():change_track(-1))
	prev.accessibility_name="Previous recording";add_child(prev)
	play_button=app.button("PLAY",Vector2(331,184),Vector2(59,28),toggle_playback)
	play_button.name="SoundtrackPlayPause";add_child(play_button)
	var next:Button=app.button("NEXT",Vector2(393,184),Vector2(55,28),func():change_track(1))
	next.accessibility_name="Next recording";add_child(next)
	for button in [prev,play_button,next]:button.disabled=tracks.is_empty()
	add_child(app.label("Music resumes on exit.",Vector2(274,215),Vector2(176,14),9,Color("#b8c2cc")))
	var back:Button=app.button("BACK TO TERMINAL",Vector2(23,244),Vector2(214,24),app.show_menu)
	add_child(back)
	add_child(app.button("RETURN TO FIELD",Vector2(244,244),Vector2(214,24),app.close_panel))
	_update_labels()
	if tracks.is_empty():track_title.text="No recordings available."

func select_track(index:int,start:bool=true):
	if tracks.is_empty() or not active:return
	selected=clampi(index,0,tracks.size()-1)
	transport.stop()
	transport.stream=null
	user_paused=false
	if start:
		var path:String="res://assets/music/"+tracks[selected].key+".ogg"
		var source=ResourceLoader.load(path)
		if source is AudioStreamOggVorbis:
			# Disable authored region looping on a private in-memory stream.
			# Never mutate resource used by the gameplay director.
			var stream:AudioStreamOggVorbis=source.duplicate()
			stream.loop=false
			transport.stream=stream
			transport.volume_db=-80.0 if app.muted else app.music_volume_db
			transport.play()
			transport.stream_paused=suspended
	seek_bar.editable=transport.stream!=null
	seek_bar.max_value=maxf(1.0,transport.stream.get_length()) if transport.stream!=null else 1.0
	seek_bar.set_value_no_signal(0.0)
	_update_labels()

func change_track(direction:int):
	if tracks.is_empty():return
	select_track(posmod(selected+direction,tracks.size()))

func toggle_playback():
	if tracks.is_empty() or not active:return
	if transport.stream==null:
		select_track(selected)
		return
	user_paused=not user_paused
	transport.stream_paused=user_paused or suspended
	_update_labels()

func set_suspended(value:bool):
	suspended=value
	if is_instance_valid(transport) and transport.stream!=null:
		transport.stream_paused=user_paused or suspended

func stop_preview():
	active=false
	if is_instance_valid(transport):
		transport.stop();transport.stream=null

func _finished():
	if active:change_track(1)

func _seek(value:float):
	if is_instance_valid(transport) and transport.stream!=null:transport.seek(value)

func _time(seconds:float)->String:
	var whole:int=maxi(0,int(seconds))
	return "%d:%02d"%[whole/60,whole%60]

func _update_labels():
	if not is_instance_valid(track_title) or tracks.is_empty():return
	track_title.text=tracks[selected].title
	track_info.text="%s  /  %d OF %d"%[tracks[selected].id,selected+1,tracks.size()]
	for i in range(rows.size()):
		rows[i].text=("%02d  "%[i+1])+("• " if i==selected else "")+tracks[i].title
	play_button.text="PLAY" if user_paused or transport.stream==null else "PAUSE"
	play_button.accessibility_name="Play recording" if play_button.text=="PLAY" else "Pause recording"

func _process(_delta:float):
	if not active or not is_instance_valid(transport) or transport.stream==null:return
	var pos:float=transport.get_playback_position()
	seek_bar.set_value_no_signal(pos)
	elapsed.text=_time(pos)+" / "+_time(transport.stream.get_length())
	transport.volume_db=-80.0 if app.muted else app.music_volume_db
