extends Control
## Separate, non-authoritative menu transport. Only existing imported tracks
## are referenced; ANTHOLOGIA is navigation metadata only. No duplicate audio.
const ANTHOLOGIA_PATH="res://data/soundtrack-anthologia.json"
const MODES=["all","function","album","playlist"]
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
var row_indices:Array[int]=[]
var active_indices:Array[int]=[]
# Browsing and playback are independent. Commit a new queue only when
# the listener chooses a recording, rather than silently at the end of a track.
var playback_indices:Array[int]=[]
var playback_mode:String="all"
var playback_name:String="ALL RECORDINGS"
var anthology:Dictionary={}
var mode:String="all"
var group_index:int=0
var group_selector:OptionButton
var mode_buttons:Array[Button]=[]
var list_container:VBoxContainer
var scroll:ScrollContainer
var previous_button:Button
var next_button:Button
var queue_label:Label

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

static func read_anthology()->Dictionary:
	var file=FileAccess.open(ANTHOLOGIA_PATH,FileAccess.READ)
	if file==null:return {}
	var parsed=JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}

# Catalog and queue are separate: editions/reprises are distinct existing
# transport streams, but no uninstalled recording can enter a playable queue.
static func queue_indices(master:Array[Dictionary],keys:Array)->Array[int]:
	var result:Array[int]=[]
	var index:Dictionary={}
	for i in range(master.size()):index[master[i].key]=i
	for key in keys:
		if index.has(key) and not result.has(index[key]):result.append(index[key])
	return result

func configure(host):
	app=host
	tracks=catalog(app.manifest,app.available_music)
	anthology=read_anthology()
	name="SoundtrackPlayer"
	position=Vector2.ZERO
	size=Vector2(480,288)
	transport=AudioStreamPlayer.new()
	transport.name="SoundtrackTransport"
	add_child(transport)
	transport.finished.connect(_finished)
	suspended=app.audio_suspended
	app.bureau_surface(self,Vector2(12,10),Vector2(456,268),Color("#b45142"),36)
	add_child(app.label("RESONANCE  /  ANTHOLOGIA",Vector2(23,14),Vector2(400,13),9,Color("#cbb78c")))
	add_child(app.label("SOUNDTRACK",Vector2(23,26),Vector2(150,18),14))
	var source_count=int(anthology.get("source_recording_count",0))
	var inventory="%d PLAYABLE"%tracks.size()
	if source_count>0:inventory+="  /  %d SOURCE RECORDINGS"%source_count
	var count_label=app.label(inventory,Vector2(180,29),Vector2(278,14),10,Color("#b8c2cc"))
	count_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	add_child(count_label)
	var modes_text=["ALL","FUNCTION","ALBUMS","PLAYLISTS"]
	for i in range(MODES.size()):
		var chosen_mode:String=MODES[i]
		var b:Button=app.button(modes_text[i],Vector2(23+i*109,46),Vector2(107,21),func():set_mode(chosen_mode))
		b.name="SoundtrackView_"+chosen_mode
		b.accessibility_name="Browse "+modes_text[i].to_lower()
		b.set_meta("preferred_focus",i==0);b.toggle_mode=true
		add_child(b);mode_buttons.append(b)
	group_selector=OptionButton.new()
	group_selector.name="SoundtrackGroup"
	group_selector.position=Vector2(23,70);group_selector.size=Vector2(231,22)
	group_selector.fit_to_longest_item=false;group_selector.clip_text=true
	group_selector.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	group_selector.add_theme_font_size_override("font_size",10)
	group_selector.get_popup().add_theme_font_size_override("font_size",10)
	# Reuse the native control's focus and institutions' button language.
	for style_name in ["normal","hover","pressed","disabled","focus"]:
		var source_style=mode_buttons[0].get_theme_stylebox(style_name)
		group_selector.add_theme_stylebox_override(style_name,source_style)
	group_selector.accessibility_name="Choose soundtrack collection"
	group_selector.item_selected.connect(_select_group)
	# Main.activate_focused_control emits Button.pressed on field-confirm.
	# Open the popup explicitly for that controller/keyboard pathway.
	group_selector.pressed.connect(func():group_selector.show_popup())
	add_child(group_selector)
	scroll=ScrollContainer.new()
	scroll.name="SoundtrackTrackList"
	scroll.position=Vector2(23,96);scroll.size=Vector2(231,139)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus=true
	add_child(scroll)
	list_container=VBoxContainer.new()
	list_container.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	list_container.add_theme_constant_override("separation",2)
	scroll.add_child(list_container)
	app.rect(self,Vector2(265,70),Vector2(193,165),Color("#222a33"))
	track_title=app.label("",Vector2(274,78),Vector2(176,39),13)
	track_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(track_title)
	track_info=app.label("",Vector2(274,117),Vector2(176,14),9,Color("#b8c2cc"))
	add_child(track_info)
	queue_label=app.label("",Vector2(274,131),Vector2(176,13),9,Color("#cbb78c"))
	add_child(queue_label)
	seek_bar=HSlider.new();seek_bar.name="SoundtrackSeek";seek_bar.position=Vector2(274,145);seek_bar.size=Vector2(175,17)
	seek_bar.min_value=0;seek_bar.max_value=1;seek_bar.step=0.1;seek_bar.editable=false
	seek_bar.accessibility_name="Playback position"
	seek_bar.value_changed.connect(_seek)
	add_child(seek_bar)
	elapsed=app.label("0:00 / 0:00",Vector2(274,164),Vector2(176,13),10,Color("#b8c2cc"))
	add_child(elapsed)
	previous_button=app.button("PREV",Vector2(274,183),Vector2(54,27),func():change_track(-1))
	previous_button.accessibility_name="Previous recording in collection";add_child(previous_button)
	play_button=app.button("PLAY",Vector2(331,183),Vector2(59,27),toggle_playback)
	play_button.name="SoundtrackPlayPause";add_child(play_button)
	next_button=app.button("NEXT",Vector2(393,183),Vector2(55,27),func():change_track(1))
	next_button.accessibility_name="Next recording in collection";add_child(next_button)
	add_child(app.label("Field score resumes on exit.",Vector2(274,215),Vector2(176,14),9,Color("#b8c2cc")))
	add_child(app.button("BACK TO TERMINAL",Vector2(23,244),Vector2(214,24),app.show_menu))
	add_child(app.button("RETURN TO FIELD",Vector2(244,244),Vector2(214,24),app.close_panel))
	set_mode("all")
	if tracks.is_empty():track_title.text="No recordings available."

func set_mode(value:String):
	if not MODES.has(value):return
	mode=value;group_index=0
	for i in range(mode_buttons.size()):mode_buttons[i].set_pressed_no_signal(MODES[i]==mode)
	group_selector.clear()
	if mode=="all":
		group_selector.add_item("ALL RECORDINGS  [%d]"%tracks.size())
		group_selector.disabled=true
	else:
		var groups:Array=anthology.get("views",{}).get(mode,[])
		for group in groups:
			var installed=queue_indices(tracks,group.get("keys",[])).size()
			group_selector.add_item("%s  [%d]"%[str(group.get("name","")),installed])
		group_selector.disabled=groups.is_empty()
		if groups.is_empty():group_selector.add_item("No collections")
	group_selector.select(0)
	_select_group(0)

func _select_group(index:int):
	group_index=maxi(0,index)
	active_indices.clear()
	if mode=="all":
		for i in range(tracks.size()):active_indices.append(i)
	else:
		var groups:Array=anthology.get("views",{}).get(mode,[])
		if group_index<groups.size():active_indices=queue_indices(tracks,groups[group_index].get("keys",[]))
	group_selector.tooltip_text=group_selector.get_item_text(group_selector.selected) if group_selector.selected>=0 else ""
	_rebuild_rows()
	_update_labels()

func _rebuild_rows():
	for child in list_container.get_children():
		list_container.remove_child(child);child.queue_free()
	rows.clear();row_indices.clear();scroll.scroll_vertical=0
	for i in range(active_indices.size()):
		var master_index:int=active_indices[i]
		var row=tracks[master_index]
		var b:Button=app.button("%02d  %s"%[i+1,row.title],Vector2.ZERO,Vector2(210,24),func():select_track(master_index,true))
		b.name="Track_"+row.key
		b.custom_minimum_size=Vector2(210,24)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.tooltip_text=row.title
		b.accessibility_name="Play "+row.title
		list_container.add_child(b);rows.append(b);row_indices.append(master_index)
	if active_indices.is_empty():
		var empty=app.label("No installed recordings in this collection.",Vector2.ZERO,Vector2(210,48),10,Color("#b8c2cc"))
		empty.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		empty.custom_minimum_size=Vector2(210,48);list_container.add_child(empty)

func select_track(index:int,start:bool=true):
	if tracks.is_empty() or not active:return
	index=clampi(index,0,tracks.size()-1)
	playback_indices=active_indices.duplicate() if active_indices.has(index) else [index]
	playback_mode=mode
	playback_name="ALL RECORDINGS"
	if mode!="all":
		var groups:Array=anthology.get("views",{}).get(mode,[])
		if group_index<groups.size():playback_name=str(groups[group_index].get("name",""))
	_load_recording(index,start)

func _load_recording(index:int,start:bool=true):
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
	var queue:Array[int]=playback_indices if transport.stream!=null and not playback_indices.is_empty() else active_indices
	if queue.is_empty():return
	var current:int=queue.find(selected)
	var next_index:int=posmod(current+direction,queue.size()) if current>=0 else (0 if direction>=0 else queue.size()-1)
	if transport.stream!=null and not playback_indices.is_empty():_load_recording(queue[next_index])
	else:select_track(queue[next_index])

func toggle_playback():
	if tracks.is_empty() or not active:return
	if transport.stream==null:
		if active_indices.is_empty():return
		select_track(selected if active_indices.has(selected) else active_indices[0])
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
	if not active:return
	if playback_indices.is_empty():
		transport.stop();transport.stream=null
		seek_bar.editable=false;user_paused=false;_update_labels()
	else:change_track(1)

func _seek(value:float):
	if is_instance_valid(transport) and transport.stream!=null:transport.seek(value)

func _time(seconds:float)->String:
	var whole:int=maxi(0,int(seconds))
	return "%d:%02d"%[whole/60,whole%60]

func _update_labels():
	if not is_instance_valid(track_title):return
	var has_queue=transport.stream!=null and not playback_indices.is_empty()
	previous_button.disabled=not has_queue and active_indices.is_empty()
	next_button.disabled=not has_queue and active_indices.is_empty()
	play_button.disabled=transport.stream==null and active_indices.is_empty()
	if tracks.is_empty():return
	track_title.text=tracks[selected].title
	track_title.tooltip_text=tracks[selected].title
	var details:Dictionary=anthology.get("tracks",{}).get(tracks[selected].key,{})
	var variant=str(details.get("variant","game audio")).to_upper()
	track_info.text=variant+"  /  "+str(details.get("source_id","")).strip_edges() if not str(details.get("source_id","")).is_empty() else variant
	var queue:Array[int]=playback_indices if has_queue else active_indices
	var index=queue.find(selected)
	var queue_type=playback_mode.to_upper() if has_queue else mode.to_upper()
	queue_label.text="%d OF %d · %s"%[index+1,queue.size(),queue_type] if index>=0 else "CHOOSE A RECORDING"
	queue_label.tooltip_text=playback_name if has_queue else group_selector.tooltip_text
	for i in range(rows.size()):
		var master_index:int=row_indices[i]
		rows[i].text=("%02d  "%[i+1])+("• " if master_index==selected else "")+tracks[master_index].title
	play_button.text="PLAY" if user_paused or transport.stream==null else "PAUSE"
	play_button.accessibility_name="Play recording" if play_button.text=="PLAY" else "Pause recording"

func _process(_delta:float):
	if not active or not is_instance_valid(transport) or transport.stream==null:return
	var pos:float=transport.get_playback_position()
	seek_bar.set_value_no_signal(pos)
	elapsed.text=_time(pos)+" / "+_time(transport.stream.get_length())
	transport.volume_db=-80.0 if app.muted else app.music_volume_db
