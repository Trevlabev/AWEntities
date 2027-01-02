extends Node2D
const AffinityImpact=preload("res://scripts/AffinityImpactAtlas.gd")
const ORC=preload("res://scripts/AffinityPresentation.gd")
const ArchiveVisual=preload("res://scripts/ArchivePresentation.gd")
const PlaceNarrative=preload("res://scripts/NarrativeEnvironment.gd")
const DimensionArt=preload("res://scripts/DimensionalArchitecture.gd")
const AstralInstruments=preload("res://scripts/AstralInstruments.gd")
const OpeningArt=preload("res://scripts/OpeningPerformance.gd")
const PhasePerformance=preload("res://scripts/BossPhasePerformance.gd")
const ArenaPresence=preload("res://scripts/BossArenaField.gd")
const BondField=preload("res://scripts/PartnerBondField.gd")
const PoseLibrary=preload("res://scripts/ActorPoseLibrary.gd")
const THRESHOLD_POSE_FAMILY=["AWE-022","AWE-023","AWE-024"]
const REDESIGNED_SPECIES=["AWE-019","AWE-020","AWE-021","AWE-031","AWE-032","AWE-033","AWE-043","AWE-044","AWE-045","AWE-049","AWE-050","AWE-051","AWE-055","AWE-056","AWE-057"]
const CinematicRain=preload("res://scripts/CinematicRain.gd")
const SceneDirector=preload("res://scripts/SceneEventDirector.gd")
const ObjectiveSignal=preload("res://scripts/FieldObjectiveSignal.gd")
const SignatureTechnique=preload("res://scripts/SignatureTechniqueField.gd")
const TacticalTechniqueVisual=preload("res://scripts/TacticalTechniqueVisual.gd")
const ManifestationTransition=preload("res://scripts/ManifestationTransition.gdshader")
const TelephoneSignal=preload("res://scripts/TelephoneSignal.gd")
const BindingField=preload("res://scripts/BindingField.gd")
const BureauTheme=preload("res://scripts/BureauTheme.gd")
const BureauFrame=preload("res://scripts/BureauFrame.gd")
const State=preload("res://scripts/State.gd")
const RecruitAppearance=preload("res://scripts/RecruitAppearance.gd")
const ManifestationBackdrop=preload("res://scripts/ManifestationBackdrop.gd")
const ManifestationSeal=preload("res://scripts/ManifestationSeal.gd")
const MusicPolicy=preload("res://scripts/MusicPolicy.gd")
const LivingAtmosphere=preload("res://scripts/LivingAtmosphere.gd")
const SpatialComposition=preload("res://scripts/WorldComposition.gd")
const EnvironmentFinish=preload("res://scripts/EnvironmentFinish.gd")
const FieldWayfinding=preload("res://scripts/FieldWayfinding.gd")
const ReceiverTraceField=preload("res://scripts/ReceiverTraceField.gd")
const FieldPhenomena=preload("res://scripts/FieldPhenomena.gd")
const InputBindings=preload("res://scripts/InputBindings.gd")
const OutdoorWeather=preload("res://scripts/OutdoorWeather.gd")
const AstralArchitecture=preload("res://scripts/AstralArchitecture.gd")
const CreatureMotionShader=preload("res://scripts/CreatureMotion.gdshader")
const SynthesisPersonaMotion=preload("res://scripts/synthesis/PersonaMotion.gd")
const SynthesisSpeakerMotion=preload("res://scripts/synthesis/SpeakerMotion.gd")
const SynthesisPersonaCues=preload("res://scripts/synthesis/PersonaCues.gd")
const SynthesisLightfield=preload("res://scripts/synthesis/Lightfield.gd")
const SynthesisEvidence=preload("res://scripts/synthesis/EvidenceWorkbench.gd")
const SynthesisEthology=preload("res://scripts/synthesis/ReserveEthology.gd")
const KinesisBank=preload("res://scripts/KinesisMotionBank.gd")
const KinesisActors=preload("res://scripts/KinesisActorBank.gd")
const KinesisOverlay=preload("res://scripts/KinesisOverlay.gd")
var kinesis_motion=KinesisBank.new()
var incarnation_spawn_pending=false
const CoherencePresentation=preload("res://scripts/CoherencePresentation.gd")
var coherence_presentation=CoherencePresentation.new()
# Individual semantic appendage-start coordinates in each alpha-bounded source.
# Source-UV morphology-directed animation for canonical regional forms.
const REGIONAL_ARTICULATION={"AWE-067":1,"AWE-068":2,"AWE-069":3,"AWE-070":4,"AWE-089":5,"AWE-090":6,"AWE-091":7,"AWE-092":8,"AWE-130":9}
const ENTITY_MOTION_PROFILES={
	"AWE-001":[1,.42],"AWE-002":[1,.37],"AWE-003":[1,.33],
	"AWE-004":[2,.68],"AWE-005":[2,.52],"AWE-006":[2,.48],
	"AWE-007":[3,.36],"AWE-008":[3,.35],"AWE-009":[3,.32],
	"AWE-022":[9,.58],"AWE-023":[9,.62],"AWE-024":[9,.64],"AWE-067":[4,.42],"AWE-068":[4,.37],"AWE-069":[9,.58],"AWE-070":[9,.56],"AWE-091":[9,.50],"AWE-092":[9,.58],"unique-occupant":[9,.54],
	"AWE-031":[5,.4],"AWE-032":[5,.42],"AWE-033":[5,.42],"AWE-043":[6,.65],"AWE-044":[6,.64],"AWE-045":[6,.64],"AWE-049":[7,.50],"AWE-050":[7,.50],"AWE-051":[7,.50],"AWE-055":[8,.52],"AWE-056":[8,.52],"AWE-057":[8,.52],"AWE-109":[3,.55],"AWE-110":[3,.43],"AWE-083":[4,.42],"AWE-084":[4,.30]
}
var boss_reveal:Control
var boss_video:VideoStreamPlayer
var boss_reveal_timer:Timer
# Shared video surface with the boss reveals, but chapter scenes remain
# presentation-only and never own the state transition.
signal story_film_finished
var story_film_done:Callable
var current_story_film:String=""
var scored_story_film=false

var state=State.new()
var new_case_mode="Standard"
var title_mode_button:Button
var world:Node2D
var scene_director:Node2D
var wayfinding:Node2D
var player:Sprite2D
var partner:Sprite2D
var camera:Camera2D
var ui:CanvasLayer
var screen:Control
var hud:Control
var layer:Control
const LocalSaveShelf=preload("res://scripts/LocalSaveShelf.gd")
var shelf_page=0
var shelf_import_slot=0
var shelf_batch_files
var shelf_batch_current=0
var shelf_batch_count=0
var shelf_batch_good=0
var shelf_batch_bad=0
var shelf_batch_reader
var shelf_batch_callback
var shelf_batch_input_callback
var shelf_batch_generation=0
var portable_input
var portable_reader
var portable_input_callback
var portable_read_callback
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
var opening_shots:Array
var battle_layer:Control
var battle_controls:Control
var battle_menu_mode="commands"
var selected_anchor="Standard"
var kit_target=0
var reserve_selected=-1
var battle_detail:Label
var battle_enemy_hp:ColorRect
var battle_ally_hp:ColorRect
var battle_enemy_health:Label
var battle_ally_health:Label
var battle_effects:Node2D
var music:AudioStreamPlayer
var spare_music:AudioStreamPlayer
var binding_audio:AudioStreamPlayer
var action_audio:AudioStreamPlayer
var entity_voice:AudioStreamPlayer
var ambience:AudioStreamPlayer
var ambience_key=""
var last_step_audio=0.0
var effects_volume_db=-11.0
var music_fade:Tween
var music_context=""
var music_prelude=false
var music_one_shot=""
var manifestation_tween:Tween
var available_music:Array=[]
var music_volume_db=-9.0
var master_volume_db=0.0
var audio_suspended=false
var pause_when_unfocused=false
var application_focused=true
var music_context_done=false
const AUDIO_SETTINGS="user://audio-settings.cfg"
var manifest:Array
var music_key=""
var music_positions={}
var soundtrack_menu:Control
var music_loop_end=0.0
var music_loop_start=0.0
var motion:Tween
var busy=false
var shown_map=""
var field_specimens:Array[Sprite2D]=[]
var world_time=0.0
var art_profiles:Dictionary={}
var idle_field:Array=[]
var field_sprite_bounds:Dictionary={}
# Only retain a working set of battle textures. Long-running investigations
# should not pin every defeated entity and action pose in GPU memory.
const BATTLE_ART_LIMIT=24
var battle_sprite_views:Dictionary={}
var battle_sprite_recent:Array[String]=[]
# Cropping metadata is tiny and independent of the actual GPU textures.
var battle_sprite_regions:Dictionary={}
var running=false
var modal=false
var next_step=0.0
var queue:Array=[]
var wanted_point:Dictionary={}
var coherence_button:Button
var page_queue:Array=[]
var panel_done:Callable
var current_panel:Control
var correlation_selected=""
var hint:Label
var field_header:ColorRect
var field_header_rule:ColorRect
var field_controls_tip:Label
var loc:Label
var log_line:Label
var action_button:Button
var observation_button:Button
var projection_button:Button
# A dialogue Continue button can disappear beneath a stationary pointer.
# Rearm only that HUD projection control on deliberate pointer movement.
var projection_pointer_guard=false
var interstice_occupants:Array=[]
var synthesis_persona_cues:Dictionary={}
var synthesis_evidence_data:Dictionary={}
var synthesis_ethology=SynthesisEthology.new()
var interstice_roster_signature=""
var projection_tween:Tween
var projection_skip=false
var guide_button:Button
var guide_active=true
var attachment_carry=false # transient, original item is never removed from the case ledger
var recording_silence_timer:Timer
var party_button:Button
var movement_dirty=false
var movement_idle=0.0
var idle_patrol_clock=0.0
var idle_patrol_tick=0
var staff_patrol_clock=0.0
var staff_patrol_tick=0
var idle_patrol_save_age=0.0
var idle_patrol_unsaved=false
var idle_patrol_presentation=false
var movement_unwritten=0
var walk_frame=0
var walk_idle_time=0.0
var walk_active=false
var held=Vector2i.ZERO
var stick=Vector2i.ZERO
var buffered_step=Vector2i.ZERO
var field_transitioning=false
var field_focus_actor:Node2D=null
var boss_approach_camera:Dictionary={}
var morrow_aftermath_stage=""
var claiming_colleagues=false
var claimed_colleague_species:Array=[]
var muted=false
var battle_animating=false
var bond_animating=false
var elevator_animating=false
var elevator_motion:Tween
var dialogue_text:Label
var dialogue_reveal:Tween
var text_speed="Normal"
var reduced_scene_motion=false
# Transient alternative controls for the direct exposure workbench.
var controller_mode:String="Automatic"
var controller_profile:String="Standard"
var deck_fullscreen:bool=true
var render_profile:String="Automatic"
var render_scale:float=1.0
var deck_trigger_held:Dictionary={}
const PRESENTATION_SETTINGS="user://presentation-settings.cfg"
const TEXT_RATES={"Instant":0.0,"Fast":160.0,"Normal":105.0,"Slow":55.0}
# Browser package admission is presentation-only. Native monolithic builds are immediately ready.
var media_required=false
var media_ready=true
var media_poll_elapsed=0.0
var media_phase="ready"
var media_downloaded=0.0
var media_total=0.0
var media_status:Label
var media_detail:Label
var media_retry:Button
var media_new_button:Button
var media_resume_button:Button
var media_has_record=false
var puzzle_pipeline_preparing=false
var puzzle_pipeline_warm_ms=0
var enemy_view:TextureRect
var ally_view:TextureRect
const INK=BureauTheme.INK
const PAPER=BureauTheme.WHITE
const GOLD=BureauTheme.AMBER
const RED=BureauTheme.RED
func _ready():
	if not OS.has_feature("web"):state.conduit=State.Conduit.new()
	InputBindings.install("Standard")
	get_viewport().canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	camera=Camera2D.new();camera.name="FieldCamera";add_child(camera);camera.enabled=true;camera.zoom=Vector2(2,2)*render_scale
	ui=CanvasLayer.new();ui.name="Interface";add_child(ui)
	screen=Control.new();screen.size=Vector2(480,288);screen.scale=Vector2(2,2);screen.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;screen.theme=BureauTheme.build();screen.mouse_filter=Control.MOUSE_FILTER_IGNORE;ui.add_child(screen)
	music=AudioStreamPlayer.new();music.name="MusicDirector";add_child(music)
	spare_music=AudioStreamPlayer.new();spare_music.name="MusicTransition";add_child(spare_music)
	binding_audio=AudioStreamPlayer.new();binding_audio.name="BindingFeedback";add_child(binding_audio)
	action_audio=AudioStreamPlayer.new();action_audio.name="ActionEffects";add_child(action_audio)
	entity_voice=AudioStreamPlayer.new();entity_voice.name="EntityVocalFeedback";add_child(entity_voice)
	ambience=AudioStreamPlayer.new();ambience.name="FieldAmbience";add_child(ambience)
	var initial=music;var alternate=spare_music
	initial.finished.connect(func():music_finished(initial))
	alternate.finished.connect(func():music_finished(alternate))
	load_audio_preferences()
	load_presentation_preferences()
	controller_profile=InputBindings.install(controller_mode)
	apply_render_profile()
	Input.joy_connection_changed.connect(controller_connection_changed)
	if controller_profile=="Steam Deck" and deck_fullscreen:apply_deck_display()
	# Cues are optional: install the reviewed JSON only after art/cue acceptance.
	synthesis_persona_cues=SynthesisPersonaCues.read("res://data/synthesis/persona-cues.json")
	synthesis_evidence_data=SynthesisPersonaCues.read("res://data/synthesis/archivist-records.json")
	synthesis_ethology.configure(SynthesisPersonaCues.read("res://data/synthesis/ethology-profiles.json"))
	manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/soundtrack-manifest.json"))
	refresh_available_music()
	if OS.has_feature("web"):
		var js=JavaScriptBridge.get_interface("window")
		if js!=null and js.awProgressiveMedia==true:
			media_required=true;media_ready=false;media_phase="downloading"
	art_profiles=JSON.parse_string(FileAccess.get_file_as_string("res://data/world-art-direction.json"))
	show_title()
	call_deferred("prepare_interactive_instruments")
# Initial title preparation only. The actual player never enters a puzzle
# or commits a receipt here. Loading progress and saved cases stay independent.
func prepare_interactive_instruments():
	if running or DisplayServer.get_name()=="headless":return
	puzzle_pipeline_preparing=true
	var indicator=label("PREPARING INTERACTIVE INSTRUMENTS",Vector2(304,106),Vector2(165,25),9,GOLD)
	indicator.name="InstrumentPreparationStatus"
	if is_instance_valid(title_layer):title_layer.add_child(indicator)
	media_controls_update()
	await get_tree().process_frame
	puzzle_pipeline_warm_ms=await preload("res://scripts/RitualPhysicalUI.gd").warm_common_pipeline(self)
	if is_instance_valid(indicator):indicator.queue_free()
	puzzle_pipeline_preparing=false
	media_controls_update()
func refresh_available_music():
	available_music.clear()
	for row in manifest:
		var key=str(row.get("key",""))
		if not key.is_empty() and ResourceLoader.exists("res://assets/music/"+key+".ogg"):available_music.append(key)
func media_controls_update():
	if is_instance_valid(media_new_button):media_new_button.disabled=not media_ready or puzzle_pipeline_preparing
	if is_instance_valid(media_resume_button):media_resume_button.disabled=not media_ready or puzzle_pipeline_preparing or not media_has_record
	if is_instance_valid(layer):
		for b in layer.find_children("*","Button",true,false):
			if b.text=="IMPORT RECORD":b.disabled=not media_ready
	if not is_instance_valid(media_status):return
	if media_ready:
		media_status.text="FIELD CONTENT READY";media_detail.text="All game media available";media_retry.hide()
	elif media_phase=="failed":
		media_status.text="DOWNLOAD INTERRUPTED";media_detail.text="Your saved cases are safe";media_retry.show()
	elif media_phase=="staged":
		media_status.text="VERIFYING FIELD CONTENT";media_detail.text="Preparing the field archive";media_retry.hide()
	else:
		media_status.text="PREPARING FIELD CONTENT"
		media_detail.text="%d / %d MB" % [int(media_downloaded/1048576.0),int(media_total/1048576.0)] if media_total>0 else "Connecting to game archive"
		media_retry.hide()
func accept_staged_media(path:String)->bool:
	if media_ready:return true
	if not ProjectSettings.load_resource_pack(path,false):
		media_phase="failed";media_controls_update();return false
	refresh_available_music()
	media_ready=true;media_phase="ready";media_controls_update()
	return true
func poll_media_admission(delta:float):
	if not media_required or media_ready or not OS.has_feature("web"):return
	media_poll_elapsed+=delta
	if media_poll_elapsed<.35:return
	media_poll_elapsed=0.0
	var js=JavaScriptBridge.get_interface("window")
	if js==null:return
	media_phase=str(js.awMediaPhase)
	media_downloaded=float(js.awMediaLoaded)
	media_total=float(js.awMediaTotal)
	if media_phase=="staged":
		if accept_staged_media("/game-media.pck"):
			js.awMediaPhase="ready"
		else:js.awMediaPhase="failed"
	media_controls_update()
func retry_media_admission():
	if media_ready or not OS.has_feature("web"):return
	var js=JavaScriptBridge.get_interface("window")
	if js==null:return
	media_phase="downloading";media_downloaded=0.0;media_controls_update()
	js.awRetryMedia()
func clear(node):
	if is_instance_valid(node):
		node.queue_free()
const EvidenceProps=preload("res://scripts/EvidenceProps.gd")
const LabInstruments=preload("res://scripts/LabInstruments.gd")
const DirectorateStaff=preload("res://scripts/DirectorateStaff.gd")
const AlderLifeField=preload("res://scripts/AlderLifeField.gd")
const MeridianEvidenceField=preload("res://scripts/MeridianEvidenceField.gd")
const RidgeMaterialWitness=preload("res://scripts/RidgeMaterialWitness.gd")
const MeridianEscalationField=preload("res://scripts/MeridianEscalationField.gd")
const EpisodeConclusion=preload("res://scripts/EpisodeConclusion.gd")
var clean_vox_microphone:AtlasTexture
func texture(key:String)->Texture2D:
	if key=="alder-address-mailbox-notice":
		var notice=MeridianEscalationField.notice_texture()
		if notice!=null:return notice
	if key in ["map-nell","map-jonah"]:
		var local_actor=State.AlderLife.role_texture(key.trim_prefix("map-"))
		if local_actor!=null:return local_actor
	# The supplied sheet includes the edge of another prop at x=351.
	# Crop the authored microphone instance, preserving its original master.
	if key=="vox-microphone":
		if clean_vox_microphone==null:
			var original=load("res://assets/world/dressing/vox-microphone.png") as Texture2D
			if original.get_width()!=387 or original.get_height()!=408:return original
			clean_vox_microphone=AtlasTexture.new();clean_vox_microphone.atlas=original;clean_vox_microphone.region=Rect2(0,0,280,408);clean_vox_microphone.filter_clip=true
		return clean_vox_microphone
	var existing_evidence="res://assets/ui/evidence/"+key+".png"
	if ResourceLoader.exists(existing_evidence):return load(existing_evidence)
	var physical=EvidenceProps.art(key)
	if physical!=null:return physical
	var instrument=AstralInstruments.alias(key)
	if instrument!=null:return instrument
	# The original semantic keys remain stable for save and narrative records.
	var station_alias={"realm-platform-speaker":"station-speaker-silent" if state.flag("darkFiled") else "station-speaker-active","realm-departures":"station-departures-cancelled" if state.flag("darkFiled") else "station-departures","realm-dark-ticket":"station-ticket-booth","lost-property-shelves":"station-lost-shelves"}
	if station_alias.has(key):
		var station_path="res://assets/world/dressing/"+station_alias[key]+".png"
		if ResourceLoader.exists(station_path):return load(station_path)
	for path in ["res://assets/ui/evidence/"+key+".png","res://assets/world/dressing/"+key+".svg","res://assets/world/dressing/"+key+".png","res://assets/world/"+key+".png","res://assets/sprites/"+key+".png","res://assets/sprites/"+key+".webp"]:
		if ResourceLoader.exists(path):return load(path)
	return load("res://assets/sprites/map-console.png")
# Configure minimum-size-affecting properties before assigning authored
# rectangles. Godot never shrinks a Control just because its minimum shrinks.
func style(bg:Color,border:Color=Color("#506463"),radius=0)->StyleBoxFlat:
	var st=StyleBoxFlat.new();st.bg_color=bg;st.border_color=border;st.set_border_width_all(1);st.set_corner_radius_all(radius)
	st.content_margin_left=4;st.content_margin_right=4;st.content_margin_top=1;st.content_margin_bottom=1
	return st
func label(text:String,pos:Vector2,size_in:Vector2,font_size=12,color=PAPER)->Label:
	var l=Label.new()
	l.add_theme_font_override("font",BureauTheme.font_for(font_size,text))
	l.add_theme_font_size_override("font_size",mini(font_size,maxi(8,floori(size_in.y*.72))));l.add_theme_color_override("font_color",color)
	l.clip_text=true;l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.text=text;l.position=pos;l.size=size_in
	l.ready.connect(func():if not l.get_parent() is Container:l.set_deferred("size",size_in))
	return l
func button(text:String,pos:Vector2,size_in:Vector2,cb:Callable)->Button:
	var b=Button.new()
	b.add_theme_font_override("font",BureauTheme.HEAD)
	b.add_theme_font_size_override("font_size",mini(11,maxi(9,floori((size_in.y-2)*.70))))
	b.add_theme_color_override("font_color",PAPER);b.add_theme_color_override("font_hover_color",PAPER);b.add_theme_color_override("font_pressed_color",PAPER);b.add_theme_color_override("font_disabled_color",Color("#87928f"))
	b.add_theme_stylebox_override("normal",style(BureauTheme.CHARCOAL,BureauTheme.DIVIDER))
	b.add_theme_stylebox_override("hover",style(Color("#3e4549"),BureauTheme.STEEL));b.add_theme_stylebox_override("pressed",style(RED,GOLD));b.add_theme_stylebox_override("disabled",style(Color("#1a1c1e"),BureauTheme.DIVIDER))
	var focus=style(Color.TRANSPARENT,GOLD);focus.draw_center=false;b.add_theme_stylebox_override("focus",focus)
	b.clip_text=true;b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	b.text=text;b.tooltip_text=text;b.disabled=false
	# A retiring modal can remain in the scene tree until the frame ends.
	# Do not let a queued pointer/controller signal replay its old action.
	b.pressed.connect(func():
		if not is_instance_valid(b) or b.disabled or not b.is_inside_tree() or not cb.is_valid():return
		var owner:Node=b
		while is_instance_valid(owner):
			if owner.is_queued_for_deletion():return
			owner=owner.get_parent()
		cb.call())
	b.position=pos;b.size=size_in
	# Theme minimum sizes settle once the widget enters the tree. Reapply the
	# intended rect then; Containers still own their children’s layout.
	b.ready.connect(func():if not b.get_parent() is Container:b.set_deferred("size",size_in))
	return b
func bureau_surface(parent:Control,p:Vector2=Vector2(12,10),size_in:Vector2=Vector2(456,268),accent:Color=Color("#b45142"),header:float=35.0)->Control:
	var frame=BureauFrame.new();frame.configure(accent,header);frame.position=p;frame.size=size_in;parent.add_child(frame);return frame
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
	cancel_cast_intro()
	morrow_visual.reset()
	stop_soundtrack_preview()
	if state.conduit!=null:state.conduit.pause()
	state.cancel_starter_experiment()
	if is_instance_valid(ambience):ambience.stop();ambience_key=""
	cancel_opening();music_context="";music_one_shot="";music_prelude=false;music_context_done=false;running=false;modal=false;clear(world);clear(hud);clear(layer);clear(battle_layer);clear(title_layer)
	world=null;hud=null;layer=null;battle_layer=null;title_layer=null;loc=null;hint=null;log_line=null;action_button=null;party_button=null
	title_layer=Control.new();title_layer.name="TitleScreen";title_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);screen.add_child(title_layer)
	rect(title_layer,Vector2.ZERO,Vector2(480,288),Color("#100f1c"))
	var title_art=image(title_layer,load("res://assets/title.png"),Vector2.ZERO,Vector2(480,288))
	title_art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	rect(title_layer,Vector2(13,142),Vector2(181,132),Color("#101b24e8"))
	title_layer.add_child(label("EPISODE ZERO + CHAPTERS I–II",Vector2(23,148),Vector2(165,14),10,GOLD))
	media_new_button=button("NEW INVESTIGATION",Vector2(23,165),Vector2(161,23),confirm_new_investigation);title_layer.add_child(media_new_button)
	media_resume_button=button("CONTINUE CASE",Vector2(23,194),Vector2(161,23),resume_title_case)
	var existing=State.new();media_has_record=existing.load_case(state.SAVE_PATH);title_layer.add_child(media_resume_button)
	title_layer.add_child(button("LOAD RECORD",Vector2(23,223),Vector2(161,23),show_save_shelf))
	title_layer.add_child(label(str(ProjectSettings.get_setting("application/config/version","0.86.0-alpha")).to_upper()+"  /  FIELD BUILD",Vector2(23,251),Vector2(165,17),9,Color("#bfc1b2")))
	if media_required:
		rect(title_layer,Vector2(305,142),Vector2(162,47),Color("#101b24e8"))
		media_status=label("",Vector2(313,145),Vector2(147,15),11,GOLD);title_layer.add_child(media_status)
		media_detail=label("",Vector2(313,160),Vector2(147,13),10,PAPER);title_layer.add_child(media_detail)
		media_retry=button("RETRY DOWNLOAD",Vector2(312,172),Vector2(148,16),retry_media_admission);title_layer.add_child(media_retry)
	media_controls_update()
	title_mode_button=button("FIELD MODE / "+new_case_mode.to_upper(),Vector2(306,251),Vector2(161,23),func():show_difficulty_options(true));title_layer.add_child(title_mode_button)
	title_layer.add_child(button("SETTINGS",Vector2(306,194),Vector2(161,23),show_title_settings))
	title_layer.add_child(button("CREDITS",Vector2(306,223),Vector2(161,23),func():show_panel("GREENKAPPA LABS","AWEntities: IRREGULAR • GreenKappa Worlds. Original RESONANCE soundtrack, GreenKappa Labs. Powered by Godot 4.8. Barlow Condensed, DM Sans and DM Mono are distributed under their open font licenses.",[["RETURN",close_panel]])))
	if not OS.has_feature("web"):title_layer.add_child(button("EXIT",Vector2(306,165),Vector2(161,23),func():get_tree().quit()))
	play_music("title")
	if controller_profile=="Steam Deck" or not Input.get_connected_joypads().is_empty():call_deferred("focus_title_controller")
func focus_title_controller():
	if running or modal or not is_instance_valid(title_layer):return
	if is_instance_valid(media_resume_button) and not media_resume_button.disabled:media_resume_button.grab_focus()
	elif is_instance_valid(media_new_button) and not media_new_button.disabled:media_new_button.grab_focus()
func resume_title_case():
	if not media_ready:return
	if state.load_case():start_case()
func confirm_new_investigation():
	if not media_ready:return
	var existing=State.new()
	if not existing.load_case(state.SAVE_PATH):begin_opening();return
	show_panel("NEW INVESTIGATION","A local record exists for "+str(existing.g.name)+". Archive it in an empty local checkpoint before starting a new investigation.",[["KEEP RECORD",close_panel],["LOCAL SAVES",show_save_shelf],["ARCHIVE & BEGIN NEW",archive_and_begin_new]])
func show_title_settings():
	modal=true;new_layer();layer.name="TitleSettings"
	bureau_surface(layer,Vector2(18,14),Vector2(444,260),BureauTheme.RED,33)
	layer.add_child(label("PERSONNEL / PRESENTATION",Vector2(28,22),Vector2(420,24),17,PAPER))
	layer.add_child(label("MASTER VOLUME",Vector2(28,48),Vector2(420,17),12,GOLD))
	var slider=HSlider.new();slider.min_value=-36;slider.max_value=0;slider.step=1;slider.value=master_volume_db;slider.position=Vector2(28,65);slider.size=Vector2(420,18);slider.value_changed.connect(set_master_volume);layer.add_child(slider)
	layer.add_child(button("MUSIC MUTED" if muted else "MUSIC ENABLED",Vector2(28,87),Vector2(205,23),func():toggle_music();show_title_settings()))
	var background=button("BACKGROUND: PAUSE" if pause_when_unfocused else "BACKGROUND: PLAY",Vector2(243,87),Vector2(205,23),func():set_pause_when_unfocused(not pause_when_unfocused);show_title_settings())
	background.name="BackgroundPlayback";background.tooltip_text="Play audio and cinematics when this window is inactive; useful for streaming.";layer.add_child(background)
	layer.add_child(label("DIALOGUE SPEED",Vector2(28,116),Vector2(420,17),12,GOLD))
	var i=0
	for mode in TEXT_RATES:
		var key=str(mode);layer.add_child(button(key.to_upper()+(" / ACTIVE" if text_speed==key else ""),Vector2(28+i*105,132),Vector2(101,23),func():text_speed=key;save_presentation_preferences();show_title_settings()));i+=1
	layer.add_child(button("SCENE MOTION: "+("REDUCED" if reduced_scene_motion else "STANDARD"),Vector2(28,160),Vector2(205,23),func():reduced_scene_motion=not reduced_scene_motion;save_presentation_preferences();show_title_settings()))
	var graphics=button(render_profile_label(),Vector2(243,160),Vector2(205,23),func():cycle_render_profile(true));graphics.name="GraphicsProfile";graphics.tooltip_text="Full uses display resolution. Balanced: 960×576. Performance: 720×432 with unchanged field of view. Automatic selects Balanced for Steam Deck.";layer.add_child(graphics)
	layer.add_child(button("CONTROLS / "+controller_profile.to_upper(),Vector2(28,187),Vector2(420,23),func():show_controller_settings(true)))
	if state.conduit!=null:
		layer.add_child(button("KAPPALINK / LOCAL GAME SHARING",Vector2(28,214),Vector2(420,23),show_conduit_settings))
		layer.add_child(button("RETURN",Vector2(28,241),Vector2(420,25),close_panel))
	else:layer.add_child(button("RETURN",Vector2(28,239),Vector2(420,25),close_panel))
func show_conduit_settings(message:String=""):
	if state.conduit==null:return
	modal=true;new_layer();layer.name="ConduitSettings"
	bureau_surface(layer,Vector2(18,14),Vector2(444,260),BureauTheme.RED,33)
	layer.add_child(label("KAPPALINK / LOCAL GAME SHARING",Vector2(28,22),Vector2(420,24),17,PAPER))
	var detail=label("Share your committed partner roster, current location and new gameplay event indicators with KappaDex on this computer. No save files, recruit name, private narrative, account credentials or network service. KappaDex controls any stream output separately.",Vector2(28,56),Vector2(420,91),12,PAPER)
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(detail)
	var status=label(message if not message.is_empty() else state.conduit.status,Vector2(28,150),Vector2(420,36),12,GOLD)
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(status)
	var toggle=button("DISCONNECT / STOP LOCAL SHARING" if state.conduit.enabled else "ENABLE LOCAL GAME SHARING",Vector2(28,188),Vector2(420,32),func():
		var requested=not state.conduit.enabled
		if not state.conduit.set_enabled(requested):
			show_conduit_settings("Could not enable sharing. No change made." if requested else "Sharing stopped for this session, but the preference could not be saved.");return
		if requested and running and not state.save_case():show_conduit_settings("Enabled. Waiting for the next successful save.");return
		show_conduit_settings())
	toggle.name="ConduitConsent";layer.add_child(toggle)
	layer.add_child(button("RETURN",Vector2(28,235),Vector2(420,28),show_presentation_settings if running else show_title_settings))
# Personal local checkpoint shelf, separate from the live autosave. All loads
# use State's existing validated portable-record transaction.
func shelf_current_record()->State:
	if running:return state
	var saved=State.new()
	return saved if saved.load_case(state.SAVE_PATH) else null
func archive_and_begin_new():
	var record=shelf_current_record()
	if record==null:close_panel();begin_opening();return
	var slot=LocalSaveShelf.first_empty()
	if slot==0:show_panel("LOCAL SHELF FULL","All checkpoint slots are occupied. Use Local Saves to deliberately replace one or export the current record before starting again.",[["LOCAL SAVES",show_save_shelf],["CANCEL",close_panel]]);return
	var result=LocalSaveShelf.store(record,slot,record.portable_record(),str(record.g.name)+" / Before new investigation")
	if not result.ok:show_panel("ARCHIVE FAILED",result.reason,[["RETURN",show_save_shelf]]);return
	close_panel();begin_opening()
func shelf_location(info:Dictionary)->String:
	var key=str(info.get("map",""));return str(state.data.maps.get(key,{}).get("name",key)).left(47)
func show_save_shelf(page:int=-1,notice:String=""):
	if not media_ready:return
	shelf_import_slot=0
	if page>=0:shelf_page=clampi(page,0,3)
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="LocalSaveShelf"
	bureau_surface(layer,Vector2(11,8),Vector2(458,272),BureauTheme.RED,36)
	layer.add_child(label("PERSONNEL / LOCAL CHECKPOINTS",Vector2(23,16),Vector2(434,22),17,PAPER))
	var active=shelf_current_record()
	var status="AUTOSAVE / "+str(active.g.name)+" · "+str(active.map_data().name) if active!=null else "AUTOSAVE / NO ACTIVE RECORD"
	layer.add_child(label(status.left(67),Vector2(23,44),Vector2(434,14),10,GOLD))
	layer.add_child(label(notice.left(84) if not notice.is_empty() else "Save slots are snapshots. Continuing play changes the autosave, not these records.",Vector2(23,59),Vector2(434,16),9,PAPER))
	for i in range(4):
		var slot=shelf_page*4+i+1;var info=LocalSaveShelf.summary(slot);var y=77+i*39
		rect(layer,Vector2(23,y),Vector2(434,36),Color("#20282f"))
		var label_text="SLOT %02d   /   EMPTY"%slot
		var secondary="Create a checkpoint or import a testing record."
		if info.status=="stored":
			label_text="%02d   /   "%slot+str(info.label);secondary=shelf_location(info)+" · "+str(info.partner_count)+" partner(s)"
		elif info.status=="damaged" or info.status=="recoverable":
			label_text="SLOT %02d   /   RECOVERY REQUIRED"%slot;secondary="Previous snapshot may still be available."
		layer.add_child(label(label_text.left(53),Vector2(31,y+3),Vector2(323,15),11,PAPER))
		layer.add_child(label(secondary.left(60),Vector2(31,y+19),Vector2(327,12),9,Color("#a7b2b9")))
		var btn=button("OPEN",Vector2(374,y+5),Vector2(75,25),func():show_shelf_slot(slot));btn.name="ShelfOpen_%02d"%slot;btn.set_meta("preferred_focus",i==0);layer.add_child(btn)
	var prev=button("PREV",Vector2(23,239),Vector2(53,18),func():show_save_shelf(shelf_page-1));prev.disabled=shelf_page==0;layer.add_child(prev)
	layer.add_child(label("PAGE %d / 4"%(shelf_page+1),Vector2(80,241),Vector2(59,14),9,GOLD))
	var next=button("NEXT",Vector2(141,239),Vector2(54,18),func():show_save_shelf(shelf_page+1));next.disabled=shelf_page==3;layer.add_child(next)
	layer.add_child(button("IMPORT RECORD",Vector2(199,239),Vector2(94,18),choose_portable_record))
	layer.add_child(button("BATCH IMPORT",Vector2(297,239),Vector2(86,18),choose_shelf_batch))
	layer.add_child(button("TRANSFER",Vector2(387,239),Vector2(70,18),show_portable_records))
	layer.add_child(button("RETURN",Vector2(23,260),Vector2(434,17),show_menu if running else close_panel))
func show_shelf_slot(slot:int):
	var info=LocalSaveShelf.summary(slot);var active=shelf_current_record()
	var text="No saved checkpoint. Save the active case here or import a portable record without replacing the active autosave."
	var actions:Array=[]
	if info.status=="stored":
		text=str(info.label)+"
"+shelf_location(info)+"
"+str(info.recruit)+" · "+str(info.partner_count)+" partner(s)
Saved "+str(info.saved_at)+" · Build "+str(info.build)
		actions.append(["LOAD CHECKPOINT",func():confirm_shelf_load(slot,false)])
		actions.append(["EXPORT CHECKPOINT",func():export_shelf_slot(slot)])
	if active!=null:actions.append(["SAVE ACTIVE HERE",func():name_shelf_snapshot(slot)])
	actions.append(["IMPORT INTO THIS SLOT",func():choose_shelf_import(slot)])
	if info.get("previous",false) or info.status=="recoverable":actions.append(["RECOVER PRIOR SNAPSHOT",func():confirm_shelf_load(slot,true)])
	actions.append(["BACK",show_save_shelf])
	modal=true;new_layer();layer.name="ShelfSlotDetail";bureau_surface(layer,Vector2(16,12),Vector2(448,264),GOLD,36)
	layer.add_child(label("PERSONNEL / LOCAL SLOT %02d"%slot,Vector2(30,22),Vector2(420,25),16,PAPER))
	var detail=label(text,Vector2(30,58),Vector2(420,85),12,PAPER);detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(detail)
	for i in range(actions.size()):
		var btn=button(actions[i][0],Vector2(30+212*(i%2),153+35*int(i/2)),Vector2(204,29),actions[i][1]);btn.name="ShelfSlotAction_%d"%i;btn.set_meta("preferred_focus",i==0);layer.add_child(btn)
func name_shelf_snapshot(slot:int):
	var active=shelf_current_record()
	if active==null:show_save_shelf(shelf_page,"No active case can be saved.");return
	var info=LocalSaveShelf.summary(slot)
	modal=true;new_layer();layer.name="ShelfName"
	bureau_surface(layer,Vector2(25,40),Vector2(430,205),GOLD,33)
	layer.add_child(label("SAVE ACTIVE CASE TO SLOT %02d"%slot,Vector2(39,52),Vector2(402,25),15,PAPER))
	layer.add_child(label("Snapshot of the current autosave. "+("The existing slot will be backed up before replacement." if info.status!="empty" else "This slot is empty."),Vector2(39,83),Vector2(402,20),10,GOLD))
	var name_edit=LineEdit.new();name_edit.position=Vector2(39,120);name_edit.size=Vector2(402,30);name_edit.max_length=48;name_edit.placeholder_text="Checkpoint name";name_edit.text=str(active.g.name)+" / "+str(active.map_data().name).get_slice("/",1).strip_edges();layer.add_child(name_edit)
	layer.add_child(button("SAVE CHECKPOINT",Vector2(39,173),Vector2(195,27),func():
		if running and not state.save_case():show_save_shelf(shelf_page,"Active autosave failed; checkpoint was not replaced.");return
		var result=LocalSaveShelf.store(active,slot,active.portable_record(),name_edit.text,true)
		show_save_shelf(shelf_page,("Saved slot %02d"%slot) if result.ok else str(result.reason))))
	layer.add_child(button("CANCEL",Vector2(244,173),Vector2(197,27),func():show_shelf_slot(slot)))
	if Input.get_connected_joypads().is_empty():name_edit.call_deferred("grab_focus")
func choose_shelf_batch():
	if not media_ready:return
	if LocalSaveShelf.first_empty()==0:show_save_shelf(shelf_page,"No empty checkpoint slots. Nothing was overwritten.");return
	shelf_import_slot=0
	if OS.has_feature("web"):
		clear_portable_overlay();shelf_batch_generation+=1
		show_panel("IMPORT MULTIPLE CHECKPOINTS","Select multiple JSON records. Valid records fill empty slots only; your active autosave is never replaced.",[["CANCEL",func():clear_portable_overlay();show_save_shelf()]])
		var document=JavaScriptBridge.get_interface("document")
		portable_input=document.createElement("input");portable_input.type="file";portable_input.accept=".json,application/json";portable_input.multiple=true
		portable_input.setAttribute("aria-label","Select multiple AWEntities case records")
		portable_input.style.cssText="position:fixed;left:50%;top:48%;transform:translate(-50%,-50%);z-index:10000;max-width:90vw;padding:12px;color:#f4f3ee;background:#25292d;border:2px solid #b3262d;font:16px sans-serif;"
		shelf_batch_input_callback=JavaScriptBridge.create_callback(shelf_batch_selected);portable_input.onchange=shelf_batch_input_callback;document.body.appendChild(portable_input);portable_input.focus()
	else:
		var dialog=FileDialog.new();dialog.title="Import multiple checkpoint records";dialog.access=FileDialog.ACCESS_FILESYSTEM;dialog.file_mode=FileDialog.FILE_MODE_OPEN_FILES;dialog.filters=PackedStringArray(["*.json ; Case record"]);add_child(dialog)
		dialog.files_selected.connect(func(paths:PackedStringArray):
			var good=0;var bad=0
			for file in paths:
				if LocalSaveShelf.first_empty()==0:break
				var bytes=LocalSaveShelf.read_bytes(file)
				if shelf_batch_store(bytes,file.get_file().get_basename()):good+=1
				else:bad+=1
			dialog.queue_free();show_save_shelf(0,"Imported %d · Rejected %d · remaining not overwritten"%[good,bad]))
		dialog.canceled.connect(dialog.queue_free);dialog.popup_centered_ratio(.7)
func shelf_batch_store(bytes:PackedByteArray,caption:String)->bool:
	var slot=LocalSaveShelf.first_empty()
	return slot>0 and LocalSaveShelf.store(state,slot,bytes,caption).get("ok",false)
func shelf_batch_selected(_args:Array):
	if portable_input==null:return
	shelf_batch_files=portable_input.files;shelf_batch_current=0;shelf_batch_count=mini(int(shelf_batch_files.length),64);shelf_batch_good=0;shelf_batch_bad=0
	portable_input.remove();portable_input=null
	shelf_batch_next(shelf_batch_generation)
func shelf_batch_next(generation:int):
	if generation!=shelf_batch_generation:return
	if shelf_batch_current>=shelf_batch_count or LocalSaveShelf.first_empty()==0:
		shelf_batch_files=null;shelf_batch_reader=null
		show_save_shelf(0,"Imported %d · Rejected %d · remaining not overwritten"%[shelf_batch_good,shelf_batch_bad]);return
	var file=shelf_batch_files[shelf_batch_current]
	if file.size>LocalSaveShelf.MAX_BYTES:
		shelf_batch_current+=1;shelf_batch_bad+=1;call_deferred("shelf_batch_next",generation);return
	var caption=str(file.name).get_basename()
	shelf_batch_reader=JavaScriptBridge.create_object("FileReader")
	shelf_batch_callback=JavaScriptBridge.create_callback(func(_args:Array):
		if generation!=shelf_batch_generation:return
		var bytes=JavaScriptBridge.js_buffer_to_packed_byte_array(shelf_batch_reader.result)
		if shelf_batch_store(bytes,caption):shelf_batch_good+=1
		else:shelf_batch_bad+=1
		shelf_batch_current+=1;shelf_batch_reader=null;call_deferred("shelf_batch_next",generation))
	shelf_batch_reader.onload=shelf_batch_callback;shelf_batch_reader.readAsArrayBuffer(file)
func choose_shelf_import(slot:int):
	shelf_import_slot=slot;choose_portable_record()
func review_shelf_import(slot:int,bytes:PackedByteArray):
	var staged=state.stage_portable_record(bytes)
	if not staged.get("ok",false):show_save_shelf(shelf_page,str(staged.reason));return
	var info=LocalSaveShelf.summary(slot)
	show_panel("IMPORT INTO SLOT %02d"%slot,str(staged.summary)+"
The active autosave is unchanged."+(" The previous slot is preserved as a backup." if info.status!="empty" else ""),[["CANCEL",show_save_shelf],["STORE CHECKPOINT",func():
		var result=LocalSaveShelf.store(state,slot,bytes,str(staged.summary).left(48),true)
		show_save_shelf(shelf_page,("Imported slot %02d"%slot) if result.ok else str(result.reason))]])
func confirm_shelf_load(slot:int,previous:bool):
	var staged=LocalSaveShelf.validated(state,slot,previous)
	if not staged.get("ok",false):show_save_shelf(shelf_page,str(staged.reason));return
	show_panel("LOAD LOCAL CHECKPOINT",str(staged.summary)+"
The current autosave is backed up before replacement. The checkpoint itself remains unchanged.",[["CANCEL",show_save_shelf],["LOAD",func():
		if running and not state.save_case():show_save_shelf(shelf_page,"Current autosave could not be protected.");return
		if state.commit_portable_record(staged):clear_portable_overlay();start_case()
		else:show_save_shelf(shelf_page,"Could not load; the previous active record remains intact.")]])
func export_shelf_slot(slot:int):
	var bytes=LocalSaveShelf.read_bytes(LocalSaveShelf.path(slot))
	if bytes.is_empty():return
	var filename="AWEntities-checkpoint-%02d.json"%slot
	if OS.has_feature("web"):JavaScriptBridge.download_buffer(bytes,filename,"application/json")
	else:
		var dialog=FileDialog.new();dialog.title="Export local checkpoint";dialog.access=FileDialog.ACCESS_FILESYSTEM;dialog.file_mode=FileDialog.FILE_MODE_SAVE_FILE;dialog.filters=PackedStringArray(["*.json ; Case record"]);dialog.current_file=filename;add_child(dialog)
		dialog.file_selected.connect(func(file:String):
			var f=FileAccess.open(file,FileAccess.WRITE)
			if f!=null:f.store_buffer(bytes);f.close()
			dialog.queue_free())
		dialog.canceled.connect(dialog.queue_free);dialog.popup_centered_ratio(.7)

func show_portable_records():
	shelf_import_slot=0
	var existing=State.new()
	var has_record=running or existing.load_case(state.SAVE_PATH)
	var actions:Array=[["EXPORT RECORD",export_portable_record],["IMPORT RECORD",choose_portable_record],["LOCAL SAVES",show_save_shelf]]
	if FileAccess.file_exists(state.SAVE_PATH+".previous"):actions.append(["RECOVER LAST AUTOSAVE",show_previous_autosave])
	actions.append(["RETURN",show_menu if running else close_panel])
	show_panel("PERSONNEL / RECORD TRANSFER","Export a portable case record to retain your progress across supported devices. Imported records are validated before replacing the current local case.",actions)
	var export_button=layer.find_children("*","Button",true,false).filter(func(b):return b.text=="EXPORT RECORD")
	if not export_button.is_empty():export_button[0].disabled=not has_record
	media_controls_update()
func show_previous_autosave():
	var staged=state.stage_portable_record(LocalSaveShelf.read_bytes(state.SAVE_PATH+".previous"))
	if not staged.get("ok",false):show_panel("AUTOSAVE BACKUP UNAVAILABLE",str(staged.reason),[["RETURN",show_save_shelf]]);return
	show_panel("RECOVER PREVIOUS AUTOSAVE",str(staged.summary)+"
The current active record is preserved in a backup before restoring this older record.",[["CANCEL",show_portable_records],["RESTORE",func():
		if state.commit_portable_record(staged):clear_portable_overlay();start_case()
		else:show_save_shelf(shelf_page,"Recovery failed. Your current record is unchanged.")]])
func export_portable_record():
	var record=state
	if not running:
		record=State.new()
		if not record.load_case(state.SAVE_PATH):return
	var bytes=record.portable_record()
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(bytes,"AWEntities-case.json","application/json")
	else:
		var dialog=FileDialog.new();dialog.title="Export case record";dialog.access=FileDialog.ACCESS_FILESYSTEM;dialog.file_mode=FileDialog.FILE_MODE_SAVE_FILE;dialog.filters=PackedStringArray(["*.json ; Case record"]);dialog.current_file="AWEntities-case.json";add_child(dialog)
		dialog.file_selected.connect(func(path:String):
			var f=FileAccess.open(path,FileAccess.WRITE)
			if f!=null:f.store_buffer(bytes);f.close()
			dialog.queue_free())
		dialog.canceled.connect(dialog.queue_free);dialog.popup_centered_ratio(.7)
func choose_portable_record():
	if not media_ready:return
	if OS.has_feature("web"):
		clear_portable_overlay()
		show_panel("SELECT PERSONNEL RECORD","Use the browser file selector above to choose a local .json case record. Nothing is uploaded to a server.",[["CANCEL",func():clear_portable_overlay();show_portable_records()]])
		var document=JavaScriptBridge.get_interface("document")
		portable_input=document.createElement("input");portable_input.type="file";portable_input.accept=".json,application/json"
		portable_input.setAttribute("aria-label","Select AWEntities case record")
		portable_input.style.cssText="position:fixed;left:50%;top:48%;transform:translate(-50%,-50%);z-index:10000;max-width:90vw;padding:12px;color:#f4f3ee;background:#25292d;border:2px solid #b3262d;font:16px sans-serif;"
		portable_input_callback=JavaScriptBridge.create_callback(portable_file_selected)
		portable_input.onchange=portable_input_callback;document.body.appendChild(portable_input);portable_input.focus()
	else:
		var dialog=FileDialog.new();dialog.title="Import case record";dialog.access=FileDialog.ACCESS_FILESYSTEM;dialog.file_mode=FileDialog.FILE_MODE_OPEN_FILE;dialog.filters=PackedStringArray(["*.json ; Case record"]);add_child(dialog)
		dialog.file_selected.connect(func(path:String):
			var f=FileAccess.open(path,FileAccess.READ)
			if f==null or f.get_length()>2*1024*1024:show_panel("RECORD REJECTED","Unable to read this record or the file is too large.",[["RETURN",show_portable_records]])
			else:var bytes=f.get_buffer(f.get_length());f.close();review_portable_record(bytes)
			dialog.queue_free())
		dialog.canceled.connect(dialog.queue_free);dialog.popup_centered_ratio(.7)
func clear_portable_overlay():
	shelf_batch_generation+=1;shelf_batch_files=null;shelf_batch_reader=null
	if portable_input!=null:portable_input.remove();portable_input=null
func portable_file_selected(_args:Array):
	if portable_input==null:return
	var files=portable_input.files
	if files.length==0:portable_input.remove();portable_input=null;return
	var file=files[0]
	if file.size>2*1024*1024:
		portable_input.remove();portable_input=null;review_portable_record(PackedByteArray());return
	portable_reader=JavaScriptBridge.create_object("FileReader")
	portable_read_callback=JavaScriptBridge.create_callback(portable_file_read)
	portable_reader.onload=portable_read_callback;portable_reader.readAsArrayBuffer(file)
func portable_file_read(_args:Array):
	var bytes=JavaScriptBridge.js_buffer_to_packed_byte_array(portable_reader.result)
	if portable_input!=null:portable_input.remove();portable_input=null
	portable_reader=null;review_portable_record(bytes)
func review_portable_record(bytes:PackedByteArray):
	if not media_ready:return
	if shelf_import_slot>0:
		var slot=shelf_import_slot;shelf_import_slot=0;review_shelf_import(slot,bytes);return
	var result=state.stage_portable_record(bytes)
	if not result.ok:show_panel("RECORD REJECTED",result.reason,[["RETURN",show_portable_records]]);return
	show_panel("IMPORT PERSONNEL RECORD",str(result.summary)+"
Replacing the active local record will preserve a byte-exact backup first.",[["CANCEL",show_portable_records],["IMPORT",func():
		if not media_ready:return
		if state.commit_portable_record(result):clear_portable_overlay();start_case()
		else:show_panel("IMPORT FAILED","The current record remains intact.",[["RETURN",show_portable_records]])]])
func cancel_opening():
	opening_epoch+=1;opening_index=-1;field_stage=-1
	if is_instance_valid(camera):camera.zoom=Vector2(2,2)*render_scale
	held=Vector2i.ZERO;stick=Vector2i.ZERO;buffered_step=Vector2i.ZERO
	if opening_motion and opening_motion.is_valid():opening_motion.kill()
	if field_text_motion and field_text_motion.is_valid():field_text_motion.kill()
	field_text=null;field_next=null
	clear(opening_layer);opening_layer=null
	if is_instance_valid(field_actor):clear(field_actor);field_actor=null
	if is_instance_valid(field_signal):clear(field_signal);field_signal=null
	if is_instance_valid(opening_clock):opening_clock.modulate=Color.WHITE;opening_clock=null
func begin_opening():
	cast_intro_seen_session.clear()
	if not media_ready or opening_index>=0:return
	clear(title_layer);title_layer=null;running=false;state.new_case();state.set_difficulty(new_case_mode)
	opening_shots=JSON.parse_string(FileAccess.get_file_as_string("res://data/opening.json"))
	opening_index=0
	# The new-case state is already established; skip only the film, then retain the interactive prologue.
	if start_story_film("hybrid_opening",begin_field_prologue):return
	render_opening()
func render_opening():
	if opening_index<0:return
	opening_epoch+=1
	if opening_motion and opening_motion.is_valid():opening_motion.kill()
	clear(opening_layer);opening_layer=Control.new();opening_layer.name="OpeningCinematic";opening_layer.size=Vector2(480,288);opening_layer.clip_contents=true;screen.add_child(opening_layer)
	var shot=opening_shots[opening_index]
	var frame=image(opening_layer,load("res://assets/cinematic/"+shot.art),Vector2.ZERO,Vector2(480,288),true)
	frame.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;frame.pivot_offset=Vector2(240,144)
	opening_motion=create_tween().set_parallel(true)
	var kind=str(shot.get("kind",""))
	if kind=="ident":
		frame.modulate=Color(.18,.20,.20,.22)
		rect(opening_layer,Vector2.ZERO,Vector2(480,288),Color("#0a1115bf"))
		var block=Control.new();block.name="InstitutionalTransmission";block.size=Vector2(480,288);opening_layer.add_child(block)
		rect(block,Vector2(42,69),Vector2(4,133),Color("#ae4e45"))
		var agency=label("CENTRAL DIRECTORATE",Vector2(55,65),Vector2(382,23),17,PAPER);block.add_child(agency)
		var dept=label("PARANATURAL ENTITY RESEARCH DIVISION",Vector2(56,96),Vector2(375,17),11,GOLD);block.add_child(dept)
		rect(block,Vector2(56,119),Vector2(367,1),Color("#617571"))
		var program=label("FIELD COMPATIBILITY PROGRAM",Vector2(56,130),Vector2(368,23),15,PAPER);block.add_child(program)
		var readout=label("TRANSMISSION 000 / PERSONNEL INTAKE",Vector2(56,177),Vector2(366,16),10,Color("#b3beb4"));block.add_child(readout)
		for n in [agency,dept,program,readout]:n.modulate.a=0
		opening_motion.tween_property(agency,"modulate:a",1.0,1.7)
		opening_motion.tween_property(dept,"modulate:a",1.0,1.5).set_delay(1.4)
		opening_motion.tween_property(program,"modulate:a",1.0,1.1).set_delay(2.5)
		opening_motion.tween_property(readout,"modulate:a",1.0,.6).set_delay(3.5)
		opening_motion.tween_callback(func():if is_instance_valid(readout):readout.text="TRANSMISSION 001 / PERSONNEL UNACCOUNTED FOR").set_delay(5.9)
		opening_motion.tween_callback(func():if is_instance_valid(readout):readout.text="TRANSMISSION 000 / PERSONNEL INTAKE").set_delay(6.5)
	else:
		opening_motion.tween_property(frame,"scale",Vector2.ONE*(1.0 if reduced_scene_motion else float(shot.get("zoom",1.065))),shot.duration).set_trans(Tween.TRANS_SINE)
		opening_motion.tween_property(frame,"modulate",Color.WHITE,.65).from(Color("#b6b6b6"))
		if kind=="street" and not reduced_scene_motion:
			for i in range(2):
				var key="traffic-east" if i==0 else "traffic-west"
				var start=Vector2(-160,160) if i==0 else Vector2(515,202)
				var finish=Vector2(540,232) if i==0 else Vector2(-175,166)
				var car=image(opening_layer,load("res://assets/cinematic/"+key+".png"),start,Vector2(123,54));car.name="StreetTraffic_"+str(i);car.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
				opening_motion.tween_property(car,"position",finish,3.3+float(i)*.4).set_delay(float(i)*.9+.1).set_trans(Tween.TRANS_LINEAR)
				opening_motion.tween_property(car,"scale",Vector2(1.18,1.18) if i==0 else Vector2(.76,.76),3.3+float(i)*.4).set_delay(float(i)*.9+.1)
		if kind in ["street","entry","motel_night"] and not reduced_scene_motion:
			var weather=CinematicRain.new();weather.name="CinematicRain";weather.size=Vector2(480,288);weather.mouse_filter=Control.MOUSE_FILTER_IGNORE;opening_layer.add_child(weather)
		rect(opening_layer,Vector2(0,0),Vector2(480,22),Color("#10171cdd"))
		opening_layer.add_child(label(shot.tag,Vector2(13,4),Vector2(375,14),10,GOLD))
		rect(opening_layer,Vector2(0,245),Vector2(480,43),Color("#111b24d8"))
		var subtitle=label(shot.line,Vector2(15,247),Vector2(450,38),11,PAPER);subtitle.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;opening_layer.add_child(subtitle)
		if kind=="motel_desk":
			# Prologue incident is intentionally shown as a human moment, not a
			# spoiler or a second source of gameplay facts. Real layered key art.
			var key_art=load("res://assets/cinematic/key-thirteen.svg")
			var counter_key=image(opening_layer,key_art,Vector2(354,190),Vector2(35,20));counter_key.name="CounterKey";counter_key.rotation=-.65;counter_key.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			var rack_key=image(opening_layer,key_art,Vector2(282,69),Vector2(10,17));rack_key.name="ReturnedKey";rack_key.modulate.a=0.0
			if not reduced_scene_motion:
				opening_motion.tween_property(counter_key,"modulate:a",0.0,.35).set_delay(1.9)
				opening_motion.tween_property(rack_key,"modulate:a",1.0,.42).set_delay(2.25)
			else:
				counter_key.hide();rack_key.modulate.a=1.0
			opening_motion.tween_callback(func():if is_instance_valid(subtitle):subtitle.text="Mara puts the spare key on the counter. It appears back on the rack.").set_delay(1.2)
			opening_motion.tween_callback(func():if is_instance_valid(subtitle):subtitle.text="The radio calls her name. Mara knows something is wrong.").set_delay(4.0)

	opening_layer.add_child(button("NEXT  /  "+str(opening_index+1)+"/"+str(opening_shots.size()),Vector2(15,223),Vector2(114,20),advance_opening))
	opening_layer.add_child(button("SKIP INTRO",Vector2(355,223),Vector2(110,20),finish_opening))
	# Hold story-bearing frames until the player chooses Next; motion may finish,
	# but reading time is not constrained by an automatic scene transition.
func advance_opening():
	if opening_index<0:return
	if field_stage>=0:
		if field_stage+1>=field_lines.size():finish_opening();return
		field_stage+=1;render_field_stage();return
	if opening_index+1>=opening_shots.size():begin_field_prologue();return
	opening_index+=1;render_opening()
# Stage presentation against the actual playable reception scene. Never commit
# cinematic movement, item discoveries, registration or quests to State.
func begin_field_prologue():
	opening_epoch+=1
	if opening_motion and opening_motion.is_valid():opening_motion.kill()
	clear(opening_layer);opening_layer=null
	opening_index=opening_shots.size();field_stage=0
	field_lines=JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue.json"))
	load_map()
	play_music("hq")
	player.position=foot(Vector2i(1,8))
	set_opening_frame("right",0)
	var objects=world.get_node("Objects")
	field_actor=Sprite2D.new();field_actor.name="PrologueRhea";field_actor.texture=texture("map-rhea");PoseLibrary.set_world_pose(field_actor,"rhea","idle")
	field_actor.scale=Vector2.ONE*(36.0/176.0);field_actor.offset=Vector2(0,104-191)
	field_actor.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;objects.add_child(field_actor);field_actor.position=foot(Vector2i(17,7));field_actor.hide()
	opening_clock=objects.get_node("Point_story-punchclock")
	field_signal=Node2D.new();field_signal.name="PrologueSignal";field_signal.position=opening_clock.position+opening_clock.get_meta("clock_projection_offset",Vector2(0,-19));objects.add_child(field_signal)
	var ring=Line2D.new();ring.width=1.35;ring.default_color=Color("#f6ac91")
	var points=PackedVector2Array()
	for j in range(33):points.append(Vector2(cos(float(j)*TAU/32),sin(float(j)*TAU/32))*15.0)
	ring.points=points;field_signal.add_child(ring);field_signal.hide()
	camera.position=Vector2(196,160);camera.zoom=Vector2(2.5,2.5)*render_scale
	render_field_stage()
func set_opening_frame(dir:String,frame:int):
	if not is_instance_valid(player):return
	var profile=state.recruit_appearance()
	var motion_tex=KinesisActors.recruit_frame(int(profile.base),dir,"walk",clampi(frame,0,7))
	var palette=RecruitAppearance.motion_material(profile,"walk")
	if motion_tex!=null and palette!=null:
		player.texture=motion_tex;player.material=palette;player.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		player.scale=Vector2.ONE*(36.0/164.0);player.offset=Vector2(0,104-188)
	else:
		player.texture=RecruitAppearance.sprite_texture(profile,dir,frame);player.material=RecruitAppearance.material(profile,false);PoseLibrary.fit_static_world(player,36.0)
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
	if field_stage==0 and try_cast_intro("officer",render_field_stage,false):return
	opening_epoch+=1
	if opening_motion and opening_motion.is_valid():opening_motion.kill()
	if field_text_motion and field_text_motion.is_valid():field_text_motion.kill()
	clear(opening_layer)
	opening_layer=Control.new();opening_layer.name="ScriptedOpening";opening_layer.size=Vector2(480,288);opening_layer.clip_contents=true;screen.add_child(opening_layer)
	var line=field_lines[field_stage].duplicate(true)
	rect(opening_layer,Vector2.ZERO,Vector2(480,21),Color("#101b24ed"))
	opening_layer.add_child(label(line.section,Vector2(12,4),Vector2(460,15),10,GOLD))
	rect(opening_layer,Vector2(0,185),Vector2(480,103),Color("#111b24f5"));rect(opening_layer,Vector2(10,188),Vector2(460,1),GOLD)
	var role=dialogue_role(line,str(line.portrait));var face=dialogue_performance_face(line,role)
	var profile=dialogue_profile(role);var customized=RecruitAppearance.valid(profile)
	var portrait:TextureRect=null
	if face!=null:
		portrait=image(opening_layer,face,Vector2(8,172),Vector2(107,95),true);portrait.name="ConversationPortrait";portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		if customized:portrait.material=RecruitAppearance.material(profile,true)
	else:image(opening_layer,texture(line.portrait),Vector2(10,216),Vector2(48,60))
	var actor_icon=image(opening_layer,RecruitAppearance.sprite_texture(profile) if customized else texture(line.portrait),Vector2(88,231),Vector2(28,42));actor_icon.name="AnimatedSpeakerSprite"
	if customized:actor_icon.material=RecruitAppearance.material(profile,false)
	var spoken_name=str(state.g.get("name","RECRUIT")) if role=="recruit" else str(line.speaker)
	opening_layer.add_child(label(spoken_name,Vector2(124,192),Vector2(340,18),12,GOLD))
	field_text=label(line.text,Vector2(124,210),Vector2(342,56),11,PAPER);field_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;field_text.visible_ratio=0.0;opening_layer.add_child(field_text)
	if portrait!=null:animate_dialogue_portrait(portrait,role,field_text,customized or not str(line.get("vitalityBeat","")).is_empty() or not str(line.get("manifestationBeat","")).is_empty())
	if SynthesisSpeakerMotion.attach(actor_icon,field_text,"recruit" if customized else role,str(line.get("pose","talk")),profile,reduced_scene_motion)==null:animate_speaker(actor_icon,role,str(line.get("pose","talk")))
	opening_layer.add_child(button("SKIP",Vector2(12,267),Vector2(48,17),finish_opening))
	field_next=button("REVEAL TEXT",Vector2(347,267),Vector2(121,17),opening_next);opening_layer.add_child(field_next)
	var rate=float(TEXT_RATES[text_speed])
	if rate<=0.0:
		field_text.visible_ratio=1.0;field_next.text=field_next_label()
	else:
		field_text_motion=create_tween()
		field_text_motion.tween_property(field_text,"visible_ratio",1.0,clampf(float(line.text.length())/rate,.2,3.5))
		field_text_motion.tween_callback(func():if is_instance_valid(field_next):field_next.text=field_next_label())
	opening_motion=create_tween().set_parallel(true)
	var target=Vector2(196,155)
	var duration=1.0
	match str(line.get("action","arrival")):
		"arrival":
			var start=foot(Vector2i(1,8));var end=foot(state.position())
			player.position=start
			opening_motion.tween_method(func(t:float):player.position=start.lerp(end,t);set_opening_frame("right",int(t*16.0)%4),0.0,1.0,1.45)
			target=Vector2(201,171);duration=1.45
		"rhea_entry":
			player.position=foot(state.position());set_opening_frame("up",0)
			field_actor.show()
			var start=foot(Vector2i(17,7));var end=foot(Vector2i(10,7))
			field_actor.position=start
			opening_motion.tween_method(func(t:float):field_actor.position=end if reduced_scene_motion else start.lerp(end,t);PoseLibrary.set_world_walk(field_actor,"rhea",end-start,start.distance_to(field_actor.position),38.0,reduced_scene_motion),0.0,1.0,1.65)
			target=Vector2(277,171);duration=1.65
		"clock":
			player.position=foot(state.position());set_opening_frame("right",0)
			field_actor.show();field_actor.position=foot(Vector2i(10,7))
			field_signal.show();field_signal.scale=Vector2(.72,.72)
			opening_clock.modulate=Color("#ffb4a5")
			opening_motion.tween_property(field_signal,"scale",Vector2(1.35,1.35),.9).set_trans(Tween.TRANS_SINE)
			opening_motion.tween_property(field_signal,"modulate",Color(1,1,1,.18),.9).set_trans(Tween.TRANS_SINE)
			opening_motion.tween_property(opening_clock,"modulate",Color.WHITE,.95)
			target=Vector2(302,174);duration=.72
		"rhea_exit":
			player.position=foot(state.position());set_opening_frame("up",0)
			field_signal.hide();opening_clock.modulate=Color.WHITE
			var start=foot(Vector2i(10,7));var end=foot(Vector2i(18,6))
			field_actor.show();field_actor.position=start
			opening_motion.tween_method(func(t:float):field_actor.position=end if reduced_scene_motion else start.lerp(end,t);PoseLibrary.set_world_walk(field_actor,"rhea",end-start,start.distance_to(field_actor.position),38.0,reduced_scene_motion);field_actor.modulate.a=clampf((1.0-t)*5.0,0.0,1.0),0.0,1.0,1.6)
			target=Vector2(225,161);duration=1.6
		"rhea_close":
			player.position=foot(state.position());field_actor.show();field_actor.position=foot(Vector2i(10,7));PoseLibrary.set_world_pose(field_actor,"rhea","talk",38.0,reduced_scene_motion);target=Vector2(245,170);duration=.85
		"officer":
			field_signal.hide();opening_clock.modulate=Color.WHITE;target=Vector2(197,155);duration=.85
		"handoff":
			field_actor.hide();target=Vector2(220,161);duration=.7
	opening_motion.tween_property(camera,"position",target,duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	opening_motion.tween_property(camera,"zoom",Vector2(2.5,2.5)*render_scale,.6).set_trans(Tween.TRANS_SINE)
	var epoch=opening_epoch
	await opening_motion.finished
	if epoch==opening_epoch and field_stage>=0:
		if field_stage==0:set_opening_frame("up",0)
		if str(line.get("action"))=="rhea_entry" and is_instance_valid(field_actor):PoseLibrary.set_world_pose(field_actor,"rhea","idle",38.0,reduced_scene_motion)
		if str(line.get("action"))=="rhea_exit":field_actor.hide()
func finish_opening():
	if opening_index<0:return
	cancel_opening();start_case()
const Interference=preload("res://scripts/Interference.gd")
const InterferenceField=preload("res://scripts/InterferenceField.gd")
const FieldPerformance=preload("res://scripts/FieldPerformance.gd")
const MaterialisDamage=preload("res://scripts/MaterialisDamage.gd")
const CrisisInspection=preload("res://scripts/CrisisPhysicalProps.gd")
var interference_active_id=""
var interference_duck=false
var interference_tween:Tween
var crisis_camera_zoom=Vector2.ZERO
var crisis_camera_hud=false
var crisis_camera_hidden:Array=[]
var crisis_camera_stage=-1
var crisis_actor_reactions:Dictionary={}
func start_case():
	post_return_quiet_seen=false;post_return_quiet_cast.clear()
	cast_intro_seen_session.clear()
	ordinary_employee_arrival_seen=false
	morrow_visual.reset()
	if not media_ready:return
	if is_instance_valid(entity_voice):entity_voice.stop()
	interference_active_id="";interference_duck=false;interference_tween=null;restore_crisis_camera()
	cancel_opening();music_context="";music_one_shot="";music_prelude=false;music_context_done=false;clear(title_layer);clear(battle_layer);clear(layer);running=true;modal=false;busy=false;movement_dirty=false;movement_unwritten=0;movement_idle=0.0;idle_patrol_clock=0.0;idle_patrol_tick=0;staff_patrol_clock=0.0;staff_patrol_tick=0;idle_patrol_save_age=0.0;idle_patrol_unsaved=false;shown_map="";queue.clear();wanted_point={};build_hud();load_map();refresh_music();state.save_case()
	if state.direct_exposure_active():show_direct_exposure()
	elif state.g.battle!=null:show_battle()
	elif state.elevator_in_transit():show_elevator()
	elif state.lab_intro_pending():show_lab_intro()
func build_hud():
	clear(hud);hud=Control.new();hud.name="HUD";hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);hud.mouse_filter=Control.MOUSE_FILTER_IGNORE;screen.add_child(hud)
	field_header=rect(hud,Vector2.ZERO,Vector2(480,30),Color("#151719e8"));field_header_rule=rect(hud,Vector2(0,29),Vector2(480,1),Color("#454b50"))
	loc=label("",Vector2(7,2),Vector2(360,13),11,GOLD);hud.add_child(loc)
	hint=label("",Vector2(7,15),Vector2(359,25),9,PAPER);hint.name="FieldObjective";hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;hint.max_lines_visible=2;hint.clip_text=true;hud.add_child(hint)
	guide_button=button("GUIDE",Vector2(369,4),Vector2(55,19),toggle_guide);guide_button.name="GuideButton";guide_button.tooltip_text="G / controller left-stick click: toggle a walking path to a known objective. No automatic movement.";hud.add_child(guide_button)
	hud.add_child(button("MENU",Vector2(429,4),Vector2(44,19),show_menu))
	rect(hud,Vector2(0,258),Vector2(480,30),Color("#151719f0"));rect(hud,Vector2(0,258),Vector2(480,1),Color("#454b50"))
	var journal_button=button("CASE FILE · VIEW" if controller_profile=="Steam Deck" else "CASE FILE  ·  J",Vector2(7,261),Vector2(96,23),show_journal);journal_button.name="CaseFileButton";hud.add_child(journal_button)
	party_button=button("PARTY · R2" if controller_profile=="Steam Deck" else "PARTY  ·  P",Vector2(108,261),Vector2(91,23),show_party);party_button.name="PartyButton";hud.add_child(party_button)
	log_line=label("",Vector2(206,263),Vector2(91,19),10,GOLD);hud.add_child(log_line)
	field_controls_tip=label("MOVE: LEFT STICK / D-PAD\nA: INTERACT · VIEW: CASE FILE" if controller_profile=="Steam Deck" else "MOVE: WASD / ARROWS OR CLICK\nINTERACT: E / CLICK OBJECT · GUIDE: G",Vector2(108,261),Vector2(189,23),9,PAPER)
	field_controls_tip.name="FieldControlsTip";field_controls_tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;field_controls_tip.tooltip_text="Move with WASD, arrows or left stick. E, controller A or click a visible object to interact. G or left-stick click toggles the guide.";hud.add_child(field_controls_tip)
	action_button=button("A · INTERACT" if controller_profile=="Steam Deck" else "E · INTERACT",Vector2(301,261),Vector2(172,23),use_advertised_action);action_button.visible=false;hud.add_child(action_button)
	action_button.button_down.connect(func():action_button.set_meta("pressed_field_context",action_button.get_meta("advertised_field_context",{}).duplicate(true)))
	action_button.button_up.connect(func():call_deferred("clear_field_action_press"))
	observation_button=button("X · OBSERVE" if controller_profile=="Steam Deck" else "Q · OBSERVE",Vector2(206,261),Vector2(91,23),partner_action);observation_button.name="FieldObservationButton";observation_button.hide();hud.add_child(observation_button)
	projection_button=button("R1 · PROJECT" if controller_profile=="Steam Deck" else "V · PROJECT",Vector2(206,261),Vector2(91,23),projection_hud_pressed);projection_button.name="ProjectionButton";projection_button.hide();hud.add_child(projection_button)
	coherence_button=button("Y · FIELD STUDY" if controller_profile=="Steam Deck" else "F · FIELD STUDY",Vector2(331,233),Vector2(142,22),show_coherence_field);coherence_button.name="SupplementalFieldStudy";coherence_button.tooltip_text="Optional observation or conversation; never required for the main case.";coherence_button.hide();hud.add_child(coherence_button)
func load_map():
	restore_boss_approach()
	attachment_carry=false # Any uncommitted handling is reset when leaving / restoring.
	scene_director=null
	if is_instance_valid(world):remove_child(world);world.queue_free()
	world=load("res://scenes/Map_"+state.g.map+".tscn").instantiate();add_child(world);move_child(world,0)
	shown_map=state.g.map
	walk_active=false;walk_idle_time=0.0;walk_frame=0;staff_patrol_clock=0.0
	field_specimens.clear();interstice_occupants.clear();interstice_roster_signature=""
	if field_stage<0:camera.zoom=render_scale*(Vector2(1.68,1.68) if (state.g.map in ["road","clearing","expedition","listening_gorge","interstice","alder_town","alder_habitat","alder_square","alder_trail","broadcast_ridge","switchback_village","relay_gorge"] or state.g.map in State.DeadAirChapter.Domain.MAPS or str(state.g.map).begins_with("astral") or str(state.g.map).begins_with("dark_")) else Vector2(2,2))
	idle_field.clear()
	var m_data=state.map_data()
	var atmosphere=LivingAtmosphere.new();atmosphere.configure(art_profiles.get(state.g.map,{}),Vector2(float(m_data.width)*24,float(m_data.height)*24),reduced_scene_motion);world.add_child(atmosphere)
	var objects=world.get_node("Objects")
	var composition=SpatialComposition.new();composition.configure(world,m_data,str(state.g.map),art_profiles.get(state.g.map,{}));world.add_child(composition);world.move_child(composition,world.get_node("FloorDetails").get_index())
	preload("res://scripts/Materialis.gd").install(world,str(state.g.map))
	preload("res://scripts/ShorelineFinish.gd").install(world,m_data,str(state.g.map))
	if state.g.map in State.DeadAirChapter.Domain.MAPS:
		var domain=preload("res://scripts/MemeticDomainField.gd").new();objects.add_child(domain);domain.configure(world,state,reduced_scene_motion)
	SynthesisLightfield.install(world,str(state.g.map),Vector2(float(m_data.width)*24,float(m_data.height)*24),reduced_scene_motion)
	wayfinding=FieldWayfinding.new();wayfinding.name="FieldWayfinding";world.add_child(wayfinding)
	if state.g.map in ["road","clearing","listening_gorge","broadcast_ridge","alder_habitat","switchback_village","relay_approach","relay_woods","alder_square","alder_trail"]:
		var weather=OutdoorWeather.new();weather.configure(world,m_data,reduced_scene_motion);world.add_child(weather);world.move_child(weather,objects.get_index())
	if str(state.g.map).begins_with("astral"):
		var architecture=AstralArchitecture.new();architecture.configure(m_data,reduced_scene_motion,str(state.g.map),art_profiles.get(state.g.map,{}).get("astral_void",[]));world.add_child(architecture);world.move_child(architecture,objects.get_index());architecture.set_stage(state.flag("astralWest"),state.flag("astralEast"),state.flag("astralFiled"))
	if str(state.g.map).begins_with("dark_"):
		var rain=load("res://scripts/RealmAtmosphere.gd").new();rain.configure(m_data,reduced_scene_motion,str(state.g.map));world.add_child(rain)
	if state.g.map in ["motel","hall","guest04","guest08","guest12","thirteen"]:
		var property=load("res://scripts/CaseEnvironment.gd").new();property.configure(Vector2(float(m_data.width)*24,float(m_data.height)*24),reduced_scene_motion);world.add_child(property)
	var phenomena=FieldPhenomena.new();phenomena.configure(state,reduced_scene_motion);world.add_child(phenomena)
	if state.g.map=="road":
		var receiver_trace=ReceiverTraceField.new();receiver_trace.configure(state,reduced_scene_motion);world.add_child(receiver_trace)
	if State.LastCall.is_map(str(state.g.map)):
		var incident=load("res://scripts/LastCallField.gd").new();incident.configure(state,world,reduced_scene_motion);world.add_child(incident);world.move_child(incident,objects.get_index())
	draw_traversal_field()
	draw_rhea_field()
	draw_additional_witnesses()
	project_full_resolution_witnesses(objects)
	if state.g.map=="orientation":
		var attendance=preload("res://scripts/AttendanceCaseField.gd").new();attendance.name="AttendanceCaseField";objects.add_child(attendance);attendance.configure(state,objects,reduced_scene_motion)
		var phone=objects.get_node_or_null("Point_call")
		if is_instance_valid(phone):
			var signal_display=TelephoneSignal.new();signal_display.name="AttendancePhoneSignal";signal_display.position=phone.position+Vector2(0,-16);signal_display.visible=(state.flag("orientation") or state.g.orientationEvent.stage in ["breach","choice"]) and not state.g.observations.has("call");objects.add_child(signal_display);signal_display.set_reduced(reduced_scene_motion)
		var target=ObjectiveSignal.new();target.name="OrientationTargetSignal";target.visible=false;target.z_index=8;objects.add_child(target)
	player=Sprite2D.new();player.name="Recruit";player.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;objects.add_child(player);player.position=foot(state.position());set_player_frame(0)
	partner=Sprite2D.new();partner.name="Partner";partner.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;objects.add_child(partner);partner.position=player.position+Vector2(-12,3);set_partner()
	for n in objects.get_children():
		if n is Sprite2D and n.has_meta("point") and n.get_meta("point").kind=="wild":
			if state.g.map=="motel" and str(n.get_meta("point").id)=="wild61" and state.g.directExposure.resolved.has("motel:wild61"):
				n.texture=texture("map-phone");n.material=null;n.scale=Vector2.ONE*28.0/n.texture.get_height();n.offset=Vector2(0,-n.texture.get_height()/2.0)
				continue
			if n.get_script()!=preload("res://scripts/PhantaxisRig.gd"):
				idle_field.append({"node":n,"offset":n.offset,"phase":float(n.position.x)*.023})
				configure_creature_pose(n,str(n.get_meta("point").get("entity","")))
		if n.has_meta("portal"):
			var d=n.get_meta("portal")
			n.visible=state.door_visible(d)
			if d.has("gate") and state.flag(d.gate):
				if n.has_meta("physical_threshold"):SpatialComposition.refresh_portal(n,true)
				else:n.texture=texture("map-open")
		if n.has_meta("portal_label"):
			var d=n.get_meta("portal_label")
			n.visible=state.door_visible(d)
			if state.g.map=="operations" and d.to=="expedition" and state.causal_return():n.text="RESEARCH CLOSED"
			if d.get("created_with","") in ["liminal-ii-astral","liminal-ii-dark"]:n.text=str(d.get("label","PASSAGE"))+("" if state.door_open(d) else " / SEALED")
			if d.to=="thirteen" and state.flag("roomAccess"):n.text="ROOM XIII"
			if state.g.map=="hall" and (str(d.to).begins_with("guest") or d.to=="service"):
				n.clip_text=true
				n.set_deferred("position",Vector2(d.x*24-18,d.y*24-14))
				n.z_index=2
				n.add_theme_stylebox_override("normal",style(Color("#14222cf5"),Color("#9e9073"),0))
				n.set_deferred("size",Vector2(60,15))
			if str(state.g.map).begins_with("guest"):
				n.clip_text=true
				n.set_deferred("position",Vector2(d.x*24-96,d.y*24+3))
				n.set_deferred("size",Vector2(84,15))
		# A pod is removed only when its starter was actually bound. Research is
	# persistent, so switching party lead or returning to the lab is harmless.
	for n in objects.find_children("*","Sprite2D",true,false):
		if n.has_meta("specimen"):
			var bound=bool(state.g.research.get(n.get_meta("specimen"),{}).get("bound",false))
			var assigned=colleague_pod_claimed(str(n.get_meta("specimen")))
			n.visible=not bound and not assigned
			field_specimens.append(n)
			configure_creature_pose(n,str(n.get_meta("specimen")))
	for n in objects.find_children("*","Polygon2D",true,false):
		if n.has_meta("pod_sensor"):
			var assigned=colleague_pod_claimed(str(n.get_meta("pod_sensor")))
			n.color=Color("#748486") if assigned or state.g.research.get(n.get_meta("pod_sensor"),{}).get("bound",false) else Color("#a0e7ad")
	for n in world.get_node("FloorDetails").find_children("*","Label",true,false):
		if n.has_meta("specimen_status"):
			var bound=bool(state.g.research.get(n.get_meta("specimen_status"),{}).get("bound",false))
			var specimen=str(n.get_meta("specimen_status"))
			var contact="RHEA / BOUND" if specimen==str(state.g.get("rivalPartner","")) else "VALE / BOUND" if specimen==str(state.g.get("valePartner","")) else ""
			n.text=contact if colleague_pod_claimed(specimen) and not contact.is_empty() else "RELEASED" if bound else str(n.get_meta("specimen_name"))
			n.add_theme_color_override("font_color",Color("#a8e7b0") if bound else GOLD)
	# A real Camera2D follows committed world coordinates, with bounds.
	var m=state.map_data();camera.limit_left=0;camera.limit_top=0;camera.limit_right=int(m.width)*24;camera.limit_bottom=int(m.height)*24
	camera.position=field_camera_target(player.position)
	camera.reset_smoothing()
	var local_loops=preload("res://scripts/CoherenceFieldLoops.gd").new()
	world.add_child(local_loops);world.move_child(local_loops,objects.get_index()+1);local_loops.configure(world,state,reduced_scene_motion)
	var vestigia_living=preload("res://scripts/VestigiaLivingOverworld.gd").new()
	world.add_child(vestigia_living)
	vestigia_living.configure(world,state,reduced_scene_motion)
	refresh_hud();refresh_music();refresh_ambience()
func field_camera_target(at:Vector2)->Vector2:
	var extent=Vector2(float(state.map_data().width)*24,float(state.map_data().height)*24)
	var half=Vector2(960,576)*render_scale/(camera.zoom*2.0)
	return Vector2(clampf(at.x,minf(half.x,extent.x*.5),maxf(extent.x*.5,extent.x-half.x)),clampf(at.y,minf(half.y,extent.y*.5),maxf(extent.y*.5,extent.y-half.y)))
func draw_rhea_field():
	if state.g.map!="road" or not state.flag("deployed"):return
	var d=state.rhea_definition;var objects=world.get_node("Objects")
	var actor=objects.get_node_or_null("Point_rhea-field") as Sprite2D
	if actor==null:
		actor=Sprite2D.new();actor.name="FieldRhea";actor.texture=texture("map-rhea");actor.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;actor.scale=Vector2.ONE*(38.0/actor.texture.get_height());actor.offset=Vector2(0,-actor.texture.get_height()/2.0);actor.position=foot(Vector2i(d.contactX,d.contactY));objects.add_child(actor)
	for point in state.map_data().points:
		if point.id==d.contact:actor.set_meta("point",point)
	PoseLibrary.set_world_pose(actor,"rhea","idle",36.0,reduced_scene_motion)
	var folder=objects.get_node_or_null("Point_rhea-form") as Sprite2D
	if folder==null:
		folder=Sprite2D.new();folder.name="RheaFieldForm";folder.texture=texture("decor-folded-form");folder.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;folder.scale=Vector2.ONE*(20.0/folder.texture.get_height());folder.offset=Vector2(0,-folder.texture.get_height()/2.0);folder.position=foot(Vector2i(d.objectX,d.objectY));objects.add_child(folder)
	folder.visible=not state.g.rheaCase.found
	for point in state.map_data().points:
		if point.id==d.object:folder.set_meta("point",point)
# Historic map .tscn files store scale/offset based on older 64px-wide
# character textures. Reproject the same 38-unit world height from actual
# texture dimensions, retaining canonical positions and collision ownership.
func project_full_resolution_witnesses(objects:Node):
	for n in objects.get_children():
		if not n is Sprite2D or not n.has_meta("point") or n.texture==null:continue
		var point=n.get_meta("point")
		if str(point.get("kind",""))!="npc":continue
		var body_role=str(point.get("asset","")).trim_prefix("map-")
		if body_role in ["rhea","june","vale","officer","mara"] or (body_role=="lena" and str(point.get("id",""))=="chapter2-relay-lena"):
			PoseLibrary.set_world_pose(n,body_role,"idle",36.0,reduced_scene_motion);continue
		if n.texture is AtlasTexture:continue
		PoseLibrary.fit_static_world(n,36.0)
		n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
func draw_additional_witnesses():
	if state.g.map!="thirteen":return
	var objects=world.get_node("Objects")
	for p in state.map_data().points:
		if p.id not in ["inez","cal"]:continue
		var actor=objects.get_node_or_null("Point_"+p.id) as Sprite2D
		if actor==null:
			actor=Sprite2D.new();actor.name="Point_"+p.id;actor.texture=texture(p.asset);actor.position=foot(Vector2i(p.x,p.y));actor.scale=Vector2.ONE*38.0/actor.texture.get_height();actor.offset=Vector2(0,-actor.texture.get_height()/2.0);actor.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;actor.set_meta("point",p);objects.add_child(actor)
		actor.visible=state.point_available(p.id)
const Parallax=preload("res://scripts/ParallaxPresentation.gd")
const Manifestation=preload("res://scripts/ManifestationPerformance.gd")
func draw_traversal_field(animate_id:String=""):
	if not is_instance_valid(world):return
	var floor=world.get_node("FloorDetails");var ground=world.get_node("Ground")
	var old=floor.get_node_or_null("ResonantCrossings")
	if is_instance_valid(old):floor.remove_child(old);old.queue_free()
	var root=Node2D.new();root.name="ResonantCrossings";floor.add_child(root)
	for id in state.traversal_definitions:
		var d=state.traversal_details(id)
		if d.map!=state.g.map:continue
		if id=="staff-passage":continue # the actual staff door and partitions are rendered from its trace
		if id=="service-cut":
			var objects=world.get_node("Objects")
			var barrier=objects.get_node_or_null("Obstacle_3") as Sprite2D
			if barrier:
				if d.active:
					if id==animate_id and not reduced_scene_motion:
						barrier.create_tween().tween_property(barrier,"modulate:a",0.0,.48).from(1.0).finished.connect(func():if is_instance_valid(barrier):barrier.hide())
					else:barrier.hide()
				else:barrier.show()
			var marker=objects.get_node_or_null("Point_"+d.point) as Sprite2D
			if not is_instance_valid(marker):
				marker=Sprite2D.new();marker.name="Point_"+d.point;marker.texture=texture("forest-road-reflector");marker.scale=Vector2.ONE*20.0/marker.texture.get_height();marker.offset=Vector2(0,-marker.texture.get_height()/2.0);marker.position=foot(Vector2i(d.pointX,d.pointY));objects.add_child(marker)
				for p in state.map_data().points:
					if p.id==d.point:marker.set_meta("point",p)
			if is_instance_valid(marker):
				marker.texture=texture("forest-road-reflector");marker.scale=Vector2.ONE*20.0/marker.texture.get_height();marker.offset=Vector2(0,-marker.texture.get_height()*.5)
			if not marker.has_node("PassageSignal"):
				var signal_node=ObjectiveSignal.new();signal_node.name="PassageSignal";signal_node.position=Vector2(0,-29);marker.add_child(signal_node)
			marker.get_node("PassageSignal").visible=not d.active
			if d.active:
				for cell in d.cells:
					var o=Vector2(cell[0]*24,cell[1]*24);var stripe=Line2D.new();stripe.points=PackedVector2Array([o+Vector2(2,12),o+Vector2(22,12)]);stripe.width=1.6;stripe.default_color=Color("#b6c5a6b0");root.add_child(stripe)
			continue
		if id in ["astral-fold","astral-approach-span"]:
			var control=str(d.point)
			if id=="astral-fold" and state.liminal_strict():control="astral-fold-console"
			if not state.point_available(control):continue
			for i in range(d.cells.size()):
				var cell=d.cells[i];var o=Vector2(float(cell[0])*24,float(cell[1])*24)
				var block=Node2D.new();block.position=o;root.add_child(block)
				var slab=Sprite2D.new();slab.name="RenderedBasalt";slab.texture=DimensionArt.slab(i,d.cells.size(),d.active,id=="astral-approach-span");slab.centered=false;slab.position=Vector2(0,0);slab.scale=Vector2(24.0/slab.texture.get_width(),27.0/slab.texture.get_height());slab.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;slab.modulate=Color.WHITE if d.active else Color(1,1,1,.52);block.add_child(slab)
				block.name="FoldCell_%d_%d"%[int(cell[0]),int(cell[1])]
				block.set_meta("committed_walkable",bool(d.active))
				if not d.active:block.rotation=(-.20 if i%2==0 else .25);block.position.y+=8 if i==1 else -6
				elif id==animate_id and not reduced_scene_motion:
					var motion=block.create_tween().set_parallel(true);motion.tween_property(block,"position",o,.55).from(o+Vector2(0,-18 if i%2==0 else 18)).set_delay(float(i)*.12);motion.tween_property(block,"rotation",0.0,.55).from(.35 if i%2==0 else -.35).set_delay(float(i)*.12);Parallax.align(slab,false,float(i)*.12)
			var marker=Polygon2D.new();marker.position=Vector2(float(d.pointX)*24+12,float(d.pointY)*24+12);marker.color=BureauTheme.ASTRAL;
			if control=="astral-fold-console":marker.position=Vector2(6*24+12,6*24+12)
			marker.polygon=PackedVector2Array([Vector2(0,-7),Vector2(7,0),Vector2(0,7),Vector2(-7,0)]);root.add_child(marker)
			var nameplate=Label.new();nameplate.text="SPAN ALIGNED" if d.active and id=="astral-approach-span" else "INTERVAL ALIGNED" if d.active else "SUSPENDED PLANES";nameplate.position=marker.position+Vector2(-31,21);nameplate.add_theme_font_size_override("font_size",7);nameplate.add_theme_color_override("font_color",Color("#cdb98f"));nameplate.add_theme_color_override("font_shadow_color",Color("#1a1e21"));nameplate.add_theme_constant_override("shadow_offset_y",1);root.add_child(nameplate);nameplate.visible=control!="astral-fold-console"
			continue
		if id=="eastern-span":
			# Render the entire reflected deck in its exact three authorized cells.
			var deck=Sprite2D.new();deck.name="EasternSpanDeck";deck.texture=load("res://assets/world/dressing/routework-bridge.png");deck.centered=false
			deck.position=Vector2(25*24,13*24);deck.scale=Vector2(24.0/deck.texture.get_width(),72.0/deck.texture.get_height());deck.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			deck.modulate=Color.WHITE if d.active else Color("#91c9d862");root.add_child(deck)
			if d.active and id==animate_id and not reduced_scene_motion:deck.create_tween().tween_property(deck,"modulate:a",1.0,.65).from(.25)
			continue
		for cell in d.cells:
			var origin=Vector2(float(cell[0])*24,float(cell[1])*24)
			var cell_id=Vector2i(int(cell[0]),int(cell[1]))
			var source=Vector2i(12,cell_id.y)
			var textured=d.active and d.map=="road" and ground.get_cell_source_id(source)>=0
			if textured:ground.set_cell(cell_id,ground.get_cell_source_id(source),ground.get_cell_atlas_coords(source),ground.get_cell_alternative_tile(source))
			else:
				var slab=Polygon2D.new();slab.position=origin;slab.polygon=PackedVector2Array([Vector2(2,1),Vector2(22,1),Vector2(22,23),Vector2(2,23)]);slab.color=Color("#665750") if d.active else Color("#81c5d22b");root.add_child(slab)
			for y in ([] if textured else [5,11,17]):
				var line=Line2D.new();line.width=1.4;line.default_color=Color("#bba27e") if d.active else Color("#8fd8ea50");line.points=PackedVector2Array([origin+Vector2(2,y),origin+Vector2(22,y)]);root.add_child(line)
			for x in [2,21]:
				var rail=Line2D.new();rail.width=1.5;rail.default_color=Color("#9eaa90") if d.active else Color("#86d4dc55");rail.points=PackedVector2Array([origin+Vector2(x,0),origin+Vector2(x,24)]);root.add_child(rail)
		var marker=Polygon2D.new();marker.position=Vector2(float(d.pointX)*24+12,float(d.pointY)*24+12);marker.color=Color("#a9d7bb") if d.active else Color("#cfbd82");marker.polygon=PackedVector2Array([Vector2(0,-5),Vector2(5,0),Vector2(0,5),Vector2(-5,0)]);root.add_child(marker)
		var l=Label.new();l.text="SPAN STABLE" if d.active else "REFLECTED SPAN";l.position=marker.position+Vector2(-29,-19);l.add_theme_font_size_override("font_size",7);l.add_theme_color_override("font_color",Color("#e3d6b0"));root.add_child(l)
func show_traversal(id:String):
	var d=state.traversal_details(id)
	if d.is_empty():close_panel();return
	var choices=[]
	if not d.compatible.is_empty():
		var partner=d.compatible[0];var index=int(partner.index)
		choices.append(["ASK "+str(partner.name).to_upper(),func():
			if state.establish_traversal(id,"partner",index):state.save_case();draw_traversal_field(id);show_panel(d.title,state.last_message,[["CONTINUE",close_panel]])])
	if d.artifact_ready:choices.append(["CHRONAL INDEX",func():
		if state.establish_traversal(id,"artifact"):state.save_case();draw_traversal_field(id);show_panel(d.title,state.last_message,[["CONTINUE",close_panel]])])
	choices.append(["LEAVE",close_panel])
	var explanation=d.description+"\n"+d.partnerExplanation
	show_panel(d.title,explanation,choices)
func refresh_key_environment(objects:Node2D):
	if state.g.map=="motel":
		var rack=objects.get_node_or_null("Point_story-keyrack") as Sprite2D
		if rack:
			var tray=objects.get_node_or_null("KeyEnamelDish") as Sprite2D
			if tray==null:
				tray=Sprite2D.new();tray.name="KeyEnamelDish";tray.texture=texture("key-enamel-tray");tray.scale=Vector2.ONE*19.0/tray.texture.get_width();tray.position=rack.position+Vector2(-22,-10);tray.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;tray.z_index=4;objects.add_child(tray)
			var key=objects.get_node_or_null("PhysicalGuestKey") as Sprite2D
			if key==null:
				key=Sprite2D.new();key.name="PhysicalGuestKey";key.texture=texture("key-thirteen");key.scale=Vector2.ONE*12.0/key.texture.get_width();key.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;key.z_index=5;objects.add_child(key)
			var placed=int(state.g.rituals.get("key",{}).get("step",0))>=1
			key.position=tray.position if placed else rack.position+(Vector2(12,-13) if rack.get_meta("detail_prop","")=="motel-key-rack" else Vector2(3,-20))
			key.rotation=0.26 if placed else PI*.5
	if state.g.map not in ["hall","office"]:return
	var open=state.flag("keyPassage");var target="office" if state.g.map=="hall" else "hall"
	var door=objects.get_node_or_null("Door_"+target) as Sprite2D
	if is_instance_valid(door) and door.has_meta("physical_threshold"):SpatialComposition.refresh_portal(door,open)
	var caption=objects.get_node_or_null("PortalLabel_"+target) as Label
	if is_instance_valid(caption):caption.text=("STAFF PASSAGE" if open else "STAFF LATCH") if state.g.map=="hall" else ("GUEST CORRIDOR" if open else "STAFF ONLY")
	if state.g.map=="hall":
		var partitions=objects.get_node_or_null("AuthoredPartitions")
		if partitions:
			for n in partitions.get_children():
				if n.get_meta("layout_cell",Vector2i(-1,-1)) in [Vector2i(7,9),Vector2i(7,10)]:n.visible=not open
		var collision=world.get_node("CollisionFromReference")
		for cell in ["Layout_7_9","Layout_7_10"]:
			var block=collision.get_node_or_null(cell) as CollisionShape2D
			if block:block.set_deferred("disabled",open)
	else:
		var ledger=objects.get_node_or_null("Point_key-staff-ledger")
		if is_instance_valid(ledger):ledger.visible=open
const AftercareField=preload("res://scripts/AftercareField.gd")
func refresh_habitat(objects:Node):
	var point=state.habitat_point()
	var old=objects.get_node_or_null("HabitatManifestation") as Sprite2D
	if is_instance_valid(old):
		if not point.is_empty() and old.get_meta("point",{}).get("id")==point.id:
			update_roaming_actor(old,point)
			return
		idle_field=idle_field.filter(func(row):return is_instance_valid(row.node) and row.node!=old)
		objects.remove_child(old);old.queue_free()
	if point.is_empty():return
	var actor=Sprite2D.new();actor.name="HabitatManifestation";actor.texture=texture(point.asset)
	actor.position=foot(Vector2i(point.x,point.y));actor.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var used=actor.texture.get_image().get_used_rect()
	if used.size.x<=0 or used.size.y<=0:actor.queue_free();return
	var crop=used.grow(13).intersection(Rect2i(Vector2i.ZERO,Vector2i(actor.texture.get_size()))) if REGIONAL_ARTICULATION.has(str(point.entity)) else used
	actor.region_enabled=true;actor.region_rect=Rect2(crop);actor.region_filter_clip_enabled=true
	actor.scale=Vector2.ONE*minf(38.0/used.size.x,34.0/used.size.y)
	# Added transparent margin never shifts a creature's native rooted foot.
	actor.offset=Vector2(float(crop.size.x)*.5-(float(used.position.x-crop.position.x)+float(used.size.x)*.5),float(crop.size.y)*.5-float(used.end.y-crop.position.y))
	actor.set_meta("point",point);objects.add_child(actor);configure_creature_pose(actor,str(point.entity))
	idle_field.append({"node":actor,"offset":actor.offset,"phase":float(actor.position.x)*.023})
	# Small neutral field tag distinguishes a free encounter from a quest goal.
	var tag=label("WILD",Vector2(-20,-43),Vector2(40,12),9,Color("#d8e4bc"));tag.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	# Use an independent, unscaled node so the tag is legible at game scale.
	var tag_root=Node2D.new();tag_root.name="HabitatTag";tag_root.scale=Vector2.ONE/actor.scale;actor.add_child(tag_root);tag_root.add_child(tag)

func update_roaming_actor(actor:Sprite2D,p:Dictionary):
	var destination=foot(Vector2i(p.x,p.y))
	actor.set_meta("point",p)
	if not reduced_scene_motion and actor.get_meta("roam_target",Vector2.INF)==destination:return
	actor.set_meta("roam_target",destination)
	var prior=actor.get_meta("roam_tween") if actor.has_meta("roam_tween") else null
	if prior is Tween and prior.is_valid():prior.kill()
	var motion=destination-actor.position
	if motion.length_squared()>.001:
		actor.set_meta("field_motion_side","back" if motion.y<0 and absf(motion.y)>absf(motion.x) else "front")
		actor.set_meta("field_motion_flip",motion.x<0)
	if reduced_scene_motion or motion.length()>28:
		actor.position=destination;actor.set_meta("RoamingMotion",false);set_creature_drive(actor,0.0,1.0)
	else:
		var tween=actor.create_tween();actor.set_meta("roam_tween",tween)
		var duration=.42 if idle_patrol_presentation else .15
		actor.set_meta("RoamingMotion",true);set_creature_drive(actor,.42,-1.0 if motion.x<0 else 1.0)
		tween.tween_property(actor,"position",destination,duration).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(func():
			if is_instance_valid(actor):
				actor.set_meta("RoamingMotion",false);set_creature_drive(actor,0.0,1.0)
		)
func refresh_authored_population(objects:Node,projected:Variant=null):
	var available={}
	for p in (state.field_points() if projected==null else projected):
		if p.kind=="wild" and not p.get("habitat",false):
			available[p.id]=p
			if p.get("created_with","") in ["realm-restoration","alder-native","memetic-native"] and not objects.has_node("Point_"+p.id):
				var sprite=Sprite2D.new();sprite.name="Point_"+p.id;sprite.texture=texture(p.asset);sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
				sprite.position=foot(Vector2i(p.x,p.y));sprite.scale=Vector2.ONE*37.0/sprite.texture.get_height();sprite.offset=Vector2(0,-sprite.texture.get_height()*.5)
				sprite.set_meta("point",p);objects.add_child(sprite);configure_creature_pose(sprite,str(p.entity))
				idle_field.append({"node":sprite,"offset":sprite.offset,"phase":1.4})
	for actor in objects.get_children():
		if not actor is Sprite2D or not actor.has_meta("point"):continue
		var p=actor.get_meta("point")
		if p.kind!="wild" or p.get("habitat",false):continue
		# An anchored object can remain as environmental art; its entity has left.
		if state.g.map=="motel" and p.id=="wild61":continue
		actor.visible=available.has(p.id) and state.point_available(p.id) and not state.g.directExposure.resolved.has(str(state.g.map)+":"+str(p.id))
		if actor.visible and available[p.id].get("roaming",false):update_roaming_actor(actor,available[p.id])
		var marker=objects.get_node_or_null("Marker_"+p.id)
		if marker:
			marker.visible=actor.visible
			if actor.visible and available[p.id].get("roaming",false):marker.position=actor.position-Vector2(0,39)
	var phenomena=world.get_node_or_null("FieldPhenomena")
	if is_instance_valid(phenomena):phenomena.refresh_points(projected)
# Use explicit committed station states. No new points, collision, or lore.
func refresh_station_realization(objects:Node2D):
	var replacements=[]
	match str(state.g.map):
		"dark_station":
			replacements=[["Point_dark-board","realm-departures",52.0,76.0],["Point_dark-ticket-window","realm-dark-ticket",61.0,66.0]]
		"dark_platform":replacements=[["Point_dark-speaker","realm-platform-speaker",62.0,39.0]]
		"dark_street":replacements=[["Point_dark-ticket","realm-dark-ticket",48.0,52.0],["Point_dark-side-alley","finish-dark-alley-door",44.0,30.0]]
		"dark_lost_property":replacements=[["Obstacle_0","lost-property-shelves",70.0,94.0],["Obstacle_1","lost-property-shelves",70.0,94.0]]
	for row in replacements:
		var n=objects.get_node_or_null(row[0]) as Sprite2D
		if n==null:continue
		var art=texture(str(row[1]))
		if n.texture==art and n.has_meta("station_realized"):continue
		n.texture=art;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		n.scale=Vector2.ONE*minf(float(row[2])/art.get_height(),float(row[3])/art.get_width())
		n.offset=Vector2(0,-art.get_height()*.5);n.set_meta("station_realized",true)
func refresh_dead_air_field(objects:Node):
	# Render authored native points, not a parallel map. All visibility and
	# aftermath derive from committed state.
	for p in state.map_data().points:
		if p.id not in ["deadair-radio","deadair-log","quest-deadAir"]:continue
		var actor=objects.get_node_or_null("Point_"+p.id) as Sprite2D
		if actor==null:
			actor=Sprite2D.new();actor.name="Point_"+p.id;actor.position=foot(Vector2i(p.x,p.y));actor.set_meta("point",p);objects.add_child(actor)
		var key=str(p.asset)
		if p.id=="deadair-radio" and state.flag("deadAirComplete"):key="deadair-radio-quiet" if ResourceLoader.exists("res://assets/world/dressing/deadair-radio-quiet.png") else key
		if p.id=="quest-deadAir" and ResourceLoader.exists("res://assets/sprites/map-lena.png"):key="map-lena";actor.set_meta("point",p)
		var art=texture(key)
		actor.texture=art;actor.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		var ht=38.0 if p.id=="quest-deadAir" else 28.0 if p.id=="deadair-radio" else 31.0
		actor.scale=Vector2.ONE*minf(ht/art.get_height(),34.0/art.get_width())
		actor.offset=Vector2(0,-art.get_height()*.5);actor.visible=true
		if p.id=="deadair-radio":
			var wave=actor.get_node_or_null("RadioInterference")
			if not is_instance_valid(wave):
				wave=load("res://scripts/ThirteenSignal.gd").new();wave.configure(actor.scale,art.get_height(),reduced_scene_motion);actor.add_child(wave)
			wave.set_quiet(state.flag("deadAirComplete"))
			var copy=objects.get_node_or_null("DeadAirPrivateCopy") as Sprite2D
			if state.g.observations.has("deadair-sealed") and ResourceLoader.exists("res://assets/world/dressing/deadair-copy.png"):
				if copy==null:
					copy=Sprite2D.new();copy.name="DeadAirPrivateCopy";copy.texture=texture("deadair-copy");copy.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;copy.position=actor.position+Vector2(20,4);copy.scale=Vector2.ONE*18.0/copy.texture.get_height();copy.offset=Vector2(0,-copy.texture.get_height()*.5);objects.add_child(copy)
				copy.visible=true
# ICONOGRAPHIA MATERIALIS III: physical narrative details over existing collision.
func directorate_prop(objects:Node2D,name_in:String,asset:String,anchor:Vector2,max_size:Vector2)->Sprite2D:
	var n=objects.get_node_or_null(name_in) as Sprite2D
	if n!=null:return n
	var tex=load("res://assets/world/dressing/"+asset+".png") as Texture2D
	if tex==null:return null
	n=Sprite2D.new();n.name=name_in;n.texture=tex;n.position=anchor;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	n.scale=Vector2.ONE*minf(max_size.x/tex.get_width(),max_size.y/tex.get_height());n.offset=Vector2(0,-tex.get_height()*.5)
	n.set_meta("materialis_iii",true);objects.add_child(n);return n
func project_directorate_materials(objects:Node2D):
	match str(state.g.map):
		"reception":
			# The original four-cell terminal-bank footprint accommodates a memorial and a compact terminal.
			var bank=objects.get_node_or_null("Obstacle_1") as Sprite2D
			if bank!=null and bank.texture!=null and not bank.has_meta("materialis_split"):
				var memorial=directorate_prop(objects,"PersonnelMemorial","missing-personnel-memorial",bank.position+Vector2(-25,0),Vector2(42,60))
				if memorial!=null:
					bank.position.x+=23.0;bank.scale=Vector2.ONE*minf(45.0/bank.texture.get_width(),45.0/bank.texture.get_height());bank.offset=Vector2(0,-bank.texture.get_height()*.5);bank.set_meta("materialis_split",true)
		"orientation":
			# Existing north-east waiting-bench footprint becomes June's assigned workstation.
			var bench=objects.get_node_or_null("Obstacle_3") as Sprite2D
			if bench!=null:
				var desk=directorate_prop(objects,"JuneWorkstation","june-workstation",bench.position,Vector2(48,58))
				if desk!=null:bench.hide()
		"lab":
			# The instrument is brought online only after the successful Astral return.
			var table=objects.get_node_or_null("Obstacle_4") as Sprite2D
			if table!=null and state.g.returnSpine.returned:
				var monitor=directorate_prop(objects,"CrossDomainMonitoringConsole","cross-domain-monitor",table.position,Vector2(48,44))
				if monitor!=null:table.hide()

func project_directorate_continuity(objects:Node2D,points:Array):
	if state.g.map not in State.DirectorateContinuity.MAPS:
		project_document_surfaces(objects,points)
		return
	var flow=State.DirectorateContinuity
	var decor=world.get_node_or_null("FloorDetails/ArtDirection")
	if decor!=null:
		for id in flow.RETIRED_DECOR.get(state.g.map,[]):
			var n=decor.get_node_or_null(id)
			if n!=null:n.hide()
	for p in state.map_data().points:
		var id=str(p.id);var n=objects.get_node_or_null("Point_"+id)
		var mark=objects.get_node_or_null("Marker_"+id)
		if id in ["register","briefing","rival","rhea-closing"]:
			var alive=state.point_available(id)
			if n!=null:n.visible=alive
			if mark!=null:mark.visible=alive
			if alive and id=="rival" and flow.rematch_terminal(state) and n is Sprite2D and not n.has_meta("evaluation_terminal"):
				PoseLibrary.stop_world_motion(n);n.texture=texture("map-console");n.scale=Vector2.ONE*minf(30.0/n.texture.get_width(),28.0/n.texture.get_height());n.offset=Vector2(0,-n.texture.get_height()*.5);n.set_meta("point",flow.point(state,p));n.set_meta("evaluation_terminal",true)
		if mark!=null:
			if id in ["heal","poster"] or (id.begins_with("story-") and state.g.observations.has(id)):mark.hide()
			if id=="training" and state.flag("training"):mark.visible=not state.TrainerCircuit.latest(state.g,"vale").is_empty()
			if id=="rhea-closing" and not state.TrainerCircuit.latest(state.g,"rhea").is_empty():mark.show()
			if id=="deploy" and state.flag("deployed"):mark.hide()
			if id=="certify" and (not state.flag("resolved") or state.flag("certification")):mark.hide()
			if id=="return-june" and state.flag("darkReunited"):mark.hide()
			if id=="return-switch" and state.g.returnSpine.dark_exit:mark.hide()
	project_document_surfaces(objects,points)

# The canonical character's new sixteen-frame articulated gait is rendered
# along the real Operations road-access path. The only durable authority
# is the native one-time petition hearing record.
const RAO_WALK_PATH="res://assets/sprites/rao-walk-4dir.png"
var rao_walk_tex:Texture2D
func get_rao_walk_texture()->Texture2D:
	if rao_walk_tex!=null:return rao_walk_tex
	if ResourceLoader.exists(RAO_WALK_PATH):rao_walk_tex=load(RAO_WALK_PATH) as Texture2D
	elif FileAccess.file_exists(RAO_WALK_PATH):
		var im=Image.new()
		if im.load_png_from_buffer(FileAccess.get_file_as_bytes(RAO_WALK_PATH))==OK:rao_walk_tex=ImageTexture.create_from_image(im)
	return rao_walk_tex
func rao_frame(actor:Sprite2D,direction:Vector2,distance:float=0.0,idle:bool=false):
	var atlas=get_rao_walk_texture()
	if atlas==null:
		actor.texture=texture("map-rao");actor.hframes=1;actor.vframes=1
		actor.scale=Vector2.ONE*(36.0/218.0);actor.offset=Vector2(0,-113);return
	if actor.texture!=atlas:
		actor.texture=atlas;actor.hframes=4;actor.vframes=4;actor.region_enabled=false
		actor.scale=Vector2.ONE*(36.0/218.0);actor.offset=Vector2(0,-113)
	var row=0
	if absf(direction.x)>absf(direction.y):row=1 if direction.x<0 else 2
	elif direction.y<0:row=3
	actor.frame=row*4+(3 if idle else posmod(int(distance/5.8),4))
func project_meridian_oversight(objects:Node2D,points:Array):
	var actor=objects.get_node_or_null("Point_"+State.MERIDIAN_OVERSIGHT_POINT) as Sprite2D
	var available=points.filter(func(p):return p.id==State.MERIDIAN_OVERSIGHT_POINT)
	if available.is_empty():
		if actor!=null and not actor.get_meta("meridian_hearing_active",false):actor.hide()
		return
	var p=available[0];var destination=Vector2i(p.x,p.y)
	if actor==null:
		actor=Sprite2D.new();actor.name="Point_"+State.MERIDIAN_OVERSIGHT_POINT;actor.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		actor.position=foot(destination);actor.set_meta("point",p);actor.set_meta("meridian_arrival_pending",true);objects.add_child(actor)
		rao_frame(actor,Vector2.DOWN,0,true)
		if not reduced_scene_motion and DisplayServer.get_name()!="headless":actor.position=foot(Vector2i(17,6))
	actor.visible=true
	if actor.get_meta("meridian_arrival_pending",false) and not busy and not modal and not field_transitioning:
		actor.set_meta("meridian_arrival_pending",false)
		if reduced_scene_motion or DisplayServer.get_name()=="headless":actor.position=foot(destination);return
		var route=State.DirectorateContinuity.walk_route(state,Vector2i(17,6),destination)
		if route.is_empty():actor.position=foot(destination);return
		call_deferred("animate_meridian_rao_arrival",actor,route)
func walk_meridian_rao(actor:Sprite2D,path:Array):
	var owner=world;var distance=0.0
	for cell in path:
		if world!=owner or not is_instance_valid(actor):return
		var start=actor.position;var end=foot(cell);var length=start.distance_to(end)
		if reduced_scene_motion or DisplayServer.get_name()=="headless":actor.position=end;continue
		var walk=actor.create_tween()
		walk.tween_method(func(t:float):
			if is_instance_valid(actor):
				actor.position=start.lerp(end,t);rao_frame(actor,end-start,distance+t*length)
		,0.0,1.0,maxf(.12,length/95.0))
		await walk.finished;distance+=length
	if is_instance_valid(actor):rao_frame(actor,Vector2.DOWN,0,true)
func animate_meridian_rao_arrival(actor:Sprite2D,route:Array):
	if not is_instance_valid(actor) or not state.meridian_oversight_pending():return
	if busy or modal or field_transitioning:
		actor.set_meta("meridian_arrival_pending",true);return
	busy=true
	await walk_meridian_rao(actor,route)
	busy=false
	if is_instance_valid(wayfinding):wayfinding.notify_at(foot(Vector2i(actor.get_meta("point").x,actor.get_meta("point").y))-Vector2(0,35),"MERIDIAN / PETITION")
func stage_meridian_hearing_vale()->Sprite2D:
	if not is_instance_valid(world):return null
	var objects=world.get_node("Objects")
	var origin=Vector2i(2,6);var end=Vector2i(-1,-1);var route=[]
	var occupied=state.navigation_point_index()
	for cell in [Vector2i(9,5),Vector2i(9,6),Vector2i(8,5)]:
		if cell==state.position() or occupied.has(cell) or not state.valid_cell(cell,state.map_data()):continue
		var path=State.DirectorateContinuity.walk_route(state,origin,cell)
		if not path.is_empty():end=cell;route=path;break
	if route.is_empty():return null
	var actor=Sprite2D.new();actor.name="Point_meridian-hearing-vale";actor.position=foot(origin);actor.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	actor.set_meta("hearing_cell",end);objects.add_child(actor)
	PoseLibrary.set_world_pose(actor,"vale","idle",36.0,reduced_scene_motion)
	if reduced_scene_motion or DisplayServer.get_name()=="headless":actor.position=foot(end);return actor
	await play_directorate_handoff([{"point":"meridian-hearing-vale","role":"vale","path":route,"origin":origin}],false)
	return actor
func show_meridian_oversight():
	if state.meridian_oversight_offer().is_empty():return
	var actor=world.get_node_or_null("Objects/Point_"+State.MERIDIAN_OVERSIGHT_POINT) as Sprite2D
	if actor==null:return
	var result=state.file_meridian_oversight()
	if not result.get("ok",false):show_panel("OVERSIGHT PETITION",result.message,[["RETURN",close_panel]]);return
	actor.set_meta("meridian_hearing_active",true)
	refresh_hud(false)
	var vale_actor=await stage_meridian_hearing_vale()
	if not is_instance_valid(actor):return
	show_pages(result.pages,func():finish_meridian_oversight(actor,vale_actor))
func finish_meridian_oversight(actor:Sprite2D,vale_actor:Sprite2D=null):
	close_panel()
	if not is_instance_valid(actor):return
	busy=true
	var p=actor.get_meta("point");var origin=Vector2i(p.x,p.y)
	var route=State.DirectorateContinuity.walk_route(state,origin,Vector2i(18,6))
	if not route.is_empty():await walk_meridian_rao(actor,route)
	if is_instance_valid(actor):
		actor.set_meta("meridian_hearing_active",false);actor.hide()
	if is_instance_valid(vale_actor):
		var path=State.DirectorateContinuity.walk_route(state,vale_actor.get_meta("hearing_cell"),Vector2i(1,6))
		if not reduced_scene_motion and DisplayServer.get_name()!="headless" and not path.is_empty():
			await play_directorate_handoff([{"point":"meridian-hearing-vale","role":"vale","path":path}],true)
		if is_instance_valid(vale_actor):vale_actor.queue_free()
	busy=false;refresh_hud()

func project_document_surfaces(objects:Node2D,points:Array):
	for p in points:
		if not p.get("research_packet",false) or not p.has("surface"):continue
		var sheet=objects.get_node_or_null("Point_"+p.id) as Sprite2D
		if sheet==null:continue
		var surface=objects.get_node_or_null(str(p.surface)) as Node2D
		if surface==null:
			var backup={"PersonnelMemorial":"Obstacle_1","CrossDomainMonitoringConsole":"Obstacle_4","CrisisEvidenceShelf":"Obstacle_0"}.get(p.surface,"")
			surface=objects.get_node_or_null(str(backup)) as Node2D
		if surface==null:continue
		# The surface sprite's anchor is the floor line; the authored attachment
		# moves the folio onto its tabletop or front-facing records board.
		sheet.position=surface.position+Vector2(p.surface_offset)
		sheet.scale=Vector2.ONE*minf(16.0/sheet.texture.get_width(),10.0/sheet.texture.get_height())
		sheet.offset=Vector2(0,-sheet.texture.get_height()*.5);sheet.z_index=2
		sheet.set_meta("point",p);sheet.set_meta("physical_document_surface",str(p.surface))
		var marker=objects.get_node_or_null("Marker_"+p.id) as Sprite2D
		if marker!=null:
			marker.position=sheet.position+Vector2(0,-12);marker.scale=Vector2.ONE*6.0/marker.texture.get_width()

const PhysicalProps=preload("res://scripts/PhysicalProps.gd")
# Project the existing witness at the current authorized contact point.
# Their Room XIII sprite is hidden after Noor chooses to visit the lobby.
func project_motel_noor(objects:Node2D):
	if state.g.map=="thirteen":
		for prefix in ["Point_","Marker_"]:
			var original=objects.get_node_or_null(prefix+"occupant")
			if is_instance_valid(original):original.visible=state.point_available("occupant")
		return
	if state.g.map!="motel":return
	var point=state.motel_noor_point()
	var actor=objects.get_node_or_null("Point_occupant") as Sprite2D
	if not point.is_empty():
		if actor==null:
			actor=Sprite2D.new();actor.name="Point_occupant";actor.texture=texture("map-occupant")
			actor.position=foot(Vector2i(point.x,point.y));actor.set_meta("point",point);objects.add_child(actor)
			PoseLibrary.fit_static_world(actor,36.0);actor.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		actor.visible=state.position()!=Vector2i(point.x,point.y)
		if actor.visible:PoseLibrary.set_world_pose(actor,"occupant","idle",36.0,reduced_scene_motion)
	elif is_instance_valid(actor):actor.hide()
	var bird=objects.get_node_or_null("ReturnedPaperBird") as Sprite2D
	if bird==null and state.aftercare_status("noor")==3:
		var art=texture("guest-bird")
		if art!=null:
			bird=Sprite2D.new();bird.name="ReturnedPaperBird";bird.texture=art;bird.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			bird.position=Vector2(6.0*24+15,4.0*24-14);bird.scale=Vector2.ONE*15.0/art.get_height();bird.offset=Vector2(0,-art.get_height()*.5);bird.z_index=3;objects.add_child(bird)
	if is_instance_valid(bird):bird.visible=state.aftercare_status("noor")==3
func refresh_field_objects():
	if not is_instance_valid(world):return
	var points=state.field_points()
	var incident=world.get_node_or_null("LastCallField")
	if incident:incident.refresh()
	var objects=world.get_node("Objects")
	refresh_research_packets(objects,points)
	refresh_habitat(objects)
	refresh_authored_population(objects,points)
	refresh_station_realization(objects)
	PhysicalProps.project(objects,state,reduced_scene_motion)
	EvidenceProps.project(objects,state)
	LabInstruments.project(objects,state)
	DirectorateStaff.project(objects,state,reduced_scene_motion)
	project_motel_noor(objects)
	EpisodeConclusion.project(objects,state)
	project_ordinary_hours(objects,points)
	project_alder_basin(objects,points)
	if state.g.map in State.AlderLife.MAPS:AlderLifeField.project(self,objects,points,reduced_scene_motion)
	project_chapter2(objects,points)
	if state.g.map in ["broadcast_ridge","operations"]:MeridianEvidenceField.restore(world,state)
	if state.g.map=="broadcast_ridge":RidgeMaterialWitness.restore(world,state)
	if state.g.map=="switchback_village":
		MeridianEscalationField.restore(world,state)
		project_switchback_refuge(objects,points)
	if state.g.map=="alder_town":MeridianEscalationField.restore_notice(world,state)
	var domain=objects.get_node_or_null("MemeticDomainField")
	if domain:domain.refresh()
	var local_loops=world.get_node_or_null("CoherenceFieldLoops")
	if local_loops:local_loops.refresh()
	project_directorate_materials(objects)
	InterferenceField.restore(world,state,interference_active_id)
	MaterialisDamage.restore(world,state,interference_active_id)
	preload("res://scripts/CrisisPhysicalProps.gd").restore(world,state,interference_active_id)
	preload("res://scripts/AlderBoundaryField.gd").restore(world,state,interference_active_id)
	project_directorate_continuity(objects,points)
	if state.g.map=="operations":project_meridian_oversight(objects,points)
	if not world.has_node("VitalityField") and state.g.map in ["reception","lab","alder_habitat"]:
		var vitality=preload("res://scripts/VitalityField.gd").new()
		world.add_child(vitality);world.move_child(vitality,objects.get_index());vitality.configure(self,world,str(state.g.map),reduced_scene_motion)
	if state.g.map=="expedition":
		var dressing=world.get_node_or_null("FloorDetails/ArtDirection")
		if dressing:
			for n in dressing.get_children():
				if n is Sprite2D and str(n.name).begins_with("Dressing_") and not n.has_meta("expedition_replaced"):
					var art=texture("detail-bureau-server-bank");n.texture=art;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;n.scale=Vector2.ONE*minf(47.0/art.get_height(),49.0/art.get_width());n.offset=Vector2(0,-art.get_height()*.5);n.set_meta("expedition_replaced",true)
		for id in ["realm-astral","realm-dark","realm-return-desk","realm-june-return"]:
			for prefix in ["Point_","Marker_"]:
				var n=objects.get_node_or_null(prefix+id)
				if is_instance_valid(n):n.visible=state.point_available(id)
		if not state.causal_return():
			for row in [["realm-astral","astral-relation-console-painterly"],["realm-dark","signal-house-patchboard"]]:
				var n=objects.get_node_or_null("Point_"+row[0]) as Sprite2D
				if n!=null:
					var art=texture(row[1]);n.texture=art;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;n.scale=Vector2.ONE*minf(36.0/art.get_height(),36.0/art.get_width());n.offset=Vector2(0,-art.get_height()*.5)
	if state.g.map=="clearing":refresh_dead_air_field(objects)
	if state.g.map==State.Interstice.MAP:
		project_meridian_anchor(objects)
		project_meridian_visitor_tray(objects)
		refresh_interstice_occupants(objects)
		if not reduced_scene_motion:animate_interstice_props(world)
	refresh_key_environment(objects)
	if state.g.map=="lab":
		if state.flag("starter"):
			var assigned={str(state.g.get("rivalPartner","")):"RHEA / BOUND",str(state.g.get("valePartner","")):"VALE / BOUND"}
			for specimen in objects.find_children("*","Sprite2D",true,false):
				if specimen.has_meta("specimen") and colleague_pod_claimed(str(specimen.get_meta("specimen"))):specimen.hide()
			for sensor in objects.find_children("*","Polygon2D",true,false):
				if sensor.has_meta("pod_sensor") and colleague_pod_claimed(str(sensor.get_meta("pod_sensor"))):sensor.color=Color("#748486")
			for nameplate in world.get_node("FloorDetails").find_children("*","Label",true,false):
				if nameplate.has_meta("specimen_status") and colleague_pod_claimed(str(nameplate.get_meta("specimen_status"))) and assigned.has(str(nameplate.get_meta("specimen_status"))):
					nameplate.text=assigned[str(nameplate.get_meta("specimen_status"))];nameplate.add_theme_color_override("font_color",Color("#a8e7b0"))
		project_colleague_partners(objects)
		var bays=world.get_node_or_null("FloorDetails/CompatibilityArchitecture")
		if bays:
			var vale_sign=bays.get_node_or_null("Zone_training") as Label
			var rhea_sign=bays.get_node_or_null("Zone_rival") as Label
			if vale_sign:vale_sign.text="VALE / LESSON" if not state.flag("training") else "VALE / PRACTICE" if not state.TrainerCircuit.latest(state.g,"vale").is_empty() else "VALE / RESEARCH"
			if rhea_sign:rhea_sign.text="EVALUATION" if state.flag("rival") else "RHEA / MATCH"
	if state.g.map=="reception":
		var actor=objects.get_node_or_null("Point_rhea-reception") as Sprite2D
		if actor==null:
			for point in state.map_data().points:
				if point.id!="rhea-reception":continue
				actor=Sprite2D.new();actor.name="Point_rhea-reception";actor.position=foot(Vector2i(point.x,point.y));actor.set_meta("point",point);objects.add_child(actor);PoseLibrary.set_world_pose(actor,"rhea","idle",36.0,reduced_scene_motion)
				var mark=ObjectiveSignal.new();mark.name="ClockInvitation";mark.position=actor.position+Vector2(0,-34);objects.add_child(mark)
		if actor:
			actor.visible=state.point_available("rhea-reception") and field_stage<0
			var marker=objects.get_node_or_null("ClockInvitation")
			if marker:marker.visible=actor.visible and state.reception_clock_stage()!="told"
		var clock_node=objects.get_node_or_null("Point_story-punchclock") as Sprite2D
		if clock_node:
			var display=objects.get_node_or_null("ReceptionClockField")
			if display==null:
				display=load("res://scripts/ReceptionClockField.gd").new();display.configure(clock_node.position+clock_node.get_meta("clock_projection_offset",Vector2(-4,-26)),reduced_scene_motion);display.z_index=2;objects.add_child(display)
			display.update_stage(state.reception_clock_stage())
	if state.g.map=="operations":
		var board=objects.get_node_or_null("Point_story-caseboard") as Sprite2D
		if board:
			for item in [["ReturnReport","field-board-report",Vector2(42,-61),"resolved"],["JuneReturnSlip","field-board-return-slip",Vector2(-50,-178),"darkFiled"]]:
				var slip=board.get_node_or_null(item[0]) as Sprite2D
				if slip==null:
					slip=Sprite2D.new();slip.name=item[0];slip.texture=load("res://assets/world/dressing/"+item[1]+".svg");slip.position=item[2];slip.z_index=1;slip.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;board.add_child(slip)
				slip.visible=state.flag(item[3])
			var petition=board.get_node_or_null("MeridianPetitionCopy") as Sprite2D
			var filed=not state.institutional_record(State.MERIDIAN_OVERSIGHT_ID).is_empty()
			if filed and petition==null:
				var paper=load("res://assets/world/dressing/field-board-report.svg") as Texture2D
				if paper!=null:
					petition=Sprite2D.new();petition.name="MeridianPetitionCopy";petition.texture=paper
					petition.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
					petition.position=Vector2(12,-35)/board.scale;petition.scale=Vector2.ONE*8.0/(paper.get_width()*board.scale.x)
					petition.modulate=Color("#b6d6c2")
					petition.rotation=-.06;petition.z_index=2;board.add_child(petition)
			if is_instance_valid(petition):petition.visible=filed
		var closer=objects.get_node_or_null("Point_rhea-closing") as Sprite2D
		if not is_instance_valid(closer):
			closer=Sprite2D.new();closer.name="Point_rhea-closing";closer.position=foot(Vector2i(12,5));objects.add_child(closer);PoseLibrary.set_world_pose(closer,"rhea","idle",36.0,reduced_scene_motion)
			var mark=ObjectiveSignal.new();mark.name="ClosingSignal";mark.position=Vector2(0,-25);closer.add_child(mark)
		closer.visible=state.point_available("rhea-closing")
		var closing_marker=closer.get_node_or_null("ClosingSignal")
		if not is_instance_valid(closing_marker):
			closing_marker=ObjectiveSignal.new();closing_marker.name="ClosingSignal";closing_marker.position=Vector2(0,-25);closer.add_child(closing_marker)
		closing_marker.visible=state.flag("certification") and (state.g.closingChoice==null or not state.g.liminalChapter.hook or (state.flag("darkReunited") and not state.g.liminalChapter.debrief))
	if state.g.map=="lab":
		var bench=objects.get_node_or_null("Point_return-switch") as Sprite2D
		if is_instance_valid(bench):
			var insert=bench.get_node_or_null("RecoveredSwitch") as Sprite2D
			if not is_instance_valid(insert):
				insert=Sprite2D.new();insert.name="RecoveredSwitch";insert.texture=texture("return-switch");insert.position=Vector2(-48,-184);insert.scale=Vector2.ONE*.58;insert.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;bench.add_child(insert)
			insert.visible=state.g.returnSpine.artifact in ["socketed","bound","ready"]
			insert.modulate=Color("#c5ede0") if state.g.returnSpine.artifact in ["bound","ready"] else Color.WHITE
	if state.g.map=="motel":
		var cups=objects.get_node_or_null("WaitingCups") as Sprite2D
		if not is_instance_valid(cups):
			cups=Sprite2D.new();cups.name="WaitingCups";cups.texture=texture("motel-mugs");cups.position=Vector2(6.0*24,4.0*24-14);cups.scale=Vector2.ONE*19.0/cups.texture.get_height();cups.offset=Vector2(0,-cups.texture.get_height()/2.0);cups.z_index=2;objects.add_child(cups)
		var returned=objects.get_node_or_null("MaraWitnessNote") as Sprite2D
		if not is_instance_valid(returned):
			returned=Sprite2D.new();returned.name="MaraWitnessNote";returned.texture=texture("decor-folded-form");returned.position=cups.position+Vector2(9,7);returned.scale=Vector2.ONE*13.0/returned.texture.get_height();returned.offset=Vector2(0,-returned.texture.get_height()/2.0);returned.z_index=3;objects.add_child(returned)
		returned.visible=state.g.witnessCase.reported;cups.modulate=Color("#dce8d0") if state.g.witnessCase.reported else Color.WHITE
	if state.g.map=="thirteen":
		var floor=world.get_node_or_null("ContinuousFloor") as Sprite2D
		if is_instance_valid(floor):
			EnvironmentFinish.apply_plate(world,state.map_data(),"thirteen",state.flag("boss"))
		draw_additional_witnesses()
		var anchor=objects.get_node_or_null("Point_resolve") as Sprite2D
		var carrier=objects.get_node_or_null("Point_benediction") as Sprite2D
		if is_instance_valid(anchor) and state.flag("resolved"):
			anchor.modulate={"secure":Color("#b5b8bf"),"monitor":Color("#a9ccd5"),"protect":Color("#b1e1c9")}.get(state.g.decision,Color.WHITE)
			var seal=anchor.get_node_or_null("ResolvedAnchor")
			if not is_instance_valid(seal):
				seal=Line2D.new();seal.name="ResolvedAnchor";seal.width=3;seal.default_color=anchor.modulate;seal.antialiased=true
				var radius=anchor.texture.get_width()*.46
				for n in range(33):seal.add_point(Vector2(cos(n*TAU/32)*radius,sin(n*TAU/32)*radius*.35)-Vector2(0,4))
				anchor.add_child(seal)
		var radio=objects.get_node_or_null("Obstacle_2") as Sprite2D
		if is_instance_valid(radio):
			radio.modulate=Color("#aaa08d") if state.flag("boss") else Color.WHITE
			var wave=radio.get_node_or_null("RadioInterference")
			if not is_instance_valid(wave):
				wave=load("res://scripts/ThirteenSignal.gd").new();wave.configure(radio.scale,radio.texture.get_height(),reduced_scene_motion);radio.add_child(wave)
			wave.set_quiet(state.flag("boss"))
		if is_instance_valid(carrier) and state.flag("boss"):
			carrier.modulate=Color("#aaa9a1")
			var rhea=objects.get_node_or_null("Point_rhea-thirteen") as Sprite2D
			if not is_instance_valid(rhea):
				rhea=Sprite2D.new();rhea.name="Point_rhea-thirteen";rhea.position=foot(Vector2i(2,8));objects.add_child(rhea)
				for point in state.map_data().points:
					if point.id=="rhea-thirteen":rhea.set_meta("point",point)
				PoseLibrary.set_world_pose(rhea,"rhea","idle",36.0,reduced_scene_motion)
			rhea.visible=true
	if state.g.map=="hall":
		var actor=objects.get_node_or_null("Point_rhea-midpoint") as Sprite2D
		if not is_instance_valid(actor):
			actor=Sprite2D.new();actor.name="Point_rhea-midpoint";actor.position=foot(Vector2i(state.midpoint_definition.x,state.midpoint_definition.y));objects.add_child(actor)
			for point in state.map_data().points:
				if point.id=="rhea-midpoint":actor.set_meta("point",point)
			PoseLibrary.set_world_pose(actor,"rhea","idle",36.0,reduced_scene_motion)
			var marker=ObjectiveSignal.new();marker.name="MidpointSignal";marker.position=Vector2(0,-25);marker.z_index=7;actor.add_child(marker)
		actor.visible=state.point_available("rhea-midpoint")
		actor.get_node("MidpointSignal").visible=state.g.midpointChoice==null
	if state.g.map=="guest04":
		var card=objects.get_node_or_null("Point_story-guest-four-card") as Sprite2D
		var case_prop=objects.get_node_or_null("Point_story-guest-four-case") as Sprite2D
		if is_instance_valid(card) and is_instance_valid(case_prop):
			var displaced=state.attachment_status()=="placed"
			card.visible=not displaced and not attachment_carry
			var pocket=objects.get_node_or_null("DisplacedPostcard") as Sprite2D
			if not is_instance_valid(pocket):
				pocket=Sprite2D.new();pocket.name="DisplacedPostcard";pocket.texture=card.texture;pocket.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;pocket.scale=card.scale*.58;pocket.z_index=6;objects.add_child(pocket);pocket.position=case_prop.position+(Vector2(0,-12) if case_prop.has_meta("chapter_art") else Vector2(7,-16))
			pocket.visible=displaced
			project_carried_postcard()
			var marker=objects.get_node_or_null("Marker_story-guest-four-card")
			if is_instance_valid(marker):marker.visible=not displaced and state.attachment_status()=="returned"
			var signal_marker=objects.get_node_or_null("RestoredPostcardSignal")
			if not is_instance_valid(signal_marker):
				signal_marker=ObjectiveSignal.new();signal_marker.name="RestoredPostcardSignal";signal_marker.z_index=8;objects.add_child(signal_marker);signal_marker.position=card.position+Vector2(0,-20)
			signal_marker.visible=state.attachment_status()=="returned"
	if state.g.map=="guest12":
		var opened=state.g.antechamber in ["open","filed"]
		var desk=objects.get_node_or_null("Obstacle_2") as Sprite2D
		if is_instance_valid(desk):desk.visible=not opened
		var alcove=world.get_node("FloorDetails").get_node_or_null("RememberedAlcove")
		if not is_instance_valid(alcove):
			alcove=Node2D.new();alcove.name="RememberedAlcove";world.get_node("FloorDetails").add_child(alcove)
			var insert=Sprite2D.new();insert.name="AlcoveArchitecture";insert.texture=texture("remembered-alcove");insert.centered=false;insert.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;insert.position=Vector2(312,48);insert.scale=Vector2(.25,.25);alcove.add_child(insert)
		alcove.visible=opened
		var prop=objects.get_node_or_null("Point_guest12-memory") as Sprite2D
		if not is_instance_valid(prop):
			prop=Sprite2D.new();prop.name="Point_guest12-memory";prop.texture=texture("chapter-memory-table");prop.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;prop.scale=Vector2.ONE*(29.0/prop.texture.get_height());prop.offset=Vector2(0,-prop.texture.get_height()/2.0);prop.position=foot(Vector2i(15,3));objects.add_child(prop)
			for point in state.map_data().points:
				if point.id=="guest12-memory":prop.set_meta("point",point)
			# This is a retained-memory projection of the three places, not an extra physical paper bird.
			var mark=ObjectiveSignal.new();mark.name="AlcoveSignal";mark.position=Vector2(0,-prop.texture.get_height()*1.4);prop.add_child(mark)
		prop.visible=opened
		var marker=prop.get_node_or_null("AlcoveSignal")
		if is_instance_valid(marker):marker.visible=state.g.antechamber=="open"
	if state.g.map=="guest08":
		var tv=objects.get_node_or_null("Point_story-guest-eight-screen") as Sprite2D
		if is_instance_valid(tv):
			var trace=tv.get_node_or_null("RetainedVoice")
			if not is_instance_valid(trace):
				trace=Node2D.new();trace.name="RetainedVoice";tv.add_child(trace)
				var glow=Polygon2D.new();glow.polygon=PackedVector2Array([Vector2(-77,-216),Vector2(47,-216),Vector2(48,-128),Vector2(-76,-128)]);glow.color=Color("#243e3d");trace.add_child(glow)
				if tv.has_meta("chapter_art"):glow.polygon=PackedVector2Array([Vector2(-77,-200),Vector2(47,-200),Vector2(48,-108),Vector2(-76,-108)])
				var signal_line=Line2D.new();signal_line.width=4;signal_line.default_color=Color("#a4e2c6")
				for i in range(31):
					var v=float(i)/30.0
					var y=sin(v*58.0)*sin(v*PI)*25.0+sin(v*117.0)*sin(v*PI)*9.0
					signal_line.add_point(Vector2(-72+115*v,(-154 if tv.has_meta("chapter_art") else -172)+y))
				trace.add_child(signal_line)
			trace.visible=state.recording_status() in ["observed","filed"]
	for id in ["realm-june-return","dark-june-platform","dark-june-street","dark-june"]:
		for prefix in ["Point_","Marker_"]:
			var actor=objects.get_node_or_null(prefix+id)
			if is_instance_valid(actor):actor.visible=state.point_available(id)
	var astral_arch=world.get_node_or_null("AstralArchitecture")
	if is_instance_valid(astral_arch):astral_arch.set_stage(state.flag("astralWest"),state.flag("astralEast"),state.flag("astralFiled"))
	var property=world.get_node_or_null("PropertyCaseEnvironment")
	if is_instance_valid(property):
		var anchors=[]
		for p in state.map_data().points:
			if state.g.observations.has(p.id) or (p.id=="broadcastClue" and state.g.evidence.has("broadcast")) or (p.id=="benediction" and state.flag("spoke")):
				anchors.append(foot(Vector2i(p.x,p.y)))
		property.set_stage(state.property_phase(),str(state.g.get("decision","")),anchors)
	var relay=state.relay_status()
	var witness=state.witness_status()
	var attendance=objects.get_node_or_null("AttendanceCaseField")
	if is_instance_valid(attendance):attendance.refresh()
	var response=objects.get_node_or_null("AttendancePhoneSignal")
	if is_instance_valid(response):response.visible=(state.flag("orientation") or state.g.orientationEvent.stage in ["breach","choice"]) and not state.g.observations.has("call")
	var objective_signal=objects.get_node_or_null("OrientationTargetSignal")
	if is_instance_valid(objective_signal):
		var target=state.prologue_response_target()
		var prop=objects.get_node_or_null("Point_"+target) as Node2D if not target.is_empty() else null
		objective_signal.visible=is_instance_valid(prop)
		if is_instance_valid(prop):objective_signal.position=prop.position+Vector2(0,-25)
	var form=objects.get_node_or_null("RheaFieldForm")
	if not is_instance_valid(form):form=objects.get_node_or_null("Point_rhea-form")
	if is_instance_valid(form):form.visible=not state.g.rheaCase.found
	for n in objects.get_children():
		var point_id=str(n.name).trim_prefix("Point_").trim_prefix("Marker_")
		if (str(n.name).begins_with("Point_") or str(n.name).begins_with("Marker_")) and (State.AstralTopology.MAPS.has(state.g.map) or State.DarkTopology.MAPS.has(state.g.map) or point_id in ["astral-terminus","wild110","astral-fold-console","astral-witness-lens","traversal-astral-fold","dark-loop-marker","dark-side-alley","return-radio","return-switch","return-june"]):
			n.visible=state.point_available(point_id)
		if n is Polygon2D and str(n.name).begins_with("Marker_story-guest-"):
			n.visible=not state.g.observations.has(str(n.name).trim_prefix("Marker_"))
		if n is Polygon2D and n.name=="Marker_occupant" and witness.eligible and witness.choice==null:n.color=Color("#8fe4ca")
		if n is Polygon2D and n.name=="Marker_clerk" and witness.choice!=null:n.color=Color("#81b8a4") if witness.reported else Color("#8fe4ca")
		if n.has_meta("portal"):
			var d=n.get_meta("portal")
			n.visible=state.door_visible(d)
			if d.has("gate"):
				if n.has_meta("physical_threshold"):SpatialComposition.refresh_portal(n,state.door_open(d))
				else:n.texture=texture("astral-monolith" if d.to=="astral" and state.door_open(d) else "map-open" if state.door_open(d) else "map-locked")
		if n.has_meta("portal_label"):
			var d=n.get_meta("portal_label")
			n.visible=state.door_visible(d)
			if state.g.map=="operations" and d.to=="expedition" and state.causal_return():n.text="RESEARCH CLOSED"
			if d.get("created_with","")=="liminal-ii-astral":n.text=str(d.get("label","PASSAGE"))+("" if state.door_open(d) else " / SEALED")
			if state.g.map=="orientation" and d.to=="lab":n.text="LAB" if state.door_open(d) else "LAB / FILE FIRST"
			if d.to=="thirteen":n.text="ROOM XIII" if state.flag("roomAccess") else "UNNUMBERED"
			if d.to=="annex":n.text="ANNEX" if state.flag("annexAccess") else "SEALED"
			if d.to=="astral" and state.g.map=="astral_approach":n.text="THE CROSSING" if state.flag("astralApproach") else "BEACONS REQUIRED"
			if state.g.map=="astral" and d.to=="astral_vault":
				n.text="THE HEART" if state.door_open(d) else "HEART / SEALED";n.clip_text=true;n.z_index=4
			if state.g.map=="astral" and d.to=="expedition":
				n.text="RETURN"
				n.set_deferred("position",Vector2(d.x*24+28,d.y*24-12))
				n.set_deferred("size",Vector2(55,14))
				n.clip_text=true;n.z_index=2
				n.add_theme_stylebox_override("normal",style(Color("#26373cf5"),Color("#b6a16c"),0))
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
	AftercareField.project(objects,state,texture,reduced_scene_motion)
	EvidenceProps.project(objects,state)
	PlaceNarrative.project(objects,state,reduced_scene_motion)
	DimensionArt.apply(world,state)
	AstralInstruments.project(world,state,reduced_scene_motion)
	draw_astral_topology_field()
	draw_dark_topology_field()
	var vestigia_living=world.get_node_or_null("VestigiaLivingOverworld")
	if vestigia_living:vestigia_living.refresh()
func draw_dark_topology_field(animate:bool=false):
	if not state.dark_expanded() or state.g.map not in ["dark_underpass","dark_signal_house","dark_platform"] or not is_instance_valid(world):return
	var floor=world.get_node("FloorDetails");var d=state.g.darkTopology
	var signature=str([state.g.map,d.light,d.circuit,d.intervention,state.flag("darkSignal"),state.flag("darkFiled"),state.g.observations.has("signal-speaker-circuit"),state.g.observations.has("signal-exit-circuit")])
	var old=floor.get_node_or_null("DarkFieldProjection")
	if is_instance_valid(old) and old.get_meta("signature")==signature:return
	if is_instance_valid(old):floor.remove_child(old);old.queue_free()
	var field=Node2D.new();field.name="DarkFieldProjection";field.set_meta("signature",signature);floor.add_child(field)
	if state.g.map=="dark_underpass":
		var committed=d.light!=null;field.set_meta("committed_walkable",committed)
		if committed:
			for i in range(State.DarkTopology.BRIDGE.size()):
				var q=State.DarkTopology.BRIDGE[i]
				var slab=Sprite2D.new();slab.name="Grate_"+str(i);slab.texture=texture("dark-walkway-grate");slab.position=Vector2(q)*24+Vector2(12,12);slab.scale=Vector2(24,24)/slab.texture.get_size();slab.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;slab.set_meta("walkable",true);field.add_child(slab)
				if animate and not reduced_scene_motion:
					slab.modulate.a=0.0;var tween=create_tween();tween.tween_interval(i%5*.10);tween.tween_property(slab,"modulate:a",1.0,.27)
			var edge=Line2D.new();edge.width=1.6;edge.default_color=Color("#d7e3bd");edge.points=PackedVector2Array([Vector2(15.4,14.14)*24,Vector2(21.6,14.14)*24]);edge.antialiased=true;field.add_child(edge)
			var lower=Line2D.new();lower.width=1.6;lower.default_color=Color("#d7e3bd");lower.points=PackedVector2Array([Vector2(15.4,15.86)*24,Vector2(21.6,15.86)*24]);lower.antialiased=true;field.add_child(lower)
			if d.light=="lamp":
				# Soft visible illumination is a projection of the committed battery
				# choice, not a collision surface or a substitute for the rendered lamp.
				var falloff=Gradient.new();falloff.offsets=PackedFloat32Array([0.0,0.48,1.0]);falloff.colors=PackedColorArray([Color(1.0,.98,.83,.28),Color(.94,.97,.86,.16),Color(.94,.97,.86,0.0)])
				var light_tex=GradientTexture2D.new();light_tex.gradient=falloff;light_tex.width=128;light_tex.height=64;light_tex.fill=GradientTexture2D.FILL_RADIAL;light_tex.fill_from=Vector2(.5,.5);light_tex.fill_to=Vector2(.5,0.0)
				var light_pool=Sprite2D.new();light_pool.name="IndependentLampGlow";light_pool.texture=light_tex;light_pool.position=Vector2(18.5,15.0)*24;light_pool.scale=Vector2(1.12,.9);light_pool.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;field.add_child(light_pool)
				if animate and not reduced_scene_motion:light_pool.modulate.a=0.0;light_pool.create_tween().tween_property(light_pool,"modulate:a",1.0,.5)
			var name_label=Label.new();name_label.text="INDEPENDENT LAMP" if d.light=="lamp" else "ALIGNED WALKWAY";name_label.position=Vector2(16*24,13*24+8);name_label.add_theme_color_override("font_color",Color("#f0e4b8"));name_label.add_theme_font_size_override("font_size",9);name_label.mouse_filter=Control.MOUSE_FILTER_IGNORE;field.add_child(name_label)
	elif state.g.map=="dark_signal_house":
		# Trace actual separate conduits, switching only the announcement when isolated.
		var seen_a=state.g.observations.has("signal-speaker-circuit");var seen_e=state.g.observations.has("signal-exit-circuit")
		if seen_a:
			var line=Line2D.new();line.name="AnnounceTest";line.width=1.45;line.default_color=Color("#8a675d") if not d.circuit.is_empty() else Color("#bd875b");line.antialiased=true;line.points=PackedVector2Array([Vector2(7.55,8.5)*24,Vector2(7.55,13.55)*24,Vector2(15.55,13.55)*24,Vector2(15.55,10.5)*24]);line.set_meta("isolated",not d.circuit.is_empty());field.add_child(line)
		if seen_e:
			var line=Line2D.new();line.name="ExitTest";line.width=1.45;line.default_color=Color("#91b0a3");line.antialiased=true;line.points=PackedVector2Array([Vector2(25.45,8.5)*24,Vector2(25.45,12.55)*24,Vector2(16.55,12.55)*24,Vector2(16.55,10.5)*24]);line.set_meta("powered",true);field.add_child(line)
		for row in [["ANNOUNCE / ISOLATED" if not d.circuit.is_empty() else "ANNOUNCE / ACTIVE",Vector2(7,9),Color("#d28e58") if d.circuit.is_empty() else Color("#ac9a92"),seen_a],["EXIT / INDEPENDENT",Vector2(24,9),Color("#c6e7d5"),seen_e]]:
			if not row[3]:continue
			var l=Label.new();l.text=row[0];l.position=row[1]*24-Vector2(32,-8);l.add_theme_font_size_override("font_size",9);l.add_theme_color_override("font_color",row[2]);l.mouse_filter=Control.MOUSE_FILTER_IGNORE;field.add_child(l)
	else:
		if state.flag("darkSignal"):
			var exit_lamp=Sprite2D.new();exit_lamp.name="ActualExitLight";exit_lamp.texture=texture("dark-platform-exit-lamp");exit_lamp.position=Vector2(8.5,9.1)*24;exit_lamp.scale=Vector2.ONE*34.0/exit_lamp.texture.get_height();exit_lamp.set_meta("powered",true);field.add_child(exit_lamp)
			var l=Label.new();l.text="EXIT / INDEPENDENT";l.position=Vector2(7.0,11.2)*24;l.add_theme_font_size_override("font_size",9);l.add_theme_color_override("font_color",Color("#c6e7d5"));l.mouse_filter=Control.MOUSE_FILTER_IGNORE;field.add_child(l)
		if not d.intervention.is_empty() or state.flag("darkFiled"):
			var l=Label.new();l.name="HornState";l.text="ANNOUNCEMENT / SILENT";l.position=Vector2(14.0,10.8)*24;l.add_theme_font_size_override("font_size",9);l.add_theme_color_override("font_color",Color("#ac9a92"));l.mouse_filter=Control.MOUSE_FILTER_IGNORE;field.add_child(l)
func draw_astral_topology_field(animate:bool=false):
	if state.g.map!="astral_gallery" or not state.astral_expanded() or not is_instance_valid(world):return
	var floor=world.get_node("FloorDetails")
	var committed=state.g.astralTopology.gallery=="convergent"
	var near_read=state.g.observations.has("gallery-near");var far_read=state.g.observations.has("gallery-far")
	var signature=str([committed,near_read,far_read])
	var old=floor.get_node_or_null("ObservationBridge")
	if is_instance_valid(old) and old.get_meta("signature")==signature:return
	if is_instance_valid(old):floor.remove_child(old);old.queue_free()
	var bridge=Node2D.new();bridge.name="ObservationBridge";bridge.set_meta("committed_walkable",committed);bridge.set_meta("signature",signature);floor.add_child(bridge)
	for i in range(State.AstralTopology.BRIDGE.size()):
		var q=State.AstralTopology.BRIDGE[i]
		var slab=Sprite2D.new();slab.name="Slab_"+str(i);slab.texture=DimensionArt.slab(i,State.AstralTopology.BRIDGE.size(),committed);slab.position=Vector2(q)*24+Vector2(12,13);slab.scale=Vector2(24.0,27.0)/slab.texture.get_size();slab.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		slab.set_meta("walkable",committed);slab.modulate=Color.WHITE if committed else Color(1,1,1,.54 if near_read or far_read else .10);slab.rotation=0.0 if committed else (.16 if i%2==0 else -.12)
		bridge.add_child(slab)
		if committed and animate and not reduced_scene_motion:
			slab.modulate.a=0.0;var tween=create_tween();tween.tween_interval(i*.1);tween.tween_property(slab,"modulate:a",1.0,.24);Parallax.align(slab,false,i*.1)
	# The two readings illuminate their distinct etched rails. Light and text
	# indicate observation, not a new collision state or automatically advanced case.
	var rails=Node2D.new();rails.name="ObservationRails";bridge.add_child(rails)
	for row in [[near_read,Vector2(7.5,18.5),Color("#7ed0d2"),"NEAR / LEFT",Vector2(14.8,12.18)],[far_read,Vector2(10.5,8.5),Color("#d5b676"),"FAR / RIGHT",Vector2(14.8,12.82)]]:
		if not row[0]:continue
		var line=Line2D.new();line.width=1.8;line.antialiased=true;line.default_color=Color(row[2],.83);line.points=PackedVector2Array([row[1]*24,Vector2(row[1].x,12.18 if row[3]=="NEAR / LEFT" else 12.82)*24,row[4]*24]);rails.add_child(line)
		var reading=Label.new();reading.text=row[3];reading.position=row[1]*24+Vector2(-32,19);reading.add_theme_font_size_override("font_size",9);reading.add_theme_color_override("font_color",row[2]);reading.mouse_filter=Control.MOUSE_FILTER_IGNORE;rails.add_child(reading)
		if committed:
			var continuation=Line2D.new();continuation.width=1.7;continuation.antialiased=true;continuation.default_color=Color(row[2],.92);continuation.points=PackedVector2Array([row[4]*24,Vector2(19.2,row[4].y)*24]);rails.add_child(continuation)
func foot(p:Vector2i)->Vector2:return Vector2(p.x*24+12,p.y*24+24)
func set_player_frame(i:int):
	if not is_instance_valid(player):return
	# The saved palette changes only when a recruit is created/edited/restored.
	# Avoid validating, normalizing and serializing seven fields every render frame.
	var raw=state.g.get("recruitAppearance",{})
	if not player.has_meta("recruit_profile") or player.get_meta("recruit_raw_profile",{})!=raw:
		var normalized=state.recruit_appearance()
		player.set_meta("recruit_raw_profile",raw.duplicate(true) if raw is Dictionary else {})
		player.set_meta("recruit_profile",normalized)
		player.set_meta("recruit_profile_key",JSON.stringify(normalized))
		player.set_meta("recruit_motion_materials",{})
	var profile:Dictionary=player.get_meta("recruit_profile")
	if not profile.is_empty():
		var palette_key:String=player.get_meta("recruit_profile_key")
		var action="idle" if i==0 or reduced_scene_motion else "run" if Input.is_action_pressed("field_sprint") else "walk"
		var kframe=KinesisActors.recruit_index(int(profile.base),action,world_time,reduced_scene_motion)
		var motion_key=palette_key+"/kinesis/"+action
		var motion_frame_key=motion_key+"/"+str(state.g.dir)+"/"+str(kframe)
		if player.get_meta("recruit_frame_key","")==motion_frame_key:return
		var motion_tex=KinesisActors.recruit_frame(int(profile.base),str(state.g.dir),action,kframe)
		if motion_tex!=null:
			var materials:Dictionary=player.get_meta("recruit_motion_materials")
			var motion_palette=materials.get(action)
			if motion_palette==null:
				motion_palette=RecruitAppearance.motion_material(profile,action)
				if motion_palette!=null:materials[action]=motion_palette
			if motion_palette!=null:
				player.texture=motion_tex;player.material=motion_palette;player.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
				player.scale=Vector2.ONE*(36.0/164.0);player.offset=Vector2(0,104-188)
				player.set_meta("recruit_palette_key",motion_key);player.set_meta("recruit_frame_key",motion_frame_key);player.set_meta("VitalisAction",action)
				return
		var frame_key=palette_key+"/"+str(state.g.dir)+"/"+str(i)
		if player.get_meta("recruit_frame_key","")==frame_key:return
		var tex=RecruitAppearance.sprite_texture(profile,str(state.g.dir),i)
		if tex!=null:
			player.texture=tex;player.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;PoseLibrary.fit_static_world(player,36.0)
			if player.get_meta("recruit_palette_key","")!=palette_key:
				player.material=RecruitAppearance.material(profile,false);player.set_meta("recruit_palette_key",palette_key)
			player.set_meta("recruit_frame_key",frame_key);return
	player.material=null;player.set_meta("recruit_palette_key","");player.set_meta("recruit_frame_key","")
	var key="agent-walk-"+str(state.g.dir)+"-"+str(i)
	if player.texture!=null and player.texture.resource_path.ends_with(key+".png"):return
	player.texture=texture(key);PoseLibrary.fit_static_world(player,36.0)
func project_carried_postcard():
	if not is_instance_valid(player):return
	var held_card=player.get_node_or_null("CarriedPostcard") as Sprite2D
	if attachment_carry and state.g.map=="guest04" and state.attachment_status()=="unseen":
		if held_card==null:
			held_card=Sprite2D.new();held_card.name="CarriedPostcard";held_card.texture=texture("guest-postcard");held_card.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;held_card.z_index=1;player.add_child(held_card)
		held_card.position=Vector2(11,-18)/player.scale
		held_card.scale=Vector2.ONE*(14.0/held_card.texture.get_width())/player.scale
		held_card.show()
	elif is_instance_valid(held_card):held_card.hide()
func change_attachment_carry(take:bool):
	if state.g.map!="guest04" or state.flag("resolved") or state.attachment_status()!="unseen" or not state.nearby("story-guest-four-card") or not state.g.observations.has("story-guest-four-card"):return
	attachment_carry=take;close_panel()
func place_carried_postcard():
	if not attachment_carry:return
	if state.place_attachment_card():
		attachment_carry=false;state.save_case();close_panel();show_panel("ROOM 04 / TEST IN PROGRESS",state.last_message,[["CONTINUE",close_panel]])
func set_partner():
	if not is_instance_valid(partner):return
	var lead=state.field_companion()
	var previous_id=str(partner.get_meta("CreatureArtId",""))
	if is_instance_valid(wayfinding) and previous_id!=str(lead.get("id","")) and state.data.entities.has(previous_id):
		var prior_name=str(state.data.entities[previous_id].name).to_upper()
		if wayfinding.notice in [prior_name+" / ATTENTIVE",prior_name+" / STAYING CLOSE"]:wayfinding.clear_notice()
	if lead.is_empty():partner.hide();return
	partner.show()
	var dir=str(state.g.dir)
	partner.texture=texture(lead.id+("-back" if dir=="up" else "-front"))
	var key=partner.texture.resource_path
	if not field_sprite_bounds.has(key):field_sprite_bounds[key]=partner.texture.get_image().get_used_rect()
	var used:Rect2i=field_sprite_bounds[key]
	if used.size.x<=0 or used.size.y<=0:return
	partner.region_enabled=true;partner.region_rect=Rect2(used);partner.region_filter_clip_enabled=true
	partner.scale=Vector2.ONE*minf(29.0/used.size.x,25.0/used.size.y);partner.offset=Vector2(0,-used.size.y/2.0)
	partner.flip_h=dir=="left"
	configure_creature_pose(partner,str(lead.id))
func toggle_guide():
	guide_active=not guide_active
	save_presentation_preferences();refresh_hud()
func current_field_objective()->String:
	var m=state.g
	if not m.interference.pending.is_empty():
		var event=Interference.by_id(str(m.interference.pending[0]))
		if not event.is_empty() and event.map==m.map:
			match str(event.id):
				"INT-10":return "Emergency: clear the aisle and witness the physical disturbance."
				"INT-13":return "Containment warning: inspect the unpowered receiver from here."
				_:return "Witness the local disturbance: "+str(event.title)+"."

	if m.map=="operations" and state.meridian_oversight_pending():return "Anika Rao is waiting in Operations with an emergency petition."
	if m.map=="operations" and m.observations.has(State.MERIDIAN_OVERSIGHT_ID):return "Meridian’s petition is on the incident board. Access remains refused."
	if m.map=="operations" and m.observations.has(State.RELAY_WARNING_ID) and not m.observations.has(State.MERIDIAN_VISITOR_ID):
		return "Optional: project into the Interstice and inspect the visitor tray." if state.projection_available() else "Warning compared. Check with Mercer before entering the Interstice."
	if m.map=="operations" and m.deadAirChapter.relay.delivered and m.interference.committed.has("INT-13") and m.interference.pending.is_empty() and not m.observations.has(State.RELAY_WARNING_ID):
		return "Compare the manifested receiver with the original Relay 06 warning."
	if m.map=="interstice" and state.meridian_visitor_visible():
		if not m.observations.has(State.MERIDIAN_VISITOR_ID):return "Inspect the east side of the exchange desk for the unissued visitor receipt."
		if not m.observations.has(State.MERIDIAN_ANCHOR_ID):return "Return via your original anchor; retain both disputed receipts."
		if not m.observations.has(State.MERIDIAN_OVERSIGHT_ID):return "Your actual anchor is intact. Return to Operations."
	if episode_conclusion_presenting and m.ordinaryHours.phase=="idle":return "Episode Zero / The Right of Return"
	if m.map in State.AlderBasin.MAPS or State.AlderBasin.active(m) or (State.AlderBasin.gate(m) and m.ordinaryHours.phase=="closed" and m.alderBasin.phase=="idle"):return State.AlderBasin.objective(m)
	if State.OrdinaryHours.earlier_optional(m) and (State.DeadAirChapter.active(m) or (State.DeadAirChapter.gate(m) and m.deadAirChapter.phase=="idle" and m.map=="operations")):return State.DeadAirChapter.objective(m)
	if State.OrdinaryHours.gate(m) and m.map in ["reception","orientation","lab","operations"]:
		if m.ordinaryHours.phase=="closed" or (State.OrdinaryHours.earlier_optional(m) and m.ordinaryHours.phase=="idle"):return state.room_objective()
		return State.OrdinaryHours.objective(m)
	var objective=state.room_objective()
	if m.map in ["reception","orientation"]:
		objective=state.attendance_objective() if not m.visited.has("lab") else ("Personnel reception. Follow the east corridor to the laboratory." if m.map=="reception" else "Orientation complete. Compatibility Lab is east.")
	if m.map in ["lab","operations"]:objective=state.room_objective()
	if m.map=="thirteen" and state.flag("resolved"):objective=state.room_objective()
	if m.map=="thirteen" and state.flag("boss") and not state.flag("resolved"):objective=state.room_objective()
	if m.map=="annex":objective=state.annex_objective()
	if m.map=="archive" and state.flag("astralAccess") and not state.causal_return() and state.local_case_focus().is_empty():objective="Astral expeditions launch from Field Operations."
	if m.map=="relay" and state.relay_status().state!="unread" and state.local_case_focus().is_empty() and not (state.g.lastCall.accepted and not state.g.lastCall.reported):objective="ARRAY 06 / "+state.phase_text()
	var trace=state.receiver_trace_details()
	if not trace.is_empty() and state.position().distance_to(Vector2i(27,7))<=7 and not state.g.rheaCase.found:objective=str(trace.hint)
	if attachment_carry and m.map=="guest04":objective="Carry the postcard to the suitcase (or return it to the desk)."
	if m.map=="switchback_village" and State.SwitchbackRefuge.carrying(m):objective="Optional: carry the blankets to the northwest porch."
	return objective
func refresh_hud(refresh_objects:bool=true):
	if not is_instance_valid(loc):return
	if is_instance_valid(wayfinding):wayfinding.invalidate_adjacency()
	if refresh_objects:refresh_field_objects()
	loc.text=state.map_data().name
	if is_instance_valid(world) and is_instance_valid(world.get_node_or_null("PropertyCaseEnvironment")):
		loc.text+="  /  "+["INITIAL","OBSERVATION","ESCALATION","INTERFERENCE","SETTLED"][state.property_phase()]
	var m=state.g
	var objective=current_field_objective()
	var trace=state.receiver_trace_details()
	hint.text=objective;hint.tooltip_text=objective;hint.accessibility_name=objective
	# Expand the actual HUD only for a wrapping objective; the map retains its
	# normal viewport margin when the instruction fits in a single line.
	var wraps=hint.get_theme_font("font").get_string_size(objective,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x>359.0
	field_header.size.y=42.0 if wraps else 30.0;field_header_rule.position.y=field_header.size.y-1.0
	if is_instance_valid(guide_button):
		var targets=state.field_objectives(attachment_carry)
		guide_button.visible=not targets.is_empty()
		guide_button.text=("L3 ON" if guide_active else "L3 GUIDE") if controller_profile=="Steam Deck" else ("GUIDE ON" if guide_active else "GUIDE")
		if is_instance_valid(wayfinding):
			# Present the exact new marker in this refresh, not one frame later.
			wayfinding.update_field(state.position(),queue,wanted_point,wayfinding.preview_adjacent(state,0.0))
			# While a committed click-route is visible, the objective breadcrumb
			# is deliberately not drawn. Avoid a redundant full BFS per step.
			# The next field refresh with an empty queue recomputes it immediately.
			wayfinding.set_guidance(targets if guide_active else [],state.objective_guide(attachment_carry,targets).get("steps",[]) if guide_active and queue.is_empty() else [])
	log_line.text=str(int(m.credits))+" CR"+(" · NOT SAVED" if movement_dirty and movement_unwritten>=8 else "")
	if is_instance_valid(party_button):
		var ready=state.g.party.any(func(u):return State.Progression.manifestation(state.data,u,state.g).ready)
		party_button.text=(("R2 "+("EVOLVE " if ready else "PARTY ")+str(m.party.size())+"/6") if controller_profile=="Steam Deck" else (("EVOLVE  " if ready else "PARTY  ")+str(m.party.size())+"/6")) if not m.party.is_empty() else ("PARTY · R2" if controller_profile=="Steam Deck" else "PARTY  ·  P")
		party_button.tooltip_text="A partner can evolve. Open Party and choose Details." if ready else ("Open Party (R2)." if controller_profile=="Steam Deck" else "Open Party (P).")
		party_button.accessibility_name=party_button.text+(" · Evolution available" if ready else "")
		party_button.visible=not m.party.is_empty()
	var context=field_context_action();var p:Dictionary=context.point;var exit:Dictionary=context.exit;action_button.visible=(not p.is_empty() or not exit.is_empty()) and not modal and state.g.battle==null
	action_button.set_meta("advertised_field_context",{"map":str(m.map),"id":str(p.get("id","")),"exit":Vector2i(int(exit.x),int(exit.y)) if not exit.is_empty() else Vector2i(-1,-1)})
	if is_instance_valid(coherence_button):coherence_button.visible=not modal and not field_transitioning and not p.is_empty() and (not state.coherence_offers(str(p.id)).is_empty() or (p.id=="interstice-resonance" and not state.coherence_gallery_pairs().is_empty()))
	var field_info=state.field_phenomenon_details(str(p.get("id",""))) if not p.is_empty() and p.kind=="wild" else {}
	var scan=not field_info.is_empty() and not modal and state.g.battle==null
	var passage=false
	if not modal and state.g.battle==null and not m.party.is_empty():
		for id in state.traversal_definitions:
			if state.traversal_details(id).can_activate:passage=true;break
	if is_instance_valid(observation_button):
		var tracing=not modal and trace.get("can_act",false)
		observation_button.visible=scan or passage or tracing;var key="X" if controller_profile=="Steam Deck" else "Q"
		observation_button.text=key+" · "+("TRACE" if tracing else "PARTNER" if passage else "READING" if scan and field_info.recorded else "OBSERVE");log_line.visible=not (scan or passage or tracing)
	if is_instance_valid(projection_button):
		projection_button.visible=not modal and not field_transitioning and not (scan or passage or trace.get("can_act",false)) and (state.g.map==State.Interstice.MAP or state.projection_available())
		projection_button.text=("R1" if controller_profile=="Steam Deck" else "V")+" · "+("RETURN" if state.g.map==State.Interstice.MAP else "PROJECT")
		if projection_button.visible:log_line.hide()
	if not p.is_empty():
		var verb={"npc":"SPEAK","story":"INSPECT","sign":"INSPECT","terminal":"EXAMINE","pod":"MEET","wild":"APPROACH"}.get(str(p.kind),"INTERACT")
		if p.kind=="wild" and field_study_offer(str(p.id)):verb="CHOOSE APPROACH" if State.DirectExposure.optional_site(str(state.g.map)+":"+str(p.id)) and field_info.get("recorded",false) else "STUDY"
		if state.g.map=="motel" and p.id=="wild61":verb="INSPECT" if state.g.directExposure.resolved.has("motel:wild61") else "RITUAL"
		if str(p.id).begins_with("traversal-"):verb="PARTNER / "+("X" if controller_profile=="Steam Deck" else "Q")
		if str(p.id).begins_with("starter") and not m.party.is_empty():verb="INSPECT"
		if attachment_carry and p.id=="story-guest-four-case":verb="PLACE"
		if attachment_carry and p.id=="story-guest-four-card":verb="RETURN"
		var requested_action=state.aftercare_action_label(str(p.id))
		if not requested_action.is_empty():verb=requested_action
		var point_label=str(p.label)
		if p.get("staff",false) and p.get("at_station",false):point_label+=" · "+str(p.duty_title)
		if state.causal_return() and state.g.map=="dark_platform" and p.id=="dark-exit-note" and state.flag("darkFiled") and not state.g.returnSpine.dark_exit:
			verb="RETURN";point_label="REAL EXIT LIGHT"
		if state.flag("resolved"):
			for id in state.aftercare_definition:
				var record=state.aftercare_definition[id]
				if record.point==p.id and state.aftercare_status(id)>=2:point_label=record.action_label
		var level=state.field_encounter_level(p)
		if level>0:point_label+=" · LV "+str(level)
		set_field_action_caption(verb,point_label)
	elif not exit.is_empty():
		var destination=str(state.data.maps[exit.to].name)
		var short_name=str(exit.get("label",destination.get_slice(" / ",destination.get_slice_count(" / ")-1)))
		set_field_action_caption("ENTER",short_name.to_upper());action_button.tooltip_text=destination
	if is_instance_valid(field_controls_tip):
		field_controls_tip.visible=m.party.is_empty() and not modal
		if field_controls_tip.visible:log_line.hide()
func set_field_action_caption(verb:String,subject:String):
	var key="A" if controller_profile=="Steam Deck" else "E"
	var line=key+" · "+verb+" / "+subject
	var font=action_button.get_theme_font("font")
	var split=font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x>158.0
	action_button.text=(key+" · "+verb+"\n"+subject) if split else line
	action_button.add_theme_font_size_override("font_size",9 if split else 11)
	action_button.tooltip_text=line;action_button.accessibility_name=line

func load_audio_preferences():
	var cfg=ConfigFile.new()
	if cfg.load(AUDIO_SETTINGS)==OK:
		muted=bool(cfg.get_value("audio","muted",false));music_volume_db=clampf(float(cfg.get_value("audio","music_db",-9.0)),-36.0,0.0)
		master_volume_db=clampf(float(cfg.get_value("audio","master_db",0.0)),-36.0,0.0)
		effects_volume_db=clampf(float(cfg.get_value("audio","effects_db",-11.0)),-60.0,0.0)
		pause_when_unfocused=bool(cfg.get_value("audio","pause_when_unfocused",false))
	binding_audio.volume_db=effects_volume_db
	if is_instance_valid(action_audio):action_audio.volume_db=effects_volume_db-6.0
	if is_instance_valid(entity_voice):entity_voice.volume_db=-80.0 if effects_volume_db<=-60 else effects_volume_db-float(entity_voice.get_meta("pad_db",3.0))
	if is_instance_valid(ambience):ambience.volume_db=effects_volume_db-16.0
	AudioServer.set_bus_volume_db(0,master_volume_db)
func save_audio_preferences():
	var cfg=ConfigFile.new();cfg.set_value("audio","muted",muted);cfg.set_value("audio","music_db",music_volume_db);cfg.set_value("audio","master_db",master_volume_db);cfg.set_value("audio","effects_db",effects_volume_db);cfg.set_value("audio","pause_when_unfocused",pause_when_unfocused);cfg.save(AUDIO_SETTINGS)
func set_effects_volume(db:float):
	effects_volume_db=clampf(db,-60.0,0.0);binding_audio.volume_db=-80.0 if effects_volume_db<=-60 else effects_volume_db
	if is_instance_valid(action_audio):action_audio.volume_db=-80.0 if effects_volume_db<=-60 else effects_volume_db-6.0
	if is_instance_valid(entity_voice):
		entity_voice.volume_db=-80.0 if effects_volume_db<=-60 else effects_volume_db-float(entity_voice.get_meta("pad_db",3.0))
		if effects_volume_db<=-60:entity_voice.stop()
	if is_instance_valid(ambience):ambience.volume_db=-80.0 if effects_volume_db<=-60 else effects_volume_db-16.0
	save_audio_preferences()
func play_binding_feedback(key:String):
	var path="res://assets/sfx/"+key+".wav"
	if not ResourceLoader.exists(path):return
	binding_audio.stream=load(path);binding_audio.volume_db=-80.0 if effects_volume_db<=-60 else effects_volume_db;binding_audio.play();binding_audio.stream_paused=audio_suspended
func play_action_effect(key:String,quiet:bool=false):
	if not is_instance_valid(action_audio) or effects_volume_db<=-60:return
	var path="res://assets/sfx/"+key+".wav"
	if not ResourceLoader.exists(path):return
	action_audio.stream=load(path);action_audio.volume_db=effects_volume_db-(14.0 if quiet else 5.0);action_audio.play();action_audio.stream_paused=audio_suspended
const RegionalFoley=preload("res://scripts/RegionalFoley.gd")
var regional_foley=RegionalFoley.new()
# VOX: short user-source vocal derivatives layered independently of soundtrack
# and existing impact/charge/binding effects. No gameplay state mutation.
func play_entity_voice(id:String,event:String)->bool:
	if not is_instance_valid(entity_voice) or effects_volume_db<=-60:return false
	if event not in ["encounter","physical","special","signature","guard","impact_light","impact_heavy","bind_reject","bind_success","observe","victory","defeat"]:return false
	var path="res://assets/sfx/vox/"+id+"-"+event+".ogg"
	var authored_vox=id in ["AWE-082","AWE-099","AWE-100","AWE-089","AWE-090","AWE-130"] and ResourceLoader.exists(path)
	var synthetic=false
	var clip:AudioStream
	if not authored_vox:
		# ACOUSTICA source-derived voices remain preferred. Original physical
		# Foley is a fallback only for the six otherwise non-vocal regional IDs.
		var category="recognition" if event in ["encounter","observe"] else "attack" if event in ["physical","special","signature"] else ""
		path="res://assets/sfx/acoustica-specimens/"+id+"-"+category+".ogg"
		if not category.is_empty() and ResourceLoader.exists(path):clip=load(path) as AudioStreamOggVorbis
		elif regional_foley.supports(id,event):
			synthetic=true
			if entity_voice.playing and entity_voice.get_meta("specimen","")==id and entity_voice.get_meta("event","")==event:return false
			clip=regional_foley.stream(id,event)
		else:return false
	else:clip=load(path) as AudioStreamOggVorbis
	if not synthetic and entity_voice.playing and entity_voice.stream!=null and entity_voice.stream.resource_path==path:return false
	if clip==null:return false
	entity_voice.set_meta("pad_db",3.0 if authored_vox else 8.0 if synthetic else 9.0)
	entity_voice.stream=clip;entity_voice.volume_db=effects_volume_db-float(entity_voice.get_meta("pad_db"));entity_voice.play();entity_voice.stream_paused=audio_suspended
	entity_voice.set_meta("specimen",id);entity_voice.set_meta("event",event)
	return true
func voice_technique_event(name:String)->String:
	if name in ["Mimetic Pulse","Borrowed Syllable","Dissonant Resolution","Late Arrival","Unfinished Sentence","Caption Trace","Delete the Caption","Standing Ovation","Rain Boundary","Fracture Seal","Hinge Snap","Permission Cut","Lock the Relation","Inside Out","No Outside","Fault in Logic"]:return "signature"
	var move=state.data.moves.get(name,{})
	if name=="Guard" or move.get("effect","")=="guard" or name=="Harmonic Shelter":return "guard"
	return "physical" if move.get("kind","")=="physical" else "special" if int(move.get("power",0))>0 else ""
func play_coherence_sound(key:String,fallback:String="",quiet:bool=false):
	if not is_instance_valid(action_audio) or effects_volume_db<=-60:return
	var clip=coherence_presentation.sound(key)
	if clip==null:
		if not fallback.is_empty():play_action_effect(fallback,quiet)
		return
	action_audio.stream=clip;action_audio.volume_db=effects_volume_db-(14.0 if quiet else 6.0);action_audio.play();action_audio.stream_paused=audio_suspended
func refresh_ambience():
	if is_instance_valid(soundtrack_menu):return
	if not is_instance_valid(ambience):return
	var key="ambient-pines" if state.g.map in ["road","clearing","alder_town","alder_habitat","broadcast_ridge","switchback_village","relay_gorge"] else "ambient-motel" if state.g.map in ["motel","hall","guest04","guest08","guest12","thirteen"] else "ambient-astral" if str(state.g.map).begins_with("astral") else "ambient-motel" if str(state.g.map).begins_with("dark_") else ""
	if state.g.battle!=null:key=""
	var bed_key=CoherencePresentation.bed_for_map(str(state.g.map),state.g.battle!=null)
	var resolved_key="coherence:"+bed_key if not bed_key.is_empty() else key
	if resolved_key==ambience_key:return
	var clip=coherence_presentation.bed(bed_key) if not bed_key.is_empty() else null
	if clip==null and not key.is_empty() and ResourceLoader.exists("res://assets/sfx/"+key+".wav"):
		clip=load("res://assets/sfx/"+key+".wav").duplicate() as AudioStreamWAV;clip.loop_mode=AudioStreamWAV.LOOP_FORWARD;clip.loop_begin=0;clip.loop_end=roundi(clip.get_length()*clip.mix_rate)
	ambience.stop();ambience_key=resolved_key
	if clip==null:return
	ambience.stream=clip;ambience.volume_db=-80.0 if effects_volume_db<=-60 else effects_volume_db-16.0;ambience.play();ambience.stream_paused=audio_suspended
func field_music_gain()->float:return -80.0 if muted else music_volume_db-(4.0 if interference_duck else 0.0)
func set_music_volume(db:float):
	music_volume_db=clampf(db,-36.0,0.0)
	if music_fade and music_fade.is_valid():music_fade.kill()
	spare_music.stop();music.volume_db=field_music_gain()
	if scored_story_film and is_instance_valid(boss_video):boss_video.volume_db=-80.0 if muted else music_volume_db
	save_audio_preferences()
func set_master_volume(db:float):
	master_volume_db=clampf(db,-36.0,0.0);AudioServer.set_bus_volume_db(0,master_volume_db);save_audio_preferences()
func set_pause_when_unfocused(enabled:bool):
	pause_when_unfocused=enabled
	apply_focus_audio_policy(not application_focused and pause_when_unfocused)
	save_audio_preferences()
func apply_focus_audio_policy(suspended:bool):
	# Do not touch deliberately paused film or jukebox channels when merely
	# switching to another window in the default keep-playing mode.
	if audio_suspended==suspended:return
	audio_suspended=suspended
	if is_instance_valid(soundtrack_menu):soundtrack_menu.set_suspended(suspended)
	var suppress_field=suspended or scored_story_film or is_instance_valid(soundtrack_menu)
	if is_instance_valid(music):music.stream_paused=suppress_field
	if is_instance_valid(spare_music):spare_music.stream_paused=suppress_field
	if is_instance_valid(binding_audio):binding_audio.stream_paused=suspended
	if is_instance_valid(action_audio):action_audio.stream_paused=suspended
	if is_instance_valid(entity_voice):entity_voice.stream_paused=suspended
	if is_instance_valid(ambience):ambience.stream_paused=suppress_field
	if is_instance_valid(boss_video):boss_video.paused=suspended
	if is_instance_valid(boss_reveal_timer):boss_reveal_timer.paused=suspended
func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		application_focused=false
		# Avoid a stuck movement key, while continuing committed movement,
		# video, sound, battle presentation and native gameplay events.
		held=Vector2i.ZERO;stick=Vector2i.ZERO;buffered_step=Vector2i.ZERO
		apply_focus_audio_policy(pause_when_unfocused)
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN:
		application_focused=true
		apply_focus_audio_policy(false)
func toggle_music():
	muted=not muted
	if music_fade and music_fade.is_valid():music_fade.kill()
	spare_music.stop();music.volume_db=field_music_gain()
	if scored_story_film and is_instance_valid(boss_video):boss_video.volume_db=-80.0 if muted else music_volume_db
	save_audio_preferences()
# Godot reports playing=false for a stream paused by application focus.
# Treat that current stream as active until focus resumes it.
func current_music_active()->bool:
	return music.playing or (audio_suspended and music.stream_paused and music.stream!=null)
func settle_music_one_shot():
	var completed=music_one_shot
	music_one_shot=""
	if completed=="ending" and music_context=="ending":music_context_done=true
	if music_key==completed:music_key=""
func music_finished(player_in:AudioStreamPlayer):
	if player_in!=music:return
	if MusicPolicy.FINITE_CONTEXT.has(music_key) and music_context==music_key:
		music_context_done=true;music_key="";refresh_music();return
	if music_one_shot.is_empty() or music_key!=music_one_shot:return
	settle_music_one_shot();refresh_music()
func request_narrative_music(cue:String):
	var scoped={"ordinary_manifest":"rv_borrowed_threshold","ordinary_independent":"rv_measurement","alder_conscience":"rv_disobedience","alder_home":"rv_home","june_partner_tea":"rv_cup_of_tea"}
	if scoped.has(cue):
		var candidate=str(scoped[cue])
		if available_music.has(candidate):cue=candidate
		else:cue={"ordinary_manifest":"vestigia_crisis","ordinary_independent":"vestigia_meridian","alder_conscience":"vestigia_method","alder_home":"ordinary_returned","june_partner_tea":"vestigia_june"}[cue]
	if not MusicPolicy.FINITE_CONTEXT.has(cue) or not available_music.has(cue):return
	if cue==music_context:return
	# A narrative cue never steals battle or scored-film authority.
	if state.g.battle!=null or scored_story_film:return
	if music_one_shot=="return":music_one_shot=""
	music_context=cue;music_context_done=false;music_prelude=false;refresh_music()
# Reprises are subordinate to authored cues, battle, one-shots, and scored films.
# Only explicitly authored scene beats request them; routine greetings stay quiet.
func request_character_reprise(cue:String):
	if not cue.begins_with("leitmotif_") and cue!="rv_hypothesis":return
	if state.g.battle!=null or scored_story_film or not music_one_shot.is_empty() or music_prelude:return
	if not music_context.is_empty():return
	request_narrative_music(cue)

func refresh_music():
	if is_instance_valid(soundtrack_menu):return
	if scored_story_film:return
	if not music_one_shot.is_empty():
		if music_key==music_one_shot and current_music_active():return
		# A failed/stopped player may never emit finished. Do not latch
		# silence or leave another valid regional cue blocked indefinitely.
		settle_music_one_shot()
	var ctx="" if music_context_done else music_context
	var music_flags=state.g.flags.duplicate();music_flags.darkStreetLoop=int(state.g.liminalChapter.get("loop",0))
	music_flags.ordinaryPhase=state.g.ordinaryHours.phase;music_flags.alderConsent=state.g.alderBasin.consent;music_flags.alderPhase=state.g.alderBasin.phase
	music_flags.deadAirPhase=state.g.deadAirChapter.phase;music_flags.relayActive=state.DeadAirChapter.Relay.active(state.g)
	music_flags.interferenceAudioAvailable=available_music.has("rv_residual")
	music_flags.interferenceResidue=Interference.events().any(func(e):return e.map==state.g.map and state.g.interference.committed.has(e.id))
	var chosen="direct_exposure" if state.direct_exposure_active() else MusicPolicy.resolve(running,str(state.g.map),music_flags,not state.g.party.is_empty(),state.g.battle,ctx,music_prelude)
	play_music(chosen)
func play_music(key:String,restart_event:bool=false):
	if is_instance_valid(soundtrack_menu):return
	var chosen=MusicPolicy.available(key,available_music)
	if chosen.is_empty():return # preserve current valid stream, never stop for missing assets
	if chosen==music_key:
		if restart_event and MusicPolicy.ONE_SHOTS.has(chosen):
			# A second committed manifestation is a distinct musical
			# event even when the first cue has not finished. Restart the
			# same player at zero; do not crossfade two copies or lose
			# the suspended regional cue's saved position.
			if music_fade and music_fade.is_valid():music_fade.kill()
			spare_music.stop();music.stop();music.stream_paused=false
			music.volume_db=field_music_gain()
			music.play(0.0);music.stream_paused=audio_suspended
			return
		if current_music_active():return
	if music_fade and music_fade.is_valid():music_fade.kill()
	spare_music.stop()
	var p="res://assets/music/"+chosen+".ogg"
	var stream=load(p)
	if stream==null:return
	var old=music
	var previous_key=music_key
	if old.playing and not MusicPolicy.ONE_SHOTS.has(music_key) and not MusicPolicy.FINITE_CONTEXT.has(music_key):
		music_positions[music_key]=old.get_playback_position()
	music_key=chosen;music_loop_end=0.0;music_loop_start=0.0
	if stream is AudioStreamOggVorbis:
		stream=stream.duplicate();stream.loop=not MusicPolicy.ONE_SHOTS.has(chosen) and not MusicPolicy.FINITE_CONTEXT.has(chosen)
		for row in manifest:
			if row.get("key")==chosen and row.get("loop") is Dictionary and row.loop.get("enabled",false):
				music_loop_start=float(row.loop.startSec);music_loop_end=float(row.loop.endSec);stream.loop_offset=music_loop_start;break
	music=spare_music;spare_music=old
	music.stream=stream
	var position=0.0 if MusicPolicy.ONE_SHOTS.has(chosen) or MusicPolicy.FINITE_CONTEXT.has(chosen) else float(music_positions.get(chosen,0.0))
	if music_loop_end>0.0 and position>=music_loop_end:position=music_loop_start
	var fades=old.playing and not muted
	music.volume_db=-48.0 if fades else field_music_gain()
	music.play(position)
	music.stream_paused=audio_suspended
	if fades:
		var duration=.18 if state.g.battle!=null or MusicPolicy.ONE_SHOTS.has(chosen) else 1.1 if chosen.begins_with("rv_") or previous_key.begins_with("rv_") or chosen.begins_with("leitmotif_") or previous_key.begins_with("leitmotif_") else .45
		music_fade=create_tween().set_parallel(true)
		music_fade.tween_property(old,"volume_db",-48.0,duration)
		music_fade.tween_property(music,"volume_db",field_music_gain(),duration)
		music_fade.chain().tween_callback(func():if old!=music:old.stop())
	else:old.stop()
func play_one_shot(key:String):
	if not MusicPolicy.ONE_SHOTS.has(key) or not available_music.has(key):return
	music_one_shot=key;play_music(key,true)
func clear_music_context():
	music_context="";music_prelude=false;music_context_done=false
	if music_one_shot in ["ending","return"]:music_one_shot=""
	refresh_music()
func flush_movement():
	if state.save_case():
		movement_dirty=false;movement_unwritten=0;movement_idle=0.0;idle_patrol_unsaved=false;idle_patrol_save_age=0.0
	else:movement_idle=0.0
func _exit_tree():
	if state.conduit!=null:state.conduit.pause()
func _process(delta):
	if projection_pointer_guard and not projection_pointer_over(get_viewport().get_mouse_position()):projection_pointer_guard=false
	if state.conduit!=null:state.conduit.tick(delta)
	poll_media_admission(delta)
	update_recording_silence()
	world_time+=delta
	if running and is_instance_valid(world) and state.g.map in State.AlderLife.MAPS:
		AlderLifeField.animate(world.get_node("Objects"),delta,reduced_scene_motion)
	if running and is_instance_valid(world) and (state.g.map in ["reception","lab","operations"]):
		DirectorateStaff.animate(world.get_node("Objects"),state,world_time,reduced_scene_motion)
		if state.g.map=="reception":tick_maren_workstation()
	if is_instance_valid(layer) and layer.name=="StarterExperiment" and state.starter_trial.get("choice","") in ["listen","wait"]:
		var id=str(state.starter_trial.id)
		var about_to_finish=float(state.starter_trial.elapsed)+minf(delta,.15)>=2.4
		var before=state.g.duplicate(true) if about_to_finish else {}
		var message=state.last_message
		var result=state.starter_experiment_tick(delta)
		if result.get("complete",false):
			if state.save_case():show_starter_contact(id)
			else:
				if not before.is_empty():state.g=before
				state.last_message=message;state.cancel_starter_experiment()
				show_panel("RECORD NOT SAVED","First contact was not recorded. You may retry without losing a partner or resource.",[["RETURN",func():show_starter_contact(id)]])
		else:refresh_starter_experiment()

	if running and not modal and not busy and not field_transitioning and state.g.battle==null and interference_active_id.is_empty() and not state.g.interference.pending.is_empty():
		var incident=Interference.by_id(str(state.g.interference.pending[0]))
		if not incident.is_empty() and incident.map==state.g.map:begin_interference(incident,false)
	if running and movement_dirty and not busy:
		movement_idle+=delta
		if movement_idle>=.55:flush_movement()
	if is_instance_valid(enemy_view) and is_instance_valid(ally_view):
		if battle_animating:
			# Preserve live internal motion throughout the committed animation.
			set_creature_phase(enemy_view,world_time);set_creature_phase(ally_view,world_time+.8)
		elif state.g.battle!=null:
			animate_creature_idle(enemy_view,world_time, bool(state.g.battle.charging))
			animate_creature_idle(ally_view,world_time+.8,false)
	# Tick offscreen proximity bookkeeping, but avoid expensive animation and
	# texture selection for distant actors during ordinary exploration.
	var cull=running and not modal and not busy and not field_transitioning and interference_active_id.is_empty() and is_instance_valid(player)
	var visible_world=Rect2()
	if cull:
		var inverse=get_viewport().get_canvas_transform().affine_inverse()
		var bounds=get_viewport_rect()
		visible_world=Rect2(inverse*bounds.position,inverse*bounds.end-inverse*bounds.position).abs().grow(96.0)
		cull=visible_world.has_point(player.global_position)
	for row in idle_field:
		if is_instance_valid(row.node):
			var n:Sprite2D=row.node
			if cull and not visible_world.has_point(n.global_position):
				if not n.has_meta("performance_far_since"):n.set_meta("performance_far_since",world_time)
				if world_time-float(n.get_meta("performance_far_since"))>=5.0:n.set_meta("performance_seen",false)
				continue
			var amplitude=1.05
			var point=n.get_meta("point",{})
			if point is Dictionary and point.get("kind","")=="wild":
				var species=str(point.get("entity",""))
				# Explicitly weightless families keep their floating silhouette.
				# Physical specimens stand on their foot anchors.
				amplitude=1.1 if species in ["AWE-001","AWE-002","AWE-003","AWE-007","AWE-008","AWE-009"] else .25
				if REGIONAL_ARTICULATION.has(species) or (not point.get("roaming",false) and not point.get("habitat",false)):amplitude=0.0
				if FieldPerformance.supports(species) and species!="AWE-023":
					var distance=n.position.distance_to(player.position) if is_instance_valid(player) else 999.0
					var prior=float(n.get_meta("performance_rearm",0.0))
					if distance>96:
						if not n.has_meta("performance_far_since"):n.set_meta("performance_far_since",world_time)
						if world_time-float(n.get_meta("performance_far_since"))>=5.0:n.set_meta("performance_seen",false)
					else:
						if n.has_meta("performance_far_since"):n.remove_meta("performance_far_since")
					if distance<=48 and not modal and not n.get_meta("performance_seen",false) and world_time>=prior:
						FieldPerformance.cue(n,species,"startle" if Input.is_action_pressed("field_sprint") and distance<=24 else "inspect",world_time);n.set_meta("performance_seen",true)
					if FieldPerformance.tick(n,species,"travel" if n.get_meta("RoamingMotion",false) else "idle",world_time,38.0,34.0,reduced_scene_motion or (modal and interference_active_id.is_empty()) or audio_suspended,kinesis_motion,str(n.get_meta("field_motion_side","front"))):
						amplitude=0.0
				if n.get_meta("RoamingMotion",false):
					amplitude*=.15
					var marker=n.get_parent().get_node_or_null("Marker_"+str(point.id))
					if is_instance_valid(marker):marker.position=n.position-Vector2(0,39)
			n.offset=row.offset if reduced_scene_motion else row.offset+Vector2(0,sin(world_time*2.1+float(row.phase))*amplitude/maxf(.01,n.scale.y))
			set_creature_phase(n,float(row.phase) if reduced_scene_motion else world_time+float(row.phase))
	for specimen in field_specimens:
		if is_instance_valid(specimen) and specimen.visible:
			if cull and not visible_world.has_point(specimen.global_position):continue
			var species=str(specimen.get_meta("specimen"))
			var phase=float(specimen.get_meta("idle_phase")) if reduced_scene_motion else world_time+float(specimen.get_meta("idle_phase"))
			var base_y=float(specimen.get_meta("idle_y"))
			var bounds=(specimen.region_rect.size if specimen.region_enabled else specimen.texture.get_size())*specimen.scale
			if FieldPerformance.tick(specimen,species,"idle",world_time,bounds.x,bounds.y,reduced_scene_motion or modal or audio_suspended,kinesis_motion):
				specimen.position=Vector2(0,base_y);specimen.rotation=0.0;specimen.modulate.a=1.0;continue
			match species:
				"AWE-001":
					specimen.position.y=base_y+sin(phase*2.9)*5.0;specimen.position.x=sin(phase*1.35)*3.0
					specimen.modulate.a=.82+.18*sin(phase*2.9)
				"AWE-004":
					specimen.position.y=base_y+sin(phase*1.5)*1.5;specimen.position.x=0.0;specimen.rotation=sin(phase*2.4)*.08
				"AWE-007":
					specimen.position.y=base_y+sin(phase*.95)*9.0;specimen.position.x=sin(phase*.85)*4.0;specimen.modulate.a=.68+.32*absf(sin(phase*1.3))
			set_creature_phase(specimen,phase)
	if not interstice_occupants.is_empty():
		synthesis_ethology.apply_occupants(interstice_occupants,world_time,player.position if is_instance_valid(player) else Vector2(-10000,-10000),reduced_scene_motion or modal,visible_world if cull else Rect2())
	for row in interstice_occupants:
		if not is_instance_valid(row.node):continue
		var n:Sprite2D=row.node;var phase=world_time+float(row.phase)
		var near_now=is_instance_valid(player) and n.position.distance_to(player.position)<=84
		if near_now:
			if bool(row.get("resting",false)) and int(row.get("bond",0))>0 and not modal:FieldPerformance.cue(n,str(n.get_meta("species","")),"recognize",world_time)
			row.last_near=world_time;row.resting=false
		elif world_time-float(row.get("last_near",world_time))>=12.0:row.resting=true
		if cull and not visible_world.has_point(n.global_position):continue
		set_creature_phase(n,0.0 if reduced_scene_motion or modal else phase)
		FieldPerformance.tick(n,str(n.get_meta("species","")),"rest" if row.get("resting",false) else "idle",world_time,33.0,30.0,reduced_scene_motion or modal or audio_suspended,kinesis_motion)
	if is_instance_valid(partner) and partner.visible:
		var partner_id=str(partner.get_meta("CreatureArtId",""))
		if state.g.dir=="up" and interference_active_id.is_empty() and not FieldPerformance.kinesis_data().has(partner_id):FieldPerformance.clear_actor(partner)
		else:FieldPerformance.tick(partner,partner_id,"travel" if walk_active else "idle",world_time,29.0,25.0,reduced_scene_motion or (modal and interference_active_id.is_empty()) or audio_suspended,kinesis_motion,"back" if state.g.dir=="up" else "front")
		set_creature_phase(partner,world_time*1.25 if walk_active else world_time)
		set_creature_drive(partner,.35 if walk_active else 0.0,-1.0 if state.g.dir=="left" else 1.0)
	if not is_instance_valid(soundtrack_menu) and music.playing and music_loop_end>0 and music.get_playback_position()>=music_loop_end:music.seek(music_loop_start)
	if is_instance_valid(wayfinding):
		var active=running and not modal and not battle_animating and state.g.battle==null
		if wayfinding.visible!=active:wayfinding.invalidate_adjacency()
		wayfinding.visible=active
		if active:
			var target:Vector2i=wayfinding.preview_adjacent(state,delta)
			wayfinding.update_field(state.position(),queue,wanted_point,target)
	if not running or modal or battle_animating or state.g.battle!=null:return
	if not is_instance_valid(player):return
	var m=state.map_data()
	var camera_subject=field_focus_actor.position if is_instance_valid(field_focus_actor) else player.position
	camera.position=camera.position.lerp(field_camera_target(camera_subject),1.0 if reduced_scene_motion else minf(1,delta*10))
	if busy:return
	if walk_active:
		walk_idle_time+=delta
		if walk_idle_time>=.085:set_player_frame(0);walk_active=false
	else:set_player_frame(0)
	next_step=maxf(0,next_step-delta)
	if next_step>0:return
	var d=field_direction()
	if d!=Vector2i.ZERO:
		idle_patrol_clock=0.0;buffered_step=Vector2i.ZERO;queue.clear();wanted_point={};do_step(d);return
	if buffered_step!=Vector2i.ZERO:
		idle_patrol_clock=0.0
		var saved=buffered_step;buffered_step=Vector2i.ZERO;queue.clear();wanted_point={};do_step(saved);return
	if not queue.is_empty():
		idle_patrol_clock=0.0
		var v:Vector2i=queue.pop_front();do_step(v);return
	if not wanted_point.is_empty():
		idle_patrol_clock=0.0
		var id=wanted_point.id;wanted_point={};interact_world(str(id));return
	# A living field while standing still. Keep creature movement native,
	# don't rerun encounter generation or add a human-visible clock.
	if not walk_active:advance_idle_patrol(delta)
func advance_idle_patrol(delta:float):
	if not is_instance_valid(world) or field_transitioning or audio_suspended:return
	idle_patrol_clock+=delta
	if state.g.map in ["reception","lab","operations"]+State.AlderLife.MAPS:
		staff_patrol_clock+=delta
		if staff_patrol_clock>=.62:
			staff_patrol_clock=0.0;staff_patrol_tick+=1
			if state.patrol_staff_idle(staff_patrol_tick):
				if state.g.map in State.AlderLife.MAPS:AlderLifeField.project(self,world.get_node("Objects"),state.field_points(),reduced_scene_motion)
				else:DirectorateStaff.project(world.get_node("Objects"),state,reduced_scene_motion)
				refresh_hud(false)
	if idle_patrol_unsaved:
		idle_patrol_save_age+=delta
		if idle_patrol_save_age>=7.0 and state.save_case():
			idle_patrol_unsaved=false;idle_patrol_save_age=0.0
	if idle_patrol_clock<1.65:return
	idle_patrol_clock=0.0;idle_patrol_tick+=1
	if state.patrol_idle(idle_patrol_tick):
		var objects=world.get_node("Objects")
		idle_patrol_presentation=true
		refresh_habitat(objects);refresh_authored_population(objects)
		idle_patrol_presentation=false
		# Updating only the HUD preserves ongoing world-space patrol tweens.
		refresh_hud(false)
		if not idle_patrol_unsaved:idle_patrol_unsaved=true;idle_patrol_save_age=0.0
func show_departure_title():
	# World remains interactive. Presentation never commits travel twice.
	var card=Control.new();card.name="DepartureTitle";card.mouse_filter=Control.MOUSE_FILTER_IGNORE;hud.add_child(card)
	rect(card,Vector2(16,36),Vector2(292,66),Color("#151719ec"))
	rect(card,Vector2(16,36),Vector2(3,66),BureauTheme.RED)
	card.add_child(label("EPISODE ZERO / CASE 00-13",Vector2(28,41),Vector2(265,16),11,BureauTheme.STEEL))
	card.add_child(label("STILLWATER COUNTY",Vector2(28,58),Vector2(265,25),21,PAPER))
	card.add_child(label("TWELVE PINES  •  ACCESS ROAD",Vector2(28,83),Vector2(265,14),10,BureauTheme.AMBER))
	var reveal=card.create_tween()
	if not reduced_scene_motion:reveal.tween_property(card,"modulate:a",1.0,.25).from(0.0)
	reveal.tween_interval(2.6)
	if not reduced_scene_motion:reveal.tween_property(card,"modulate:a",0.0,.4)
	reveal.tween_callback(card.queue_free)
func show_motel_arrival():
	# This is a first-arrival performance, never a substitute for interviewing
	# Mara or recording the register. Restoration leaves the actual case intact.
	show_pages([
		{"speaker":"MARA","role":"mara","pose":"concern","sceneAction":"mara_desk","text":"Oh, thank God. I thought nobody was coming."},
		{"speaker":"MARA","role":"mara","pose":"talk","sceneAction":"mara_desk","text":"Come to the desk. I kept their keys. I don’t know what else to do."}
	],close_panel)
func field_direction()->Vector2i:
	if Input.is_action_pressed("field_left"):return Vector2i.LEFT
	if Input.is_action_pressed("field_right"):return Vector2i.RIGHT
	if Input.is_action_pressed("field_up"):return Vector2i.UP
	if Input.is_action_pressed("field_down"):return Vector2i.DOWN
	return held if held!=Vector2i.ZERO else stick
func analog_direction(x:float,y:float)->Vector2i:
	if maxf(absf(x),absf(y))<.35:return Vector2i.ZERO
	return Vector2i(signi(int(signf(x))),0) if absf(x)>=absf(y) else Vector2i(0,signi(int(signf(y))))

func play_directorate_handoff(cast:Array,leaving:bool=true,focus_actor:bool=false):
	if not is_instance_valid(world):return
	var owner=world
	var objects=world.get_node("Objects")
	busy=true
	# Committed case flags determine who is actually leaving. The recruit's
	# native door transition happens after foot-planted movement; no teleport
	# or second actor state is written.
	for row in cast:
		var actor=objects.get_node_or_null("Point_"+str(row.point)) as Sprite2D
		if actor==null or not actor.visible:continue
		if not leaving and row.has("origin"):actor.position=foot(row.origin)
		var arrival_marker=objects.get_node_or_null("Marker_"+str(row.point)) if focus_actor else null
		if focus_actor:
			field_focus_actor=actor
			if arrival_marker!=null:arrival_marker.hide()
		var dist=0.0
		for cell in row.path:
			if world!=owner or not is_instance_valid(actor):break
			var start=actor.position;var end=foot(cell);var distance=start.distance_to(end)
			var companion=row.get("companion",null) as Sprite2D
			var walk=actor.create_tween();walk.tween_method(func(t:float):
				if is_instance_valid(actor):
					actor.position=start.lerp(end,t);PoseLibrary.set_world_walk(actor,str(row.role),end-start,dist+t*distance,36.0,false)
					if is_instance_valid(companion):companion.position=actor.position+Vector2(-14,3)
				,0.0,1.0,maxf(.085,distance/(64.0 if str(row.role)=="lena" else 130.0)))
			await walk.finished
			dist+=distance
		if is_instance_valid(actor):
			if leaving:actor.hide();PoseLibrary.stop_world_motion(actor)
			else:PoseLibrary.set_world_pose(actor,str(row.role),"idle",36.0,reduced_scene_motion)
		if is_instance_valid(arrival_marker):arrival_marker.show()
	field_focus_actor=null
	busy=false
func do_step(d:Vector2i):
	if not running or busy or modal or battle_animating:return
	var maren_was_returned=State.OrdinaryHours.maren_returned(state.g)
	var prev=state.position();var prev_map=state.g.map;var prev_progress=int(state.g.annexProgress);var prev_spawn=int(state.g.ecology.serial);var prev_loop=int(state.g.liminalChapter.loop)
	var first_departure=prev_map=="operations" and not state.g.visited.has("road")
	var first_motel=prev_map=="road" and not state.g.visited.has("motel")
	var first_thirteen=not state.g.visited.has("thirteen")
	var target_door=state.door_at(prev+d)
	var first_directorate_arrival=not target_door.is_empty() and not state.g.visited.has(str(target_door.get("to","")))
	if not target_door.is_empty() and not reduced_scene_motion and DisplayServer.get_name()!="headless":
		var procession=state.directorate_handoff(target_door)
		if not procession.is_empty():await play_directorate_handoff(procession)
	if not state.step(d.x,d.y):
		queue.clear();wanted_point={};set_player_frame(0);next_step=.12
		var attempted=prev+d;var door=state.door_at(attempted)
		if not door.is_empty() and not state.door_open(door) and is_instance_valid(wayfinding):wayfinding.notify_at(foot(attempted),"PASSAGE NOT CLEARED")
		refresh_hud();return
	if prev_map!=state.g.map:
		queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;music_context="";music_prelude=false;music_context_done=false;music_one_shot=""
		if prev_map.begins_with("astral") and state.g.map=="expedition" and available_music.has("return"):play_one_shot("return")
		load_map();movement_dirty=true;flush_movement()
		play_coherence_sound("door_shift","",true)
		if not reduced_scene_motion and not state.elevator_in_transit() and not state.lab_intro_pending():
			field_transitioning=true;busy=true
			var curtain=ColorRect.new();curtain.name="SectorTransition";curtain.color=Color("#10191e");curtain.size=Vector2(480,288);curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE;screen.add_child(curtain)
			var fade=curtain.create_tween();fade.tween_property(curtain,"modulate:a",0.0,.18).from(1.0);await fade.finished;curtain.queue_free()
			busy=false;field_transitioning=false
		if prev_map=="orientation" and state.g.map=="reception":
			if state.g.ordinaryHours.phase=="resolved" and not ordinary_employee_arrival_seen:
				ordinary_employee_arrival_seen=true
				if not reduced_scene_motion and DisplayServer.get_name()!="headless":await play_ordinary_employee_arrival()
			elif not maren_was_returned and State.OrdinaryHours.maren_returned(state.g) and not reduced_scene_motion and DisplayServer.get_name()!="headless":
				await play_ordinary_employee_arrival()
		if first_directorate_arrival and not reduced_scene_motion and DisplayServer.get_name()!="headless":
			var arrival=State.DirectorateContinuity.arrival(state,str(prev_map))
			if not arrival.is_empty():await play_directorate_handoff(arrival,false)
		if state.elevator_in_transit():show_elevator()
		elif state.lab_intro_pending():show_lab_intro()
		elif first_departure and state.g.map=="road":show_departure_title()
		elif first_motel and state.g.map=="motel":show_motel_arrival()
		elif first_thirteen and state.g.map=="thirteen" and not movement_dirty:
			# The real doorway has been traversed and saved. A reload never
			# replays this shot, and the next room is the native interactive room.
			busy=true;modal=true
			await play_story_film_wait("thirteen")
			busy=false;modal=false;refresh_hud()
		return
	if prev_map=="dark_street" and prev.distance_to(state.position())>1 and state.g.liminalChapter.loop==1:
		queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;player.position=foot(state.position());set_partner();movement_dirty=true;flush_movement();refresh_music()
		if prev_loop==0 and not movement_dirty:
			busy=true;modal=true
			await play_story_film_wait("dark-fold")
			busy=false;modal=false
		show_pages([{"speaker":"JUNE","role":"june","pose":"talk","expression":"concern","sceneAction":"june_realm","text":"Wait. That shop again. The red light in the window. We were already past it."},{"speaker":"JUNE","role":"june","pose":"talk","expression":"focused","sceneAction":"june_realm","text":"Every time I follow that announcement, I end up back at this phone. Let's stop following it. Mark the shopfront on the west side; we'll take the alley and see if the mark stays put."}],close_panel)
		return
	if state.g.battle!=null and state.position()==prev:
		# The actual collision already opened battle at the field boundary.
		# Do not slide the companion into the recruit or animate a nonexistent step.
		queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;walk_active=false;set_player_frame(0)
		movement_dirty=true;flush_movement();refresh_hud();show_committed_battle();return
	movement_dirty=true;movement_unwritten+=1;movement_idle=0.0
	if world_time-last_step_audio>.22:last_step_audio=world_time;play_action_effect("field-step",true)
	busy=true;next_step=0.0;walk_idle_time=0.0;walk_active=true;walk_frame=1 if walk_frame==3 else 3;set_player_frame(walk_frame)
	var old=player.position;motion=create_tween().set_parallel(true)
	var step_time=.090 if Input.is_action_pressed("field_sprint") else .125
	motion.tween_property(player,"position",foot(state.position()),step_time)
	motion.tween_method(func(progress:float):
		if is_instance_valid(player):
			set_player_frame(walk_frame if progress<.66 else 2)
	,.0,1.0,step_time)
	if partner.visible:
		set_partner()
		var companion_target=old
		motion.tween_property(partner,"position",companion_target,step_time).set_trans(Tween.TRANS_SINE)
		var base:Vector2=partner.offset
		motion.tween_method(func(t:float):
			if is_instance_valid(partner):partner.offset=base+Vector2(0,-sin(t*PI)*1.9/maxf(.01,partner.scale.y))
		,0.0,1.0,step_time)
	await motion.finished
	busy=false;refresh_hud()
	if state.g.battle!=null:
		queue.clear();wanted_point={};buffered_step=Vector2i.ZERO
		flush_movement();show_committed_battle();return
	if state.meridian_anchor_offer():
		await present_meridian_anchor();return
	if wanted_point.is_empty():
		var incident=state.interference_step()
		if not incident.is_empty():
			queue.clear();buffered_step=Vector2i.ZERO;flush_movement();begin_interference(incident,true);return
	if not wanted_point.is_empty() and (wanted_point.get("roaming",false) or wanted_point.get("habitat",false)):
		var live=state.field_points().filter(func(q):return q.id==wanted_point.id)
		if live.is_empty():queue.clear();wanted_point={}
		elif Vector2i(live[0].x,live[0].y)!=Vector2i(wanted_point.x,wanted_point.y):
			var reroute=state.route(Vector2i(live[0].x,live[0].y))
			if reroute.is_empty():queue.clear();wanted_point={}
			else:queue=reroute.steps;wanted_point=reroute.point
	if int(state.g.annexProgress)!=prev_progress or int(state.g.ecology.serial)!=prev_spawn or movement_unwritten>=8:flush_movement()
var chapter2_reveal_finish:Callable
func _input(event:InputEvent):
	if is_instance_valid(cast_intro_layer):
		if (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_ESCAPE,KEY_SPACE,KEY_ENTER,KEY_E]) or (event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_A,JOY_BUTTON_B]):
			get_viewport().set_input_as_handled();finish_cast_intro();return
		if event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
			get_viewport().set_input_as_handled();return
	if chapter2_reveal_finish.is_valid() and is_instance_valid(layer) and layer.name=="RefrainWitness":
		if (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_ESCAPE,KEY_SPACE,KEY_ENTER]) or (event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_A,JOY_BUTTON_B]):
			get_viewport().set_input_as_handled();chapter2_reveal_finish.call();return
		if event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
			get_viewport().set_input_as_handled();return
	if is_instance_valid(boss_reveal):
		if scored_story_film and ((event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_ENTER) or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_A)):
			get_viewport().set_input_as_handled();finish_boss_reveal();return
		if (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_ESCAPE,KEY_SPACE]) or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_B):
			get_viewport().set_input_as_handled();finish_boss_reveal();return
		# Pointer/touch is reserved for the accessible Skip control.
		if event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
			get_viewport().set_input_as_handled();return
	if running and not modal and not battle_animating and not field_transitioning and state.g.battle==null:
		var direction=InputBindings.move_from_event(event)
		if direction!=Vector2i.ZERO:buffered_step=direction
func _unhandled_input(event:InputEvent):
	if battle_animating or bond_animating or field_transitioning:return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.is_action_pressed("field_fullscreen"):
			var fullscreen=DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
			if controller_profile=="Steam Deck" and OS.has_feature("linux"):deck_fullscreen=fullscreen;save_presentation_preferences()
			return
		if opening_index>=0:
			if event.physical_keycode==KEY_ESCAPE:finish_opening()
			elif event.physical_keycode in [KEY_ENTER,KEY_SPACE,KEY_E]:opening_next()
			return
		if not running:return
		if state.elevator_in_transit() and event.physical_keycode==KEY_ESCAPE:
			finish_elevator(true);return
		if modal:
			if state.g.battle!=null:
				if not battle_animating and event.physical_keycode==KEY_ESCAPE:
					if is_instance_valid(layer):clear(layer);layer=null
					render_battle_controls()
				elif not battle_animating and event.physical_keycode==KEY_E:
					var focused=get_viewport().gui_get_focus_owner()
					if focused is Button and not focused.disabled:
						if (is_instance_valid(battle_controls) and battle_controls.is_ancestor_of(focused)) or (is_instance_valid(layer) and layer.is_ancestor_of(focused)):focused.pressed.emit()
				return
			if event.physical_keycode in [KEY_ENTER,KEY_SPACE,KEY_E] and panel_done.is_valid():advance_conversation()
			elif event.physical_keycode==KEY_E:activate_focused_control()
			elif event.physical_keycode==KEY_ESCAPE and state.g.battle==null:
				if complete_growth_report():return
				if is_instance_valid(layer) and layer.has_node("WitnessReadingTable"):commit_direct_exposure("address_back")
				else:close_panel()
			return
		if event.is_action_pressed("field_cancel") or event.is_action_pressed("field_terminal"):show_menu()
		elif event.is_action_pressed("field_cases"):show_journal()
		elif event.is_action_pressed("field_guide"):toggle_guide()
		elif event.is_action_pressed("field_party"):show_party()
		elif event.is_action_pressed("field_partner"):partner_action()
		elif event.is_action_pressed("field_kit"):show_kit()
		elif event.is_action_pressed("field_audio"):show_audio_settings()
		elif event.is_action_pressed("field_projection"):request_projection()
		elif event.is_action_pressed("field_map"):show_local_map()
		elif event.is_action_pressed("field_coherence"):show_coherence_field()
		elif event.is_action_pressed("field_confirm"):use_near()
	if event is InputEventJoypadMotion:
		if event.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
			stick=analog_direction(Input.get_joy_axis(event.device,JOY_AXIS_LEFT_X),Input.get_joy_axis(event.device,JOY_AXIS_LEFT_Y)) if running and not modal else Vector2i.ZERO
		elif controller_profile=="Steam Deck" and InputBindings.DECK_TRIGGER_ACTIONS.has(event.axis):
			var key=str(event.device)+":"+str(event.axis)
			var down=event.axis_value>=.60
			var prior=bool(deck_trigger_held.get(key,false))
			if event.axis_value<=.30:deck_trigger_held[key]=false
			elif down and not prior:
				deck_trigger_held[key]=true
				if running and not modal and state.g.battle==null and not state.elevator_in_transit():
					if event.axis==JOY_AXIS_TRIGGER_LEFT:show_kit()
					else:show_party()
	if event is InputEventJoypadButton and event.pressed:
		if opening_index>=0:
			if event.button_index==JOY_BUTTON_A:opening_next()
			elif event.button_index==JOY_BUTTON_START:finish_opening()
			return
		if modal:
			if event.button_index==JOY_BUTTON_A:
				if not battle_animating:activate_focused_control()
			elif event.button_index==JOY_BUTTON_B:
				if complete_growth_report():return
				if is_instance_valid(layer) and layer.has_node("WitnessReadingTable"):commit_direct_exposure("address_back");return
				if state.g.battle!=null:
					if not battle_animating:
						if is_instance_valid(layer):clear(layer);layer=null
						render_battle_controls()
				else:close_panel()
			return
		if not running:return
		var direction=InputBindings.move_from_event(event)
		if direction!=Vector2i.ZERO:held=direction
		elif event.is_action_pressed("field_confirm"):use_near()
		elif event.is_action_pressed("field_partner"):partner_action()
		elif event.is_action_pressed("field_coherence"):show_coherence_field()
		elif event.is_action_pressed("field_projection"):request_projection()
		elif event.is_action_pressed("field_guide"):toggle_guide()
		elif event.is_action_pressed("field_terminal") or event.is_action_pressed("field_cancel"):show_menu()
		elif event.is_action_pressed("field_cases"):show_journal()
		elif event.is_action_pressed("field_map"):show_local_map()
	elif event is InputEventJoypadButton and not event.pressed and event.button_index in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN]:held=Vector2i.ZERO
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed and running and not modal and not field_transitioning and state.g.battle==null:
		buffered_step=Vector2i.ZERO
		var p=field_pick_cell(get_global_mouse_position())
		var r=state.route(p)
		if not r.is_empty():queue=r.steps;wanted_point=r.point
		else:
			queue.clear();wanted_point={}
			if not is_instance_valid(wayfinding):return
			var door=state.door_at(p)
			if not door.is_empty() and not state.door_open(door):wayfinding.notify_at(foot(p),"PASSAGE NOT CLEARED")
			else:wayfinding.notify_at(foot(p),"NO ROUTE")
func field_pick_cell(at:Vector2)->Vector2i:
	# Clicking the visible upper body of an NPC/prop selects its authoritative
	# cell, not an unrelated tile underneath the overhanging artwork.
	var fallback=Vector2i(floori(at.x/24.0),floori(at.y/24.0))
	if not is_instance_valid(world):return fallback
	var objects=world.get_node_or_null("Objects")
	if objects==null:return fallback
	# A visible destination sign is a control, not an unrelated floor tile.
	# Use the actual door metadata so route admission, locks and traversal remain authoritative.
	for node in objects.get_children():
		if node is Label and node.is_visible_in_tree() and node.has_meta("portal_label") and node.get_global_rect().has_point(at):
			var door:Dictionary=node.get_meta("portal_label")
			if state.door_visible(door):return Vector2i(int(door.x),int(door.y))
	var nearest=INF;var hit=fallback
	for node in objects.get_children():
		if not node is Sprite2D or not node.is_visible_in_tree():continue
		var meta:Dictionary={}
		if node.has_meta("point"):
			meta=node.get_meta("point")
			if not state.point_available(str(meta.id)):continue
		elif node.has_meta("portal"):meta=node.get_meta("portal")
		else:continue
		var box:Rect2=node.get_rect();var local:Vector2=node.to_local(at)
		if not box.has_point(local) or not node.is_pixel_opaque(local):continue
		var dist=node.to_global(box.get_center()).distance_squared_to(at)
		if dist<nearest:nearest=dist;hit=Vector2i(int(meta.x),int(meta.y))
	return hit
func show_closing_choice():
	modal=true;new_layer();layer.name="ClosingChoice"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.RED,34)
	layer.add_child(label("RHEA / FIELD DEBRIEF",Vector2(22,17),Vector2(430,24),17,PAPER))
	var portrait=speaker_portrait("rhea")
	if portrait!=null:image(layer,portrait,Vector2(24,58),Vector2(138,138),true)
	layer.add_child(label("The original briefing was wrong.",Vector2(177,57),Vector2(279,22),13,PAPER))
	layer.add_child(label("What do you think?",Vector2(177,81),Vector2(279,20),11,BureauTheme.STEEL))
	var n=0
	for id in state.climax_definition.responses:
		var key=str(id)
		var c=button(state.climax_definition.responses[id].label,Vector2(177,108+n*36),Vector2(279,31),func():
			var r=state.resolve_closing(key)
			if r.ok:
				state.save_case()
				if state.liminal_strict() and not state.g.liminalChapter.hook:
					show_pages(r.pages,func():
						if state.causal_return():show_live_tactility_radio()
						else:handle(state.interact("rhea-closing")))
				else:handle(r))
		decorate_command(c,"dossier",BureauTheme.AMBER);layer.add_child(c);n+=1
	layer.add_child(button("CONTINUE LATER",Vector2(24,241),Vector2(432,25),close_panel))
func show_resolution(r:Dictionary):
	modal=true;new_layer();layer.name="SanctuaryResolution"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.RED,34)
	layer.add_child(label("ROOM THIRTEEN / DISPOSITION",Vector2(22,17),Vector2(430,24),17,PAPER))
	layer.add_child(label("The carrier is quiet. The guests remain people, not specimens.",Vector2(22,45),Vector2(436,16),11,BureauTheme.STEEL))
	var n=0
	for o in r.options:
		var choice=str(o.id);var y=69+n*59
		rect(layer,Vector2(22,y),Vector2(436,55),BureauTheme.CHARCOAL)
		var c=button(o.label,Vector2(28,y+6),Vector2(150,42),func():commit_resolution(choice))
		decorate_command(c,"dossier",BureauTheme.AMBER);layer.add_child(c)
		var t=label(o.summary,Vector2(189,y+4),Vector2(263,47),11,PAPER);t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(t)
		n+=1
	layer.add_child(button("NOT YET / RETURN TO FIELD",Vector2(22,248),Vector2(436,23),close_panel))
func commit_resolution(choice:String):
	if not state.resolve(choice):return
	state.save_case();close_panel();load_map()
	var text=state.last_message
	var option=state.climax_definition.options.filter(func(o):return o.id==choice)[0]
	var pages=[{"speaker":"FIELD RECORD","role":"","asset":"map-threshold","text":text},
		{"speaker":"NOOR","role":"occupant","pose":"talk","sceneAction":"noor_first","text":str(option.witness)},
		{"speaker":"INEZ","role":"inez","pose":"talk","sceneAction":"inez_interview","text":"I can decide what happens to my letter now. Thank you."},
		{"speaker":"CAL","role":"cal","pose":"talk","sceneAction":"cal_interview","text":"It’s my voice again. I can ask Inez what she wants to hear."},
		{"speaker":"AGENT RHEA","role":"rhea","pose":"talk","expression":"relieved","sceneAction":"rhea_anchor","text":"The room is still here. Their voices are theirs. Let’s go tell Mara all three are safe."}]
	show_pages(pages,close_panel)
func show_live_refuge(context:String=""):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="LiveRefuge"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.AMBER,31)
	layer.add_child(label("ROOM 12 / A PLACE FOR THREE",Vector2(14,10),Vector2(452,20),13,GOLD))
	var bench=preload("res://scripts/LiveRefugeTable.gd").new()
	bench.name="PhysicalRefuge";bench.position=Vector2(9,33);bench.size=Vector2(462,199);layer.add_child(bench)
	var clue=label("Noor’s bird names all three guests. Breakfast is laid for them. Leave each place undisturbed." if context.is_empty() or context==str(state.antechamber_definition.prompt) else context,Vector2(14,233),Vector2(452,24),9,PAPER)
	clue.name="RefugeWitness";clue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(clue)
	var readout=label("Look at the three places. Leave their belongings as they are, then pull the door open.",Vector2(14,259),Vector2(345,21),8,GOLD)
	readout.name="RefugeReadout";readout.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(readout)
	bench.cue_changed.connect(func(t):if is_instance_valid(readout):readout.text=t)
	bench.opened.connect(func():
		if is_instance_valid(layer) and layer.get_node_or_null("PhysicalRefuge")==bench:open_shared_refuge())
	bench.dismissed.connect(close_panel)
	var leave=button("STEP BACK",Vector2(366,255),Vector2(100,22),close_panel);leave.name="RefugeExit";layer.add_child(leave)
func open_shared_refuge():
	var before=state.g.duplicate(true)
	if not state.open_antechamber("share"):
		show_live_refuge("The relationship is not yet established. Study the meal and Noor’s bird.");return
	if not state.save_case():
		state.g=before;show_live_refuge("Record not saved. The room remains unchanged.");return
	var objects=world.get_node("Objects")
	var desk=objects.get_node_or_null("Obstacle_2") as Sprite2D
	var ghost:Sprite2D=null
	if is_instance_valid(desk) and not reduced_scene_motion:
		ghost=Sprite2D.new();ghost.name="RetreatingDesk";ghost.texture=desk.texture;ghost.scale=desk.scale;ghost.offset=desk.offset;ghost.position=desk.position;ghost.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	close_panel()
	var alcove=world.get_node_or_null("FloorDetails/RememberedAlcove") as Node2D
	if is_instance_valid(ghost):
		objects.add_child(ghost);var motion=ghost.create_tween().set_parallel(true)
		motion.tween_property(ghost,"position",ghost.position+Vector2(-32,-8),.85).set_trans(Tween.TRANS_SINE)
		motion.tween_property(ghost,"modulate:a",0.0,.85)
		motion.chain().tween_callback(ghost.queue_free)
	if is_instance_valid(alcove) and not reduced_scene_motion:
		alcove.modulate.a=.2;alcove.create_tween().tween_property(alcove,"modulate:a",1.0,.85)
	if is_instance_valid(wayfinding):wayfinding.notify_at(foot(Vector2i(14,3)),"A TABLE FOR THREE")
	play_action_effect("field-scan",true)
func make_guest_receiver(mode:String)->Control:
	var tool=preload("res://scripts/LiveObservationInstrument.gd").new()
	tool.name="PhysicalGuestReceiver";tool.position=Vector2(9,33);tool.size=Vector2(462,185);tool.configure(mode,false,true,reduced_scene_motion);layer.add_child(tool)
	tool.exit_requested.connect(close_panel)
	return tool
func show_recording_trial(r:Dictionary):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="RecordingTrial"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.RED,31)
	layer.add_child(label("ROOM 08 / CONTROLLED SIGNAL TEST",Vector2(14,10),Vector2(452,20),13,GOLD))
	var tool=make_guest_receiver("receiver")
	var prompt=label("What does it play when you give it nothing? The plug is disconnected. Start the watch for ten seconds of silence or press the microphone to say TEST COMPLETE.",Vector2(14,222),Vector2(452,30),9,PAPER);prompt.name="ReceiverPrompt";prompt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(prompt)
	tool.readout.connect(func(t):if is_instance_valid(prompt):prompt.text=t)
	var leave=button("STEP BACK",Vector2(366,253),Vector2(100,22),close_panel);layer.add_child(leave)
	tool.operated.connect(func(action):
		if not is_instance_valid(layer) or layer.get_node_or_null("PhysicalGuestReceiver")!=tool:return
		if action=="silence":begin_recording_silence()
		elif action=="phrase":commit_recording_stimulus("phrase"))
func begin_recording_silence():
	if state.g.map!="guest08" or state.recording_status()!="unseen" or not state.nearby("story-guest-eight-screen"):return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="RecordingSilence"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.RED,31)
	layer.add_child(label("ROOM 08 / TEN SECONDS OF SILENCE",Vector2(14,10),Vector2(452,20),13,GOLD))
	make_guest_receiver("silence")
	var prompt=label("No voice. No power. Let the room make the first move.",Vector2(14,220),Vector2(452,18),10,PAPER);prompt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(prompt)
	var count=label("10.0 s",Vector2(14,246),Vector2(85,24),15,GOLD);count.name="SilenceCountdown";layer.add_child(count)
	rect(layer,Vector2(95,256),Vector2(256,8),Color("#3c4d4f"))
	var bar=rect(layer,Vector2(95,256),Vector2(0,8),BureauTheme.STABLE);bar.name="SilenceProgress"
	layer.add_child(button("CANCEL TEST",Vector2(366,253),Vector2(100,22),close_panel))
	var owner=layer
	recording_silence_timer=Timer.new();recording_silence_timer.one_shot=true;recording_silence_timer.wait_time=10.0;owner.add_child(recording_silence_timer)
	recording_silence_timer.timeout.connect(func():
		if is_instance_valid(owner) and layer==owner and modal:commit_recording_stimulus("silence"))
	recording_silence_timer.start()
func update_recording_silence():
	if not is_instance_valid(recording_silence_timer) or not is_instance_valid(layer) or layer.name!="RecordingSilence":return
	var left=recording_silence_timer.time_left
	var count=layer.get_node_or_null("SilenceCountdown") as Label
	var bar=layer.get_node_or_null("SilenceProgress") as ColorRect
	if count:count.text="%.1f s"%left
	if bar:bar.size.x=256.0*clampf(1.0-left/10.0,0,1)
	var tool=layer.get_node_or_null("PhysicalGuestReceiver")
	if tool and not reduced_scene_motion:tool.set_silence_fraction(1.0-left/10.0)
func commit_recording_stimulus(stimulus:String):
	var before=state.g.duplicate(true)
	if not state.start_recording_trial(stimulus):return
	if not state.save_case():
		state.g=before;close_panel();show_panel("OBSERVATION NOT SAVED","No test was filed. The unplugged receiver remains available.",[["RETURN",close_panel]]);return
	var owner=layer
	var tool=owner.get_node_or_null("PhysicalGuestReceiver") if is_instance_valid(owner) else null
	if is_instance_valid(tool) and tool.tactility_receiver:
		await tool.show_accepted_observation()
	if is_instance_valid(owner) and layer==owner:close_panel();refresh_hud()

func field_study_offer(id:String)->bool:
	var d=state.field_phenomenon_details(id)
	if d.is_empty():return false
	if State.DirectExposure.optional_site(str(d.key)):return true
	if d.get("regional",false) and not d.recorded and (not d.get("habitat",false) or d.get("regional_new",false)):return true
	return not d.recorded and not State.DirectExposure.SITES.has(d.key) and not state.g.research.get(d.entity,{}).get("seen",false)
func show_field_reading(id:String,feedback:String=""):
	var d=state.field_phenomenon_details(id)
	if d.is_empty():close_panel();return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="FieldPhenomenon"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.AMBER,34)
	layer.add_child(label("FIELD OBSERVATION  /  "+("RECORD ESTABLISHED" if d.recorded else "NEW LOCAL OBSERVATION" if d.get("regional",false) and state.g.research.get(d.entity,{}).get("seen",false) else "UNCLASSIFIED PHENOMENON"),Vector2(20,17),Vector2(440,21),13,GOLD))
	var art=image(layer,battle_actor_texture(d.entity+"-front"),Vector2(24,45),Vector2(145,135));art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	if not feedback.is_empty():
		if REGIONAL_ARTICULATION.has(str(d.entity)) and not reduced_scene_motion and not audio_suspended:
			regional_inspection_gesture(art,str(d.entity))
		else:FieldPerformance.panel_display(art,str(d.entity),reduced_scene_motion or audio_suspended,kinesis_motion)
	var phenomenon=load("res://scripts/EncounterFieldVisual.gd").new();phenomenon.configure_reading(str(d.entity),str(d.visual),bool(d.recorded),reduced_scene_motion);layer.add_child(phenomenon)
	var partner_art=image(layer,battle_actor_texture(str(state.g.party[int(d.partner_index)].id)+"-front"),Vector2(38,163),Vector2(80,60));partner_art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	layer.add_child(label("FIELD PARTNER",Vector2(28,226),Vector2(138,17),9,BureauTheme.STABLE))
	layer.add_child(label(str(d.name).to_upper() if d.recorded or (d.get("regional",false) and state.g.research.get(d.entity,{}).get("seen",false)) else "VISIBLE BEHAVIOR",Vector2(184,52),Vector2(269,20),12,PAPER))
	var message=label(feedback if feedback!="" else d.reading if d.recorded else d.behavior,Vector2(184,78),Vector2(269,93),11 if d.get("regional",false) else 12,PAPER);message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(message)
	var h=label(("PREPARATION USED / " if d.used else "SAFE OPENING · " if d.get("regional",false) else "FIELD PREPARATION / ")+d.hint if d.recorded else "Observe the phenomenon with your partner to open a direct ritual, or choose ordinary partner combat." if State.DirectExposure.optional_site(str(d.key)) else "Study it with your partner for a safe opening in this encounter, or approach directly." if d.get("regional",false) else "Study its behavior without combat. Your partner can record evidence and may prepare an approach. Or approach directly.",Vector2(184,174),Vector2(269,60),10,GOLD);h.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(h)
	var witness_route=State.DirectExposure.optional_site(str(d.key))
	var record=button("OBSERVE" if witness_route else "OBSERVE WITH PARTNER",Vector2(20,248),Vector2(117 if witness_route else 180,23),func():
		var r=state.read_field_phenomenon(id)
		if r.get("ok",false):state.save_case();play_action_effect("field-scan");play_entity_voice(str(d.entity),"observe");show_field_reading(id,r.message))
	record.name="FieldObserve";record.disabled=d.recorded;layer.add_child(record)
	if witness_route:
		var ritual=button("EXAMINE OBJECT",Vector2(143,248),Vector2(115,23),func():
			var reading=state.field_phenomenon_details(id)
			if not reading.get("direct_ritual",false):return
			var profile=State.DirectExposure.SITES[str(reading.key)]
			handle({"kind":"directExposureOffer","site":reading.key,"message":profile.intro}))
		ritual.name="FieldDirectRitual";ritual.disabled=not d.get("direct_ritual",false)
		ritual.tooltip_text="Compare physical evidence yourself, without partner combat." if not ritual.disabled else "Observe with your partner first to identify a supported relation."
		layer.add_child(ritual)
		layer.add_child(button("PARTNER COMBAT",Vector2(264,248),Vector2(119,23),func():close_panel();handle(state.interact(id))))
		layer.add_child(button("LEAVE",Vector2(389,248),Vector2(69,23),close_panel))
	else:
		layer.add_child(button("APPROACH",Vector2(207,248),Vector2(132,23),func():close_panel();handle(state.interact(id))))
		layer.add_child(button("LEAVE",Vector2(345,248),Vector2(113,23),close_panel))
func partner_action():
	if not running or modal or busy or battle_animating or state.g.battle!=null or state.g.party.is_empty():return
	var trace=state.receiver_trace_details()
	if trace.get("can_act",false):
		queue.clear();wanted_point={};buffered_step=Vector2i.ZERO
		var response=state.advance_receiver_trace()
		if response.get("ok",false):
			state.save_case();play_action_effect("field-scan")
			if is_instance_valid(wayfinding):wayfinding.notify_at(foot(state.position()),["SIGNAL FOUND","SIGNATURE FOUND","SOURCE LOCATED"][int(response.stage)-1])
			if is_instance_valid(partner) and not reduced_scene_motion:
				var home=partner.position;var tm=partner.create_tween();tm.tween_property(partner,"position",foot(trace.target)+Vector2(0,-5),.18);tm.tween_property(partner,"position",home,.18)
			refresh_hud()
		return
	var p:Dictionary=field_context_action().point
	for id in state.traversal_definitions:
		var candidate=state.traversal_details(id)
		if candidate.can_activate:
			queue.clear();wanted_point={};handle(state.interact(str(candidate.point)));return
	if not p.is_empty() and p.kind=="wild" and not state.field_phenomenon_details(str(p.id)).is_empty():
		show_field_reading(str(p.id));return
	if not is_instance_valid(partner):return
	var lead=state.field_companion()
	if lead.is_empty():return
	var nm=str(state.data.entities[lead.id].name)
	play_entity_voice(str(lead.id),"observe")
	if is_instance_valid(wayfinding):wayfinding.notify_at(partner.position,nm.to_upper()+" / "+("ATTENTIVE" if not p.is_empty() else "STAYING CLOSE"))
	if not reduced_scene_motion:
		if FieldPerformance.supports(str(lead.id)):FieldPerformance.cue(partner,str(lead.id),"recognize",world_time)
		else:
			var home=partner.position;var tm=partner.create_tween();tm.tween_property(partner,"position",home+Vector2(0,-4),.12);tm.tween_property(partner,"position",home,.15)
func nearby_field_exit()->Dictionary:
	var fallback={}
	var facing=Vector2i.RIGHT if state.g.dir=="right" else Vector2i.LEFT if state.g.dir=="left" else Vector2i.UP if state.g.dir=="up" else Vector2i.DOWN
	for d in state.map_data().doors:
		var offset=Vector2i(int(d.x),int(d.y))-state.position()
		if abs(offset.x)+abs(offset.y)==1 and state.door_open(d):
			if offset==facing:return d
			if fallback.is_empty():fallback=d
	return fallback
func field_context_action()->Dictionary:
	# A distinct east-side document tray without hijacking ordinary exchange.
	var visitor=state.meridian_visitor_offer()
	if not visitor.is_empty() and not visitor.recorded:
		return {"point":{"id":"meridian-visitor-tray","label":"INSPECT UNISSUED VISITOR RECEIPT","kind":"story"},"exit":{}}

	# Advertise the newly manifested receiver at its real footprint even when
	# the Operations case board is adjacent. Once filed, ordinary context wins.
	var warning=Interference.inspect_event(state)
	if warning.get("id","")=="INT-13":
		var comparison=state.relay_warning_comparison_offer()
		if not comparison.is_empty() and not comparison.recorded:return {"point":{"id":"interference:INT-13","label":"COMPARE INDEPENDENT WARNING","kind":"story"},"exit":{}}
	var facing=Vector2i.RIGHT if state.g.dir=="right" else Vector2i.LEFT if state.g.dir=="left" else Vector2i.UP if state.g.dir=="up" else Vector2i.DOWN
	var point=state.point_at(state.position()+facing)
	if not point.is_empty():return {"point":point,"exit":{}}
	var exit=nearby_field_exit()
	if not exit.is_empty() and Vector2i(int(exit.x),int(exit.y))==state.position()+facing:return {"point":{},"exit":exit}
	point=state.adjacent_point()
	if point.is_empty() and exit.is_empty():
		var incident=Interference.inspect_event(state)
		if not incident.is_empty():point={"id":"interference:"+incident.id,"label":incident.title,"kind":"story"}
		elif MaterialisDamage.near_desk(state):point={"id":"materialis-desk","label":"Damp writing desk","kind":"story"}
		else:
			var changed=CrisisInspection.inspect_near(state)
			if not changed.is_empty():point={"id":"crisis-prop:"+changed.id,"label":changed.title,"kind":"story"}
	return {"point":point,"exit":exit if point.is_empty() else {}}
# A pointer/controller activation of a specific advertised button must not
# silently select a new creature if the field moves between press and release.
# Keyboard E still uses the actual current facing context via use_near().
func clear_field_action_press():
	if is_instance_valid(action_button):action_button.remove_meta("pressed_field_context")
func use_advertised_action():
	if not is_instance_valid(action_button):return
	var advertised:Dictionary=action_button.get_meta("pressed_field_context",action_button.get_meta("advertised_field_context",{}))
	clear_field_action_press()
	if bond_animating or not running or modal or busy or battle_animating or field_transitioning or state.g.battle!=null:return
	if advertised.get("map","")!=str(state.g.map):return
	var id=str(advertised.get("id",""));var exit:Vector2i=advertised.get("exit",Vector2i(-1,-1))
	queue.clear();wanted_point={};buffered_step=Vector2i.ZERO
	if id=="meridian-visitor-tray":
		if not state.meridian_visitor_offer().is_empty():interact_world(id)
		return
	if id=="materialis-desk":
		if MaterialisDamage.near_desk(state):interact_world(id)
		return
	if id.begins_with("crisis-prop:"):
		var changed=CrisisInspection.inspect_near(state)
		if not changed.is_empty() and id=="crisis-prop:"+changed.id:interact_world(id)
		return
	if id.begins_with("interference:"):
		var incident=Interference.inspect_event(state)
		if not incident.is_empty() and id=="interference:"+incident.id:interact_world(id)
		return
	if not id.is_empty() and state.nearby(id):interact_world(id);return
	if exit!=Vector2i(-1,-1):
		var d=state.door_at(exit);var offset=exit-state.position()
		if not d.is_empty() and abs(offset.x)+abs(offset.y)==1 and state.door_open(d):do_step(offset);return
	# A vanished/moved target is not replaced by another action.
	refresh_hud(false)
func use_near():
	if bond_animating:return
	if not running or modal or busy or battle_animating or field_transitioning or state.g.battle!=null:return
	queue.clear();wanted_point={};buffered_step=Vector2i.ZERO
	var context=field_context_action();var p:Dictionary=context.point;var exit:Dictionary=context.exit
	if not p.is_empty():interact_world(str(p.id))
	elif not exit.is_empty():do_step(Vector2i(int(exit.x),int(exit.y))-state.position())
func handle(r:Dictionary):
	if r.is_empty():return
	state.save_case()
	music_context=str(r.get("music_cue",""));music_context_done=false;music_prelude=r.kind=="battle" and music_context in ["rival_theme","rv_hypothesis"]
	if music_context=="ending":play_one_shot("ending")
	elif not music_context.is_empty():
		# Any actual new narrative cue may interrupt a brief return transition.
		if music_one_shot=="return":music_one_shot=""
		refresh_music()
	if r.get("observation",{}).get("id","")=="story-guest-four-card" and state.g.map=="guest04" and not state.flag("resolved") and state.attachment_status()=="unseen":
		if attachment_carry:show_panel("INEZ'S POSTCARD","Return the postcard to its original place, or carry it to the suitcase.",[["RETURN TO DESK",func():change_attachment_carry(false)],["KEEP HOLDING",close_panel]],"guest-postcard")
		else:show_panel("UNSENT POSTCARD",str(r.message)+"\n\nCarry it to the suitcase if you want to test why it keeps returning.",[["CARRY POSTCARD",func():change_attachment_carry(true)],["LEAVE IT",close_panel]],"guest-postcard")
		return
	match r.kind:
		"vestigiaWitness":
			var point=str(r.point);var id=str(r.id);var token=str(r.token)
			show_pages(r.pages,func():
				if not state.personhood_complete(point,id,token):
					show_panel("OBSERVATION NOT SAVED","The place remains available. You can return to it.",[["RETURN",close_panel]])
				else:close_panel())
		"researchPacket":
			if r.ids.has("vestigia-vst-r02"):request_narrative_music("vestigia_memorial")
			present_recovered_folio(r)
		"episodeConclusion":show_episode_record()
		"intersticeExchange":show_reserve()
		"intersticeReturn":request_projection()
		"intersticeHabitat":show_interstice_habitat(str(r.zone))
		"directExposureOffer":
			# Interaction with the physical source opens its live close-up directly.
			# Admission spends no exposure; the player can always step back.
			begin_direct_exposure(str(r.site))
		"directExposure":show_direct_exposure()
		"lastCallRoute":show_live_last_call_route(str(r.mode),str(r.message))
		"lastCallChoice":
			show_scene_choice("MERRIN","merrin",r.message,[["KEEP THE ORIGINAL",func():
				var result=state.finish_last_call("keep");if result.get("ok",false):handle(result)],["LET IT GO QUIET",func():
				var result=state.finish_last_call("erase");if result.get("ok",false):handle(result)],["NOT YET",close_panel]])
		"carrierFieldOffer":
			show_boss_approach("CHANNEL ZERO / PREPARED INTERVENTION",str(r.message),"benediction",[["ISOLATE SIGNAL",show_carrier_field],["FACE CARRIER",func():handle(state.start_carrier_combat())]])
		"astralPuzzle":show_astral_puzzle(str(r.task))
		"darkPuzzle":show_dark_puzzle(str(r.task))
		"tribunalGuardianOffer":
			show_boss_approach("PHANTAXIS / THE UNSEEN ANGLE",str(r.message),"tribunal-guardian",[["STABILIZE REFLECTION",func():show_astral_puzzle("guardian")],["FACE PHANTAXIS",func():handle(state.start_tribunal_battle())]])
		"returnSwitch":show_return_switch(r)
		"returnHeartExit":show_panel("THE HEART / THE DOOR HOME",r.message,[["CROSS HOME",func():commit_return_transition("heart")],["STAY HERE",close_panel]],"return-switch")
		"returnDarkExit":show_panel("PLATFORM THREE / THE REAL EXIT",r.message,[["LET JUNE GO FIRST",func():show_pages(state.humanity_pages("A009"),func():commit_return_transition("dark"))],["WAIT",close_panel]],"dark-platform-exit-lamp")
		"realmLaunch":show_realm_launch(str(r.realm),str(r.message))
		"astralHeart":
			if state.first_astral_rupture():show_panel("THE HEART / THE RETURN SWITCH",r.message,[["RECOVER SWITCH & TICKET",func():finish_realm("astral","return")],["LEAVE",close_panel]],"return-switch")
			elif state.flag("darkFiled"):
				show_panel("THE HEART / JUNE'S TICKET",r.message,[["RECORD THE TRACE",func():finish_realm("astral","return")],["LEAVE",close_panel]],"realm-ticket")
			else:show_panel("JUNE / THE HEART",r.message,[["CALL TO JUNE",func():finish_realm("astral","listen")],["KEEP THE TICKET",func():finish_realm("astral","return")],["LEAVE",close_panel]],"realm-ticket")
		"darkResolution":
			var choices=[]
			if r.can_silence:
				if r.get("prepared",false):choices.append(["ISOLATE ANNOUNCEMENT",func():show_dark_puzzle("intervention")])
				else:choices.append(["CUT THE SPEAKER",func():finish_realm("dark","silence")])
			choices.append(["FACE THE CREATURE",func():finish_realm("dark","confront")])
			choices.append(["LEAVE",close_panel])
			show_panel("JUNE / THE LAST TRAIN",r.message,choices,"realm-platform-speaker")
		"registration":show_registration()
		"receptionClock":show_live_reception_clock(r.message)
		"witnessInterview":show_witness_interview(r)
		"rheaMidpoint":show_pages(r.pages,show_rhea_midpoint_choice)
		"rheaPersonal":show_pages(r.pages,show_rhea_personal_choice)
		"closingChoice":show_pages(r.pages,show_closing_choice)
		"liminalMaraReport":show_pages(r.pages,func():finish_liminal_event("mara"))
		"liminalHook":show_pages(r.pages,func():finish_liminal_event("hook"))
		"chapter2Case":show_alder_case(r)
		"chapter2Result":show_alder_case(state.chapter2_offer(str(r.id)),str(r.message))
		"alderCase":show_alder_case(r)
		"alderResult":show_alder_case(state.alder_offer(str(r.id)),str(r.message))
		"ordinaryHours":show_ordinary_hours_panel(r)
		"ordinaryHoursResult":show_ordinary_hours_panel(state.ordinary_hours_offer(str(r.id)),str(r.message))
		"liminalAstralReturn":show_pages(r.pages,func():finish_liminal_event("astral_return"))
		"liminalDebrief":show_pages(r.pages,func():finish_liminal_event("debrief"))
		"liminalRadio":
			if r.get("threshold_revealed",false):
				refresh_field_objects()
				if not r.pages.is_empty():r.pages[0].sceneAction="room_reveal"
			show_pages(r.pages,func():show_liminal_radio_board(r))
		"liminalFold":show_liminal_fold()
		"liminalLens":show_pages(r.pages,func():finish_liminal_event("lens"))
		"liminalLost":show_pages(r.pages,func():finish_liminal_event("lost"))
		"antechamberChoice":show_live_refuge(r.message)
		"recordingTrial":show_recording_trial(r)
		"attachmentTrial":
			if attachment_carry:show_panel("SUITCASE / OUTER POCKET","Leave the postcard in the outer pocket and step outside. The bus ticket stays where it is.",[["PLACE IT IN THE POCKET",place_carried_postcard],["KEEP HOLDING",close_panel]],"chapter-open-suitcase")
			else:show_panel("SUITCASE / OUTER POCKET","The pocket has room for the postcard. Return to Inez's writing desk and carry it here if you want to test the room.",[["RETURN TO FIELD",close_panel]],"chapter-open-suitcase")
		"orientationResponse":show_orientation_response(r)
		"orientationDebrief":show_orientation_debrief()
		"deadAirChoice":
			show_scene_choice("LENA","lena",r.message,[["END THE LOOP",func():finish_dead_air("grounded")],["KEEP ONE COPY",func():finish_dead_air("sealed")],["NOT YET",close_panel]])
		"rheaCaseChoice":
			show_scene_choice("RHEA","rhea",r.message,[["RETURN PRIVATELY",func():finish_rhea_case("private")],["AUTHORIZE SEALED COPY",func():finish_rhea_case("sealed")],["NOT YET",close_panel]])
		"traversal":show_traversal(str(r.id))
		"rivalRematch":
			show_panel("AGENT RHEA / FOLLOW-UP EVALUATION",r.message,[["BEGIN REMATCH",func():
				if state.begin_rival_rematch():state.save_case();show_battle()],["NOT YET",close_panel]],"map-rhea")
		"starter":
			show_compatibility_dossier(str(r.entity))
		"battle":
			if not r.get("pages",[]).is_empty():show_pages(r.pages,show_committed_battle)
			else:show_committed_battle()
		"relayTune":
			var choices=[["TURN COUPLED",func():turn_dial(r.id,false)]]
			if not state.relay_assist().is_empty():choices.append(["PARTNER ISOLATE",func():turn_dial(r.id,true)])
			choices.append(["RETURN",close_panel])
			show_panel("ARRAY 06 / PHASE",r.message,choices)
		"witnessChoice":
			show_scene_choice("NOOR","occupant","Mara helped all three of us. Please tell her we’re safe. You can give her our private message or leave an anonymous note.",[["PRIVATE MESSAGE",func():choose_witness("private")],["ANONYMOUS NOTE",func():choose_witness("anonymous")],["RETURN",close_panel]])
		"annexChoice":show_panel("WITNESS RECORD",r.message,[["FILE ANONYMOUSLY",func():choose_annex("file")],["SEAL FOR WITNESSES",func():choose_annex("protect")],["RETURN",close_panel]],"annex-record")
		"resolve":
			if not r.get("pages",[]).is_empty():show_pages(r.pages,func():show_resolution(r))
			else:show_resolution(r)
		_:
			if not r.get("pages",[]).is_empty():show_pages(r.pages,finish_attendance_incident if r.get("attendance_followup",false) else close_panel)
			elif r.has("observation"):
				if r.get("episode_review",false):show_panel(r.observation.title,str(r.message),[["REVIEW EPILOGUE",begin_episode_conclusion],["CONTINUE",close_panel]],r.observation.asset)
				elif r.has("artifact_use"):
					var found=state.artifact_details(str(r.artifact_use))
					show_panel(r.observation.title,str(r.message),[[found.consult_label,func():consult_artifact(found.id,close_panel)],[ "CONTINUE",close_panel]],r.observation.asset)
				elif r.observation.get("id","")=="call":show_attendance_phone(r)
				elif r.has("artifact"):
					show_panel(r.observation.title,str(r.message),[["EXAMINE OBJECT",func():show_artifact_ritual(str(r.artifact))],["CONTINUE",close_panel]],r.observation.asset)
				elif r.get("correlation",false):
					show_panel(r.observation.title,str(r.message),[["OPEN CASE 00-09",func():correlation_selected="";show_correlation()],["CONTINUE",close_panel]],r.observation.asset)
					var open=layer.get_children().filter(func(n):return n is Button and n.text=="OPEN CASE 00-09")
					if not open.is_empty():open[0].name="OpenCorrelation"
				else:show_panel(r.observation.title,str(r.message),[["CONTINUE",close_panel]],r.observation.asset)
			elif r.has("artifact_visual"):show_panel("FIELD RECORD",str(r.message),[["CONTINUE",close_panel]],r.artifact_visual)
			elif r.has("theory"):
				var choices=[["OPEN CASE BOARD",func():show_case_theory(str(r.theory))]]
				if r.has("artifact_use"):
					var artifact=state.artifact_details(str(r.artifact_use))
					choices.append([artifact.consult_label,func():consult_artifact(artifact.id,close_panel)])
				choices.append(["RETURN TO FIELD",close_panel])
				if r.get("threshold_revealed",false) and is_instance_valid(world):
					refresh_field_objects()
					if not is_instance_valid(scene_director):
						scene_director=SceneDirector.new();world.add_child(scene_director);scene_director.configure(camera,world.get_node("Objects"),reduced_scene_motion)
					scene_director.play("room_reveal")
				show_panel("CASE 00-13 / THE MISSING ROOM",str(r.message),choices)
			elif r.has("artifact_use"):
				var artifact=state.artifact_details(str(r.artifact_use))
				show_panel("ALTERED ITEM / RESONANCE AVAILABLE",str(r.message),[[artifact.consult_label,func():consult_artifact(artifact.id,close_panel)],["CONTINUE",close_panel]])
			else:show_panel("FIELD RECORD",str(r.get("message","")),[["CONTINUE",close_panel]])
	refresh_hud()
func show_liminal_fold(feedback:String="",draft:Array=[]):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="LiminalFold"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.AMBER,31)
	layer.add_child(label("THE FOLD / ALIGN THE RELATION",Vector2(14,10),Vector2(450,20),14,GOLD))
	var surface=preload("res://scripts/LiveAstralFold.gd").new()
	surface.name="LiveAstralFold";surface.position=Vector2(10,32);surface.size=Vector2(460,207);surface.configure(draft,reduced_scene_motion);layer.add_child(surface)
	surface.verified.connect(func(i,rotations):
		if is_instance_valid(layer) and layer.get_node_or_null("LiveAstralFold")==surface:commit_liminal_fold(i,rotations))
	surface.exit_requested.connect(close_panel)
	var message=feedback if not feedback.is_empty() else "Turn the two stone planes until the gold marks face one another. Press the independent lens to test the crossing."
	var cue=label(message,Vector2(14,243),Vector2(345,37),9,PAPER);cue.name="FoldWitnessText";cue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(cue)
	surface.draft_changed.connect(func():if is_instance_valid(cue):cue.text="Turn the two stone planes until the gold marks face one another. Press the independent lens to test the crossing.")
	var leave=button("STEP BACK",Vector2(366,252),Vector2(100,23),close_panel);leave.name="FoldPhysicalExit";layer.add_child(leave)
func commit_liminal_fold(i:int,draft:Array=[]):
	var snapshot=state.g.duplicate(true);var r=state.align_liminal_fold(i)
	if not r.get("ok",false):
		show_liminal_fold(str(r.get("message","The gold marks do not align.")),draft)
		return
	if not state.save_case():
		state.g=snapshot;show_liminal_fold("The bridge was not committed. The previous relation is intact.",draft);return
	# The native bridge is now saved; the original INCARNATION film actually
	# shows the architecture folding. Skip and reduced motion never undo it.
	close_panel();draw_traversal_field("astral-fold");busy=true;modal=true
	await play_story_film_wait("astral-fold")
	busy=false;modal=false;refresh_hud();handle(r)
func show_lost_property_choice_reveal():
	if state.g.map!="dark_lost_property" or not state.g.liminalChapter.get("lost",false):return
	var after=PhysicalProps.inspection_texture("lost-property-bag",state)
	var original_path="res://assets/world/dressing/dark-june-satchel-tape.png"
	if after==null or not ResourceLoader.exists(original_path):return
	var before=load(original_path) as Texture2D
	if before==null:return
	# The final beat is visual and read-only. The canonical acknowledgment
	# was already saved; cancelling or reduced motion cannot reverse it.
	modal=true;queue.clear();new_layer();layer.name="LostPropertyChoiceReveal"
	var token=layer
	rect(token,Vector2(102,24),Vector2(276,170),Color("#171b1af2"))
	rect(token,Vector2(102,24),Vector2(276,1),Color("#b6a179"))
	var reclaimed=image(token,after,Vector2(117,30),Vector2(246,137));reclaimed.name="ReclaimedSatchel";reclaimed.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var prior=image(token,before,Vector2(117,30),Vector2(246,137));prior.name="BeforeTapeRemoval";prior.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	token.add_child(label("June takes the tape.",Vector2(114,171),Vector2(252,18),11,PAPER))
	if reduced_scene_motion:prior.hide()
	else:
		var reveal=prior.create_tween();reveal.tween_interval(.18);reveal.tween_property(prior,"modulate:a",0.0,.56).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(.45 if reduced_scene_motion else 1.15).timeout
	if is_instance_valid(token) and token==layer:close_panel()
func finish_liminal_event(event:String):
	var snapshot=state.g.duplicate(true);var from_map=state.g.map
	if not state.acknowledge_liminal(event):close_panel();return
	if not state.save_case():
		state.g=snapshot;show_panel("RECORD NOT SAVED","The chapter was not advanced. Please try again.",[["RETURN",close_panel]]);return
	close_panel()
	if from_map!=state.g.map:
		transition_return_scene("EPISODE ZERO / GEOMETRY WITHOUT MATTER",{"kind":"dialogue","pages":[{"speaker":"UNKNOWN VOICE","role":"","text":"You arrived by a route that was not made for you."},{"speaker":"RHEA / COMMS","role":"rhea","text":"If you can hear me, stay near something that doesn't move."}],"message":"Establish the landing anchors."},Color("#e0dccb"),"astral");return
	refresh_hud()
	if event in ["mara","lens","lost"]:
		if is_instance_valid(wayfinding):wayfinding.notify_at(foot(state.position()),{"mara":"ALL THREE ARE SAFE","lens":"TRACE VERIFIED","lost":"INVENTORY CORRECTED"}[event])
		if event=="lost":await show_lost_property_choice_reveal()
		return
	if event=="debrief" and state.causal_return():
		# The printer is a diegetic next objective, not another chapter confirmation menu.
		show_pages([{"speaker":"ADRIAN MERCER","role":"officer","expression":"focused","text":"That’s everything I need. Go get some rest."},{"speaker":"RHEA","role":"rhea","expression":"concern","text":"Hang on. The printer just started again. Is that your name on the return entry?"}],close_panel);return
	var titles={"hook":"EPISODE ZERO / GEOMETRY WITHOUT MATTER","astral_return":"EPISODE ZERO / THE RETURN SWITCH" if state.causal_return() else "EPISODE ZERO / THE LAST DEPARTURE","debrief":"EPISODE ZERO / THE RETURN"}
	var body={"hook":"Case 00-13 is filed. The surviving pulse leads to Bureau Expeditions, north of Operations.","astral_return":"Examine the switch at the bench and test the lamp." if state.causal_return() else "The 11:17 ticket supplies an address. The Dark Place array is ready.","debrief":"June is home. The guests are safe. Inspect the case board for the unexpected return entry." if state.causal_return() else "June is home. The guests are safe. The source of the signal remains unknown."}
	show_panel(titles[event],body[event],[["CONTINUE",close_panel]],"return-switch" if event=="astral_return" and state.causal_return() else "realm-ticket" if event!="debrief" else "map-june")
func transition_return_scene(title_text:String,r:Dictionary,curtain_color:Color,arrival:String=""):
	# The State transaction and saved checkpoint already own the destination.
	queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;music_context="";music_one_shot=""
	modal=true;busy=true;field_transitioning=true
	if shown_map=="motel" and not reduced_scene_motion and is_instance_valid(world):
		var radio=world.get_node_or_null("Objects/Point_return-radio") as Sprite2D
		var white=ColorRect.new();white.color=curtain_color;white.size=Vector2(480,288);white.mouse_filter=Control.MOUSE_FILTER_IGNORE;white.modulate.a=0.0;screen.add_child(white)
		var rupture=white.create_tween().set_parallel(true);rupture.tween_property(white,"modulate:a",1.0,.65)
		if is_instance_valid(radio):rupture.tween_property(radio,"position:y",radio.position.y-15,.50);rupture.tween_property(radio,"rotation",.22,.50)
		await rupture.finished;white.queue_free()
	var threshold_view:TextureRect=null
	if arrival=="dark" and shown_map=="lab" and not reduced_scene_motion:
		threshold_view=Manifestation.portal_card(screen,Vector2(87,0),Vector2(306,288),false)
		if is_instance_valid(threshold_view):await get_tree().create_timer(.90).timeout
	if not arrival.is_empty() and arrival!="home":
		# Refresh against the already saved destination for its real cue;
		# the supplied film contains no fixed protagonist or invented outcome.
		refresh_music()
		await play_story_film_wait(arrival)
	if is_instance_valid(threshold_view):threshold_view.queue_free()
	load_map();refresh_hud()
	var curtain=ColorRect.new();curtain.name="ReturnSpineTransition";curtain.color=curtain_color;curtain.size=Vector2(480,288);curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE;screen.add_child(curtain)
	if not reduced_scene_motion:
		var fade=Parallax.doorway(curtain,false);await fade.finished
	curtain.queue_free();busy=false;field_transitioning=false
	if arrival=="home":
		request_narrative_music("vestigia_june")
		show_pages(r.pages,complete_home_arrival);return
	var arrival_line="The radio is gone. Under your boots, the stone is still moving." if arrival=="astral" else "The lamp goes dark. Somewhere ahead, a station bell rings." if arrival=="dark" else "The familiar laboratory lights return. Someone is waiting at the bench." if state.g.map=="lab" else "The passage settles. You know the way from here."
	show_panel(title_text,arrival_line,[["CONTINUE",func():handle(r)]],"return-switch" if state.g.returnSpine.returned else "liminal-fold")
func show_carrier_field(feedback:String=""):
	var d=state.carrier_field_details()
	if d.is_empty():close_panel();return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="CarrierField"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.AMBER,31)
	layer.add_child(label("CHANNEL ZERO / SEPARATE THE CARRIER  ·  "+str(int(d.stage)+1)+"/3",Vector2(14,10),Vector2(452,20),13,GOLD))
	var bench=preload("res://scripts/LiveCarrierWorkbench.gd").new()
	bench.name="PhysicalCarrier";bench.position=Vector2(9,33);bench.size=Vector2(462,191);bench.configure(int(d.stage),reduced_scene_motion);layer.add_child(bench)
	var clue=label(bench.INSTRUCTIONS[int(d.stage)],Vector2(14,225),Vector2(452,24),9,PAPER)
	clue.name="CarrierEvidence";clue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(clue)
	var line=label(feedback if not feedback.is_empty() else "Observe the objects. Make a physical intervention.",Vector2(14,251),Vector2(345,27),8,GOLD)
	line.name="CarrierFindingText";line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(line)
	bench.operated.connect(func(choice):
		if is_instance_valid(layer) and layer.get_node_or_null("PhysicalCarrier")==bench:commit_carrier_field(choice))
	bench.exit_requested.connect(close_panel)
	var leave=button("STEP BACK",Vector2(367,253),Vector2(99,22),close_panel);leave.name="PhysicalCarrierExit";layer.add_child(leave)
func commit_carrier_field(choice:String):
	var snapshot=state.g.duplicate(true);var r=state.carrier_field_action(choice)
	if not r.get("ok",false):show_carrier_field(str(r.get("message","The field reading is not available.")));return
	if not state.save_case():state.g=snapshot;show_carrier_field("Record not saved. No action committed.");return
	if not r.complete:show_carrier_field(r.message);return
	close_panel();refresh_field_objects();refresh_hud();handle(r)
func show_live_last_call_route(kind:String,context:String=""):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="LiveLastCallRoute"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.AMBER,31)
	layer.add_child(label("THE LAST CALL / "+("GROUND LINE" if kind=="ground" else "REFLECTED CROSSING"),Vector2(14,10),Vector2(452,20),13,GOLD))
	var tool=preload("res://scripts/LiveLastCallCrossing.gd").new();tool.name="PhysicalLastCall";tool.position=Vector2(9,33);tool.size=Vector2(462,199);tool.configure(kind);layer.add_child(tool)
	var clue=label(context,Vector2(14,233),Vector2(452,24),9,PAPER);clue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(clue)
	var cue=label("Seat the clip on the existing ground connection." if kind=="ground" else "Turn the receiver toward the reflected line.",Vector2(14,258),Vector2(345,23),8,GOLD);cue.name="LastCallReadout";cue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(cue)
	tool.cue_changed.connect(func(text):if is_instance_valid(cue):cue.text=text)
	tool.dismissed.connect(close_panel)
	tool.operated.connect(func(choice):
		if not is_instance_valid(layer) or layer.get_node_or_null("PhysicalLastCall")!=tool:return
		var before=state.g.duplicate(true);var result=state.choose_last_call_route(choice)
		if not result.get("ok",false):
			show_live_last_call_route(kind,"The crossing cannot be established from here.");return
		if not state.save_case():
			state.g=before;show_live_last_call_route(kind,"Record not saved. The line remains unchanged.");return
		refresh_field_objects();handle(result))
	var leave=button("STEP BACK",Vector2(366,254),Vector2(100,23),close_panel);leave.name="LastCallRouteExit";layer.add_child(leave)
func show_live_route_instrument(kind:String,d:Dictionary,feedback:String="",draft:Array=[]):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="LiveRouteInstrument"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.AMBER,31)
	layer.add_child(label(str(d.title),Vector2(14,10),Vector2(452,20),13,GOLD))
	var instrument=preload("res://scripts/LiveRouteInstrument.gd").new()
	instrument.name="PhysicalRoute";instrument.position=Vector2(9,33);instrument.size=Vector2(462,201);instrument.configure(kind,draft,reduced_scene_motion);layer.add_child(instrument)
	var cue=label(feedback if not feedback.is_empty() else instrument.CUES[kind],Vector2(14,238),Vector2(345,40),9,PAPER);cue.name="PhysicalRouteWitness";cue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(cue)
	instrument.draft_changed.connect(func(t):if is_instance_valid(cue):cue.text=t)
	instrument.operated.connect(func(choice,local_draft):
		if not is_instance_valid(layer) or layer.get_node_or_null("PhysicalRoute")!=instrument:return
		if kind in ["archive","gallery","tribunal"]:commit_astral_puzzle(kind,choice,local_draft)
		else:commit_dark_puzzle(kind,choice,local_draft))
	instrument.exit_requested.connect(close_panel)
	var leave=button("STEP BACK",Vector2(366,252),Vector2(100,23),close_panel);leave.name="PhysicalRouteExit";layer.add_child(leave)
	refresh_music()
func show_astral_puzzle(kind:String,feedback:String="",draft:Array=[]):
	var d=state.astral_puzzle_details(kind)
	if d.is_empty():close_panel();return
	if kind in ["archive","gallery","tribunal"]:
		show_live_route_instrument(kind,d,feedback,draft);return
	if kind!="guardian":return
	show_live_phantaxis_puzzle(d,feedback,draft)
func show_live_phantaxis_puzzle(d:Dictionary,feedback:String="",draft:Array=[]):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="AstralPuzzle"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.AMBER,31)
	var phase=int(state.g.astralTopology.guardian_steps.size())
	layer.add_child(label("PHANTAXIS / INDEPENDENT WITNESSES",Vector2(14,10),Vector2(452,20),13,GOLD))
	if phase==0:
		var w=preload("res://scripts/LivePhantaxisOptics.gd").new()
		w.name="LivePhantaxisOptics";w.position=Vector2(9,33);w.size=Vector2(462,201);w.configure(draft,reduced_scene_motion);layer.add_child(w)
		var cue=label(feedback if not feedback.is_empty() else w.CUE,Vector2(14,238),Vector2(345,40),9,PAPER);cue.name="PhantaxisWitnessReadout";cue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(cue)
		w.reading_changed.connect(func(t):if is_instance_valid(cue):cue.text=t)
		w.operated.connect(func(choice,local_draft):if is_instance_valid(layer) and layer.get_node_or_null("LivePhantaxisOptics")==w:commit_astral_puzzle("guardian",choice,local_draft))
		w.exit_requested.connect(close_panel)
	else:
		var w=preload("res://scripts/LiveRouteInstrument.gd").new()
		w.name="PhysicalGuardianRecords";w.position=Vector2(9,33);w.size=Vector2(462,201);w.configure("tribunal",draft,reduced_scene_motion);layer.add_child(w)
		var cue=label(feedback if not feedback.is_empty() else "Seat both independent position marks. Do not erase either address as the aperture closes. Press the witness lens.",Vector2(14,238),Vector2(345,40),9,PAPER);cue.name="PhantaxisWitnessReadout";cue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(cue)
		w.draft_changed.connect(func(t):if is_instance_valid(cue):cue.text=t)
		w.operated.connect(func(choice,local_draft):if is_instance_valid(layer) and layer.get_node_or_null("PhysicalGuardianRecords")==w:commit_astral_puzzle("guardian","relation" if choice=="both" else "erase",local_draft))
		w.exit_requested.connect(close_panel)
	var leave=button("STEP BACK",Vector2(366,252),Vector2(100,23),close_panel);leave.name="PhysicalGuardianExit";layer.add_child(leave)
	refresh_music()
func commit_astral_puzzle(kind:String,choice:String,draft:Array=[]):
	var snapshot=state.g.duplicate(true);var r=state.astral_puzzle_action(kind,choice)
	if not r.get("ok",false):play_coherence_sound("file_reject","",true);show_astral_puzzle(kind,str(r.get("message","The observation is not available.")),draft);return
	if not state.save_case():state.g=snapshot;show_astral_puzzle(kind,"Record not saved. No action committed.",draft);return
	if not r.complete:play_coherence_sound("alignment","field-scan",true);show_astral_puzzle(kind,r.message);return
	play_coherence_sound("anomaly_resolve","field-scan");close_panel()
	if r.get("bridge",false):
		draw_astral_topology_field(true);busy=true;await get_tree().create_timer(.64 if not reduced_scene_motion else .01).timeout;busy=false
	if kind=="guardian":await present_phantaxis_withdrawal()
	refresh_field_objects();refresh_hud();handle(r)
func show_dark_puzzle(kind:String,feedback:String="",draft:Array=[]):
	var d=state.dark_puzzle_details(kind)
	if d.is_empty():close_panel();return
	if kind in ["circuit","intervention"]:
		show_live_dark_circuit(kind,d,feedback);return
	if kind in ["switch","lamp"]:show_live_route_instrument(kind,d,feedback,draft)
func show_live_dark_circuit(kind:String,d:Dictionary,feedback:String=""):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="DarkCircuit"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.AMBER,31)
	layer.add_child(label(str(d.title),Vector2(14,10),Vector2(454,20),13,GOLD))
	var phase=int(state.g.darkTopology.circuit.size()) if kind=="circuit" else int(state.g.darkTopology.intervention.size())
	var b=preload("res://scripts/LiveCircuitWorkbench.gd").new()
	b.name="LiveCircuitWorkbench";b.position=Vector2(9,33);b.size=Vector2(462,199);b.configure(kind,phase,reduced_scene_motion);layer.add_child(b)
	b.operated.connect(func(choice):if is_instance_valid(layer) and layer.get_node_or_null("LiveCircuitWorkbench")==b:commit_dark_puzzle(kind,choice))
	b.exit_requested.connect(close_panel)
	var cue=str(d.prompt)
	if phase==0:cue="Amber ANNOUNCE feeds the horn. White EXIT has a separate battery. Isolate the correct physical feed."
	else:cue="The horn is quiet. Press the independent white EXIT test; never cut its separate power."
	var read=label(cue,Vector2(14,234),Vector2(452,23),8,PAPER);read.name="PhysicalCircuitWitness";read.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(read)
	var short_feedback=feedback
	if phase>0 and feedback.begins_with("Amber ANNOUNCE is isolated"):short_feedback="ANNOUNCE isolated. EXIT remains independently lit."
	if phase>0 and feedback.begins_with("The horn has gone quiet"):short_feedback="ANNOUNCE is quiet. The independent EXIT is lit."
	var status=label(short_feedback,Vector2(14,258),Vector2(345,22),8,Color("#b8c2cc"));status.name="PhysicalCircuitResult";status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(status)
	var leave=button("STEP BACK",Vector2(366,252),Vector2(100,23),close_panel);leave.name="PhysicalCircuitExit";layer.add_child(leave)
	refresh_music()
func commit_dark_puzzle(kind:String,choice:String,draft:Array=[]):
	var snapshot=state.g.duplicate(true);var r=state.dark_puzzle_action(kind,choice)
	if not r.get("ok",false):play_coherence_sound("file_reject","",true);show_dark_puzzle(kind,str(r.get("message","The observation is not available.")),draft);return
	if not state.save_case():state.g=snapshot;show_dark_puzzle(kind,"Record not saved. No action committed.",draft);return
	if not r.complete:play_coherence_sound("alignment","field-scan",true);refresh_field_objects();show_dark_puzzle(kind,r.message);return
	play_coherence_sound("anomaly_resolve","field-scan");close_panel()
	if r.get("bridge",false):
		draw_dark_topology_field(true);busy=true;await get_tree().create_timer(.66 if not reduced_scene_motion else .01).timeout;busy=false
	refresh_field_objects();refresh_hud();handle(r)
func show_return_switch(r:Dictionary):
	var stage=str(r.get("stage",""))
	if stage not in ["test","socket","prepare"]:return
	modal=true;queue.clear();wanted_point={};panel_done=Callable();page_queue.clear()
	if is_instance_valid(layer):layer.get_parent().remove_child(layer);layer.queue_free();layer=null
	new_layer();layer.name="ReturnSwitchExamination"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),Color("#a88c59"),31)
	layer.add_child(label("AI-0004 / RETURN SWITCH",Vector2(14,10),Vector2(340,20),14,GOLD))
	layer.add_child(label({"test":"INDEPENDENT TEST","socket":"ADDRESS & SOCKET","prepare":"RETURN TETHER"}[stage],Vector2(348,13),Vector2(119,18),8,PAPER))
	var prompt={"test":"Throw the recovered switch. Observe the reflection and the independent lamp.","socket":"Seat the recovered switch and slide June’s Platform Three, 11:17 ticket into the reader.","prepare":"Inspect the return reflection and test the independent lamp. Both relations must be verified."}[stage]
	var readout=label(prompt,Vector2(13,244),Vector2(346,35),9,PAPER);readout.name="ExaminationReadout";readout.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(readout)
	var surface=preload("res://scripts/LiveReturnExamination.gd").new()
	surface.name="LiveReturnExamination";surface.position=Vector2(10,33);surface.size=Vector2(460,207);surface.configure_phase(r,reduced_scene_motion);layer.add_child(surface)
	surface.witness_changed.connect(func(t):if is_instance_valid(readout):readout.text=t)
	surface.operated.connect(func(action):
		if is_instance_valid(layer) and layer.get_node_or_null("LiveReturnExamination")==surface:commit_switch_action(action))
	surface.exit_requested.connect(close_panel)
	var leave=button("STEP BACK",Vector2(366,252),Vector2(100,23),close_panel);leave.name="ReturnExaminationExit";layer.add_child(leave)
	refresh_music()
func commit_switch_action(action:String):
	var snapshot=state.g.duplicate(true);var r=state.return_switch_action(action)
	if not r.get("ok",false):return
	if not state.save_case():state.g=snapshot;show_panel("RECORD NOT SAVED","Nothing was committed.",[["RETURN",close_panel]]);return
	close_panel();refresh_hud()
	var switch=world.get_node_or_null("Objects/Point_return-switch") as Sprite2D if is_instance_valid(world) else null
	Parallax.align(switch,reduced_scene_motion);handle(r)
func commit_return_transition(method:String):
	var snapshot=state.g.duplicate(true)
	var r=state.return_from_heart() if method=="heart" else state.leave_dark_with_june()
	if not r.get("ok",false):return
	if not state.save_case():state.g=snapshot;show_panel("RECORD NOT SAVED","The transition was not committed.",[["RETURN",close_panel]]);return
	close_panel();transition_return_scene("THE DIRECTORATE / RECOVERY" if method=="heart" else "THE DIRECTORATE / REUNION",r,Color("#151c20"),"home" if method!="heart" else "")
func complete_home_arrival():
	# The native reunion remains the authoritative interaction; this only stages it.
	if state.flag("darkReunited"):close_panel();return
	var snapshot=state.g.duplicate(true);var reunion=state.interact("return-june")
	if reunion.is_empty():close_panel();return
	if not state.save_case():
		state.g=snapshot;show_panel("REUNION NOT SAVED","June is safe. Speak to her beside the desk to retry the reunion.",[["RETURN",close_panel]]);return
	refresh_hud(false)
	show_pages(reunion.pages,close_panel)
func show_live_tactility_radio():
	if not state.causal_return() or state.g.map!="motel" or not state.point_available("return-radio") or not state.nearby("return-radio") or state.direct_exposure_active() or state.g.battle!=null:close_panel();return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="TactilityReturnRadio"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.AMBER,31)
	layer.add_child(label("TWELVE PINES / RETURN RADIO",Vector2(14,10),Vector2(452,20),13,GOLD))
	var work=preload("res://scripts/LiveReturnRadio.gd").new();work.name="PhysicalReturnRadio";work.position=Vector2(9,33);work.size=Vector2(462,186);work.configure(reduced_scene_motion);layer.add_child(work)
	if not work.ready_model:
		close_panel();commit_tactility_radio();return
	var clue=label("The needle moves between stations. Turn the receive knob to hear the transmission.",Vector2(14,222),Vector2(452,24),10,PAPER);clue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(clue)
	work.operated.connect(func():if is_instance_valid(layer) and layer.get_node_or_null("PhysicalReturnRadio")==work:commit_tactility_radio())
	work.exit_requested.connect(close_panel)
	layer.add_child(button("STEP BACK",Vector2(366,253),Vector2(100,22),close_panel))
func commit_tactility_radio():
	var before=state.g.duplicate(true);var r=state.interact("return-radio")
	if r.is_empty():close_panel();return
	if not state.save_case():
		state.g=before;show_panel("RADIO RECORD NOT SAVED","Nothing has been filed. You can retry the receiver.",[["RETURN",close_panel]]);return
	handle(r)
func show_liminal_radio_board(r:Dictionary):
	refresh_field_objects()
	var choices=[["OPEN CASE BOARD",func():show_case_theory(str(r.theory))]]
	if r.has("artifact_use"):
		var artifact=state.artifact_details(str(r.artifact_use))
		choices.append([artifact.consult_label,func():consult_artifact(artifact.id,close_panel)])
	choices.append(["RETURN TO FIELD",close_panel])
	show_panel("CASE 00-13 / THE MISSING ROOM","Room XIII is now visible at the east end of the corridor. The three other rooms contain optional leads.",choices,"liminal-evidence")
func show_live_reception_clock(context:String=""):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="LiveReceptionClock"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.AMBER,31)
	layer.add_child(label("RECEPTION / THE STOPPED CLOCK",Vector2(14,10),Vector2(452,20),13,GOLD))
	var work=preload("res://scripts/LiveReceptionClock.gd").new()
	work.name="PhysicalReceptionClock";work.position=Vector2(9,33);work.size=Vector2(462,199);work.configure(reduced_scene_motion,effects_volume_db);layer.add_child(work)
	var clue=label(context,Vector2(14,233),Vector2(452,24),9,PAPER);clue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(clue)
	var cue=label("Hold the clock face to listen, or drag June’s card into the felt tray.",Vector2(14,258),Vector2(345,23),8,GOLD);cue.name="ReceptionClockReadout";cue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(cue)
	work.cue_changed.connect(func(text):if is_instance_valid(cue):cue.text=text)
	work.operated.connect(func(choice):if is_instance_valid(layer) and layer.get_node_or_null("PhysicalReceptionClock")==work:commit_reception_clock(choice))
	work.dismissed.connect(close_panel)
	var leave=button("STEP BACK",Vector2(366,254),Vector2(100,23),close_panel);leave.name="ReceptionClockExit";layer.add_child(leave)
func commit_reception_clock(choice:String):
	var before=state.g.duplicate(true)
	var r=state.choose_reception_clock(choice)
	if r.get("ok",false):
		if not state.save_case():
			state.g=before;show_live_reception_clock("Record not saved. The clock remains unclassified.");return
		if choice=="listen":handle(r)
		else:close_panel();refresh_hud()
	else:close_panel()
func show_witness_interview(d:Dictionary):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="WitnessInterview"
	# An intimate scene-level conversation, not another full-screen administrative form.
	rect(layer,Vector2(8,159),Vector2(464,123),Color("#141e24f5"));rect(layer,Vector2(8,159),Vector2(464,1),GOLD)
	var face=speaker_portrait(str(d.role))
	if face!=null:image(layer,face,Vector2(12,161),Vector2(100,89),true)
	else:image(layer,texture("map-"+str(d.role)),Vector2(26,173),Vector2(77,72))
	layer.add_child(label(str(d.name).to_upper()+" / WITNESS",Vector2(120,163),Vector2(340,17),13,GOLD))
	var l=label(str(d.prompt),Vector2(120,183),Vector2(340,38),12,PAPER);l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(l)
	var idx=0
	for key in d.topics:
		var topic=str(key);var info=d.topics[key]
		var option=button(str(info.label)+( " [OK]" if info.recorded else ""),Vector2(120+idx*171,227),Vector2(166,27),func():
			var result=state.commit_witness_interview(str(d.id),topic)
			if not result.is_empty():state.save_case();show_pages(result.pages,close_panel))
		option.name="WitnessTopic_"+topic;layer.add_child(option);idx+=1
	layer.add_child(button("LEAVE",Vector2(14,254),Vector2(98,22),close_panel))
	layer.add_child(label("Statement recorded only with the witness's own words.",Vector2(121,259),Vector2(336,17),10,BureauTheme.STEEL))
func show_rhea_personal_choice():
	if state.g.rheaMotivation!=null:close_panel();return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="RheaPersonalChoice"
	# The conversation remains anchored to the live scene instead of becoming a character sheet.
	rect(layer,Vector2(8,79),Vector2(464,201),Color("#151f24fa"));rect(layer,Vector2(8,79),Vector2(464,2),GOLD)
	var face=speaker_portrait("rhea");if face!=null:image(layer,face,Vector2(14,86),Vector2(132,132),true)
	layer.add_child(label("RHEA / AFTER THE EVALUATION",Vector2(157,88),Vector2(302,16),11,GOLD))
	layer.add_child(label("What brought you here?",Vector2(157,108),Vector2(302,17),12,PAPER))
	var i=0
	for id in state.rhea_personal_definition.choices:
		var key=str(id);var row=state.rhea_personal_definition.choices[key]
		var option=button(row.label,Vector2(156,130+i*25),Vector2(300,23),func():
			var r=state.resolve_rhea_motivation(key)
			if r.get("ok",false):state.save_case();handle(r))
		layer.add_child(option);i+=1
	layer.add_child(button("NOT NOW",Vector2(18,247),Vector2(124,24),close_panel))
func show_rhea_midpoint_choice():
	if state.g.midpointChoice!=null:close_panel();return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="RheaMidpointChoice"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),Color("#b45142"),34)
	var portrait=image(layer,speaker_portrait("rhea"),Vector2(19,57),Vector2(129,171),true);portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	layer.add_child(label("FIELD DECISION  /  TWELVE PINES",Vector2(19,15),Vector2(439,20),14,GOLD))
	layer.add_child(label("RHEA IS WAITING FOR YOUR JUDGMENT.",Vector2(159,52),Vector2(296,16),10,PAPER))
	var i=0
	for id in ["secure","understand","uncertain"]:
		var row=state.midpoint_definition.choices[id];var y=77+i*58
		var option=button(row.label,Vector2(160,y),Vector2(295,24),func():
			var r=state.resolve_rhea_midpoint(id)
			if r.get("ok",false):state.save_case();handle(r))
		layer.add_child(option)
		var detail=label(row.description,Vector2(160,y+26),Vector2(295,26),10,PAPER);detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(detail);i+=1
	layer.add_child(button("THINK ABOUT IT",Vector2(19,253),Vector2(437,22),close_panel))
func show_elevator():
	if not state.elevator_in_transit():return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="ElevatorTransit"
	var plate=image(layer,load("res://assets/cinematic/elevator/cab.webp"),Vector2.ZERO,Vector2(480,288),true);plate.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var aperture=Control.new();aperture.name="ElevatorAperture";aperture.position=Vector2(118.5,60);aperture.size=Vector2(242.5,188);aperture.clip_contents=true;layer.add_child(aperture)
	rect(aperture,Vector2.ZERO,aperture.size,Color("#101c25"))
	var left=image(aperture,load("res://assets/cinematic/elevator/left.webp"),Vector2.ZERO,Vector2(121,188),true);left.name="LeftDoor";left.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var right=image(aperture,load("res://assets/cinematic/elevator/right.webp"),Vector2(121,0),Vector2(121.5,188),true);right.name="RightDoor";right.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var floor=label("01",Vector2(220,34),Vector2(40,14),12,Color("#f3bb78"));floor.name="FloorDesignation";floor.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;layer.add_child(floor)
	var body=label("The elevator begins to descend.",Vector2(17,218),Vector2(446,37),12,PAPER);body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;body.name="TransitObservation"
	rect(layer,Vector2.ZERO,Vector2(480,22),Color("#101921e5"));layer.add_child(label("PROVISIONAL INTAKE   /   ELEVATOR 02",Vector2(12,4),Vector2(459,15),10,GOLD))
	rect(layer,Vector2(7,210),Vector2(466,72),Color("#111a20f2"));rect(layer,Vector2(7,210),Vector2(466,1),GOLD);layer.add_child(body)
	var ghost=image(layer,texture("agent-walk-down-0"),Vector2(417,95),Vector2(37,55));ghost.name="MirrorReflection";ghost.modulate=Color(0.66,0.72,0.69,0.0)
	var blink=ghost.create_tween();blink.tween_interval(2.5);blink.tween_property(ghost,"modulate:a",.42,.8);blink.tween_interval(.8);blink.tween_property(ghost,"modulate:a",0.0,.4)
	for i in range(4):
		var id=["phone","plate","badge","reflection"][i]
		var option=button(state.elevator_definition[id].label,Vector2(12+i*114,183),Vector2(110,21),func():
			var r=state.inspect_elevator(id)
			if r.get("ok",false):state.save_case();body.text=r.text
			if id=="reflection":ghost.modulate.a=.5)
		option.name="Inspect_"+id;layer.add_child(option)
	var exit=button("ARRIVE / OPEN DOORS",Vector2(260,258),Vector2(202,20),func():finish_elevator(false));exit.name="ExitElevator";layer.add_child(exit)
	layer.add_child(button("SKIP TRANSIT",Vector2(12,258),Vector2(112,20),func():finish_elevator(true)))
	elevator_motion=layer.create_tween()
	for mark in ["00","−01","∅ / 13","−02"]:
		elevator_motion.tween_interval(.9 if mark!="∅ / 13" else 1.35)
		elevator_motion.tween_callback(func():if is_instance_valid(floor):floor.text=mark)
	exit.grab_focus.call_deferred()
func finish_elevator(skip:bool=false):
	if not state.elevator_in_transit() or elevator_animating:return
	if elevator_motion and elevator_motion.is_valid():elevator_motion.kill()
	elevator_animating=true
	if not skip and is_instance_valid(layer) and layer.name=="ElevatorTransit":
		var left=layer.find_child("LeftDoor",true,false);var right=layer.find_child("RightDoor",true,false)
		for b in layer.find_children("*","Button",true,false):b.disabled=true
		var floor=layer.find_child("FloorDesignation",true,false);if is_instance_valid(floor):floor.text="−02"
		var t=layer.create_tween().set_parallel(true)
		t.tween_property(left,"position:x",-121.0,1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(right,"position:x",242.5,1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		await t.finished
	if state.complete_elevator():state.save_case()
	elevator_animating=false;close_panel();refresh_hud()
func show_registration():
	if try_cast_intro("officer",show_registration):return
	show_recruit_creator(true)
func show_recruit_creator(registering:bool=false):
	if state.g.battle!=null or state.elevator_in_transit() or not running:return
	modal=true;queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;new_layer();layer.name="RecruitCreator"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),BureauTheme.RED,35)
	layer.add_child(label("ADRIAN MERCER / PERSONNEL INTAKE" if registering else "PERSONNEL / CHARACTER CREATOR",Vector2(20,14),Vector2(440,22),16,GOLD))
	var draft=state.recruit_appearance().duplicate(true)
	for k in RecruitAppearance.SHAPE_OPTIONS:draft[k]=int(draft.get(k,0))
	var direction=[0]
	var portrait=image(layer,RecruitAppearance.portrait_texture(draft),Vector2(19,42),Vector2(157,157),true)
	portrait.name="RecruitPortraitPreview";portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	rect(layer,Vector2(178,42),Vector2(53,157),Color("#16262c"))
	layer.add_child(label("FIELD",Vector2(182,48),Vector2(46,14),9,BureauTheme.AMBER))
	var sprite=image(layer,RecruitAppearance.sprite_texture(draft),Vector2(179,76),Vector2(51,82))
	sprite.name="RecruitSpritePreview";sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var facing=label("FRONT",Vector2(180,162),Vector2(49,13),9,PAPER);facing.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;layer.add_child(facing)
	layer.add_child(label("NAME / CALL SIGN",Vector2(238,31),Vector2(222,9),8,BureauTheme.STEEL))
	var input=LineEdit.new();input.name="RecruitName";input.text=state.g.name;input.max_length=20;input.placeholder_text="Name / call sign";input.position=Vector2(238,40);input.add_theme_font_size_override("font_size",11);input.add_theme_color_override("font_color",PAPER);input.add_theme_stylebox_override("normal",style(Color("#23353c"),BureauTheme.STEEL));input.add_theme_stylebox_override("read_only",style(BureauTheme.CHARCOAL,BureauTheme.DIVIDER))
	var input_focus=style(Color.TRANSPARENT,GOLD);input_focus.draw_center=false;input.add_theme_stylebox_override("focus",input_focus)
	input.editable=registering;layer.add_child(input);input.size=Vector2(222,22)
	var values={};var captions={"base":"HAIR / FACE","face":"JAW SHAPE","volume":"HAIR VOLUME","build":"BODY BUILD","skin":"SKIN TONE","hair":"HAIR TONE","eyes":"EYE COLOR","jacket":"JACKET","shirt":"SHIRT","accessory":"DETAIL"}
	var refresh=func():
		portrait.texture=RecruitAppearance.portrait_texture(draft);portrait.material=RecruitAppearance.material(draft,true)
		sprite.texture=RecruitAppearance.sprite_texture(draft,RecruitAppearance.DIRECTIONS[direction[0]],0);sprite.material=RecruitAppearance.material(draft,false)
		facing.text=["FRONT","LEFT","RIGHT","BACK"][direction[0]]
		for k in values:
			var picker:OptionButton=values[k]
			picker.select(int(draft[k]))
			picker.tooltip_text="%s: %s. Open to choose directly." % [captions[k],picker.get_item_text(picker.selected)]
			if RecruitAppearance.PALETTE.has(k):
				picker.set_item_icon(0,RecruitAppearance.swatch_icon(RecruitAppearance.swatch_color(draft,k,0)))
	for i in range(RecruitAppearance.EDIT_IDS.size()):
		var k=RecruitAppearance.EDIT_IDS[i];var y=68+i*17
		layer.add_child(label(captions[k],Vector2(238,y+2),Vector2(74,14),9,BureauTheme.STEEL))
		var prev=button("−",Vector2(312,y),Vector2(21,16),func():
			draft[k]=posmod(int(draft[k])-1,RecruitAppearance.choices(k).size());refresh.call())
		prev.name="Previous_"+k;prev.tooltip_text="Previous "+str(captions[k]).to_lower();layer.add_child(prev)
		var picker=OptionButton.new();picker.name="Pick_"+k;picker.position=Vector2(335,y);picker.custom_minimum_size=Vector2(101,16)
		picker.size=picker.custom_minimum_size;picker.fit_to_longest_item=false;picker.clip_text=true
		picker.add_theme_font_size_override("font_size",9);picker.add_theme_color_override("font_color",PAPER)
		picker.add_theme_stylebox_override("normal",style(BureauTheme.CHARCOAL,BureauTheme.DIVIDER))
		picker.add_theme_stylebox_override("hover",style(Color("#3e4549"),BureauTheme.STEEL))
		picker.add_theme_stylebox_override("pressed",style(RED,GOLD))
		picker.add_theme_constant_override("arrow_margin",2)
		var popup=picker.get_popup();popup.max_size=Vector2i(0,195)
		popup.add_theme_font_size_override("font_size",11);popup.add_theme_constant_override("v_separation",5)
		for j in range(RecruitAppearance.choices(k).size()):
			var option_name:String=RecruitAppearance.choices(k)[j]
			if RecruitAppearance.PALETTE.has(k):
				picker.add_icon_item(RecruitAppearance.swatch_icon(RecruitAppearance.swatch_color(draft,k,j)),option_name,j)
			else:picker.add_item(option_name,j)
		picker.item_selected.connect(func(index:int):draft[k]=picker.get_item_id(index);refresh.call())
		layer.add_child(picker);values[k]=picker
		var next=button("+",Vector2(439,y),Vector2(21,16),func():
			draft[k]=posmod(int(draft[k])+1,RecruitAppearance.choices(k).size());refresh.call())
		next.name="Next_"+k;next.tooltip_text="Next "+str(captions[k]).to_lower();layer.add_child(next)
	layer.add_child(button("−",Vector2(180,177),Vector2(23,19),func():direction[0]=posmod(int(direction[0])-1,4);refresh.call()))
	layer.add_child(button("+",Vector2(205,177),Vector2(23,19),func():direction[0]=posmod(int(direction[0])+1,4);refresh.call()))
	layer.add_child(label("OPEN A VALUE TO BROWSE ALL CHOICES",Vector2(20,202),Vector2(212,14),9,BureauTheme.STEEL))
	layer.add_child(button("RANDOMIZE",Vector2(19,219),Vector2(102,22),func():
		for k in RecruitAppearance.EDIT_IDS:draft[k]=randi_range(0,RecruitAppearance.choices(k).size()-1)
		refresh.call()))
	layer.add_child(button("RESET",Vector2(126,219),Vector2(105,22),func():
		for k in RecruitAppearance.EDIT_IDS:draft[k]=0
		refresh.call()))
	var msg=label("",Vector2(238,237),Vector2(220,12),9,Color("#d9a57e"));layer.add_child(msg)
	var sign=func():
		var before=state.g.duplicate(true)
		if registering:
			var r=state.register_recruit(input.text,draft)
			if not r.get("ok",false):msg.text="Enter 1–20 readable characters.";return
			if not state.save_case():state.g=before;msg.text="Unable to save personnel record.";return
			set_player_frame(0);handle(r)
		else:
			if not state.set_recruit_appearance(draft):return
			if not state.save_case():state.g=before;msg.text="Unable to save appearance.";return
			set_player_frame(0);close_panel();refresh_hud()
	var commit=button("SIGN PERSONNEL RECORD" if registering else "SAVE APPEARANCE",Vector2(19,254),Vector2(285,22),sign);commit.name="CommitRecruit";layer.add_child(commit)
	layer.add_child(button("STEP AWAY" if registering else "CANCEL",Vector2(314,254),Vector2(145,22),close_panel))
	if registering:input.text_submitted.connect(func(_name:String):sign.call())
	refresh.call()
func show_orientation_response(record:Dictionary):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="OrientationResponse"
	var still=image(layer,load("res://assets/cinematic/attendance.webp"),Vector2.ZERO,Vector2(480,288),true);still.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	if str(state.g.orientationEvent.stage) in ["breach","choice","responding"]:Manifestation.portal_card(layer,Vector2(308,24),Vector2(153,123),reduced_scene_motion)
	rect(layer,Vector2.ZERO,Vector2(480,23),Color("#101b24ed"));layer.add_child(label("ORIENTATION / THE UNCONNECTED TELEPHONE",Vector2(12,4),Vector2(452,15),11,GOLD))
	bureau_surface(layer,Vector2(10,150),Vector2(460,130),Color("#ba564b"),26)
	var clue=label("Rhea wants to follow June’s voice. Close the false doorway without crossing it.",Vector2(21,154),Vector2(434,29),10,PAPER);clue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(clue)
	for idx in range(2):
		var choice=["ground","trace"][idx];var row=state.interactive_prologue_definition.choices[choice];var x=21+idx*222
		var c=button(row.label,Vector2(x,185),Vector2(213,27),func():
			if state.choose_orientation_response(choice).ok:
				state.save_case();close_panel());layer.add_child(c)
		var detail=label(row.description,Vector2(x,215),Vector2(213,35),10,PAPER);detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(detail)
	layer.add_child(button("STEP AWAY",Vector2(21,253),Vector2(435,20),close_panel))
func show_attendance_phone(record:Dictionary):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="AttendancePhoneRecord"
	var still=image(layer,load("res://assets/cinematic/attendance.webp"),Vector2.ZERO,Vector2(480,288),true);still.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	if str(state.g.orientationEvent.stage) in ["breach","choice","responding"]:Manifestation.portal_card(layer,Vector2(312,28),Vector2(151,163),reduced_scene_motion)
	rect(layer,Vector2.ZERO,Vector2(480,22),Color("#111b24e9"));layer.add_child(label("FIELD RECORD / UNCONNECTED TELEPHONE",Vector2(12,4),Vector2(457,15),11,GOLD))
	rect(layer,Vector2(0,194),Vector2(480,94),Color("#111b24f5"));rect(layer,Vector2(12,200),Vector2(456,1),GOLD)
	var sc=ScrollContainer.new();sc.position=Vector2(12,205);sc.size=Vector2(456,51);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var text=Label.new();text.text=record.message;text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;text.custom_minimum_size.x=445;text.add_theme_color_override("font_color",PAPER);text.add_theme_font_size_override("font_size",12);sc.add_child(text)
	if record.has("artifact"):
		layer.add_child(button("EXAMINE OBJECT",Vector2(12,262),Vector2(224,22),func():show_artifact_ritual(str(record.artifact))))
		layer.add_child(button("CONTINUE",Vector2(244,262),Vector2(224,22),close_panel))
	else:layer.add_child(button("CONTINUE",Vector2(12,262),Vector2(456,22),close_panel))
	if not reduced_scene_motion:
		still.pivot_offset=Vector2(240,144);var motion=still.create_tween();motion.tween_property(still,"scale",Vector2(1.045,1.045),3.0).set_trans(Tween.TRANS_SINE)
func finish_attendance_incident():
	if state.orientation_details().can_file:show_orientation_debrief()
	else:close_panel()
# Evidence illustrations are presentation-only; the recorded discovery is
# still the canonical source, and hidden information never becomes visible.
const EVIDENCE_ART={"story-punchclock":"record-punchcards","story-quality-misdirected-mail":"record-mail","call":"record-telephone","clerk":"record-testimony","register":"record-register","broadcast":"record-signal"}
func inspect_case_evidence(id:String,back:Callable):
	var discovered=state.g.observations.has(id) or state.g.evidence.has(id)
	if not discovered or not EVIDENCE_ART.has(id):return
	play_coherence_sound("file_open","",true)
	var title="";var body=""
	if state.data.environmentStories.has(id):
		var record=state.data.environmentStories[id];title=record.title;body=record.text
	elif state.data.caseEvidence.has(id):
		title={"clerk":"Mara’s testimony","register":"Guest register","broadcast":"Recorded signal"}.get(id,id);body=state.data.caseEvidence[id]
	else:return
	if state.liminal_strict() and state.liminal_story.evidence.has(id):
		var meaning=state.liminal_story.evidence[id]
		body="OBSERVED FACT\n"+str(meaning.fact)+"\n\nPOSSIBLE INTERPRETATION\n"+str(meaning.inference)+"\n\nORIGINAL RECORD\n"+body
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="FiledEvidenceInspection"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.AMBER,34)
	layer.add_child(label("FILED EVIDENCE / "+title.to_upper(),Vector2(22,17),Vector2(436,22),14,GOLD))
	rect(layer,Vector2(22,48),Vector2(182,181),Color("#203039"))
	var art=image(layer,texture(EVIDENCE_ART[id]),Vector2(27,53),Vector2(172,171));art.name="EvidenceArtwork";art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var sc=ScrollContainer.new();sc.position=Vector2(215,52);sc.size=Vector2(241,175);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var note=Label.new();note.text=body;note.custom_minimum_size.x=231;note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;note.add_theme_font_size_override("font_size",13);note.add_theme_color_override("font_color",PAPER);sc.add_child(note)
	# Preserve the filed record as the default mode. Only native-known IDs reach the workbench.
	var known:Array=[]
	for key in synthesis_evidence_data.get("records",{}):
		if state.g.observations.has(key) or state.g.evidence.has(key):known.append(key)
	var examination=SynthesisEvidence.new()
	if examination.setup(synthesis_evidence_data,id,known,texture(EVIDENCE_ART[id])):
		examination.name="EvidenceWorkbench"
		examination.position=Vector2(22,48)
		layer.add_child(examination)
		for hotspot in examination.find_children("Hotspot_*","Button",true,false):hotspot.pressed.connect(func():play_coherence_sound("hotspot","",true))
		examination.hide()
		var toggle=button("EXAMINE",Vector2(22,242),Vector2(212,24),func():pass)
		toggle.name="EvidenceExamineToggle"
		toggle.pressed.connect(func():
			examination.visible=not examination.visible
			art.visible=not examination.visible
			sc.visible=not examination.visible
			toggle.text="ORIGINAL RECORD" if examination.visible else "EXAMINE"
			if examination.visible:
				var target=examination.get_node_or_null("Hotspot_1")
				if target:target.grab_focus())
		layer.add_child(toggle)
		layer.add_child(button("BACK TO FILE",Vector2(246,242),Vector2(212,24),back))
	else:
		examination.free()
		layer.add_child(button("BACK TO FILE",Vector2(22,242),Vector2(436,24),back))
func show_orientation_debrief():
	var d=state.orientation_details()
	if not d.can_file:close_panel();return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="AttendanceCase"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),Color("#b45142"),31)
	layer.add_child(label("FILE 00-00 / THE MISSING ATTENDANCE",Vector2(19,15),Vector2(440,20),14,GOLD))
	var portrait=image(layer,speaker_portrait("vale"),Vector2(19,54),Vector2(114,114),true);portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var record_ids=["story-punchclock","story-quality-misdirected-mail","call"]
	var record_labels=["CLOCK","MAIL","CALL"]
	for i in range(record_ids.size()):
		var id=record_ids[i]
		if not state.g.observations.has(id):continue
		var btn=button("",Vector2(19+i*38,174),Vector2(35,40),func():inspect_case_evidence(id,show_orientation_debrief))
		btn.name="InspectAttendance_"+str(i);btn.icon=texture(EVIDENCE_ART[id]);btn.expand_icon=true;btn.tooltip_text="Inspect filed "+record_labels[i].to_lower()+" record";btn.add_theme_constant_override("icon_max_width",28);layer.add_child(btn)
		layer.add_child(label(record_labels[i],Vector2(20+i*38,215),Vector2(34,14),8,GOLD))
	var text=label(str(d.prompt),Vector2(147,51),Vector2(310,62),12,PAPER);text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(text)
	layer.add_child(label("BRIEFING SECURED  ·  3 / 3 RECORDS",Vector2(147,114),Vector2(310,15),10,GOLD))
	var row=0
	for key in d.choices:
		var id=str(key);var c=d.choices[key];var y=140+row*51
		var option=button(str(c.label).to_upper(),Vector2(147,y),Vector2(310,22),func():
			var result=state.resolve_orientation_debrief(id)
			if result.get("ok",false):
				if state.save_case():play_coherence_sound("file_confirm","",true)
				handle(result))
		layer.add_child(option);var detail=label(c.description,Vector2(148,y+24),Vector2(307,24),9,PAPER);detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(detail);row+=1
	layer.add_child(button("NOT YET",Vector2(19,251),Vector2(438,23),close_panel))
func show_lab_intro():
	if not state.lab_intro_pending():return
	show_pages(state.lab_intro_pages(),finish_lab_intro)
func finish_lab_intro():
	if state.complete_lab_intro():state.save_case()
	close_panel()
func show_compatibility_dossier(id:String):
	if not state.data.starters.has(id) or not state.g.party.is_empty():close_panel();return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="CompatibilityDossier"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),Color("#b45142"),31)
	var e=state.data.entities[id];var u=state.unit(id);var affinity=str(e.affinities[0])
	layer.add_child(label("COMPATIBILITY DIVISION   /   VOLUNTARY RELATION",Vector2(19,14),Vector2(440,19),12,GOLD))
	rect(layer,Vector2(19,48),Vector2(174,190),Color("#21353b"))
	var field=ManifestationBackdrop.new();field.position=Vector2(19,48);field.size=Vector2(174,190);field.clip_contents=true;field.configure(affinity,5.0);layer.add_child(field)
	if reduced_scene_motion:field.settle()
	var subject=image(layer,texture(id+"-front"),Vector2(27,58),Vector2(158,158));subject.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	layer.add_child(label(id+"   /   CLEARED",Vector2(28,218),Vector2(160,15),10,GOLD))
	var relation={"AWE-001":"Whisplet listens for a response. Echo its call to meet it. Its Pulse can help you learn how a signal behaves.","AWE-004":"Motif repeats shapes it sees. Trace its pattern to meet it. Tessellate is its own patterned attack.","AWE-007":"Facet appears in two places at once. Align its reflection to meet it. It attacks with Fold."}
	layer.add_child(label(data_name(id).to_upper(),Vector2(207,52),Vector2(251,26),20,PAPER))
	orc_row(layer,e.affinities,Vector2(208,79),"ORCStarter",18)
	layer.add_child(label("LEVEL "+str(int(u.level)),Vector2(345,79),Vector2(112,16),11,PAPER))
	var profile=label(str(int(u.maxHp))+" HP   ·   "+str(u.moves[0]),Vector2(208,105),Vector2(251,18),13,GOLD);profile.name="StarterCombatProfile";layer.add_child(profile)
	var desc=label(str(relation.get(id,e.concept)),Vector2(208,132),Vector2(252,65),12,PAPER);desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(desc)
	var contact=state.starter_contact_details(id)
	var first_contact=contact.choice.is_empty()
	var meet=button("MEET "+data_name(id).to_upper() if first_contact else "FIRST CONTACT / REVISIT",Vector2(208,207),Vector2(250,27),func():show_starter_contact(id));meet.name="MeetStarter";meet.set_meta("preferred_focus",first_contact);layer.add_child(meet)
	var bind=button("BIND WITHOUT MEETING" if first_contact else "BIND PARTNER",Vector2(19,251),Vector2(260,24),func():
		commit_initial_partner(id));bind.name="DirectBindStarter";bind.set_meta("preferred_focus",not first_contact);layer.add_child(bind)
	layer.add_child(button("NOT YET",Vector2(289,251),Vector2(172,24),close_panel))
# The first-contact ritual is a physical lab instrument alongside the
# canonical partner illustration. Separate voluntary binding remains native.
func starter_contact_instrument(id:String,choice:String,model:Dictionary)->Control:
	var instrument=preload("res://scripts/LiveStarterInstrument.gd").new()
	instrument.name="PhysicalStarterInstrument";instrument.position=Vector2(151,43);instrument.size=Vector2(312,172)
	instrument.configure(id,choice,model,reduced_scene_motion);layer.add_child(instrument)
	return instrument
func starter_exhibit(id:String,hue:Color):
	rect(layer,Vector2(17,43),Vector2(130,172),Color("#162a2c"))
	var field=ManifestationBackdrop.new();field.position=Vector2(17,43);field.size=Vector2(130,172);field.clip_contents=true;field.configure(str(state.data.entities[id].affinities[0]),4.0);layer.add_child(field)
	if reduced_scene_motion:field.settle()
	var subject=image(layer,texture(id+"-front"),Vector2(19,51),Vector2(126,151))
	subject.name="TrialSpecimen";subject.pivot_offset=subject.size*.5;subject.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
func show_starter_contact(id:String):
	state.cancel_starter_experiment()
	var contact=state.starter_contact_details(id)
	if contact.is_empty():show_compatibility_dossier(id);return
	modal=true;new_layer();layer.name="StarterContact"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),affinity_tint(contact.affinity),34)
	layer.add_child(label("MEET "+data_name(id).to_upper()+"  /  VOLUNTARY FIRST CONTACT",Vector2(19,13),Vector2(440,21),12,PAPER))
	if contact.choice.is_empty():
		starter_exhibit(id,affinity_tint(contact.affinity))
		var instrument=starter_contact_instrument(id,"",{})
		var prompts={"AWE-001":"Touch either diaphragm to answer; use the quiet lever to let the smaller voice finish.","AWE-004":"Trace the glass spiral, or touch the stillness lever and watch its spindle.","AWE-007":"Grip the rotating reflector or move the observer carriage. Each is an independent way to meet Facet."}
		var readout=label(str(prompts[id]),Vector2(20,219),Vector2(438,30),10,PAPER)
		readout.name="StarterInstrumentCue";readout.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(readout)
		instrument.chosen.connect(func(choice):
			if not is_instance_valid(layer) or layer.get_node_or_null("PhysicalStarterInstrument")!=instrument:return
			var result=state.begin_starter_experiment(id,choice)
			if result.ok:show_starter_experiment(id,choice))
		instrument.exit_requested.connect(func():show_compatibility_dossier(id))
		layer.add_child(button("BACK TO PARTNER",Vector2(20,252),Vector2(438,23),func():show_compatibility_dossier(id)))
		return
	# Committed contact reads as a relationship, not another experiment menu.
	var field=ManifestationBackdrop.new();field.position=Vector2(24,48);field.size=Vector2(192,178);field.clip_contents=true;field.configure(contact.affinity,4.0);layer.add_child(field)
	if reduced_scene_motion:field.settle()
	var response=load("res://scripts/StarterContactResponse.gd").new();response.position=Vector2(24,48);response.size=Vector2(192,178);response.configure(contact.choice,affinity_tint(contact.affinity),reduced_scene_motion);layer.add_child(response)
	var subject=image(layer,texture(id+"-front"),Vector2(31,57),Vector2(177,161));subject.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;subject.pivot_offset=subject.size*.5
	var description=label(contact.options[contact.choice].text,Vector2(229,58),Vector2(225,116),13,PAPER);description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(description)
	layer.add_child(label("FIRST CONTACT RECORDED",Vector2(229,191),Vector2(222,22),11,GOLD))
	if not reduced_scene_motion:
		var motion=subject.create_tween()
		match contact.affinity:
			"Memetic":motion.tween_property(subject,"scale",Vector2(1.05,.95),.24);motion.tween_property(subject,"scale",Vector2(.97,1.04),.23);motion.tween_property(subject,"scale",Vector2.ONE,.3)
			"Patterned":motion.tween_property(subject,"rotation",.09,.2);motion.tween_property(subject,"rotation",-.09,.38);motion.tween_property(subject,"rotation",0.0,.2)
			"Astral":motion.tween_property(subject,"position:x",subject.position.x+13,.3);motion.tween_property(subject,"position:x",subject.position.x,.4)
	var bind=button("BIND PARTNER",Vector2(24,244),Vector2(208,24),func():commit_initial_partner(id));bind.name="BindAfterContact";layer.add_child(bind)
	var back=button("BACK TO PARTNER",Vector2(244,244),Vector2(212,24),func():show_compatibility_dossier(id));back.set_meta("preferred_focus",true);layer.add_child(back)
func starter_experiment_action(input_id:String):
	if not is_instance_valid(layer) or layer.name!="StarterExperiment" or state.starter_trial.is_empty():return
	var id=str(state.starter_trial.id);var before=state.g.duplicate(true);var message=state.last_message
	var result=state.starter_experiment_input(input_id)
	if result.get("complete",false):
		if not state.save_case():
			state.g=before;state.last_message=message;state.cancel_starter_experiment()
			show_panel("RECORD NOT SAVED","First contact was not recorded. You may retry without losing a partner or resource.",[["RETURN",func():show_starter_contact(id)]]);return
		play_action_effect("field-scan");show_starter_contact(id)
	elif result.get("ok",false):refresh_starter_experiment()
func refresh_starter_experiment():
	if not is_instance_valid(layer) or layer.name!="StarterExperiment" or state.starter_trial.is_empty():return
	var d=state.starter_trial_details()
	var field=layer.get_node_or_null("PhysicalStarterInstrument")
	if is_instance_valid(field):field.update_model(d)
	var line=layer.get_node_or_null("TrialFeedback") as Label
	if is_instance_valid(line):
		var caption={"trace":"Trace from the first engraved mark along the physical spiral. Touch or drag the brass contacts.","echo":"Observe the returning rhythm: right · left · right. Answer on the two real diaphragms.","reflect":"Grip and turn the actual reflector until its blade meets the fixed teal witness. Press the brass TEST contact.","angle":"Drag the observer carriage along its three detents to the far aperture. Press the brass TEST contact.","listen":"Stay quiet. Let the smaller voice answer in its own rhythm.","wait":"Stay still. Let the spindle make its own pattern."}[d.choice]
		line.text=str(d.feedback) if not str(d.feedback).is_empty() else caption
		if d.choice in ["listen","wait"]:line.text=caption+"  "+str(roundi(100.0*float(d.elapsed)/2.4))+"%"
	var creature=layer.get_node_or_null("TrialSpecimen")
	if is_instance_valid(creature) and not reduced_scene_motion:
		match str(d.choice):
			"echo":creature.scale=Vector2(1.0+.025*int(d.progress),1.0)
			"trace":creature.rotation=float(d.progress)*.045
			"reflect":creature.rotation=float(d.index)*PI/32.0
			"angle":creature.position.x=19+int(d.index)*5
func show_starter_experiment(id:String,choice:String):
	var contact=state.starter_contact_details(id)
	if state.starter_trial.is_empty():show_starter_contact(id);return
	modal=true;new_layer();layer.name="StarterExperiment"
	var hue=affinity_tint(contact.affinity)
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),hue,34)
	layer.add_child(label(data_name(id).to_upper()+" / "+str(contact.options[choice].label),Vector2(19,13),Vector2(440,21),13,PAPER))
	starter_exhibit(id,hue)
	var instrument=starter_contact_instrument(id,choice,state.starter_trial_details())
	instrument.operated.connect(func(action):
		if is_instance_valid(layer) and layer.get_node_or_null("PhysicalStarterInstrument")==instrument:starter_experiment_action(action))
	instrument.exit_requested.connect(func():show_starter_contact(id))
	var line=label("",Vector2(20,219),Vector2(438,30),10,PAPER);line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;line.name="TrialFeedback";layer.add_child(line)
	layer.add_child(button("RETURN WITHOUT RECORDING",Vector2(20,252),Vector2(438,23),func():show_starter_contact(id)))
	refresh_starter_experiment()
func commit_initial_partner(id:String):
	if not state.g.party.is_empty() or is_instance_valid(boss_reveal):return
	var snapshot=state.g.duplicate(true);var previous=state.last_message;var trial=state.starter_trial.duplicate(true)
	if not state.choose(id):return
	if not state.save_case():
		state.g=snapshot;state.last_message=previous;state.starter_trial=trial
		show_panel("RECORD NOT SAVED","Your partner was not registered. Please retry.",[["RETURN",func():show_starter_contact(id)]])
		return
	close_panel();claiming_colleagues=not reduced_scene_motion and DisplayServer.get_name()!="headless";claimed_colleague_species.clear();load_map();present_initial_bond(id)
# Both remaining compatibility assignments were committed in State.choose.
# On an interrupted/reloaded binding scene the settled projection is restored;
# only the first transient performance moves the human and creature sprites.
func colleague_pod_claimed(species:String)->bool:
	return state.flag("starter") and species in [str(state.g.get("rivalPartner","")),str(state.g.get("valePartner",""))] and (not claiming_colleagues or claimed_colleague_species.has(species))
func colleague_sprite(objects:Node2D,role:String,species:String,at:Vector2)->Sprite2D:
	var n=objects.get_node_or_null("ColleaguePartner_"+role) as Sprite2D
	if n==null:
		n=Sprite2D.new();n.name="ColleaguePartner_"+role;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;objects.add_child(n)
	if n.get_meta("CreatureArtId","")!=species:
		n.texture=texture(species+"-front");PoseLibrary.fit_static_world(n,27.0);configure_creature_pose(n,species)
	n.position=at;n.visible=true;return n
func project_colleague_partners(objects:Node2D):
	if state.g.map!="lab":return
	for role in ["vale","rhea"]:
		var station="training" if role=="vale" else "rival"
		var root=str(state.g.get("valePartner" if role=="vale" else "rivalPartner",""))
		var actor=objects.get_node_or_null("Point_"+station) as Sprite2D
		var existing=objects.get_node_or_null("ColleaguePartner_"+role) as Sprite2D
		var admitted=actor!=null and actor.visible and colleague_pod_claimed(root) and (role!="rhea" or not State.DirectorateContinuity.rematch_terminal(state))
		if not admitted:
			if existing!=null:existing.hide()
			continue
		var species=state.TrainerCircuit.visible_partner(state.g,state.data,role)
		if not species.is_empty():colleague_sprite(objects,role,species,actor.position+Vector2(-14,3))
func present_colleague_claims():
	if not is_instance_valid(world) or state.g.map!="lab":return
	var owner=world;var objects=world.get_node("Objects") as Node2D
	modal=false;busy=true
	for role in ["rhea","vale"]:
		if not is_instance_valid(owner) or world!=owner:break
		var claim=state.TrainerCircuit.claim_plan(state,role)
		if claim.is_empty():continue
		await play_directorate_handoff([claim],false,true)
		if not is_instance_valid(owner) or world!=owner:break
		busy=true
		var actor=objects.get_node_or_null("Point_"+str(claim.point)) as Sprite2D
		if not is_instance_valid(actor):continue
		var species=str(claim.species);claimed_colleague_species.append(species)
		for pod_sprite in objects.find_children("*","Sprite2D",true,false):
			if pod_sprite.get_meta("specimen","")==species:pod_sprite.hide()
		var creature=colleague_sprite(objects,role,species,foot(claim.pod)+Vector2(0,-12))
		var field=BondField.new();field.configure(str(state.data.entities[species].affinities[0]));field.position=creature.position+Vector2(0,-12);world.add_child(field)
		var banner=Control.new();banner.name="ColleagueClaim_"+role;banner.mouse_filter=Control.MOUSE_FILTER_IGNORE;screen.add_child(banner);banner.size=Vector2(480,288)
		rect(banner,Vector2(94,43),Vector2(292,36),Color("#102128ec"));banner.add_child(label(role.to_upper()+" / "+data_name(species).to_upper(),Vector2(103,53),Vector2(273,20),12,GOLD))
		field_focus_actor=actor
		var join=creature.create_tween().tween_property(creature,"position",actor.position+Vector2(-14,3),.55).set_trans(Tween.TRANS_SINE)
		await join.finished
		clear(field);clear(banner)
		var back={"role":role,"point":claim.point,"origin":claim.target,"path":claim.back,"companion":creature}
		await play_directorate_handoff([back],false,true);busy=true
	field_focus_actor=null;busy=false;modal=true

func present_initial_bond(id:String):
	if not is_instance_valid(world) or not is_instance_valid(partner):return
	var films={"AWE-001":"hybrid_whisplet","AWE-004":"hybrid_motif","AWE-007":"hybrid_facet"}
	if films.has(id) and not state.g.party.is_empty() and str(state.g.party[0].id)==id:
		bond_animating=true;modal=true
		await play_story_film_wait(str(films[id]))
		if not is_instance_valid(world) or not is_instance_valid(partner):claiming_colleagues=false;bond_animating=false;modal=false;return
	var pod:Dictionary={}
	for point in state.map_data().points:
		if point.get("entity","")==id and str(point.kind)=="pod":pod=point;break
	if pod.is_empty():claiming_colleagues=false;bond_animating=false;modal=false;return
	bond_animating=true;modal=true;queue.clear();wanted_point={}
	var start=foot(Vector2i(pod.x,pod.y));var target=player.position+Vector2(-12,3);partner.position=start
	var field=BondField.new();field.configure(str(state.data.entities[id].affinities[0]));field.position=start+Vector2(0,-18);world.add_child(field)
	var banner=Control.new();banner.name="PartnerBondScene";banner.mouse_filter=Control.MOUSE_FILTER_IGNORE;screen.add_child(banner)
	banner.size=Vector2(480,288);rect(banner,Vector2(94,43),Vector2(292,43),Color("#102128ec"));rect(banner,Vector2(94,43),Vector2(292,2),GOLD)
	banner.add_child(label("VOLUNTARY RELATION ESTABLISHED",Vector2(103,50),Vector2(273,15),11,GOLD));banner.add_child(label(data_name(id).to_upper()+" / ACTIVE PARTNER",Vector2(103,65),Vector2(273,16),11,PAPER))
	var relation_motion=partner.create_tween().set_parallel(true)
	relation_motion.tween_method(func(t:float):
		if is_instance_valid(partner):partner.position=start.lerp(target,t)+Vector2(0,-sin(t*PI)*9);set_creature_drive(partner,.38,1.0)
		if is_instance_valid(field):field.position=partner.position+Vector2(0,-18)
	,0.0,1.0,1.25).set_trans(Tween.TRANS_SINE)
	await relation_motion.finished
	if is_instance_valid(partner):set_creature_drive(partner,0.0,1.0)
	clear(field);clear(banner)
	if claiming_colleagues:
		await present_colleague_claims()
	claiming_colleagues=false;claimed_colleague_species.clear();refresh_field_objects()
	if state.g.labIntro=="seen":
		var end_card=Control.new();end_card.name="EpisodeTitleReveal";end_card.size=Vector2(480,288);end_card.mouse_filter=Control.MOUSE_FILTER_IGNORE;screen.add_child(end_card)
		rect(end_card,Vector2.ZERO,Vector2(480,288),Color("#10191edb"))
		rect(end_card,Vector2(38,87),Vector2(4,104),Color("#ae4e45"))
		end_card.add_child(label("AWENTITIES : IRREGULAR",Vector2(54,94),Vector2(390,29),19,PAPER))
		end_card.add_child(label("EPISODE ZERO",Vector2(55,133),Vector2(387,17),10,GOLD))
		end_card.add_child(label("THE THINGS WE KEEP",Vector2(55,153),Vector2(387,25),16,PAPER))
		rect(end_card,Vector2(55,187),Vector2(363,1),Color("#b2a079"))
		var fade=end_card.create_tween();fade.tween_property(end_card,"modulate:a",1.0,.38).from(0.0);fade.tween_interval(1.65);fade.tween_property(end_card,"modulate:a",0.0,.55);await fade.finished;clear(end_card)
	bond_animating=false;modal=false;refresh_hud()
func turn_dial(id:String,assist:bool):
	if state.tune_relay(id,assist):
		state.save_case();refresh_field_objects()
		show_panel("ARRAY 06 / "+state.relay_status().state.to_upper(),state.last_message,[["CONTINUE",close_panel]])
func finish_rhea_case(choice:String):
	var result=state.resolve_rhea_case(choice)
	if result.is_empty():return
	state.save_case();handle(result)
func choose_witness(choice:String):
	if state.choose_witness(choice):
		state.save_case();refresh_field_objects()
		show_panel("NOOR / MESSAGE AUTHORIZED",state.last_message,[["CONTINUE",close_panel]],"map-occupant")
func choose_annex(choice:String):
	if state.resolve_annex(choice):
		state.save_case();refresh_field_objects()
		show_panel("WITNESS RECORD / CLOSED",state.last_message,[["CONTINUE",close_panel]],"annex-record")
func show_correlation(feedback:String=""):
	if not state.nearby(State.CORRELATION_TERMINAL) or state.g.map!="archive" or not state.correlation_status().started:
		close_panel();return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="CorrelationBoard"
	var status=state.correlation_status();var order=["record","instrument","signal"];var claims=["instrument","signal","record"]
	var found:Array[bool]=[];var placed:Array[int]=[-1,-1,-1];var ids:Array[String]=[];var missing:Array[String]=[]
	for key in order:
		var id=str(State.CORRELATION_SOURCES[key]);ids.append(id);found.append(state.g.observations.has(id))
		if not state.g.observations.has(id):missing.append(str(State.CORRELATION_HINTS[key]))
	for i in range(claims.size()):placed[i]=ids.find(str(status.links.get(claims[i],"")))
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),BureauTheme.AMBER,31)
	layer.add_child(label("CASE 00-09 / ABSENCE IS NOT REMOVAL    "+str(status.found)+"/3",Vector2(14,11),Vector2(452,20),13,GOLD))
	var tool=preload("res://scripts/LiveArchiveInstrument.gd").new();tool.name="LiveCorrelationBoard"
	tool.configure_correlation(found,placed,bool(status.filed),reduced_scene_motion);tool.position=Vector2(10,33);tool.size=Vector2(460,171);layer.add_child(tool)
	var detail="Drag each recovered record into the finding it supports. Left contact clears; right contact files."
	if not missing.is_empty():detail="Recover missing originals at "+", ".join(missing)+"."
	if status.filed:detail="FILE CLOSED: Three independent traces corroborate an unresolved absence. No entity or person is presumed responsible. Requisition awarded: 30 CR and one Isolation Anchor."
	elif not feedback.is_empty():detail=feedback
	var desc=label(detail,Vector2(14,207),Vector2(452,38),9,PAPER);desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(desc)
	var clue=label("Physical connections remain part of your saved case. Press the record contact only when the evidence agrees.",Vector2(14,245),Vector2(344,30),8,GOLD);clue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(clue)
	tool.correlation_focus.connect(func(card):
		if card>=0 and card<ids.size() and found[card] and is_instance_valid(desc):desc.text=str(state.data.environmentStories[ids[card]].text))
	tool.cue_changed.connect(func(t):if is_instance_valid(clue):clue.text=t)
	tool.correlation_link.connect(func(card,claim):
		var prior=state.g.duplicate(true)
		if not state.link_correlation(claims[claim],ids[card]) or not state.save_case():
			state.g=prior;show_correlation("The link was not saved. Original evidence remains intact.");return
		if is_instance_valid(desc):desc.text=str(State.CORRELATION_QUESTIONS[claims[claim]])+" — "+str(state.data.environmentStories[ids[card]].title))
	tool.correlation_clear.connect(func():
		var prior=state.g.duplicate(true)
		if not state.clear_correlation() or not state.save_case():
			state.g=prior;show_correlation("The clearing operation was not saved.");return
		if is_instance_valid(desc):desc.text="All proposed links cleared. Original recovered records are retained."
		if is_instance_valid(clue):clue.text="Drag the original cards to the supported findings."
	)
	tool.submitted.connect(func(_readings):
		var prior=state.g.duplicate(true);var before=state.last_message
		if not state.file_correlation():tool.retry(state.last_message);return
		if not state.save_case():state.g=prior;state.last_message=before;tool.retry("Finding not saved. No reward was committed.");return
		refresh_hud();play_coherence_sound("file_confirm","field-scan");show_correlation(state.last_message))
	tool.exit_requested.connect(close_panel)
	layer.add_child(button("STEP BACK",Vector2(366,253),Vector2(100,22),close_panel))
	call_deferred("focus_memetic_workbench",tool)

func data_name(id:String)->String:return State.Morrow.definition(state.data,id).name
func new_layer()->Control:
	stop_soundtrack_preview()
	if is_instance_valid(coherence_button):coherence_button.hide()
	if dialogue_reveal and dialogue_reveal.is_valid():dialogue_reveal.kill()
	dialogue_text=null
	if is_instance_valid(layer):
		if layer.get_parent()!=null:layer.get_parent().remove_child(layer)
		layer.queue_free()
	layer=Control.new();layer.name="Dialogue";layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);screen.add_child(layer);held=Vector2i.ZERO;stick=Vector2i.ZERO;buffered_step=Vector2i.ZERO;call_deferred("focus_current_layer");return layer
func focus_current_layer():
	if is_instance_valid(layer):focus_layer(layer)
func focus_layer(panel:Control):
	if not is_instance_valid(panel) or panel!=layer:return
	# Registration keyboard entry takes precedence over decorative appearance controls.
	# A gamepad still starts at the appearance buttons and can move focus to Name.
	if panel.name=="DirectExposure":
		var live=panel.get_node_or_null("LiveReturnSwitch")
		if live==null:live=panel.get_node_or_null("LiveEntityRitual")
		if is_instance_valid(live):live.grab_focus();return
		var witness_table=panel.get_node_or_null("WitnessReadingTable")
		if is_instance_valid(witness_table):witness_table.grab_focus();return
	if panel.name in ["StarterContact","StarterExperiment"]:
		var contact=panel.get_node_or_null("PhysicalStarterInstrument")
		if is_instance_valid(contact):contact.grab_focus();return
	if panel.name=="LiveRouteInstrument":
		var route=panel.get_node_or_null("PhysicalRoute")
		if is_instance_valid(route):route.grab_focus();return
	if panel.name=="LiveArtifactEvidence":
		var physical=panel.get_node_or_null("LiveArtifactObject")
		if is_instance_valid(physical):physical.grab_focus();return
	if panel.name=="EvidenceRelationPuzzle":
		var instrument=panel.get_node_or_null("RelationInstrument")
		if is_instance_valid(instrument):instrument.grab_focus();return
	if panel.name=="RecruitCreator" and Input.get_connected_joypads().is_empty():
		var name_field=panel.get_node_or_null("RecruitName") as LineEdit
		if is_instance_valid(name_field) and name_field.editable:
			name_field.grab_focus();name_field.select_all();return
	var buttons=panel.find_children("*","Button",true,false)
	for node in buttons:
		if node.get_meta("preferred_focus",false) and node.visible and not node.disabled:node.grab_focus();return
	for node in buttons:
		if node.visible and not node.disabled:node.grab_focus();return
func activate_focused_control()->bool:
	var focused=get_viewport().gui_get_focus_owner()
	if not focused is Button or focused.disabled:return false
	if (is_instance_valid(layer) and layer.is_ancestor_of(focused)) or (is_instance_valid(battle_controls) and battle_controls.is_ancestor_of(focused)):
		focused.pressed.emit();return true
	return false
func show_realm_launch(realm:String,body:String):
	modal=true;queue.clear();wanted_point={};new_layer()
	rect(layer,Vector2.ZERO,Vector2(480,288),Color("#141d23"))
	var path="res://assets/cinematic/dark-arrival.webp" if realm=="dark" else "res://assets/encounter/arenas/battle-astral.webp"
	var art=load(path) as Texture2D
	if art!=null:image(layer,art,Vector2(0,0),Vector2(480,222))
	rect(layer,Vector2(0,194),Vector2(480,94),Color("#141e27f8"))
	rect(layer,Vector2(0,194),Vector2(480,2),GOLD)
	var title="THE DARK PLACE" if realm=="dark" else "THE ASTRAL PLANE"
	layer.add_child(label(title,Vector2(12,164),Vector2(456,29),21,PAPER))
	var summary=Label.new();summary.name="RealmLaunchBriefing";summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;summary.custom_minimum_size.x=456;summary.add_theme_font_size_override("font_size",12);summary.add_theme_color_override("font_color",PAPER);summary.text=body;summary.position=Vector2(12,202);summary.size=Vector2(456,49);layer.add_child(summary);summary.set_deferred("size",Vector2(456,49))
	layer.add_child(button("ENTER "+title.trim_prefix("THE "),Vector2(12,261),Vector2(275,23),func():
		var snapshot=state.g.duplicate(true);var r=state.enter_realm(realm)
		if r.get("ok",false):
			if state.save_case():
				close_panel()
				if state.causal_return():transition_return_scene("EPISODE ZERO / THE LAST DEPARTURE",r,Color("#10202a"),"dark" if not snapshot.visited.has("dark_street") else "")
				else:load_map();handle(r)
			else:state.g=snapshot;show_panel("RECORD NOT SAVED","The doorway was not crossed.",[["RETURN",close_panel]])
		else:close_panel()))
	layer.add_child(button("STAY HERE",Vector2(295,261),Vector2(173,23),close_panel))
func finish_realm(realm:String,choice:String):
	var snapshot=state.g.duplicate(true);var r=state.complete_astral(choice) if realm=="astral" else state.resolve_dark(choice)
	if r.get("ok",false):
		if not state.save_case():state.g=snapshot;show_panel("RECORD NOT SAVED","The outcome was not committed. Try again.",[["RETURN",close_panel]]);return
		close_panel()
		if realm=="astral" and state.g.map=="astral_vault" and not reduced_scene_motion:
			# Let the physical Heart open on the field before the outcome sheet.
			modal=true;queue.clear();refresh_hud()
			await get_tree().create_timer(.86).timeout
			modal=false
		else:refresh_hud()
		handle(r)
	else:close_panel()
func show_institutional_record(id:String,back:Callable,finish_label:String="CONTINUE"):
	var record=state.institutional_record(id)
	if record.is_empty():return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="InstitutionalRecord"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.AMBER,29)
	layer.add_child(label("DIRECTORATE / INSTITUTIONAL ARCHIVE",Vector2(22,14),Vector2(436,23),13,GOLD))
	ArchiveVisual.backing(layer,id,Vector2(22,43),Vector2(436,194))
	var sc=ScrollContainer.new();sc.name="InstitutionalRecordScroll";sc.position=Vector2(34,50);sc.size=Vector2(413,181);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;sc.focus_mode=Control.FOCUS_ALL;layer.add_child(sc)
	var contents=VBoxContainer.new();contents.custom_minimum_size.x=398;contents.add_theme_constant_override("separation",6);sc.add_child(contents)
	var title_text=Label.new();title_text.name="PublicRecordTitle";title_text.text=("EXT" if id==State.MERIDIAN_OVERSIGHT_ID else ArchiveVisual.template_code(id))+" / "+str(record.title).to_upper();title_text.add_theme_font_size_override("font_size",17);title_text.add_theme_color_override("font_color",Color("#222b2d"));title_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;contents.add_child(title_text)
	var metadata=Label.new();metadata.name="PublicRecordDepartment";metadata.text=str(record.department).to_upper()+"  /  "+str(state.data.maps[record.map].name);metadata.add_theme_font_size_override("font_size",10);metadata.add_theme_color_override("font_color",ArchiveVisual.accent(id));metadata.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;contents.add_child(metadata)
	var body=Label.new();body.name="PublicRecordBody";body.text=str(record.public_body);body.custom_minimum_size.x=398;body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;body.add_theme_font_size_override("font_size",13);body.add_theme_color_override("font_color",Color("#172327"));contents.add_child(body)
	layer.add_child(button("SCROLL UP",Vector2(22,244),Vector2(111,21),func():sc.scroll_vertical=maxi(0,sc.scroll_vertical-105)))
	layer.add_child(button("SCROLL DOWN",Vector2(139,244),Vector2(120,21),func():sc.scroll_vertical+=105))
	var finish=button(finish_label,Vector2(265,244),Vector2(193,21),back);finish.set_meta("preferred_focus",true);layer.add_child(finish)
func show_panel(title:String,body:String,buttons:Array,asset=""):
	modal=true;queue.clear();wanted_point={};new_layer()
	var width=384 if not asset.is_empty() else 460
	var rows=maxi(1,ceili(float(body.length())/(46.0 if not asset.is_empty() else 60.0)))
	var h=clampf(72+rows*16,112,208);var top=288-h
	rect(layer,Vector2(0,top),Vector2(480,h),Color("#14222cf7"));rect(layer,Vector2(0,top),Vector2(480,2),GOLD)
	layer.add_child(label(title.to_upper(),Vector2(9,top+5),Vector2(450,20),14,GOLD))
	var start=Vector2(10,top+27)
	if not asset.is_empty():
		var inspection_art=PhysicalProps.inspection_texture(str(asset),state)
		image(layer,inspection_art if inspection_art!=null else texture(asset),Vector2(10,top+27),Vector2(68,64));start.x=86
	var sc=ScrollContainer.new();sc.position=start;sc.size=Vector2(width,h-54);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var t=Label.new();t.text=body;t.custom_minimum_size.x=width-8;t.size_flags_horizontal=Control.SIZE_EXPAND_FILL;t.add_theme_font_size_override("font_size",12);t.add_theme_color_override("font_color",PAPER);t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;sc.add_child(t)
	for i in range(buttons.size()):
		var w=460.0/buttons.size();layer.add_child(button(buttons[i][0],Vector2(10+i*w,262),Vector2(w-4,22),buttons[i][1]))
func show_scene_choice(speaker:String,role:String,body:String,choices:Array):
	modal=true;queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;new_layer()
	layer.name="SceneChoice"
	# Keep the actual environment visible, use authored expressive portrait,
	# and let the two or three meaningful responses have equal access.
	rect(layer,Vector2(8,150),Vector2(464,134),Color("#16191df7"))
	rect(layer,Vector2(8,150),Vector2(464,2),Color("#b29b73"))
	role=dialogue_role({"speaker":speaker,"role":role})
	var profile=dialogue_profile(role);var customized=RecruitAppearance.valid(profile)
	var face=speaker_portrait(role,"concern")
	var portrait:TextureRect=null
	if face!=null:
		portrait=image(layer,face,Vector2(17,124),Vector2(130,130),true);portrait.name="ConversationPortrait";portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		if customized:portrait.material=RecruitAppearance.material(profile,true)
	else:image(layer,texture("map-"+role),Vector2(26,160),Vector2(95,93),true)
	var sprite=image(layer,RecruitAppearance.sprite_texture(profile) if customized else texture("map-"+role),Vector2(114,211),Vector2(26,43));sprite.name="SpeakerSprite"
	if customized:sprite.material=RecruitAppearance.material(profile,false)
	layer.add_child(label(speaker,Vector2(154,158),Vector2(302,17),14,GOLD))
	rect(layer,Vector2(154,179),Vector2(303,1),Color("#6b8179"))
	var sc=ScrollContainer.new();sc.position=Vector2(154,184);sc.size=Vector2(304,71);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var line=Label.new();line.name="ChoiceDialogue";line.text=body;line.custom_minimum_size.x=294;line.add_theme_font_size_override("font_size",12);line.add_theme_color_override("font_color",PAPER);line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;sc.add_child(line)
	if portrait!=null:animate_dialogue_portrait(portrait,role,line,customized)
	if SynthesisSpeakerMotion.attach(sprite,line,"recruit" if customized else role,"concern",profile,reduced_scene_motion)==null:animate_speaker(sprite,role,"concern")
	for i in range(choices.size()):
		var width=456.0/choices.size()
		var b=button(choices[i][0],Vector2(12+i*width,262),Vector2(width-4,22),choices[i][1]);b.set_meta("preferred_focus",i==0);layer.add_child(b)
func show_pages(pages:Array,done:Callable):
	page_queue=pages.duplicate(true);panel_done=done;advance_page()
# Dialogue content has historical role keys. Resolve only known human identities;
# do not invent a face for documents, voices, or unidentified speakers.
func dialogue_role(page:Dictionary,fallback:String="")->String:
	var role=str(page.get("role",fallback)).strip_edges().to_lower().trim_prefix("map-")
	var speaker=str(page.get("speaker","")).strip_edges().to_upper()
	if DirectorateStaff.is_staff(role):return role
	if speaker=="RECRUIT" or role in ["recruit","agent"] or (role.is_empty() and not str(state.g.get("name","")).is_empty() and speaker==str(state.g.name).to_upper()):return "recruit"
	if speaker=="MARA" or role=="clerk":return "mara"
	if speaker in ["ADRIAN MERCER","MERCER","CASE OFFICER"] or role=="case-officer":return "officer"
	if speaker=="NOOR" or role=="noor":return "occupant"
	return role
func dialogue_profile(role:String)->Dictionary:
	if role=="maren":return State.OrdinaryHours.EMPLOYEE_PROFILE
	if DirectorateStaff.is_staff(role):return DirectorateStaff.profile(role)
	if role=="recruit":return state.recruit_appearance()
	return {}
func speaker_portrait(role:String,expression:String="neutral")->Texture2D:
	if role in ["nell","jonah"]:return AlderLifeField.portrait(role)
	var profile=dialogue_profile(role)
	if RecruitAppearance.valid(profile):return RecruitAppearance.portrait_texture(profile)
	if (expression in ["concern","relieved","focused","skeptical"] or (role=="soren" and expression=="resolved")) and not (role=="rao" and expression=="relieved"):
		var expressive="res://assets/cinematic/portraits/expressions/"+role+"-"+expression+".webp"
		if ResourceLoader.exists(expressive):return load(expressive)
	var path="res://assets/cinematic/portraits/"+role+".webp"
	return load(path) if ResourceLoader.exists(path) else null
# Authored emotion beats choose an existing canonical portrait. For Vale,
# preserve the deliberately exuberant VITALITY performance instead of
# overwriting delight/speculation with the subtler manifestation fallback.
func dialogue_performance_face(p:Dictionary,role:String)->Texture2D:
	var expression=SynthesisPersonaCues.expression(p,role,synthesis_persona_cues)
	var face=speaker_portrait(role,expression)
	var vitality_selected=false
	var vitality_beat=str(p.get("vitalityBeat",""))
	var authored_beat=str(p.get("manifestationBeat",""))
	if authored_beat.is_empty():
		authored_beat=str({"vale":{"speculation":"curious","delight":"curious","realization":"realization","command":"authority"},"officer":{"vigilance":"command","protection":"protective_concern"},"rhea":{"concern":"worried","admiration":"relieved"},"june":{"tentative":"recognition"}}.get(role,{}).get(vitality_beat,""))
	if not vitality_beat.is_empty():
		var performance_path="res://assets/vitality/expressions/"+role+"-"+vitality_beat+".webp"
		if ResourceLoader.exists(performance_path):
			face=load(performance_path);vitality_selected=true
		else:p.erase("vitalityBeat")
	if not authored_beat.is_empty() and not (role=="vale" and vitality_selected):
		var authored_path="res://assets/manifestation/expressions/"+role+"-"+authored_beat+".webp"
		if ResourceLoader.exists(authored_path):
			face=load(authored_path);p.manifestationBeat=authored_beat
	return face
func animate_dialogue_portrait(portrait:TextureRect,role:String,speech:Label,customized:bool=false):
	SynthesisPersonaMotion.frame_static(portrait)
	if reduced_scene_motion:return
	# The authored sheets supply blinking and expressions where available.
	# Customized portraits retain their original masks and appearance.
	if not customized and SynthesisPersonaMotion.attach(portrait,role,false,"res://assets/synthesis/persona",speech)!=null:return
	portrait.pivot_offset=portrait.size*Vector2(.5,.78)
	var breath=portrait.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	breath.tween_property(portrait,"scale",Vector2(1.012,1.012),1.55)
	breath.tween_property(portrait,"scale",Vector2.ONE,1.55)
# Resolve semantic direction only to clips present in the canonical actor bank.
# An explicit authored gesture always outranks inferred emotion.
func dialogue_gesture(page:Dictionary,role:String)->String:
	var pose=str(page.get("pose","talk"))
	var available:Dictionary=KinesisActors.data().get("npc",{}).get(role,{})
	if available.is_empty():return pose
	if pose not in ["talk","idle"]:return pose if available.has(pose) else "talk"
	var expression=str(page.get("expression",""))
	var performance=str(page.get("vitalityBeat",""))
	var authored=str(page.get("manifestationBeat",""))
	var gesture=""
	if role=="officer" and authored in ["protective_concern","command"] and ("safe" in str(page.get("text","")).to_lower() or authored=="protective_concern"):gesture="safety"
	elif role=="vale" and performance in ["delight","relief"]:gesture="relieved"
	elif role=="mara" and authored=="resolute":gesture="resolve"
	elif expression in ["concern","relieved"]:gesture=expression
	elif authored in ["worried","protective_concern"] or performance in ["concern","vigilance"]:gesture="concern"
	elif authored=="relieved" or performance=="relief":gesture="relieved"
	return gesture if available.has(gesture) else pose if available.has(pose) else "talk"
# Continue is also the explicit next-page affordance on an overflowing line.
# The same action is used for keyboard, controller and pointer; nothing is
# hidden behind a wheel-only interaction.
func dialogue_scroll_remaining(sc:ScrollContainer)->bool:
	if not is_instance_valid(sc):return false
	var bar=sc.get_v_scroll_bar()
	return bar.max_value-bar.page-float(sc.scroll_vertical)>2.0
func refresh_dialogue_continue(sc,b,t):
	if not is_instance_valid(sc) or not is_instance_valid(b) or not is_instance_valid(t):return
	if not is_instance_valid(layer) or not layer.is_ancestor_of(b) or layer.is_queued_for_deletion():return
	b.text="REVEAL TEXT" if t.visible_ratio<1.0 else "READ MORE  ↓" if dialogue_scroll_remaining(sc) else "CONTINUE"
	b.accessibility_name="Reveal dialogue text" if t.visible_ratio<1.0 else "Read next part of dialogue" if dialogue_scroll_remaining(sc) else "Continue conversation"
	b.tooltip_text=b.accessibility_name
func animate_speaker(icon:TextureRect,role:String,expression:String="talk"):
	SynthesisSpeakerMotion.fit_static(icon)
	if not PoseLibrary.has(role):return
	var first=KinesisActors.npc_frame(role,expression,0.0,reduced_scene_motion)
	if first!=null:
		icon.texture=first;icon.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		if not reduced_scene_motion:
			var animated=icon.create_tween().set_loops(2)
			animated.tween_method(func(phase:float):
				if is_instance_valid(icon):
					var tex=KinesisActors.npc_frame(role,expression,phase,false)
					if tex!=null:icon.texture=tex
				,0.0,.999,1.0)
		return
	if reduced_scene_motion:
		var still=PoseLibrary.pose(role,expression);if still!=null:icon.texture=still
		return
	var frames=[]
	for key in ([expression,"talk",expression,"idle"] if expression=="concern" else ["talk","idle","talk","idle"]):
		var frame=PoseLibrary.pose(role,key)
		if frame!=null:frames.append(frame)
	if frames.is_empty():return
	icon.texture=frames[0]
	var animation=icon.create_tween().set_loops(2)
	for frame in frames:
		animation.tween_callback(func():if is_instance_valid(icon):icon.texture=frame)
		animation.tween_interval(.24)
func apply_scene_beat(p:Dictionary):
	if not p.has("sceneAction") or not is_instance_valid(world):return
	if not is_instance_valid(scene_director):
		scene_director=SceneDirector.new();world.add_child(scene_director);scene_director.configure(camera,world.get_node("Objects"),reduced_scene_motion)
	scene_director.play(str(p.sceneAction))
	if str(p.sceneAction)=="phone_ring" and str(p.role)=="phone":
		play_binding_feedback("phone-ring")
		# Only the authored live telephone beat gets a carrier waveform.
		# Filed evidence and later scene visits never replay a false call.
		var phone=world.get_node_or_null("Objects/Point_call") as Node2D
		if is_instance_valid(phone) and not reduced_scene_motion and phone.is_visible_in_tree():
			coherence_cue(world,"phone",world.to_local(phone.global_position)+Vector2(0,-24),.72,36.0,.42)
func show_manifestation_reading(key:String):
	var title_text=""
	var line1=""
	var line2=""
	var stage=str(state.g.returnSpine.artifact)
	match key:
		"independent-trace":
			if not state.g.returnSpine.returned:return
			title_text="MERIDIAN / INDEPENDENT MEASUREMENT";line1="TWO VALID READINGS";line2="Different destinations. No shared instrument."
		"switch-examine":
			if stage not in ["examined","socketed","bound","ready"]:return
			title_text="RETURN SWITCH / LAMP TEST";line1="LAMP UNCHANGED";line2="The doorway reflection shifts."
		"switch-socket":
			if stage not in ["socketed","bound","ready"]:return
			title_text="RETURN SWITCH / SOCKET";line1="11:17 / ADDRESS ALIGNED";line2="Anchored here. Passage not yet verified."
		"switch-ready":
			if stage!="ready":return
			title_text="RETURN SWITCH / INDEPENDENT RETURN";line1="TETHER VERIFIED";line2="The exit light is independent."
		_:return
	rect(layer,Vector2(0,0),Vector2(480,132),Color("#131d22f5"));rect(layer,Vector2(0,0),Vector2(480,21),Color("#0b1318"));rect(layer,Vector2(0,21),Vector2(480,1),GOLD)
	layer.add_child(label(title_text,Vector2(10,3),Vector2(460,16),11,PAPER))
	Manifestation.attach(layer,key,Vector2(12,25),Vector2(142,104),reduced_scene_motion)
	rect(layer,Vector2(163,32),Vector2(1,77),Color("#657269"))
	layer.add_child(label(line1,Vector2(177,36),Vector2(291,18),14,GOLD))
	var sub=label(line2,Vector2(177,60),Vector2(291,55),11,PAPER);sub.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(sub)
	if key=="switch-examine":
		sub.size.x=186.0
		Manifestation.portal_card(layer,Vector2(362,26),Vector2(104,101),reduced_scene_motion,1.25)
# Authored crisis beats are full-frame actual artwork, not a new state owner.
func show_crisis_page(p:Dictionary):
	modal=true;queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;new_layer();layer.name="CrisisWitness"
	var sequence=load("res://scripts/CrisisSequence.gd").new();layer.add_child(sequence)
	sequence.configure(str(p.crisis_sequence),str(state.g.name),reduced_scene_motion)
	var next=button("CONTINUE" if sequence.finished else "SKIP ANIMATION",Vector2(12,260),Vector2(456,23),func():
		if not is_instance_valid(sequence):return
		if not sequence.finished:sequence.finish_now();return
		advance_page())
	next.name="CrisisContinue";next.set_meta("preferred_focus",true);layer.add_child(next)
	sequence.settled.connect(func():if is_instance_valid(next):next.text="CONTINUE";next.tooltip_text="Continue with the observed evidence")
# Presentation projection: only the authored independent reading page has
# this close-up. Reduced motion receives the settled pair immediately.
func show_independent_meridian_trace(parent:Control):
	var atlas_path="res://assets/cinematic/illustrations/meridian-traces/meridian-independent-briefing.webp"
	if not ResourceLoader.exists(atlas_path):return
	var atlas=AtlasTexture.new();atlas.atlas=load(atlas_path);atlas.filter_clip=true
	atlas.region=Rect2(5*256,5*183,256,183) if reduced_scene_motion else Rect2(0,0,256,183)
	rect(parent,Vector2(6,5),Vector2(468,134),Color("#10191ef7"))
	rect(parent,Vector2(6,5),Vector2(468,1),Color("#b59b6c"))
	parent.add_child(label("INDEPENDENT OBSERVATIONS",Vector2(18,12),Vector2(427,17),12,GOLD))
	var observation=image(parent,atlas,Vector2(20,29),Vector2(196,105));observation.name="MeridianIndependentTrace";observation.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	parent.add_child(label("DIRECTORATE",Vector2(227,33),Vector2(220,13),10,Color("#a5dbca")))
	rect(parent,Vector2(228,49),Vector2(176,1),Color("#a5dbca"))
	parent.add_child(label("MERIDIAN",Vector2(227,58),Vector2(220,13),10,Color("#eabb7c")))
	rect(parent,Vector2(228,73),Vector2(176,1),Color("#eabb7c"))
	parent.add_child(label("BOTH READINGS VALID / NO SHARED FEED",Vector2(227,82),Vector2(239,24),9,PAPER))
	observation.set_meta("trace_frame",35 if reduced_scene_motion else 0)
	if not reduced_scene_motion:
		var playback=observation.create_tween()
		playback.tween_method(func(v:float):
			if not is_instance_valid(observation):return
			var n=clampi(int(v),0,35)
			atlas.region=Rect2((n%6)*256,int(n/6)*183,256,183)
			observation.set_meta("trace_frame",n)
			,0.0,35.999,3.0)
func show_speaker_page(p:Dictionary,role:String,face:Texture2D):
	modal=true;queue.clear();wanted_point={};new_layer()
	layer.name="BureauSpeakerDialogue"
	if p.get("training_record","") in ["june","rhea"]:OpeningArt.stage(layer,str(p.training_record),reduced_scene_motion)
	var illustration=str(p.get("illustration",""))
	if illustration=="dark-shopfront-chalk" and state.g.map=="dark_street" and int(state.g.liminalChapter.loop)>=2:
		var marked=PhysicalProps.inspection_texture("realm-signal",state)
		if marked!=null:
			rect(layer,Vector2(255,8),Vector2(219,124),Color("#14191aee"))
			rect(layer,Vector2(255,8),Vector2(219,1),Color("#867c62"))
			var witness=image(layer,marked,Vector2(264,10),Vector2(202,105));witness.name="StreetChalkCloseup";witness.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			layer.add_child(label("THE CHALK STAYED",Vector2(266,114),Vector2(196,14),10,Color("#d1c7b1")))
	if illustration=="ward-personnel-photo" and role=="rhea" and state.g.map=="lab":
		var photograph=load("res://assets/cinematic/illustrations/ward-personnel-photo.webp") as Texture2D
		if photograph!=null:
			bureau_surface(layer,Vector2(248,7),Vector2(226,124),BureauTheme.AMBER,12)
			var memory=image(layer,photograph,Vector2(255,12),Vector2(212,99),true);memory.name="WardPersonnelPhotograph";memory.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;memory.clip_contents=true
			layer.add_child(label("E. WARD  /  STATUS: MISSING",Vector2(260,113),Vector2(205,15),10,PAPER))
	if illustration=="lost-property-satchel" and state.g.map=="dark_lost_property":
		var bag=PhysicalProps.inspection_texture("lost-property-bag",state)
		if bag!=null:
			rect(layer,Vector2(255,8),Vector2(219,124),Color("#14191aee"))
			rect(layer,Vector2(255,8),Vector2(219,1),Color("#867c62"))
			var closeup=image(layer,bag,Vector2(264,12),Vector2(202,101));closeup.name="LostPropertyCloseup";closeup.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			layer.add_child(label("JUNE’S BAG",Vector2(266,114),Vector2(196,14),10,Color("#d1c7b1")))
	if illustration in ["meridian-vale-mercer","meridian-rao","meridian-return-switch"]:
		var scenario=load("res://assets/cinematic/illustrations/"+illustration+".webp") as Texture2D
		if scenario!=null:
			var crop=AtlasTexture.new();crop.atlas=scenario;crop.region=Rect2(0,scenario.get_height()*.22 if illustration=="meridian-return-switch" else 0.0,scenario.get_width(),scenario.get_width()*142.0/480.0)
			var dramatic_plate=image(layer,crop,Vector2(0,0),Vector2(480,142),true);dramatic_plate.name="MeridianScenePlate";dramatic_plate.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			dramatic_plate.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;dramatic_plate.clip_contents=true
			if not reduced_scene_motion:
				dramatic_plate.modulate.a=0.0;dramatic_plate.create_tween().tween_property(dramatic_plate,"modulate:a",1.0,.25)
	if illustration=="cross-domain-divergence":
		var trace=load("res://assets/cinematic/illustrations/cross-domain-divergence.webp") as Texture2D
		if trace!=null:
			var plate=image(layer,trace,Vector2(0,0),Vector2(480,142),true);plate.name="CrossDomainTrace";plate.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			rect(layer,Vector2(0,0),Vector2(480,19),Color("#101719ed"))
			layer.add_child(label("RECONSTRUCTED OBSERVATION  /  DESTINATION DIVERGENCE",Vector2(8,2),Vector2(464,14),10,PAPER))
			if not reduced_scene_motion:
				plate.modulate.a=0.0;plate.create_tween().tween_property(plate,"modulate:a",1.0,.22);Parallax.divergence(plate,false)
	if p.has("disposition_visual") and state.flag("resolved") and str(p.disposition_visual)==str(state.g.decision):
		var art=PlaceNarrative.tray_art(str(state.g.decision))
		if art!=null:
			bureau_surface(layer,Vector2(258,7),Vector2(216,121),BureauTheme.AMBER,12)
			var measure=image(layer,art,Vector2(276,24),Vector2(180,78),true);measure.name="DispositionObjectCloseup";measure.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			var label_text={"protect":"REFUGE PROTECTED","monitor":"FOLLOW-UP REQUESTED","secure":"SECURITY REVIEW ORDERED"}.get(str(state.g.decision),"")
			layer.add_child(label(label_text,Vector2(268,104),Vector2(196,15),10,GOLD))
	if p.has("manifestation"):show_manifestation_reading(str(p.manifestation))
	if role=="rao" and bool(p.get("meridian_trace",false)):show_independent_meridian_trace(layer)
	if role in ["rao","soren"]:
		rect(layer,Vector2(288,111),Vector2(186,28),Color("#172b2bee"))
		var emblem=image(layer,load("res://assets/ui/meridian/meridian-primary.png"),Vector2(295,113),Vector2(23,23));emblem.name="MeridianCommsEmblem";emblem.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		layer.add_child(label("MERIDIAN / IN PERSON" if p.get("meridian_in_person",false) else "MERIDIAN / REMOTE COMMS",Vector2(324,117),Vector2(146,15),10,Color("#d9d9c4")))
	rect(layer,Vector2(6,142),Vector2(468,140),Color("#151719f7"));rect(layer,Vector2(6,142),Vector2(468,2),GOLD)
	rect(layer,Vector2(16,132),Vector2(125,125),Color("#25292d"))
	var portrait=image(layer,face,Vector2(16,132),Vector2(125,125),true);portrait.name="ConversationPortrait";portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var staff_style=DirectorateStaff.is_staff(role)
	var custom_profile=dialogue_profile(role)
	var custom_style=RecruitAppearance.valid(custom_profile)
	var entity_scene=role=="entity" and state.data.entities.has(str(p.get("entity_id","")))
	var icon=image(layer,face if entity_scene else RecruitAppearance.sprite_texture(custom_profile) if custom_style else texture("map-"+role),Vector2(112,208),Vector2(28,47));icon.name="SpeakerSprite"
	if entity_scene or role in ["rao","soren"]:icon.hide()
	if custom_style:
		portrait.material=RecruitAppearance.material(custom_profile,true);icon.material=RecruitAppearance.material(custom_profile,false)
	layer.add_child(label(str(p.speaker).to_upper(),Vector2(153,152),Vector2(306,20),14,GOLD))
	rect(layer,Vector2(153,174),Vector2(302,1),Color("#6b8179"))
	var sc=ScrollContainer.new();sc.name="DialogueTextScroll";sc.position=Vector2(153,178);sc.size=Vector2(304,74);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var t=Label.new();t.name="DialogueText";t.text=str(p.text);t.custom_minimum_size.x=292;t.add_theme_font_size_override("font_size",12);t.add_theme_color_override("font_color",PAPER);t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;sc.add_child(t)
	var group=str(p.get("humanityScene",""))
	var next=button("CONTINUE",Vector2(10,262),Vector2(456 if group.is_empty() else 300,22),advance_conversation)
	next.name="DialogueContinue";next.set_meta("preferred_focus",true);layer.add_child(next)
	if not group.is_empty():
		var skip=button("SKIP SCENE",Vector2(318,262),Vector2(148,22),func():skip_humanity_scene(group));skip.name="SkipHumanityScene";layer.add_child(skip)
	dialogue_text=t
	var rate=float(TEXT_RATES[text_speed])
	t.visible_ratio=1.0 if rate<=0.0 else 0.0
	animate_dialogue_portrait(portrait,role,t,custom_style or not str(p.get("vitalityBeat","")).is_empty() or not str(p.get("manifestationBeat","")).is_empty())
	var physical_pose=dialogue_gesture(p,role)
	if not entity_scene and role not in ["rao","soren"]:
		# Use the same bounded authored motion as the opening. Main characters
		# no longer repeat a gesture after the spoken line has settled.
		if SynthesisSpeakerMotion.attach(icon,t,"recruit" if custom_style else role,physical_pose,custom_profile,reduced_scene_motion)==null:animate_speaker(icon,role,physical_pose)
	sc.get_v_scroll_bar().value_changed.connect(func(_value):refresh_dialogue_continue(sc,next,t))
	sc.get_v_scroll_bar().changed.connect(func():refresh_dialogue_continue(sc,next,t))
	refresh_dialogue_continue.call_deferred(sc,next,t)
	if rate>0.0:
		dialogue_reveal=t.create_tween();dialogue_reveal.tween_property(t,"visible_ratio",1.0,clampf(float(t.text.length())/rate,.2,3.5))
		dialogue_reveal.tween_callback(func():refresh_dialogue_continue(sc,next,t))
func advance_conversation():
	if is_instance_valid(dialogue_text):
		var sc=dialogue_text.get_parent() as ScrollContainer
		var next=layer.get_node_or_null("DialogueContinue") as Button if is_instance_valid(layer) else null
		if dialogue_text.visible_ratio<1.0:
			if dialogue_reveal and dialogue_reveal.is_valid():dialogue_reveal.kill()
			dialogue_text.visible_ratio=1.0;refresh_dialogue_continue(sc,next,dialogue_text);return
		if dialogue_scroll_remaining(sc):
			sc.scroll_vertical+=maxi(1,int(sc.size.y)-15);refresh_dialogue_continue(sc,next,dialogue_text);return
	advance_page()
func skip_humanity_scene(group:String):
	if group.is_empty():return
	if dialogue_reveal and dialogue_reveal.is_valid():dialogue_reveal.kill()
	while not page_queue.is_empty() and str(page_queue[0].get("humanityScene",""))==group:page_queue.pop_front()
	advance_page()
func set_recorded_training_hold(hold:bool):
	if not is_instance_valid(world):return
	var field=world.get_node_or_null("Objects/AttendanceCaseField")
	if is_instance_valid(field):field.set_pre_record(hold)
# Native equivalents of the Rhea evaluation graphic: shared institutional
# typography, a sweeping diagonal panel and full canonical character portrait.
# The player's next line is retained verbatim and never consumed by the card.
var cast_intro_layer:Control
var cast_intro_motion:Tween
var cast_intro_done:Callable
var cast_intro_role:String=""
var cast_intro_persist:bool=true
var cast_intro_previous_modal:bool=false
var cast_intro_seen_session:Array=[]
func cancel_cast_intro():
	if cast_intro_motion and cast_intro_motion.is_valid():cast_intro_motion.kill()
	if is_instance_valid(cast_intro_layer):clear(cast_intro_layer)
	cast_intro_layer=null;cast_intro_role="";cast_intro_done=Callable()
func try_cast_intro(role:String,done:Callable,persist:bool=true)->bool:
	# Headless native qualification does not interrupt dialogue for cinematic
	# playback, just as the existing Rhea film does. Rendered web/desktop do.
	if DisplayServer.get_name()=="headless" or not state.cast_intro_available(role) or role in cast_intro_seen_session:return false
	return show_cast_intro(role,done,persist)
func show_cast_intro(role:String,done:Callable,persist:bool=true)->bool:
	if not state.cast_intro_available(role) or is_instance_valid(cast_intro_layer):return false
	var card=State.CastIntroductions.profile(role)
	var face=speaker_portrait(role)
	if role=="vale":
		var delighted="res://assets/vitality/expressions/vale-delight.webp"
		if ResourceLoader.exists(delighted):face=load(delighted)
	if card.is_empty() or face==null:return false
	cast_intro_previous_modal=modal;modal=true;queue.clear();wanted_point={};held=Vector2i.ZERO;stick=Vector2i.ZERO
	cast_intro_role=role;cast_intro_done=done;cast_intro_persist=persist
	request_character_reprise(str(card.get("cue","")))
	cast_intro_layer=Control.new();cast_intro_layer.name="CastIntroduction";cast_intro_layer.size=Vector2(480,288);cast_intro_layer.clip_contents=true;cast_intro_layer.mouse_filter=Control.MOUSE_FILTER_STOP
	screen.add_child(cast_intro_layer);cast_intro_layer.z_index=70
	var accent=Color(str(card.accent));var shell=cast_intro_layer
	rect(shell,Vector2.ZERO,Vector2(480,288),Color("#09151b"))
	var bg_path="res://assets/cinematic/"+str(card.background)
	if ResourceLoader.exists(bg_path):
		var scene=image(shell,load(bg_path),Vector2.ZERO,Vector2(480,288),true);scene.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;scene.modulate=Color("#536266")
	rect(shell,Vector2.ZERO,Vector2(480,288),Color("#07131c87"))
	var swipe=Polygon2D.new();swipe.name="CastDiagonal";swipe.polygon=PackedVector2Array([Vector2(178,0),Vector2(480,0),Vector2(480,288),Vector2(248,288)]);swipe.color=accent;shell.add_child(swipe)
	var edge=Line2D.new();edge.points=PackedVector2Array([Vector2(178,0),Vector2(248,288)]);edge.width=1.4;edge.default_color=GOLD;swipe.add_child(edge)
	# One thin radial tick ring recalls the original animated Rhea motif.
	var ring=Line2D.new();ring.width=.65;ring.default_color=Color(GOLD,.48)
	var pts=PackedVector2Array()
	for n in range(49):pts.append(Vector2(270,141)+Vector2.from_angle(float(n)*TAU/48.0)*112.0)
	ring.points=pts;swipe.add_child(ring)
	var portrait=image(shell,face,Vector2(221,0),Vector2(259,288),true);portrait.name="CastPortrait";portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;portrait.clip_contents=true
	var slate=Control.new();slate.name="CastIdentityBlock";slate.size=Vector2(305,288);slate.mouse_filter=Control.MOUSE_FILTER_IGNORE;shell.add_child(slate)
	rect(slate,Vector2(0,62),Vector2(250,188),Color("#08141cf1"))
	rect(slate,Vector2(0,62),Vector2(250,2),accent)
	var title=label(str(card.title),Vector2(15,72),Vector2(236,20),10,GOLD);slate.add_child(title)
	var name=label(str(card.name),Vector2(14,91),Vector2(237,48),31,PAPER);name.name="CastName";slate.add_child(name)
	rect(slate,Vector2(16,140),Vector2(204,1),Color(accent,.9))
	var description=label(str(card.description),Vector2(16,146),Vector2(219,48),10,PAPER);description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;description.name="CastDescription";slate.add_child(description)
	var quote=label("“"+str(card.quote)+"”",Vector2(16,198),Vector2(221,45),12,Color("#e3cca0"));quote.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;quote.name="CastQuote";slate.add_child(quote)
	var classification="EXTERNAL CONTACT / MERIDIAN" if role in ["rao","soren"] else "FIELD CONTACT / STILLWATER" if role in ["mara","theo","lena"] else "DIRECTORATE / PERSONNEL FILE"
	var ident=label(classification,Vector2(16,15),Vector2(245,16),9,Color("#d0c8ad"));shell.add_child(ident)
	var proceed=button("CONTINUE",Vector2(16,260),Vector2(167,22),finish_cast_intro);proceed.name="ContinueCastIntro";shell.add_child(proceed);proceed.call_deferred("grab_focus")
	if not reduced_scene_motion:
		cast_intro_motion=create_tween().set_parallel(true)
		cast_intro_motion.tween_property(swipe,"position",Vector2.ZERO,.48).from(Vector2(305,0)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		cast_intro_motion.tween_property(portrait,"position",Vector2(221,0),.54).from(Vector2(482,0)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		cast_intro_motion.tween_property(slate,"position",Vector2.ZERO,.37).from(Vector2(-256,0)).set_delay(.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		cast_intro_motion.tween_property(description,"modulate:a",1.0,.22).from(0.0).set_delay(.59)
		cast_intro_motion.tween_property(quote,"modulate:a",1.0,.24).from(0.0).set_delay(.73)
	return true
func finish_cast_intro():
	if not is_instance_valid(cast_intro_layer):return
	var who=cast_intro_role;var done=cast_intro_done;var persist=cast_intro_persist
	var prior_modal=cast_intro_previous_modal
	cast_intro_seen_session.append(who);cancel_cast_intro()
	state.acknowledge_cast_intro(who,persist)
	modal=prior_modal
	if done.is_valid():done.call()

func advance_page():
	if page_queue.is_empty():
		# Completion is a one-shot delivery, even when the next panel is
		# another choice rather than a close. Reset before calling it so a
		# nested show_pages() owns its new completion independently.
		var completed=panel_done
		panel_done=Callable()
		if completed.is_valid():completed.call()
		else:close_panel()
		return
	var p=page_queue.pop_front()
	var role=dialogue_role(p)
	request_narrative_music(str(p.get("music_cue","")))
	if not p.has("music_cue"):request_character_reprise(str(p.get("leitmotif_cue","")))
	if not p.has("crisis_sequence") and try_cast_intro(role,func():present_dialogue_page(p)):return
	present_dialogue_page(p)
func present_dialogue_page(p:Dictionary):
	set_recorded_training_hold(bool(p.get("pre_breach",false)))
	if p.has("crisis_sequence"):
		show_crisis_page(p);return
	if p.has("record_id") and not state.institutional_record(str(p.record_id)).is_empty():
		show_institutional_record(str(p.record_id),advance_page);return
	apply_scene_beat(p)
	var role=dialogue_role(p)
	if role=="recruit" and str(p.get("speaker","")).to_upper()=="RECRUIT" and not str(state.g.get("name","")).is_empty():p.speaker=state.g.name
	var portrait="map-"+role
	if not ResourceLoader.exists("res://assets/sprites/"+portrait+".png") and role not in ["nell","jonah"]:portrait=""
	var face=dialogue_performance_face(p,role)
	if role=="entity" and state.data.entities.has(str(p.get("entity_id",""))):
		var entity_id=str(p.entity_id)
		if ResourceLoader.exists("res://assets/sprites/"+entity_id+"-front.png"):face=battle_actor_texture(entity_id+"-front")
	if face!=null:show_speaker_page(p,role,face)
	else:
		var actions=[["CONTINUE",advance_page]]
		var group=str(p.get("humanityScene",""))
		if not group.is_empty():actions.append(["SKIP SCENE",func():skip_humanity_scene(group)])
		show_panel(p.speaker,p.text,actions,str(p.get("asset",portrait)))
func close_panel(refresh_objects:bool=true):
	restore_boss_approach()
	if not post_return_quiet_cast.is_empty():restore_post_return_quiet()
	var soundtrack_was_open=is_instance_valid(soundtrack_menu)
	stop_soundtrack_preview()
	if state.direct_exposure_active():return
	set_recorded_training_hold(false)
	clear_personhood_guest()
	if is_instance_valid(recording_silence_timer):recording_silence_timer.stop();recording_silence_timer=null
	state.cancel_starter_experiment()
	clear_portable_overlay()
	if battle_animating or bond_animating or state.elevator_in_transit():return
	if dialogue_reveal and dialogue_reveal.is_valid():dialogue_reveal.kill()
	dialogue_text=null;dialogue_reveal=null
	if state.lab_intro_pending():state.complete_lab_intro();state.save_case()
	if is_instance_valid(scene_director):scene_director.reset();scene_director=null
	if not interference_active_id.is_empty():
		interference_duck=false
		if is_instance_valid(music):music.volume_db=field_music_gain()
		interference_active_id=""
		if interference_tween and interference_tween.is_valid():interference_tween.kill()
		restore_crisis_camera()
		if is_instance_valid(world):InterferenceField.restore(world,state);MaterialisDamage.restore(world,state);CrisisInspection.restore(world,state)
	if modal and is_instance_valid(layer):arm_projection_click_guard(get_viewport().get_mouse_position())
	clear(layer);layer=null;modal=false;page_queue.clear();panel_done=Callable()
	if not soundtrack_was_open:clear_music_context()
	episode_conclusion_presenting=false;refresh_hud(refresh_objects)
	if not running and (controller_profile=="Steam Deck" or not Input.get_connected_joypads().is_empty()):call_deferred("focus_title_controller")
func show_menu():
	if bond_animating or state.elevator_in_transit() or state.lab_intro_pending():return
	if not running or battle_animating or state.g.battle!=null:return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="FieldTerminal"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),Color("#ba564b"),37)
	layer.add_child(label("DIRECTORATE   /   OPERATIONS",Vector2(23,15),Vector2(305,13),9,Color("#cbb78c")))
	layer.add_child(label("FIELD TERMINAL  /  "+state.g.name.to_upper(),Vector2(23,27),Vector2(239,19),14,PAPER))
	layer.add_child(button("DISPLAY",Vector2(263,20),Vector2(60,23),show_presentation_settings))
	layer.add_child(button("AUDIO",Vector2(326,20),Vector2(53,23),show_audio_settings))
	var soundtrack=button("SOUNDTRACK",Vector2(382,20),Vector2(76,23),show_soundtrack_player);soundtrack.add_theme_font_size_override("font_size",10);layer.add_child(soundtrack)
	var q=state.main_assignment()
	rect(layer,Vector2(23,56),Vector2(226,183),BureauTheme.ARCHIVE)
	rect(layer,Vector2(23,56),Vector2(226,3),BureauTheme.RED)
	layer.add_child(label(str(q.get("status","OPEN FILE  /  ACTIVE CASE")),Vector2(32,65),Vector2(208,14),10,Color("#51575a")))
	var heading=str(q.title).to_upper()
	var title=label(heading,Vector2(32,81),Vector2(208,34),19 if heading.length()<=22 else 15,BureauTheme.INK);title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;title.tooltip_text=heading;layer.add_child(title)
	# The active instruction is never truncated into a different meaning.
	# Short objectives fit naturally; long authored explanations scroll inside
	# the case paper instead of clipping under location and progress.
	var obj_scroll=ScrollContainer.new();obj_scroll.name="CaseObjectiveScroll";obj_scroll.position=Vector2(32,116);obj_scroll.size=Vector2(208,57);obj_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;obj_scroll.focus_mode=Control.FOCUS_ALL;obj_scroll.accessibility_name="Current investigation objective";layer.add_child(obj_scroll)
	var body=Label.new();body.name="CaseObjectiveText";body.text=str(q.description);body.custom_minimum_size.x=197;body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;body.clip_text=false;body.mouse_filter=Control.MOUSE_FILTER_IGNORE;body.add_theme_font_override("font",BureauTheme.font_for(11,body.text));body.add_theme_font_size_override("font_size",11);body.add_theme_color_override("font_color",BureauTheme.INK);obj_scroll.tooltip_text=body.text;obj_scroll.add_child(body)
	rect(layer,Vector2(32,176),Vector2(208,1),Color("#a5adb3"))
	layer.add_child(label(str(q.location).to_upper(),Vector2(32,180),Vector2(207,14),10,Color("#51575a")))
	var milestone_count=maxi(0,int(q.total))
	var segment=minf(18.0,208.0/maxf(1.0,float(milestone_count)))
	for i in range(milestone_count):
		rect(layer,Vector2(32+i*segment,197),Vector2(maxf(1.0,segment-3.0),4),BureauTheme.RED if i<int(q.done) else Color("#b9b9b2"))
	layer.add_child(label(str(q.done)+"/"+str(q.total)+" MILESTONES    /    "+str(int(state.g.credits))+" CR",Vector2(32,204),Vector2(209,13),10,BureauTheme.INK))
	var mode=button("FIELD MODE / "+str(state.g.difficulty).to_upper(),Vector2(32,218),Vector2(208,19),func():show_difficulty_options(false));layer.add_child(mode)
	# Operations are grouped by purpose rather than a long undifferentiated menu.
	var groups=[
		["INVESTIGATION", [["CASE FILE","dossier",show_journal],["RESEARCH","dossier",show_research_archive],["MAP / TRANSIT","dossier",show_local_map],["FIELD MANUAL","dossier",show_field_manual]]],
		["FIELD PERSONNEL", [["PARTY","party",show_party],["FIELD KIT","bind",show_kit],["ALTERED ITEMS","protocol",show_artifacts],["EDIT RECRUIT / APPEARANCE","party",func():show_recruit_creator(false)]]],
		["CASE MANAGEMENT", [["SAVE","dossier",save_from_terminal],["LOCAL SAVES","dossier",show_save_shelf],["TITLE","withdraw",return_to_title]]]]
	groups[2][1].append(["RETURN TO BODY" if state.g.map==State.Interstice.MAP else "INTERSTICE","party",request_projection])
	for section in range(groups.size()):
		var y=53+section*62;layer.add_child(label(groups[section][0],Vector2(263,y),Vector2(195,12),9,GOLD))
		var commands=groups[section][1]
		for i in range(commands.size()):
			var cmd=commands[i];var caption=str(cmd[0])
			var shown="EDIT RECRUIT" if caption=="EDIT RECRUIT / APPEARANCE" else "PROJECT" if caption=="ASTRAL PROJECTION" else "RETURN BODY" if caption=="RETURN TO BODY" else caption
			var c=button(shown,Vector2(263+(i%2)*98,y+14+floori(i/2.0)*22),Vector2(95,21),cmd[2])
			c.tooltip_text=caption;c.accessibility_name=caption;c.add_theme_font_size_override("font_size",9)
			decorate_command(c,"",Color("#b7cdb6"));c.set_meta("preferred_focus",section==0 and i==0)
			if caption=="EDIT RECRUIT / APPEARANCE":c.name="EditRecruit"
			if caption=="RESEARCH":c.name="TerminalResearchArchive";c.accessibility_name="Research Archive"
			if caption=="INTERSTICE":c.name="TerminalInterstice";c.tooltip_text="Project to the Interstice" if state.projection_available() else State.Interstice.unavailable_reason(state.g,state.data,state.traversal_definitions)
			layer.add_child(c)
	layer.add_child(button("RETURN TO FIELD",Vector2(23,244),Vector2(435,23),close_panel))
# The transport never reassigns music_key, director context, or gameplay state.
func show_soundtrack_player():
	if not running or state.g.battle!=null or scored_story_film:return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="Soundtrack"
	if music_fade and music_fade.is_valid():music_fade.kill()
	spare_music.stop();music.volume_db=field_music_gain()
	music.stream_paused=true;ambience.stream_paused=true
	soundtrack_menu=preload("res://scripts/SoundtrackPlayer.gd").new()
	layer.add_child(soundtrack_menu);soundtrack_menu.configure(self)
func stop_soundtrack_preview():
	if not is_instance_valid(soundtrack_menu):return
	soundtrack_menu.stop_preview()
	soundtrack_menu=null
	var should_pause=audio_suspended or scored_story_film
	if is_instance_valid(music):music.stream_paused=should_pause
	if is_instance_valid(spare_music):spare_music.stream_paused=should_pause
	if is_instance_valid(ambience):ambience.stream_paused=should_pause
func show_field_manual():
	show_field_handbook("field")
func show_controls_manual():
	show_field_handbook("controls")
func show_tactical_manual():
	show_field_handbook("combat")
func show_field_handbook(topic:String):
	var handbook=preload("res://scripts/FieldHandbook.gd")
	if not handbook.TITLES.has(topic):topic="field"
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="FieldHandbook"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),Color("#b45142"),35)
	layer.add_child(label("DIRECTORATE / RECRUIT FIELD HANDBOOK",Vector2(18,14),Vector2(441,20),15,PAPER))
	rect(layer,Vector2(18,47),Vector2(132,196),Color("#182128"))
	rect(layer,Vector2(157,47),Vector2(298,196),Color("#111b23"))
	var title=label(str(handbook.TITLES[topic]),Vector2(165,49),Vector2(187,20),13,GOLD);title.name="HandbookTitle";layer.add_child(title)
	var tabs=handbook.TOPICS
	for i in range(tabs.size()):
		var id=str(tabs[i][0]);var selected=id==topic
		var tab=button(str(tabs[i][1]),Vector2(22,52+i*30),Vector2(124,26),func():show_field_handbook(id))
		tab.name="Handbook_"+id;tab.set_meta("selected_topic",selected);tab.set_meta("preferred_focus",selected)
		tab.add_theme_font_size_override("font_size",10);tab.alignment=HORIZONTAL_ALIGNMENT_LEFT
		decorate_command(tab,"",GOLD if selected else BureauTheme.STEEL,selected)
		tab.accessibility_name=str(tabs[i][1])+(" · selected" if selected else "")
		layer.add_child(tab)
	var content=ScrollContainer.new();content.name="HandbookContent";content.position=Vector2(164,70);content.size=Vector2(288,175);content.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;content.focus_mode=Control.FOCUS_ALL;content.accessibility_name="Handbook article / "+str(handbook.TITLES[topic]);layer.add_child(content)
	var up=button("UP",Vector2(359,49),Vector2(43,19),func():content.scroll_vertical=maxi(0,content.scroll_vertical-125));up.name="HandbookPageUp";up.accessibility_name="Page up in handbook article";up.tooltip_text=up.accessibility_name;layer.add_child(up)
	var down=button("DOWN",Vector2(406,49),Vector2(46,19),func():content.scroll_vertical+=125);down.name="HandbookPageDown";down.accessibility_name="Page down in handbook article";down.tooltip_text=down.accessibility_name;layer.add_child(down)
	var list=VBoxContainer.new();list.custom_minimum_size.x=274;list.size_flags_horizontal=Control.SIZE_EXPAND_FILL;list.add_theme_constant_override("separation",4);content.add_child(list)
	var partner_name="" if state.g.party.is_empty() else data_name(str(state.g.party[0].id))
	for section in handbook.sections(topic,current_field_objective(),partner_name,controller_profile):
		var heading=Label.new();heading.text=str(section[0]);heading.add_theme_font_size_override("font_size",10);heading.add_theme_color_override("font_color",GOLD);list.add_child(heading)
		var body=Label.new();body.text=str(section[1]);body.custom_minimum_size.x=270;body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;body.add_theme_font_size_override("font_size",12);body.add_theme_color_override("font_color",PAPER);list.add_child(body)
		var divider=HSeparator.new();list.add_child(divider)
	var back=button("RETURN TO TERMINAL",Vector2(18,250),Vector2(188,23),show_menu);back.name="HandbookReturn";layer.add_child(back)
	layer.add_child(button("CASE FILE",Vector2(213,250),Vector2(115,23),show_journal))
	var party_button=button("PARTY",Vector2(334,250),Vector2(124,23),show_party);party_button.disabled=state.g.party.is_empty();layer.add_child(party_button)
func show_local_map():
	if not running or state.g.battle!=null or state.elevator_in_transit() or state.lab_intro_pending():return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="FieldMapTerminal"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.RED,34)
	layer.add_child(label("DIRECTORATE / LOCAL SURVEY",Vector2(22,17),Vector2(434,22),16,PAPER))
	var d=state.local_map_details(attachment_carry)
	layer.add_child(label(d.name.to_upper(),Vector2(22,43),Vector2(430,16),12,GOLD))
	var map_control=load("res://scripts/LocalFieldMap.gd").new()
	map_control.position=Vector2(22,62);map_control.size=Vector2(305,174);map_control.configure(d);layer.add_child(map_control)
	var info=label("CURRENT POSITION",Vector2(339,65),Vector2(118,22),11,BureauTheme.AMBER);info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(info)
	var routes=ScrollContainer.new();routes.position=Vector2(338,88);routes.size=Vector2(121,74);routes.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(routes)
	var list=VBoxContainer.new();list.custom_minimum_size.x=106;list.add_theme_constant_override("separation",2);routes.add_child(list)
	for o in d.get("objectives",[]):
		if o.kind!="point":continue
		var target:Vector2i=o.target
		var short_label={"register":"MERCER","story-punchclock":"CLOCK","story-quality-misdirected-mail":"MAIL SHELF","rhea-reception":"RHEA","rhea-field":"RHEA","rhea-form":"FOLDED FORM","mile-receiver":"RECEIVER","story-quality-empty-queue":"EMPTY QUEUE","registerClue":"REGISTER","broadcastClue":"RADIO","rhea-midpoint":"RHEA","rhea-closing":"RHEA","training":"VALE","story-notice":"NOTICE","story-guest-four-card":"POSTCARD","story-guest-four-case":"SUITCASE","story-guest-eight-tape":"CASSETTE","story-guest-eight-screen":"TELEVISION","story-guest-twelve-meal":"THREE PLACES","story-guest-twelve-bird":"PAPER BIRD","guest12-memory":"ALCOVE"}.get(str(o.id),str(o.label))
		var dest=button(("OPT " if o.optional else "GOAL ")+str(short_label).to_upper(),Vector2.ZERO,Vector2(103,20),func():map_control.select_target(target));dest.custom_minimum_size=Vector2(103,19);dest.tooltip_text=str(o.label);list.add_child(dest)
	for e in d.exits:
		var target:Vector2i=e.target;var short=str(e.label).get_slice(" / ",str(e.label).get_slice_count(" / ")-1)
		var dest=button(short.to_upper(),Vector2.ZERO,Vector2(103,20),func():map_control.select_target(target));dest.custom_minimum_size=Vector2(103,19);dest.disabled=not e.open;dest.tooltip_text=str(e.label);list.add_child(dest)
	var detail=label("Select a marked destination or tile.",Vector2(339,165),Vector2(119,37),10,PAPER);detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(detail)
	var marker=button("WALK TO MARK",Vector2(339,206),Vector2(119,29),func():
		var route=state.map_route(map_control.selected,attachment_carry)
		if route.is_empty():return
		close_panel();queue=route.steps;wanted_point={})
	marker.name="WalkToMapMark";marker.disabled=true;layer.add_child(marker)
	# Legend remains on the surveyed map itself; exits and route details stay separate.
	var legend=Control.new();legend.name="MapLegend";legend.position=Vector2(27,222);legend.size=Vector2(292,12);legend.mouse_filter=Control.MOUSE_FILTER_IGNORE;layer.add_child(legend)
	for item in [[0,"YOU",Color("#b7ffe2")],[48,"EXIT",Color("#d2be8b")],[97,"KNOWN RECORD",Color("#d2be8b")],[197,"GOAL",Color("#abf1d4")]]:
		var x=float(item[0]);var shape=Polygon2D.new();shape.position=Vector2(x+5,6);shape.color=item[2]
		if item[1]=="YOU":
			var points=PackedVector2Array()
			for j in range(16):points.append(Vector2(cos(j*TAU/16),sin(j*TAU/16))*3.3)
			shape.polygon=points
		elif item[1]=="GOAL":
			var ring=Line2D.new();ring.position=shape.position;ring.default_color=item[2];ring.width=1.2;ring.closed=true
			for j in range(20):ring.add_point(Vector2(cos(j*TAU/20),sin(j*TAU/20))*3.8)
			legend.add_child(ring);shape.polygon=PackedVector2Array()
		elif item[1]=="EXIT":shape.polygon=PackedVector2Array([Vector2(-3,-3),Vector2(3,-3),Vector2(3,3),Vector2(-3,3)])
		else:shape.polygon=PackedVector2Array([Vector2(0,-4),Vector2(4,0),Vector2(0,4),Vector2(-4,0)])
		legend.add_child(shape);legend.add_child(label(item[1],Vector2(x+12,0),Vector2(80,12),8,GOLD))
	map_control.target_selected.connect(func(target:Vector2i):
		var r=state.map_route(target,attachment_carry);map_control.set_path(r.get("steps",[]));marker.disabled=r.is_empty() or r.steps.is_empty()
		info.text="MARK "+str(target.x).pad_zeros(2)+":"+str(target.y).pad_zeros(2)
		detail.text="No confirmed path." if r.is_empty() else str(r.steps.size())+(" walkable step." if r.steps.size()==1 else " walkable steps.")
		for e in d.exits:
			if e.target==target:detail.text=e.label+"
"+("Open" if e.open else "Not cleared")
		for q in d.points:
			if q.target==target:detail.text=q.label+"
Approach in field.")
	layer.add_child(button("BACK TO TERMINAL",Vector2(22,244),Vector2(140,24),show_menu))
	var transit=button("FAST TRAVEL",Vector2(170,244),Vector2(140,24),show_fast_travel)
	transit.name="OpenFieldTransit";transit.accessibility_name="Fast travel / Directorate transit";layer.add_child(transit)
	layer.add_child(button("RETURN TO FIELD",Vector2(318,244),Vector2(140,24),close_panel))
	map_control.grab_focus.call_deferred()
func show_fast_travel():
	if not running or busy or field_transitioning or battle_animating or bond_animating or state.g.battle!=null:return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="FieldTransit"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.RED,34)
	layer.add_child(label("DIRECTORATE / SURFACE TRANSIT",Vector2(22,17),Vector2(436,19),15,PAPER))
	layer.add_child(label("CURRENT STOP  /  "+str(state.map_data().name).to_upper(),Vector2(22,38),Vector2(436,12),9,GOLD))
	var status=state.fast_travel_status()
	var enabled=status.ok and not attachment_carry
	var desc=label("Return to a cleared, previously visited location." if enabled else ("Put down the carried object before transit." if attachment_carry else str(status.message)),Vector2(22,54),Vector2(434,27),11,PAPER);desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(desc)
	var routes=state.fast_travel_destinations() if enabled else []
	if routes.is_empty():
		rect(layer,Vector2(22,86),Vector2(436,116),Color("#182128"))
		var message=label("NO ADDITIONAL CLEARED STOPS" if enabled else "TRANSIT TEMPORARILY UNAVAILABLE",Vector2(34,100),Vector2(405,22),14,GOLD);layer.add_child(message)
		var explanation=label("Visit locations on foot to add them to the network." if enabled else "Your current location and case remain unchanged. Return to the field to continue your investigation.",Vector2(34,133),Vector2(408,45),12,PAPER);explanation.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(explanation)
	else:
		for i in range(routes.size()):
			var row:Dictionary=routes[i];var id=str(row.id);var x=22+(i%2)*222;var y=83+floori(i/2.0)*31
			rect(layer,Vector2(x,y),Vector2(214,29),Color("#182128"))
			layer.add_child(label(str(row.region),Vector2(x+7,y+1),Vector2(200,10),8,GOLD))
			var stop=button(str(row.name),Vector2(x+5,y+11),Vector2(204,17),func():confirm_field_transit(id,str(row.name)))
			stop.name="Transit_"+id;stop.accessibility_name="Travel to "+str(row.name);stop.add_theme_font_size_override("font_size",10);stop.set_meta("preferred_focus",i==0);layer.add_child(stop)
	layer.add_child(button("BACK TO MAP",Vector2(22,244),Vector2(214,24),show_local_map))
	layer.add_child(button("RETURN TO FIELD",Vector2(244,244),Vector2(214,24),close_panel))
func confirm_field_transit(id:String,destination:String):
	if attachment_carry:return
	show_panel("CONFIRM FIELD TRANSIT","Travel to "+destination+"? Your case, party and discoveries are preserved.",[["TRAVEL",func():commit_field_transit(id)],["CANCEL",show_fast_travel]])
func commit_field_transit(id:String):
	if attachment_carry or busy or field_transitioning or not running:return
	var maren_returned=State.OrdinaryHours.maren_returned(state.g)
	var result=state.commit_fast_travel(id)
	if not result.ok:
		show_panel("TRANSIT NOT COMPLETED",str(result.message),[["BACK",show_fast_travel]])
		return
	close_panel(false);queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;held=Vector2i.ZERO;stick=Vector2i.ZERO
	music_context="";music_prelude=false;music_context_done=false;music_one_shot=""
	field_transitioning=true;busy=true
	var curtain=ColorRect.new();curtain.name="FieldTransitCurtain";curtain.color=Color("#10191e");curtain.size=Vector2(480,288);curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE;screen.add_child(curtain)
	load_map();movement_dirty=false;movement_unwritten=0;movement_idle=0.0;idle_patrol_unsaved=false;idle_patrol_save_age=0.0
	refresh_music();play_coherence_sound("door_shift","",true)
	if not reduced_scene_motion:
		var fade=curtain.create_tween();fade.tween_property(curtain,"modulate:a",0.0,.35).from(1.0);await fade.finished
	curtain.queue_free();field_transitioning=false;busy=false;refresh_hud()
	if not maren_returned and State.OrdinaryHours.maren_returned(state.g) and not reduced_scene_motion and DisplayServer.get_name()!="headless":await play_ordinary_employee_arrival()
func show_difficulty_options(from_title:bool=false):
	if battle_animating or (not from_title and state.g.battle!=null):return
	modal=true;new_layer();layer.name="FieldDifficulty"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),Color("#b45142"),34)
	layer.add_child(label("PERSONNEL / ENCOUNTER AUTHORIZATION",Vector2(24,18),Vector2(430,22),14,GOLD))
	var active=new_case_mode if from_title else str(state.g.difficulty)
	var index=0
	for name_in in State.Difficulty.MODES:
		var mode=str(name_in);var y=52+index*44
		var c=button(mode.to_upper()+("  /  ACTIVE" if mode==active else ""),Vector2(24,y),Vector2(156,32),func():
			if from_title:
				new_case_mode=mode
				if is_instance_valid(title_mode_button):title_mode_button.text="FIELD MODE / "+mode.to_upper()
				clear(layer);layer=null;modal=false
			else:
				var previous=str(state.g.difficulty)
				if state.set_difficulty(mode):
					if state.save_case():show_menu()
					else:state.set_difficulty(previous);show_panel("FIELD TERMINAL","Unable to persist difficulty; previous mode retained.",[["RETURN",show_menu]]))
		decorate_command(c,"dossier",GOLD,mode==active);layer.add_child(c)
		var explanation=label(str(State.Difficulty.MODES[mode]),Vector2(193,y+2),Vector2(257,34),11,PAPER);explanation.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(explanation);index+=1
	layer.add_child(button("RETURN",Vector2(24,244),Vector2(432,23),func():
		if from_title:clear(layer);layer=null;modal=false
		else:show_menu()))
func save_from_terminal():
	var saved=state.save_case()
	show_panel("FIELD TERMINAL","Case saved." if saved else "Save failed. Your current case remains open.",[["RETURN",show_menu]])
func return_to_title():
	state.save_case();show_title()
func load_presentation_preferences():
	var cfg=ConfigFile.new()
	if cfg.load(PRESENTATION_SETTINGS)==OK:
		var value=str(cfg.get_value("presentation","text_speed","Normal"))
		text_speed=value if TEXT_RATES.has(value) else "Normal"
		reduced_scene_motion=bool(cfg.get_value("presentation","reduce_scene_motion",false))
		guide_active=bool(cfg.get_value("presentation","guide_active",true))
		var mode=str(cfg.get_value("presentation","controller_mode","Automatic"));controller_mode=mode if InputBindings.MODES.has(mode) else "Automatic"
		deck_fullscreen=bool(cfg.get_value("presentation","deck_fullscreen",true))
		var render=str(cfg.get_value("presentation","render_profile","Automatic"));render_profile=render if render in ["Automatic","Full","Balanced","Performance"] else "Automatic"
func save_presentation_preferences():
	var cfg=ConfigFile.new();cfg.set_value("presentation","text_speed",text_speed);cfg.set_value("presentation","reduce_scene_motion",reduced_scene_motion);cfg.set_value("presentation","guide_active",guide_active);cfg.set_value("presentation","controller_mode",controller_mode);cfg.set_value("presentation","deck_fullscreen",deck_fullscreen);cfg.set_value("presentation","render_profile",render_profile);return cfg.save(PRESENTATION_SETTINGS)==OK
func apply_render_profile():
	preload("res://scripts/RitualPhysicalUI.gd").set_profile(render_profile)
	var performance=render_profile=="Performance"
	var balanced=performance or render_profile=="Balanced" or (render_profile=="Automatic" and controller_profile=="Steam Deck")
	var previous=render_scale
	render_scale=.75 if performance else 1.0
	get_window().content_scale_size=Vector2i(720,432) if performance else Vector2i(960,576)
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT if balanced else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	if is_instance_valid(screen):screen.scale=Vector2.ONE*2.0*render_scale
	if is_instance_valid(camera):camera.zoom*=render_scale/previous
func render_profile_label()->String:
	return "GRAPHICS: "+render_profile.to_upper()
func cycle_render_profile(from_title:bool=false):
	var modes=["Automatic","Full","Balanced","Performance"]
	render_profile=modes[(modes.find(render_profile)+1)%modes.size()]
	apply_render_profile();save_presentation_preferences()
	if from_title:show_title_settings()
	else:show_presentation_settings()
func apply_deck_display():
	if OS.has_feature("web") or DisplayServer.get_name()=="headless" or not OS.has_feature("linux"):return
	if controller_profile=="Steam Deck":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if deck_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
func controller_connection_changed(_device:int,connected:bool):
	# Standard/PlayStation pads often leave the selected profile unchanged.
	# Hot-plug must still focus the existing native title without rebuilding it
	# or altering the player's explicit device preference.
	if connected and not running and not modal and not is_instance_valid(get_viewport().gui_get_focus_owner()):
		call_deferred("focus_title_controller")
	if not connected:stick=Vector2i.ZERO;held=Vector2i.ZERO;deck_trigger_held.clear()
	if controller_mode!="Automatic":return
	var next=InputBindings.choose_profile("Automatic")
	if next==controller_profile:return
	controller_profile=InputBindings.install("Automatic");deck_trigger_held.clear();apply_render_profile()
	if controller_profile=="Steam Deck" and deck_fullscreen:apply_deck_display()
	if running:build_hud();refresh_hud()
	elif not modal:call_deferred("focus_title_controller")
func set_controller_mode(mode:String,refresh_panel:bool=true):
	if not InputBindings.MODES.has(mode):return
	controller_mode=mode;controller_profile=InputBindings.install(mode);deck_trigger_held.clear();apply_render_profile()
	save_presentation_preferences()
	if controller_profile=="Steam Deck" and InputBindings.steam_deck_detected():apply_deck_display()
	if running:build_hud();refresh_hud()
	if refresh_panel:show_controller_settings(not running)
func show_controller_settings(from_title:bool):
	modal=true;new_layer();layer.name="ControllerSettings"
	bureau_surface(layer,Vector2(18,14),Vector2(444,260),BureauTheme.RED,33)
	layer.add_child(label("CONTROLS / DEVICE PROFILE",Vector2(28,22),Vector2(420,23),17,PAPER))
	layer.add_child(label("ACTIVE: "+controller_profile.to_upper(),Vector2(28,50),Vector2(420,17),13,GOLD))
	var i=0
	for mode in InputBindings.MODES:
		var choice=str(mode)
		var b=button(choice.to_upper()+(" · ON" if controller_mode==choice else ""),Vector2(28+i*141,69),Vector2(137,25),func():set_controller_mode(choice))
		b.name="Controller"+choice.replace(" ","");b.set_meta("preferred_focus",controller_mode==choice);layer.add_child(b);i+=1
	var layout_text="LEFT STICK / D-PAD — move and navigate\nA — interact / confirm     B — cancel / terminal\nX — partner ability       Y — field study\nL1 — sprint              R1 — astral projection\nVIEW — case file         MENU — terminal\nL2 — field kit           R2 — active party\nL3 — guide               R3 — local map"
	if controller_profile!="Steam Deck":layout_text="WASD / ARROWS or LEFT STICK / D-PAD — move\nE / A — interact       Esc / B — cancel\nQ / X — partner        F / Y — field study\nShift / L1 — sprint    V / R1 — projection\nG / L3 — guide         Tab / Menu — terminal\nJ — case file           P — active party\nI — field kit           L — local map"
	var help=label(layout_text,Vector2(28,103),Vector2(420,106),12,PAPER);help.name="ControllerLayoutGuide";help.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(help)
	if OS.has_feature("linux") and not OS.has_feature("web") and controller_profile=="Steam Deck":layer.add_child(button("DECK DISPLAY / "+("FULLSCREEN" if deck_fullscreen else "WINDOWED"),Vector2(28,211),Vector2(420,23),func():deck_fullscreen=not deck_fullscreen;save_presentation_preferences();apply_deck_display();show_controller_settings(from_title)))
	else:layer.add_child(label("Keyboard / mouse and independent control mappings are retained.",Vector2(28,212),Vector2(420,15),10,GOLD))
	layer.add_child(button("RETURN",Vector2(28,239),Vector2(420,25),func():
		if from_title:show_title_settings()
		else:show_presentation_settings()))
func toggle_field_motion():
	reduced_scene_motion=not reduced_scene_motion;save_presentation_preferences()
	var phenomena=world.get_node_or_null("FieldPhenomena") if is_instance_valid(world) else null
	if phenomena:phenomena.reduced=reduced_scene_motion
	var trace=world.get_node_or_null("ReceiverTraceField") if is_instance_valid(world) else null
	if trace:trace.reduced=reduced_scene_motion
	if is_instance_valid(world):
		for visual in ["LivingAtmosphere","AstralArchitecture","RealmAtmosphere","OutdoorWeather","LastCallField","SynthesisLightfield","VitalityField","CoherenceFieldLoops","VestigiaLivingOverworld"]:
			var node=world.get_node_or_null(visual)
			if node:node.set_reduced(reduced_scene_motion)
		var clock=world.get_node_or_null("Objects/ReceptionClockField")
		if clock:clock.set_reduced(reduced_scene_motion)
		var attendance=world.get_node_or_null("Objects/AttendanceCaseField")
		if attendance:attendance.set_reduced(reduced_scene_motion)
		var phone=world.get_node_or_null("Objects/AttendancePhoneSignal")
		if phone:phone.set_reduced(reduced_scene_motion)
		for sprite in world.find_children("*","Sprite2D",true,false):
			if sprite.has_meta("KinesisProp"):
				for child in sprite.get_children():
					if child is KinesisOverlay:child.reduced=reduced_scene_motion;child.update_frame()
		if not reduced_scene_motion and state.g.map==State.Interstice.MAP:animate_interstice_props(world)
		if reduced_scene_motion and running:
			var objects=world.get_node_or_null("Objects")
			if objects:
				refresh_habitat(objects);refresh_authored_population(objects)
	show_presentation_settings()
func show_presentation_settings():
	if not running or battle_animating or state.g.battle!=null:return
	modal=true;new_layer();layer.name="PresentationSettings"
	bureau_surface(layer,Vector2(18,14),Vector2(444,260),BureauTheme.RED,33)
	layer.add_child(label("FIELD PREFERENCES   /   PERSONNEL",Vector2(28,22),Vector2(420,24),17,PAPER))
	layer.add_child(label("DIALOGUE TEXT SPEED",Vector2(28,55),Vector2(420,18),12,GOLD))
	var i=0
	for mode in TEXT_RATES:
		var value=str(mode);var b=button(value.to_upper()+(" · ACTIVE" if text_speed==value else ""),Vector2(28+i*105,77),Vector2(101,29),func():text_speed=value;save_presentation_preferences();show_presentation_settings());layer.add_child(b);i+=1
	var help=label("Continue: reveal, then advance. Balanced: faster rendering.",Vector2(28,109),Vector2(420,30),12,PAPER);help.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(help)
	layer.add_child(button("SCENE MOTION: REDUCED" if reduced_scene_motion else "SCENE MOTION: STANDARD",Vector2(28,142),Vector2(205,25),toggle_field_motion))
	var graphics=button(render_profile_label(),Vector2(243,142),Vector2(205,25),func():cycle_render_profile(false));graphics.name="GraphicsProfile";graphics.tooltip_text="Full uses display resolution. Balanced: 960×576. Performance: 720×432 with unchanged field of view. Automatic selects Balanced for Steam Deck.";layer.add_child(graphics)
	var ecology=button("ROAMING ENTITIES: "+("ON" if state.g.ecology.enabled else "OFF"),Vector2(28,172),Vector2(420,25),func():
		var prior:bool=state.g.ecology.enabled
		if state.set_ecology_enabled(not prior):
			if not state.save_case():state.set_ecology_enabled(prior)
			refresh_field_objects();show_presentation_settings())
	ecology.name="HabitatEcologyToggle";layer.add_child(ecology)
	if state.conduit!=null:
		ecology.tooltip_text="Optional wild manifestations appear during exploration. Story encounters are unchanged."
		layer.add_child(button("KAPPALINK",Vector2(28,201),Vector2(205,23),show_conduit_settings))
		layer.add_child(button("CONTROLS / "+controller_profile.to_upper(),Vector2(243,201),Vector2(205,23),func():show_controller_settings(false)))
	else:
		layer.add_child(button("CONTROLS / "+controller_profile.to_upper(),Vector2(28,201),Vector2(420,23),func():show_controller_settings(false)))
	layer.add_child(button("BACK TO TERMINAL",Vector2(28,230),Vector2(205,28),show_menu))
	layer.add_child(button("RETURN TO FIELD",Vector2(243,230),Vector2(205,28),close_panel))
func show_audio_settings():
	if not running or battle_animating or state.g.battle!=null:return
	modal=true;new_layer();layer.name="AudioSettings"
	bureau_surface(layer,Vector2(18,14),Vector2(444,260),Color("#b2a173"),33)
	layer.add_child(label("AUDIO  /  RESONANCE",Vector2(28,22),Vector2(420,24),16,GOLD))
	layer.add_child(label("MASTER LEVEL",Vector2(28,48),Vector2(420,15),12,PAPER))
	var master=HSlider.new();master.min_value=-36;master.max_value=0;master.step=1;master.value=master_volume_db;master.position=Vector2(28,64);master.size=Vector2(420,17);master.value_changed.connect(set_master_volume);layer.add_child(master)
	layer.add_child(label("MUSIC LEVEL",Vector2(28,87),Vector2(420,15),12,PAPER))
	var slider=HSlider.new();slider.min_value=-36;slider.max_value=0;slider.step=1;slider.value=music_volume_db;slider.position=Vector2(28,104);slider.size=Vector2(420,17);slider.value_changed.connect(set_music_volume);layer.add_child(slider)
	layer.add_child(label("PROCEDURE EFFECTS",Vector2(28,129),Vector2(420,15),12,PAPER))
	var fx=HSlider.new();fx.name="EffectsVolume";fx.min_value=-60;fx.max_value=0;fx.step=1;fx.value=effects_volume_db;fx.position=Vector2(28,146);fx.size=Vector2(420,17);fx.value_changed.connect(set_effects_volume);layer.add_child(fx)
	layer.add_child(button("MUSIC MUTED" if muted else "MUSIC ON",Vector2(28,174),Vector2(205,24),func():toggle_music();show_audio_settings()))
	var background=button("BACKGROUND: PAUSE" if pause_when_unfocused else "BACKGROUND: PLAY",Vector2(243,174),Vector2(205,24),func():set_pause_when_unfocused(not pause_when_unfocused);show_audio_settings())
	background.name="BackgroundPlayback";background.tooltip_text="Keep audio and cinematics playing while working in KappaDex or another window.";layer.add_child(background)
	layer.add_child(label("Current cue: "+music_key.replace("_"," ").capitalize(),Vector2(28,200),Vector2(420,18),11,GOLD))
	layer.add_child(button("BACK TO TERMINAL",Vector2(28,230),Vector2(205,28),show_menu))
	layer.add_child(button("RETURN TO FIELD",Vector2(243,230),Vector2(205,28),close_panel))
func show_kit():
	if not running or battle_animating or state.g.battle!=null:return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="FieldKit"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),Color("#ba564b"),34)
	layer.add_child(label("FIELD KIT  /  "+str(int(state.g.credits))+" CR",Vector2(22,18),Vector2(212,23),15,GOLD))
	layer.add_child(button("ANCHORS",Vector2(239,18),Vector2(96,23),show_anchor_inventory))
	layer.add_child(button("ALTERED ITEMS",Vector2(340,18),Vector2(118,23),show_artifacts))
	var party_size=state.g.party.size()
	kit_target=clampi(kit_target,0,maxi(0,party_size-1))
	var target="No compatibility partner" if party_size==0 else data_name(state.g.party[kit_target].id)+"   "+str(int(state.g.party[kit_target].hp))+"/"+str(int(state.g.party[kit_target].maxHp))+" HP"
	layer.add_child(label(target,Vector2(22,44),Vector2(340,18),11,PAPER))
	if party_size>1:layer.add_child(button("NEXT PARTNER",Vector2(349,43),Vector2(109,20),func():kit_target=(kit_target+1)%party_size;show_kit()))
	var i=0
	for id in State.SUPPLIES:
		var d=state.supply_details(id,kit_target);var y=69+i*51
		rect(layer,Vector2(22,y),Vector2(436,47),Color("#21353b"));image(layer,texture(d.asset),Vector2(27,y+3),Vector2(36,40))
		layer.add_child(label(d.name+"   ×"+str(d.quantity),Vector2(70,y+3),Vector2(221,18),12,GOLD))
		layer.add_child(label(d.description,Vector2(70,y+21),Vector2(254,22),10,PAPER))
		var use=button("USE",Vector2(331,y+4),Vector2(60,36),func():if state.use_supply(id,kit_target).ok:state.save_case();show_kit())
		use.disabled=not d.usable;use.tooltip_text=d.reason if not d.usable else d.description;use.set_meta("supply_id",id);layer.add_child(use)
		var buy=button("BUY "+str(d.cost),Vector2(395,y+4),Vector2(59,36),func():if state.requisition(id):state.save_case();show_kit())
		buy.disabled=not state.can_requisition() or state.g.credits<d.cost or d.quantity>=99;buy.set_meta("requisition_id",id);buy.tooltip_text="Requisition for "+str(d.cost)+" CR at a supply station.";layer.add_child(buy)
		i+=1
	layer.add_child(label("Requisition available here." if state.can_requisition() else "Visit a recovery or requisition station to buy supplies.",Vector2(22,224),Vector2(430,15),10,GOLD))
	layer.add_child(button("BACK TO TERMINAL",Vector2(22,244),Vector2(214,24),show_menu))
	layer.add_child(button("RETURN TO FIELD",Vector2(244,244),Vector2(214,24),close_panel))
func show_anchor_inventory():
	if not running or battle_animating or state.g.battle!=null:return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="FieldAnchorInventory"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),BureauTheme.AMBER,34)
	layer.add_child(label("CONTAINMENT EQUIPMENT / ANCHOR CASE",Vector2(22,18),Vector2(435,23),14,GOLD))
	var case_art=encounter_asset("anchor","Case")
	if case_art!=null:image(layer,case_art,Vector2(19,55),Vector2(149,148))
	layer.add_child(label("Each anchor commits one procedure.",Vector2(21,206),Vector2(145,32),10,PAPER))
	var i=0
	for name in State.ANCHOR_AFFINITY:
		var y=47+i*38;var art=encounter_asset("anchor",str(name));if art!=null:image(layer,art,Vector2(179,y),Vector2(38,36))
		layer.add_child(label(str(name).to_upper()+"  ·  "+str(int(state.g.anchors.get(name,0)))+" AVAILABLE",Vector2(220,y+1),Vector2(232,17),11,GOLD))
		var affinities=State.ANCHOR_AFFINITY[name];layer.add_child(label("Universal baseline" if affinities.is_empty() else "Matches "+" / ".join(affinities),Vector2(220,y+18),Vector2(235,15),10,PAPER));i+=1
	layer.add_child(button("BACK TO FIELD KIT",Vector2(22,244),Vector2(436,24),show_kit))
func consult_artifact(id:String,done:Callable):
	var d=state.artifact_details(id)
	var result=state.use_artifact(id)
	if result.ok:
		state.save_case();refresh_hud();show_panel(str(d.name).to_upper()+" / TRACE FILED",result.message+"  +8 CR.",[["CONTINUE",done]],d.asset)
func show_artifacts(selected:String=""):
	if selected=="return_switch":show_return_artifact_record();return
	if not running or battle_animating or state.g.battle!=null:return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="AlteredItems"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),Color("#ba564b"),34)
	layer.add_child(label("DIRECTORATE / ALTERED ITEM RECORDS",Vector2(22,18),Vector2(436,22),14,GOLD))
	var items=State.Artifacts.ITEMS.keys()
	if state.causal_return() and state.g.returnSpine.artifact!="none":items.append("return_switch")
	if not items.has(selected):
		selected=str(items[0])
		for key in items:
			if str(key)=="return_switch" or state.artifact_details(str(key)).discovered:selected=str(key);break
	for i in range(items.size()):
		var key=str(items[i]);var d={"name":"RETURN SWITCH","discovered":true} if key=="return_switch" else state.artifact_details(key)
		var width=436.0/items.size();var tab=button(str(d.name).to_upper() if d.discovered else "UNOBSERVED / "+str(i+1).pad_zeros(2),Vector2(22+i*width,48),Vector2(width-4,22),func():show_artifacts(key))
		decorate_command(tab,"dossier",GOLD,key==selected);layer.add_child(tab)
	if selected=="return_switch":show_return_artifact_record();return
	var item=state.artifact_details(selected);var record=item.record
	if item.discovered:
		rect(layer,Vector2(22,76),Vector2(436,159),Color("#21353b"))
		var visual=image(layer,texture(item.asset),Vector2(27,86),Vector2(104,108));visual.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		layer.add_child(label(item.designation,Vector2(141,81),Vector2(306,15),10,GOLD))
		layer.add_child(label(str(item.name).to_upper() if record.bound else "UNRESOLVED RELATION",Vector2(141,98),Vector2(305,20),13,PAPER))
		var t=label(item.description if record.bound else item.requirement,Vector2(141,120),Vector2(304,35),10,PAPER);t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(t)
		var f=label(item.progress_text if item.id=="key" else item.trace if record.traced else item.field_hint if record.bound else str(record.step)+"/"+str(item.steps.size())+" observations",Vector2(141,157),Vector2(304,44),10,PAPER);f.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(f)
		var note=label("TRACE FILED" if record.traced else "Visit the observed field location to use this relation." if record.bound else "Examine the actual object in the field to establish the relation.",Vector2(141,204),Vector2(304,29),10,GOLD)
		note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(note)
	else:
		var t=label("This item has not been observed. Explore the Directorate and inspect unusual objects; combat Anchors do not establish relations with inanimate anomalies.",Vector2(29,95),Vector2(418,94),13,PAPER);t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(t)
	layer.add_child(button("FIELD KIT",Vector2(22,244),Vector2(214,24),show_kit));layer.add_child(button("RETURN TO FIELD",Vector2(244,244),Vector2(214,24),close_panel))
func show_return_artifact_record():
	if not running or state.g.battle!=null or not state.causal_return() or state.g.returnSpine.artifact=="none":return
	var stage=str(state.g.returnSpine.artifact)
	var descriptions={"recovered":"Recovered at the Astral Heart. A warm two-position switch and an 11:17 Platform Three ticket.","examined":"The independent lamp stays off. The doorway changes when the switch is operated.","socketed":"Seated in the Compatibility Lab. Address confirmed. Direct relation not yet sealed.","bound":"The relation is established; verify an independent return tether.","ready":"Attuned to Platform Three, 11:17. Use it from Vale’s examination bench in the Compatibility Lab."}
	show_panel("AI-0004 / RETURN SWITCH  ·  "+stage.to_upper(),descriptions[stage]+"\n\nThis is a unique Altered Item, not a party entity.",[["ALTERED ITEMS",func():show_artifacts("key")],["RETURN TO FIELD",close_panel]],"return-switch")
func show_key_ritual(feedback:String=""):
	var d=state.artifact_details("key")
	if d.is_empty() or d.record.bound:show_artifacts("key");return
	var step=int(d.record.step)
	if step==2:
		show_relation_puzzle("key",["lobby","corridor"],feedback);return
	if step<0 or step>1 or (step==0 and not d.can_ritual):show_artifacts("key");return
	show_live_artifact("key",step,[],d,feedback)
func show_artifact_ritual(id:String,feedback:String=""):
	if id=="key":show_key_ritual(feedback);return
	show_relation_puzzle(id,[1,1,1] if id=="phone" else [0,0,1],feedback)
func show_relation_puzzle(id:String,draft:Array,feedback:String=""):
	var d=state.relation_puzzle_details(id)
	if d.is_empty():show_artifacts(id);return
	show_live_artifact(id,2 if id=="key" else 0,draft,d,feedback)
func show_live_artifact(id:String,phase:int,draft:Array,d:Dictionary,feedback:String=""):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="LiveArtifactEvidence"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),Color("#a88c58"),31)
	var title=str(d.get("title","AI-0003 / KEY XIII"))
	layer.add_child(label(title,Vector2(13,9),Vector2(452,20),13,GOLD))
	var model=preload("res://scripts/LiveArtifactEvidence.gd").new()
	model.name="LiveArtifactObject";model.position=Vector2(9,31);model.size=Vector2(462,181);model.configure(id,phase,draft,d,reduced_scene_motion);layer.add_child(model)
	# Evidence remains available in-world; the object itself is the only way to submit.
	var evidence=""
	if d.has("clues"):
		evidence="\n".join(d.clues)
	else:evidence=str(d.steps[phase].prompt)
	var clue=label(evidence,Vector2(13,214),Vector2(452,37),9,PAPER);clue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(clue)
	var instructions=str(d.get("prompt","Drag the key into Mara’s enamel dish." if phase==0 else "Visit the staff latch in the guest corridor."))
	if id=="phone":instructions="Slide PAUSE 1–3 to match the three recorded silences. Press TEST."
	elif id=="clock":instructions="Slide the two cards until BELL and KNOCK match. Set INTERVAL; press TEST."
	elif id=="key" and phase==2:instructions="Drag ORIGIN and RETURN tokens to the witnessed boundaries. Press the key."
	var readout=label(feedback if not feedback.is_empty() else instructions,Vector2(13,252),Vector2(349,27),9,GOLD)
	readout.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(readout)
	var leave=button("STEP BACK",Vector2(366,253),Vector2(100,22),close_panel);leave.name="PhysicalArtifactExit";layer.add_child(leave)
	model.exit_requested.connect(close_panel)
	model.key_placed.connect(func():
		var result=state.ritual_submit_key("place")
		if result.get("ok",false):refresh_hud();show_key_ritual(str(result.get("message","")))
		else:show_key_ritual(str(result.get("message","The key was not placed."))))
	model.submitted.connect(func(value):
		var result=state.submit_relation_puzzle(id,value)
		if result.get("bound",false):
			refresh_hud();show_panel("RELATION ESTABLISHED",str(result.get("message",""))+"  +10 CR.",[["RETURN TO FIELD",close_panel]],str(d.asset))
		else:show_relation_puzzle(id,value,str(result.get("message","The relation remains unresolved."))))

func projection_pointer_over(pointer:Vector2)->bool:
	if not is_instance_valid(projection_button):return false
	var local=projection_button.get_global_transform_with_canvas().affine_inverse()*pointer
	return Rect2(Vector2.ZERO,projection_button.size).has_point(local)
func arm_projection_click_guard(pointer:Vector2):
	projection_pointer_guard=projection_pointer_over(pointer)
func projection_hud_pressed():
	if not projection_pointer_guard:
		request_projection();return
	# The cursor was sitting over a newly revealed projection control when
	# the previous modal closed. One additional click cannot transfer worlds.
	# Offer explicit choices well above the old Continue coordinates. V/R1,
	# menu and Party projection retain their direct intentional paths.
	projection_pointer_guard=false
	if not running or modal or busy or state.g.battle!=null:return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="ProjectionConfirmation"
	var returning=state.g.map==State.Interstice.MAP
	bureau_surface(layer,Vector2(80,80),Vector2(320,148),GOLD,25)
	layer.add_child(label("RETURN TO BODY?" if returning else "PROJECT TO INTERSTICE?",Vector2(96,95),Vector2(290,22),16,PAPER))
	layer.add_child(label("This is a separate field action. Choose deliberately." if returning else "Your current field position stays anchored.",Vector2(96,126),Vector2(290,44),12,PAPER))
	layer.add_child(button("STAY HERE",Vector2(96,187),Vector2(137,25),close_panel))
	layer.add_child(button("RETURN" if returning else "PROJECT",Vector2(247,187),Vector2(137,25),func():close_panel();projection_pointer_guard=false;request_projection()))
func request_projection():
	if not running or busy or field_transitioning or battle_animating or bond_animating or state.direct_exposure_active() or attachment_carry:return
	if modal and (not is_instance_valid(layer) or str(layer.name) not in ["FieldTerminal","PartyRoster","ReserveRoster","Dialogue"]):return
	var returning=state.g.map==State.Interstice.MAP
	var first_view=not returning and not state.g.vestibule.first_visit
	if not returning and not state.projection_available():
		var back=show_party if is_instance_valid(layer) and layer.name=="PartyRoster" else show_menu if is_instance_valid(layer) and layer.name=="FieldTerminal" else close_panel
		show_panel("INTERSTICE / PROJECTION",State.Interstice.unavailable_reason(state.g,state.data,state.traversal_definitions),[["RETURN",back]])
		return
	var target=state.g.vestibule.projection.map if returning else State.Interstice.MAP
	var scene_path="res://scenes/Map_"+str(target)+".tscn"
	if not ResourceLoader.exists(scene_path):
		show_panel("RELATION UNAVAILABLE","The destination cannot be loaded. Your position is unchanged.",[["RETURN",close_panel]]);return
	var packed=load(scene_path)
	if not packed is PackedScene:return
	var probe=packed.instantiate()
	var valid_scene=probe.has_node("Objects") and probe.has_node("FloorDetails")
	probe.free()
	if not valid_scene:return
	# Commit only at the obscured midpoint. Queue cleared, all input locked.
	var prior=state.g.duplicate(true);var prior_message=state.last_message
	queue.clear();wanted_point={};held=Vector2i.ZERO;stick=Vector2i.ZERO;buffered_step=Vector2i.ZERO
	field_transitioning=true;busy=true;modal=true;projection_skip=false
	if is_instance_valid(layer):layer.queue_free();layer=null
	var curtain=ColorRect.new();curtain.name="ProjectionCurtain";curtain.color=Color("#080e16");curtain.size=Vector2(480,288);curtain.mouse_filter=Control.MOUSE_FILTER_STOP;curtain.modulate.a=0;screen.add_child(curtain)
	# The specialist's location-neutral film is purely presentation; the
	# recruit's actual afterimage and state-owned transfer remain unchanged.
	if not reduced_scene_motion and DisplayServer.get_name()!="headless":
		var film_path="res://assets/incarnation/films/"+("return-neutral" if returning else "project-neutral")+".ogv" if first_view or returning else "res://assets/cinematics/kinesis-transition/project.ogv"
		if not ResourceLoader.exists(film_path):film_path="res://assets/cinematics/kinesis-iii/projection-"+("return" if returning else "arrival")+".ogv"
		if not ResourceLoader.exists(film_path):film_path="res://assets/cinematics/kinesis-transition/"+("return" if returning else "project")+".ogv"
		if ResourceLoader.exists(film_path):
			var clip=load(film_path)
			if clip is VideoStream:
				var film=VideoStreamPlayer.new();film.name="KinesisProjectionFilm";film.stream=clip;film.expand=true;film.size=Vector2(480,288);film.mouse_filter=Control.MOUSE_FILTER_IGNORE;curtain.add_child(film);film.play()
				if not film.is_playing():film.queue_free()
	if not reduced_scene_motion:
		var transit=add_kinesis_overlay(curtain,"projection","return_anchor" if returning else "project_out",Vector2(240,144),230.0)
		if transit!=null:transit.modulate.a=.52
	var text=label("RETURN RELATION" if returning else "ESTABLISHING PHYSICAL ANCHOR",Vector2(12,18),Vector2(456,29),14,Color("#a8d9cc"));text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;curtain.add_child(text)
	if not reduced_scene_motion:
		var skip=button("SKIP",Vector2(405,255),Vector2(62,24),func():
			projection_skip=true
			if is_instance_valid(projection_tween):projection_tween.set_speed_scale(100.0));curtain.add_child(skip)
	if not reduced_scene_motion and is_instance_valid(player):
		var ghost=player.duplicate() as Sprite2D;ghost.name="ProjectionAfterimage";player.get_parent().add_child(ghost);ghost.position=player.position;ghost.modulate=Color("#9cdbd0b0");ghost.z_index=9
		var drift=ghost.create_tween().set_parallel(true);drift.tween_property(ghost,"position",ghost.position+Vector2(0,-30),.95 if first_view else .52);drift.tween_property(ghost,"modulate:a",0.0,.95 if first_view else .52);drift.chain().tween_callback(ghost.queue_free)
	projection_tween=curtain.create_tween();projection_tween.tween_property(curtain,"modulate:a",1.0,.18 if reduced_scene_motion else 1.05 if first_view else .58);await projection_tween.finished
	var r=state.return_from_interstice() if returning else state.project_to_interstice()
	if not r.get("ok",false) or not state.save_case():
		state.g=prior;state.last_message=prior_message;curtain.queue_free();field_transitioning=false;busy=false;modal=false
		show_panel("RELATION NOT COMMITTED","Your original position is intact. The transfer could not be saved.",[["RETURN",close_panel]]);return
	music_context="";music_one_shot="";music_prelude=false;music_context_done=false
	load_map();screen.move_child(curtain,screen.get_child_count()-1)
	text.text="PHYSICAL RELATION ANCHORED / INTERSTICE" if not returning else "PHYSICAL RELATION RESTORED"
	projection_tween=curtain.create_tween()
	if first_view and not reduced_scene_motion and not projection_skip:projection_tween.tween_interval(.55)
	projection_tween.tween_property(curtain,"modulate:a",0.0,.18 if reduced_scene_motion or projection_skip else 1.0 if first_view else .56)
	if projection_skip:projection_tween.set_speed_scale(100.0)
	await projection_tween.finished
	curtain.queue_free();field_transitioning=false;busy=false;modal=false;movement_dirty=false;movement_unwritten=0;refresh_hud()
	if is_instance_valid(wayfinding):wayfinding.notify_at(foot(state.position()),"PHYSICAL RELATION RESTORED" if returning else "UNISSUED RECEIPT · EXCHANGE DESK" if state.meridian_visitor_visible() and not state.g.observations.has(State.MERIDIAN_VISITOR_ID) else "BODY ANCHORED · V RETURNS")
# The original illustrated document physically rests on the exchange
# terminal. Only the anomalous unfiled receipt is highlighted; no extra
# collision, fake portal or persistent shader is introduced.
func project_meridian_visitor_tray(objects:Node2D):
	var desk=objects.get_node_or_null("Point_interstice-exchange") as Sprite2D
	if desk==null:return
	var paper=objects.get_node_or_null("MeridianVisitorReceipt") as Sprite2D
	if not state.meridian_visitor_visible():
		if paper!=null:paper.hide()
		return
	if paper==null:
		var art:Texture2D=null
		const RECEIPTS="res://assets/world/dressing/interstice-visitor-receipts.png"
		if ResourceLoader.exists(RECEIPTS):art=load(RECEIPTS) as Texture2D
		elif FileAccess.file_exists(RECEIPTS):
			var im=Image.new()
			if im.load_png_from_buffer(FileAccess.get_file_as_bytes(RECEIPTS))==OK:art=ImageTexture.create_from_image(im)
		if art==null:return
		paper=Sprite2D.new();paper.name="MeridianVisitorReceipt";paper.texture=art;paper.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		paper.scale=Vector2.ONE*minf(22.0/art.get_width(),13.0/art.get_height());paper.offset=Vector2(0,-art.get_height()*.5)
		paper.position=desk.position+Vector2(-5,-22);paper.z_index=3;objects.add_child(paper)
		if not reduced_scene_motion and not state.g.observations.has(State.MERIDIAN_VISITOR_ID):
			var settled=paper.position;paper.position=settled+Vector2(0,5);paper.self_modulate.a=0.0
			var motion=paper.create_tween().set_parallel(true);motion.tween_property(paper,"position",settled,.65).set_delay(.15);motion.tween_property(paper,"self_modulate:a",1.0,.55).set_delay(.15)
	paper.visible=true
	paper.modulate=Color("#cfc4aa") if state.g.observations.has(State.MERIDIAN_VISITOR_ID) else Color.WHITE
	paper.set_meta("visitor_receipt_filed",state.g.observations.has(State.MERIDIAN_VISITOR_ID))

func show_meridian_visitor_receipt():
	var offer=state.meridian_visitor_offer()
	if offer.is_empty():return
	if offer.recorded:show_institutional_record(State.MERIDIAN_VISITOR_ID,close_panel,"RETURN TO INTERSTICE");return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="MeridianVisitorReceipt"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),BureauTheme.AMBER,30)
	layer.add_child(label("INTERSTICE / UNISSUED VISITOR RECEIPT",Vector2(14,12),Vector2(452,20),13,GOLD))
	var tool=preload("res://scripts/LiveArchiveInstrument.gd").new();tool.name="LiveArchiveInstrument"
	tool.configure_pair(["denial","receipt"],["ORIGINAL ACCESS LOG: Meridian technical readings only; entry and specimen transfer refused.","UNISSUED RECEIPT: Meridian visitor admitted / inspection complete / tomorrow 11:17. No verified arrival."],reduced_scene_motion,["ACCESS / REFUSED","VISITOR / 11:17"])
	tool.position=Vector2(10,38);tool.size=Vector2(460,178);layer.add_child(tool)
	var hint=label("Read both embossed originals with the physical head. Do not authorize the receipt.",Vector2(14,220),Vector2(452,33),9,PAPER);hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(hint)
	tool.cue_changed.connect(func(t):if is_instance_valid(hint):hint.text=t)
	tool.record_read.connect(func(_index):play_action_effect("acoustica-vox-broadcast",true))
	tool.submitted.connect(func(samples):
		var result=state.file_meridian_visitor_receipt(samples)
		if not result.get("ok",false):tool.retry(str(result.message));return
		project_meridian_visitor_tray(world.get_node("Objects"));play_coherence_sound("alignment","field-scan");show_pages(result.pages,close_panel))
	tool.exit_requested.connect(close_panel)
	layer.add_child(button("STEP BACK",Vector2(366,254),Vector2(100,22),close_panel))
	call_deferred("focus_memetic_workbench",tool)

const DIVIDED_ANCHOR_ART="res://assets/world/dressing/ics-anchor-divided.png"
var meridian_anchor_tex:Texture2D
func get_divided_anchor_texture()->Texture2D:
	if meridian_anchor_tex!=null:return meridian_anchor_tex
	if ResourceLoader.exists(DIVIDED_ANCHOR_ART):meridian_anchor_tex=load(DIVIDED_ANCHOR_ART) as Texture2D
	elif FileAccess.file_exists(DIVIDED_ANCHOR_ART):
		var im=Image.new()
		if im.load_png_from_buffer(FileAccess.get_file_as_bytes(DIVIDED_ANCHOR_ART))==OK:meridian_anchor_tex=ImageTexture.create_from_image(im)
	return meridian_anchor_tex
func project_meridian_anchor(objects:Node2D):
	if not state.g.observations.has(State.MERIDIAN_ANCHOR_ID):return
	var n=objects.get_node_or_null("Point_interstice-return") as Sprite2D
	if n==null or n.get_meta("meridian_anchor_pending",false):return
	var art=get_divided_anchor_texture()
	if art==null:return
	if n.get_meta("meridian_anchor_state","")!="divided":
		for child in n.get_children():
			if child is KinesisOverlay:n.remove_child(child);child.queue_free()
		n.self_modulate.a=1.0;n.texture=art;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;n.hframes=1;n.vframes=1;n.frame=0
		n.set_meta("meridian_anchor_state","divided");n.set_meta("KinesisProp",true)

func present_meridian_anchor():
	var objects=world.get_node("Objects")
	var n=objects.get_node_or_null("Point_interstice-return") as Sprite2D
	var art=get_divided_anchor_texture()
	if n==null or art==null:return
	var result=state.file_meridian_anchor_witness()
	if not result.get("ok",false):
		show_panel("RETURN ANCHOR",result.get("message","The original remains unchanged."),[["RETURN",close_panel]]);return
	queue.clear();wanted_point={};buffered_step=Vector2i.ZERO
	var prior_texture=n.texture;var original_material=n.material
	for child in n.get_children():
		if child is KinesisOverlay:n.remove_child(child);child.queue_free()
	n.self_modulate.a=1.0
	n.set_meta("KinesisProp",true);n.set_meta("meridian_anchor_pending",true)
	if not reduced_scene_motion and DisplayServer.get_name()!="headless" and is_instance_valid(camera) and prior_texture!=null and prior_texture.get_size()==art.get_size() and n.hframes==1 and n.vframes==1:
		busy=true;modal=true
		var hud_was=hud.visible
		hud.hide();var normal_zoom=camera.zoom
		var focus=create_tween().set_parallel(true)
		focus.tween_property(camera,"zoom",normal_zoom*2.0,.48).set_trans(Tween.TRANS_SINE)
		focus.tween_property(camera,"position",n.position-Vector2(0,18),.48).set_trans(Tween.TRANS_SINE)
		await focus.finished
		var material=ShaderMaterial.new();material.shader=preload("res://scripts/CrisisBankMaterial.gdshader");material.set_shader_parameter("transformed",art);material.set_shader_parameter("mode",2);material.set_shader_parameter("progress",0.0);n.material=material
		play_action_effect("acoustica-crisis-incursion",true)
		var fold=create_tween()
		fold.tween_method(func(progress:float):
			if is_instance_valid(n) and n.material==material:material.set_shader_parameter("progress",progress)
		,0.0,1.0,2.0)
		await fold.finished
		n.material=original_material;n.set_meta("meridian_anchor_pending",false);project_meridian_anchor(objects)
		await get_tree().create_timer(.42).timeout
		var back=create_tween().set_parallel(true)
		back.tween_property(camera,"zoom",normal_zoom,.42).set_trans(Tween.TRANS_SINE)
		back.tween_property(camera,"position",player.position,.42).set_trans(Tween.TRANS_SINE)
		await back.finished
		camera.zoom=normal_zoom;camera.position=field_camera_target(player.position);hud.visible=hud_was;busy=false;modal=false
	else:
		n.set_meta("meridian_anchor_pending",false);project_meridian_anchor(objects)
	show_pages(result.pages,close_panel)

func animate_interstice_props(objects:Node):
	for sprite in objects.find_children("*","Sprite2D",true,false):
		if sprite.texture==null or sprite.region_enabled or sprite.material!=null or sprite.has_meta("KinesisProp"):continue
		var key=sprite.texture.resource_path.get_file().get_basename()
		if not KinesisOverlay.records().get("props",{}).has(key):continue
		var original_size=sprite.texture.get_size()
		var overlay=add_kinesis_overlay(sprite,"props",key,sprite.offset,maxf(original_size.x,original_size.y))
		if overlay==null:continue
		# Preserve the existing physical footprint exactly, including nonuniform
		# dimensions. The original is retained as a recoverable static fallback.
		overlay.scale=original_size/overlay.frame_size
		sprite.self_modulate.a=0;sprite.set_meta("KinesisProp",true)
func refresh_interstice_occupants(objects:Node2D):
	var signature=JSON.stringify(state.g.reserve.map(func(u):return [u.specimen_id,u.id,u.ics.bond]))
	if signature==interstice_roster_signature and is_instance_valid(objects.get_node_or_null("IntersticeOccupants")):return
	interstice_roster_signature=signature
	var old=objects.get_node_or_null("IntersticeOccupants")
	if is_instance_valid(old):objects.remove_child(old);old.queue_free()
	interstice_occupants.clear()
	var group=Node2D.new();group.name="IntersticeOccupants";group.y_sort_enabled=true;objects.add_child(group)
	for zone in State.Interstice.ZONES:
		var rows=state.interstice_specimens(zone);var anchors=State.Interstice.ZONES[zone].anchors
		for i in range(mini(rows.size(),anchors.size())):
			var u=rows[i];var a=anchors[i];var loc=foot(Vector2i(a[0],a[1]))
			var specimen=Sprite2D.new();specimen.name="Specimen_"+str(u.specimen_id);specimen.texture=texture(u.species+"-front")
			var used=specimen.texture.get_image().get_used_rect()
			if used.size.x<=0 or used.size.y<=0:continue
			specimen.region_enabled=true;specimen.region_rect=Rect2(used);specimen.region_filter_clip_enabled=true
			specimen.scale=Vector2.ONE*minf(33.0/used.size.x,30.0/used.size.y);specimen.offset=Vector2(0,-used.size.y/2.0);specimen.position=loc;specimen.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			specimen.set_meta("specimen_id",u.specimen_id);specimen.set_meta("species",u.species);group.add_child(specimen);configure_creature_pose(specimen,u.species)
			interstice_occupants.append({"node":specimen,"home":loc,"zone":zone,"phase":i*.61,"last_near":world_time,"resting":false,"bond":int(u.bond)})
			var tag=label("#"+str(int(str(u.specimen_id).trim_prefix("ICS-"))),loc+Vector2(-18,1),Vector2(36,11),8,Color("#c8ded8"));tag.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;tag.add_theme_color_override("font_shadow_color",Color("#132129"));tag.add_theme_constant_override("shadow_offset_x",1);tag.add_theme_constant_override("shadow_offset_y",1);group.add_child(tag)
	# Enlarge instrument scenery to a consistent logical cell-scale.
	for point in state.map_data().points:
		var n=objects.get_node_or_null("Point_"+str(point.id)) as Sprite2D
		if n and n.texture:n.scale=Vector2.ONE*minf(47.0/n.texture.get_width(),48.0/n.texture.get_height());n.offset=Vector2(0,-n.texture.get_height()/2.0);n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
func show_interstice_habitat(zone:String):
	if state.g.map!=State.Interstice.MAP or not State.Interstice.ZONES.has(zone):return
	var spec=State.Interstice.ZONES[zone]
	if not state.nearby(spec.point):return
	modal=true;new_layer();layer.name="IntersticeHabitat"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),Color("#81a99b"),34)
	var rows=state.interstice_specimens(zone);layer.add_child(label(spec.name+" / "+str(rows.size())+" SPECIMENS",Vector2(22,17),Vector2(435,23),14,GOLD))
	var t=label("Meet your reserve here. Inspect a specimen or move it into your party.",Vector2(22,43),Vector2(430,28),10,PAPER);t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(t)
	var sc=ScrollContainer.new();sc.position=Vector2(22,76);sc.size=Vector2(436,160);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var list=VBoxContainer.new();list.custom_minimum_size.x=416;list.add_theme_constant_override("separation",4);sc.add_child(list)
	if rows.is_empty():dossier_line(list,"NO SPECIMENS IN THIS HABITAT","Newly bound entities join the reserve after all six party slots are filled. Exchange an active partner through the Nexus.")
	for u in rows:
		var sid=str(u.specimen_id);var b=button(str(u.name)+" / "+sid+"   ·   BOND "+str(u.bond),Vector2.ZERO,Vector2(412,35),func():show_interstice_specimen(zone,sid));b.name="Inspect_"+sid;b.custom_minimum_size=Vector2(412,35);b.icon=texture(u.species+"-icon");b.expand_icon=true;b.add_theme_constant_override("icon_max_width",28);list.add_child(b)
	layer.add_child(button("RETURN TO HABITAT",Vector2(22,246),Vector2(436,25),close_panel))
func show_interstice_specimen(zone:String,sid:String,feedback:String=""):
	var index=state.interstice_reserve_index(sid)
	if index<0 or not State.Interstice.ZONES.has(zone) or not state.nearby(State.Interstice.ZONES[zone].point):show_interstice_habitat(zone);return
	var u=state.g.reserve[index];var profile=State.Interstice.experiment(state.data,u.id)
	var done=not profile.is_empty() and u.ics.discoveries.has(profile.id)
	if not profile.is_empty() and not done:
		show_interstice_stimulus(zone,sid,u,profile,feedback);return
	modal=true;new_layer();layer.name="IntersticeSpecimen";bureau_surface(layer,Vector2(12,10),Vector2(456,268),Color("#81a99b"),35)
	layer.add_child(label(data_name(u.id).to_upper()+" / "+sid,Vector2(22,17),Vector2(436,23),15,GOLD))
	var art=image(layer,battle_actor_texture(u.id+"-front"),Vector2(18,48),Vector2(180,139));art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;art.name="ContainedSpecimenArt"
	if not feedback.is_empty() and not profile.is_empty():
		add_kinesis_overlay(layer,"experiments",str(u.id)+"--"+str(profile.id),Vector2(109,117),134.0)
	if not feedback.is_empty() and not reduced_scene_motion and not profile.is_empty():
		var reaction=preload("res://scripts/IntersticeReaction.gd").new();reaction.position=Vector2(109,117);reaction.configure(u.id,str(state.data.entities[u.id].affinities[0]));layer.add_child(reaction)
		art.pivot_offset=art.size*.5
		var tw=art.create_tween()
		if u.id=="AWE-001":tw.tween_property(art,"position",art.position+Vector2(12,-6),.35).set_trans(Tween.TRANS_SINE);tw.tween_property(art,"position",art.position,.35)
		elif u.id=="AWE-004":tw.tween_property(art,"rotation",.14,.3);tw.tween_property(art,"rotation",0.0,.35)
		elif u.id=="AWE-007":tw.tween_property(art,"modulate",Color("#fff0c2"),.28);tw.tween_property(art,"modulate",Color.WHITE,.4)
		elif u.id=="AWE-022":tw.tween_property(art,"scale",Vector2(.78,1.03),.27);tw.tween_property(art,"scale",Vector2.ONE,.4)
		else:
			var home=art.position
			match str(profile.get("motion","pulse")):
				"approach":tw.tween_property(art,"position",home+Vector2(13,-2),.32).set_trans(Tween.TRANS_SINE);tw.tween_property(art,"position",home,.42)
				"flutter":tw.tween_property(art,"rotation",.08,.16);tw.tween_property(art,"position",home+Vector2(-3,-12),.22);tw.tween_property(art,"rotation",-.04,.15);tw.tween_property(art,"position",home,.22);tw.tween_property(art,"rotation",0.0,.12)
				"fold":tw.tween_property(art,"scale",Vector2(.79,1.04),.34);tw.tween_property(art,"scale",Vector2.ONE,.38).set_trans(Tween.TRANS_SINE)
				"orbit":tw.tween_property(art,"rotation",.13,.34);tw.tween_property(art,"rotation",0.0,.38)
				"sketch":tw.tween_property(art,"position",home+Vector2(7,-5),.26);tw.tween_property(art,"position",home,.43)
				"signal":tw.tween_property(art,"modulate",Color("#c1d8ed"),.20);tw.tween_property(art,"modulate",Color.WHITE,.46)
				"glow":tw.tween_property(art,"modulate",Color("#fff0c2"),.27);tw.tween_property(art,"modulate",Color.WHITE,.40)
				_:tw.tween_property(art,"scale",Vector2(1.045,1.045),.29);tw.tween_property(art,"scale",Vector2.ONE,.4)

	orc_row(layer,state.data.entities[u.id].affinities,Vector2(26,184),"ContainedAffinities",13)
	layer.add_child(label("BOND "+str(u.ics.bond)+" / 100",Vector2(26,205),Vector2(174,17),11,PAPER))
	if feedback.is_empty() and (done or profile.is_empty()):play_coherence_sound("specimen_rest","",true)
	var copy=feedback if not feedback.is_empty() else str(profile.response) if done else "Try an appropriate stimulus and watch how this manifestation reacts. Only a new observation creates a record." if not profile.is_empty() else "This specimen is resting. Its specific behavior is not yet documented."
	var info=label(copy,Vector2(207,53),Vector2(249,101),11,PAPER);info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;info.name="SpecimenResponse";layer.add_child(info)
	if done:
		var recorded=label("OBSERVATION RECORDED",Vector2(208,162),Vector2(248,24),11,GOLD);recorded.name="SpecimenObservationRecorded";layer.add_child(recorded)
	layer.add_child(button("PARTNER DETAILS",Vector2(208,194),Vector2(120,25),func():show_partner_details(state.interstice_reserve_index(sid),true)))
	var visit=button("SPEND TIME",Vector2(332,194),Vector2(124,25),func():show_coherence_relationship(zone,sid));visit.name="SpecimenRelationship";visit.disabled=not state.coherence_specimen_allowed(zone,sid) or not state.coherence.relationships.species.has(u.id);layer.add_child(visit)
	layer.add_child(button("BACK",Vector2(22,246),Vector2(170,25),func():show_interstice_habitat(zone)))
	layer.add_child(button("MOVE TO PARTY",Vector2(207,246),Vector2(249,25),func():
		reserve_selected=state.interstice_reserve_index(sid);show_exchange()))

func show_interstice_stimulus(zone:String,sid:String,u:Dictionary,profile:Dictionary,feedback:String=""):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="IntersticeSpecimen"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),Color("#81a99b"),32)
	layer.add_child(label(data_name(u.id).to_upper()+" / "+sid,Vector2(13,9),Vector2(323,20),13,GOLD))
	layer.add_child(label("BOND "+str(u.ics.bond)+" / 100",Vector2(345,13),Vector2(122,17),9,PAPER))
	var subject=image(layer,battle_actor_texture(u.id+"-front"),Vector2(12,49),Vector2(112,125));subject.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;subject.name="ContainedSpecimenArt"
	orc_row(layer,state.data.entities[u.id].affinities,Vector2(20,182),"ContainedAffinities",12)
	var instrument=preload("res://scripts/LiveSpecimenStimulus.gd").new()
	instrument.name="LiveSpecimenStimulus";instrument.position=Vector2(132,33);instrument.size=Vector2(338,174);instrument.configure(str(u.id),profile,reduced_scene_motion);layer.add_child(instrument)
	var cue=label(feedback if not feedback.is_empty() else instrument.current_text(),Vector2(13,211),Vector2(450,37),9,PAPER);cue.name="SpecimenPhysicalCue";cue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(cue)
	instrument.cue_changed.connect(func(t):if is_instance_valid(cue):cue.text=t)
	instrument.contact.connect(func(kind):
		# Existing original acoustic witness cues preserve the two distinct returns.
		if kind=="tap:ST_PadL":play_action_effect("aftervoice/echo012",true);play_entity_voice(str(u.id),"observe")
		elif kind=="tap:ST_PadR":play_action_effect("aftervoice/echo210",true);play_entity_voice(str(u.id),"observe")
		elif kind!="hold":play_coherence_sound("alignment","field-scan",true)
		# Reuse authored species-specific field displays, never layer repeated tweens.
		if kind!="hold" and is_instance_valid(subject) and not subject.has_meta("StimulusReactionShown"):
			subject.set_meta("StimulusReactionShown",true);FieldPerformance.panel_display(subject,str(u.id),reduced_scene_motion or audio_suspended,kinesis_motion))
	instrument.completed.connect(func():
		if not is_instance_valid(layer) or layer.get_node_or_null("LiveSpecimenStimulus")!=instrument:return
		var snapshot=state.g.duplicate(true);var previous=state.last_message
		var r=state.interstice_experiment(sid,str(profile.id))
		if not r.get("ok",false):show_interstice_specimen(zone,sid,"This observation is no longer available.");return
		if not state.save_case():state.g=snapshot;state.last_message=previous;show_interstice_specimen(zone,sid,"The observation could not be saved.");return
		play_coherence_sound("specimen_accept","field-scan");play_entity_voice(str(u.id),"observe");refresh_hud();show_interstice_specimen(zone,sid,str(r.message)))
	instrument.exit_requested.connect(func():show_interstice_habitat(zone))
	layer.add_child(button("BACK",Vector2(13,252),Vector2(96,24),func():show_interstice_habitat(zone)))
	layer.add_child(button("PARTNER DETAILS",Vector2(115,252),Vector2(120,24),func():show_partner_details(state.interstice_reserve_index(sid),true)))
	var visit=button("SPEND TIME",Vector2(241,252),Vector2(102,24),func():show_coherence_relationship(zone,sid));visit.name="SpecimenRelationship";visit.disabled=not state.coherence_specimen_allowed(zone,sid) or not state.coherence.relationships.species.has(u.id);layer.add_child(visit)
	layer.add_child(button("MOVE TO PARTY",Vector2(349,252),Vector2(117,24),func():reserve_selected=state.interstice_reserve_index(sid);show_exchange()))

func show_party(focus_index:int=0,feedback:String=""):
	if not running or battle_animating or state.g.battle!=null:return
	modal=true;new_layer();layer.name="PartyRoster";bureau_surface(layer,Vector2(12,10),Vector2(456,268),BureauTheme.AMBER,33)
	layer.add_child(label("PERSONNEL / FIELD RELATIONS",Vector2(23,17),Vector2(207,23),14,GOLD))
	var projection=button("RETURN BODY" if state.g.map==State.Interstice.MAP else "INTERSTICE",Vector2(235,20),Vector2(95,22),request_projection);projection.name="PartyProjection"
	projection.tooltip_text="Project to the Interstice" if state.projection_available() or state.g.map==State.Interstice.MAP else State.Interstice.unavailable_reason(state.g,state.data,state.traversal_definitions)
	layer.add_child(projection)
	layer.add_child(button("RESERVE  "+str(state.g.reserve.size()),Vector2(337,20),Vector2(121,22),show_reserve))
	var party=state.g.party
	# The assigned companion is the focal artifact, not just another row.
	rect(layer,Vector2(20,47),Vector2(149,184),Color("#202f33"));rect(layer,Vector2(20,47),Vector2(149,2),GOLD)
	if not party.is_empty():
		var lead=party[0];var lead_art=image(layer,battle_actor_texture(lead.id+"-front"),Vector2(24,51),Vector2(141,113));lead_art.name="FieldLeadPortrait";lead_art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		layer.add_child(label("LEAD / "+str(lead.specimen_id),Vector2(28,166),Vector2(137,15),9,GOLD))
		layer.add_child(label(data_name(lead.id).to_upper()+" · LV "+str(int(lead.level)),Vector2(27,183),Vector2(138,18),11,PAPER))
		orc_row(layer,state.data.entities[lead.id].affinities,Vector2(27,195),"ORCLeadAffinities",10)
		hp_bar(layer,Vector2(28,207),Vector2(132,5),lead.hp,lead.maxHp)
		layer.add_child(label(str(int(lead.hp))+"/"+str(int(lead.maxHp))+" HP  ·  "+str(int(lead.xp))+" XP",Vector2(27,215),Vector2(139,15),9,PAPER))
	else:layer.add_child(label("NO ASSIGNED PARTNER",Vector2(27,117),Vector2(133,24),10,PAPER))
	layer.add_child(label("ACTIVE TEAM  ·  "+str(party.size())+"/6",Vector2(177,46),Vector2(281,12),9,GOLD))
	for i in range(maxi(6,party.size())):
		var y=59+i*28
		if i>=party.size():
			rect(layer,Vector2(177,y),Vector2(281,25),Color("#20262a"))
			layer.add_child(label("%02d  /  EMPTY FIELD SLOT"%(i+1),Vector2(184,y+5),Vector2(263,15),9,Color("#87939e")))
			continue
		var u=party[i];var index=i
		rect(layer,Vector2(177,y),Vector2(281,25),Color("#344644") if i==0 else Color("#222d32"));rect(layer,Vector2(177,y),Vector2(2,25),GOLD if i==0 else Color("#526265"))
		var icon=image(layer,texture(u.id+"-icon"),Vector2(181,y+1),Vector2(28,23));icon.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		var display=label(data_name(u.id)+" · Lv "+str(int(u.level)),Vector2(213,y+1),Vector2(100,12),10,PAPER);display.clip_text=true;display.tooltip_text=str(u.specimen_id);layer.add_child(display)
		var health=label("%d/%d HP"%[u.hp,u.maxHp]+(" · READY" if state.manifestation_details(i,false).ready else ""),Vector2(213,y+14),Vector2(100,10),8,BureauTheme.STEEL);layer.add_child(health)
		orc_row(layer,state.data.entities[u.id].affinities,Vector2(310,y+1),"PartyAffinity_"+str(i),10,false)
		hp_bar(layer,Vector2(310,y+17),Vector2(33,4),u.hp,u.maxHp)
		var inspect=button("DETAILS",Vector2(347,y+2),Vector2(52,21),func():show_partner_details(index,false));inspect.name="PartyDetails_"+str(i);inspect.accessibility_name="Inspect "+data_name(u.id)+" / "+str(u.specimen_id);inspect.add_theme_font_size_override("font_size",9);inspect.set_meta("preferred_focus",i==clampi(focus_index,0,maxi(0,party.size()-1)));layer.add_child(inspect)
		var lead=button("LEAD" if i==0 else "SET LEAD",Vector2(402,y+2),Vector2(55,21),func():
			var result=state.commit_field_lead(index)
			if result.ok:set_partner();refresh_hud()
			show_party(0 if result.ok else index,str(result.message)))
		lead.name="PartySetLead_"+str(i);lead.accessibility_name="Current field lead" if i==0 else "Set "+data_name(u.id)+" as field lead";lead.disabled=i==0 or u.hp<=0;lead.add_theme_font_size_override("font_size",9);layer.add_child(lead)
	if not feedback.is_empty():
		var note_label=label(feedback,Vector2(22,229),Vector2(436,11),8,GOLD);note_label.tooltip_text=feedback;note_label.name="PartyOrderReceipt";layer.add_child(note_label)
	layer.add_child(button("FIELD KIT",Vector2(20,240),Vector2(73,27),show_kit))
	var order_button=button("ORDER",Vector2(97,240),Vector2(72,27),func():show_party_order());order_button.name="PartyOrder";order_button.tooltip_text="Choose a partner and move it to another numbered field slot.";order_button.disabled=party.size()<2;layer.add_child(order_button)
	layer.add_child(button("RETURN",Vector2(329,240),Vector2(129,27),close_panel))
	var share=button("XP SHARE: "+("ON" if state.g.xpShare else "OFF"),Vector2(177,240),Vector2(144,27),func():
		var prior:bool=state.g.xpShare
		if state.set_xp_share(not prior):
			if not state.save_case():state.set_xp_share(prior)
			show_party())
	share.name="ExperienceShare";share.tooltip_text="Active partners and field participants earn full XP; conscious bench partners receive half when enabled. Reserve specimens grow through their own Interstice experiments.";layer.add_child(share)
func show_party_order(selected_index:int=-1,feedback:String="",focus_index:int=0):
	if not running or battle_animating or state.g.battle!=null:return
	var party=state.g.party
	if party.size()<2:show_party();return
	if selected_index>=party.size():selected_index=-1
	modal=true;new_layer();layer.name="PartyOrderRoster"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),BureauTheme.AMBER,34)
	layer.add_child(label("PERSONNEL / FIELD ORDER",Vector2(23,17),Vector2(430,22),15,GOLD))
	var prompt="Choose a partner to move. Slot 01 is your field lead."
	if selected_index>=0:prompt="Move "+data_name(party[selected_index].id)+" to a numbered slot."
	layer.add_child(label(prompt,Vector2(23,43),Vector2(434,16),11,PAPER))
	for i in range(6):
		var y=64+i*27
		var occupied=i<party.size()
		var selected=i==selected_index
		rect(layer,Vector2(22,y),Vector2(436,24),Color("#3c4b42") if selected else Color("#303d3c") if i==0 else Color("#222d32"))
		rect(layer,Vector2(22,y),Vector2(2,24),GOLD if selected or i==0 else Color("#526265"))
		layer.add_child(label("%02d"%(i+1),Vector2(28,y+4),Vector2(20,16),10,GOLD if i==0 or selected else BureauTheme.STEEL))
		if not occupied:
			layer.add_child(label("EMPTY FIELD SLOT",Vector2(56,y+4),Vector2(365,16),10,BureauTheme.STEEL))
			continue
		var u=party[i]
		var icon=image(layer,texture(u.id+"-icon"),Vector2(51,y+1),Vector2(30,22));icon.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		layer.add_child(label(data_name(u.id)+" · Lv "+str(int(u.level)),Vector2(85,y+1),Vector2(142,13),10,PAPER))
		layer.add_child(label(("LEAD · " if i==0 else "")+"%d/%d HP"%[u.hp,u.maxHp],Vector2(85,y+13),Vector2(142,10),8,GOLD if i==0 else BureauTheme.STEEL))
		orc_row(layer,state.data.entities[u.id].affinities,Vector2(230,y+2),"PartyOrderAffinity_"+str(i),10,false)
		hp_bar(layer,Vector2(230,y+17),Vector2(50,4),u.hp,u.maxHp)
		var target=i
		var command="SELECTED" if selected else "MOVE HERE" if selected_index>=0 else "SELECT"
		var action=button(command,Vector2(344,y+2),Vector2(111,20),func():
			if selected_index<0:show_party_order(target,"",target);return
			if target==selected_index:show_party_order(-1,"Selection cleared.",target);return
			var result=state.commit_party_order(selected_index,target)
			if result.ok:
				set_partner();refresh_hud()
				show_party_order(-1,str(result.message),target)
			else:show_party_order(selected_index,str(result.message),target))
		action.name="PartyOrderSlot_"+str(i);action.accessibility_name=command+" slot "+str(i+1)+" "+data_name(u.id)
		action.set_meta("preferred_focus",i==focus_index);action.add_theme_font_size_override("font_size",10);layer.add_child(action)
	if not feedback.is_empty():
		var receipt=label(feedback,Vector2(23,229),Vector2(434,15),9,GOLD);receipt.name="PartyOrderReceipt";receipt.tooltip_text=feedback;layer.add_child(receipt)
	var back=button("CANCEL SELECTION" if selected_index>=0 else "BACK TO PARTY",Vector2(22,247),Vector2(436,23),func():
		if selected_index>=0:show_party_order(-1,"Selection cleared.",selected_index)
		else:show_party(focus_index))
	back.name="PartyOrderBack";layer.add_child(back)
func show_individual_study(sid:String):
	var receipt=State.SpecimenArchive.individual_receipt(state,sid)
	if receipt.is_empty():show_party();return
	var copy="INDIVIDUAL  "+sid+"  ·  "+receipt.name+"\n"+("INTERSTICE RESERVE" if receipt.reserve else "FIELD PARTY")+"  /  BOND "+str(receipt.bond)+"/100"
	copy+="\n\nCONTROLLED STUDY"
	if receipt.studies.is_empty():copy+="\nNo controlled study recorded for this individual."
	for study in receipt.studies:copy+="\n"+study.form+" · "+study.method+"\n"+study.finding
	for location in receipt.rituals:copy+="\n\nDIRECT RITUAL · "+location+"\nThis is the individual recovered through that encounter."
	if not receipt.pending.is_empty():
		copy+="\n\nNEXT OBSERVATION · "+receipt.pending.zone+"\n"+receipt.pending.method
		copy+=" — Visit the indicated habitat." if receipt.reserve else " — Deposit this individual after projection clearance."
		if not receipt.pending.conscious:copy+=" Observation is possible now; restore health to earn observation XP."
	var manifest:Dictionary=receipt.manifestation
	if not manifest.next.is_empty():copy+="\n\nDEVELOPMENT · "+str(manifest.get("reason",""))
	copy+="\n\nSPECIES DOSSIER · "+("Recovered" if receipt.dossier_recovered else "Not yet recovered")
	show_panel("INDIVIDUAL RESEARCH RECEIPT",copy,[["PARTNER",func():show_partner_details(receipt.index,receipt.reserve)],["SPECIES ARCHIVE",func():show_research_archive("all","",receipt.id)]],receipt.id+"-front")
	layer.name="IndividualStudyReceipt"
func show_partner_details(index:int,in_reserve:bool):
	var roster=state.g.reserve if in_reserve else state.g.party
	if index<0 or index>=roster.size():return
	var u=roster[index];var e=state.data.entities[u.id]
	modal=true;new_layer();layer.name="PartnerProfile"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),Color("#ba564b"),34)
	layer.add_child(label(data_name(u.id).to_upper()+"  /  "+str(u.id)+"  /  "+str(u.specimen_id),Vector2(22,17),Vector2(430,23),16,GOLD))
	rect(layer,Vector2(22,45),Vector2(150,152),Color("#20353a"))
	var art=image(layer,texture(u.id+"-front"),Vector2(28,49),Vector2(138,104));art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var receipt_button=button("INDIVIDUAL STUDY",Vector2(28,155),Vector2(138,19),func():show_individual_study(str(u.specimen_id)));receipt_button.name="IndividualStudy";layer.add_child(receipt_button)
	orc_row(layer,e.affinities,Vector2(29,177),"ORCPartnerProfile",12 if e.affinities.size()>1 else 14)
	layer.add_child(label("LV "+str(int(u.level))+"     HP "+str(int(u.hp))+"/"+str(int(u.maxHp)),Vector2(22,201),Vector2(151,18),12,PAPER))
	hp_bar(layer,Vector2(22,222),Vector2(150,7),u.hp,u.maxHp)
	layer.add_child(label("XP "+str(int(u.xp))+"/14",Vector2(22,232),Vector2(151,15),10,PAPER))
	var st=state.partner_stats(u);var ability=state.data.abilities[u.id]
	layer.add_child(label(ability.name.to_upper(),Vector2(184,44),Vector2(274,16),12,GOLD))
	var ability_text=str(ability.description)
	if ability.has("field_trait"):ability_text+="\nFIELD · "+str(ability.field_trait.label)+": "+str(ability.field_trait.description)
	var description=label(ability_text,Vector2(184,60),Vector2(274,31),8,PAPER);description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;description.clip_text=false;description.name="AbilityDescription";description.tooltip_text=ability_text;layer.add_child(description)
	layer.add_child(label("ATK %d   DEF %d   SP %d   RES %d   SPD %d"%[st.atk,st.def,st.sp,st.res,st.spd],Vector2(184,93),Vector2(274,15),10,PAPER))
	var form=state.manifestation_details(index,in_reserve)
	if not form.next.is_empty():
		var text="MANIFEST "+data_name(form.next).to_upper() if form.ready else ("NEXT FORM  /  LV "+str(form.minimum) if int(u.level)<form.minimum else "FIELD READING REQUIRED" if not form.evidence_ready else "FINISH CURRENT ENCOUNTER")
		var evolve=button(text,Vector2(184,110),Vector2(274,22),func():confirm_manifestation(index,in_reserve));evolve.name="ManifestPartner";evolve.disabled=not form.ready;layer.add_child(evolve)
		var requirement=str(form.requirement)
		if not requirement.is_empty():
			evolve.tooltip_text=str(form.get("reason",requirement))
			var hint=label("EVIDENCE RECORDED" if form.evidence_ready else requirement,Vector2(184,134),Vector2(274,32),8,PAPER);hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;hint.clip_text=false;hint.name="ManifestationRequirement";layer.add_child(hint)
	var expanded=not form.next.is_empty() and not str(form.get("requirement","")).is_empty()
	var tech_y=170 if expanded else 136
	var selection=state.equipped_techniques(u)
	layer.add_child(label("EQUIPPED / "+str(selection.size())+"/4",Vector2(184,tech_y),Vector2(125,14),10,GOLD))
	var library=button("LIBRARY",Vector2(311,tech_y-3),Vector2(66,18),func():show_technique_library(index,in_reserve));library.name="OpenTechniqueLibrary";library.add_theme_font_size_override("font_size",9);layer.add_child(library)
	var recommend=button("RECOMMEND",Vector2(380,tech_y-3),Vector2(78,18),func():show_recommended_loadout(index,in_reserve));recommend.name="RecommendedLoadout";recommend.add_theme_font_size_override("font_size",9);recommend.disabled=state.g.battle!=null or state.direct_exposure_active();layer.add_child(recommend)
	# All four active slots are displayed together; the learned library is now
	# a dedicated surface with room for tactic descriptions and clear actions.
	for i in range(4):
		var move_id=str(selection[i]) if i<selection.size() else ""
		var caption="OPEN SLOT"
		var tip="Choose a learned technique from the library."
		if not move_id.is_empty():
			var move=state.data.moves[move_id]
			caption=move_id+"\n"+str(int(u.pp.get(move_id,move.get("pp",99))))+"/"+str(int(move.get("pp",99)))+" PP"
			tip=move_id+" · "+str(move.get("type","Neutral"))+" · Standard field: "+field_technique_caption(move_id,move)
		var slot=button(caption,Vector2(184+(i%2)*139,tech_y+16+floori(i/2.0)*29),Vector2(135,27),func():show_technique_library(index,in_reserve));slot.name="EquippedSlot_"+str(i);slot.add_theme_font_size_override("font_size",9 if move_id.length()<20 else 8);slot.tooltip_text=tip;slot.accessibility_name="Equipped slot "+str(i+1)+" · "+caption.replace("\n"," · ");layer.add_child(slot)
	var can_deposit=not in_reserve and state.g.map==State.Interstice.MAP and state.g.party.size()>1
	layer.add_child(button("BACK",Vector2(22,252),Vector2(214 if in_reserve or can_deposit else 436,22),show_reserve if in_reserve else func():show_party(index)))
	if in_reserve:layer.add_child(button("MOVE TO PARTY",Vector2(244,252),Vector2(214,22),func():reserve_selected=index;show_exchange()))
	elif can_deposit:
		var transfer=button("RETURN TO HABITAT",Vector2(244,252),Vector2(214,22),func():
			var prior=state.g.duplicate(true)
			if not state.deposit_partner(index):show_panel("RELATION HELD","Keep at least one conscious partner in the active party.",[["RETURN",show_party]]);return
			if not state.save_case():state.g=prior;show_panel("RECORD NOT SAVED","The transfer was not committed.",[["RETURN",show_party]]);return
			set_partner();refresh_hud();show_party())
		transfer.name="DepositSpecimen";layer.add_child(transfer)
func field_technique_caption(move_id:String,move:Dictionary)->String:
	var context={"kind":"wild","convergence_signature_revision":2,"convergence_signatures":true,"family_signature_revision":1}
	var effect=State.Rules.technique_effect(context,move_id,move)
	return str({"disorient":"Disorients target","colonize":"Colonizes target","fracture":"Fractures target","drowse":"Drowses target","anchor":"Anchors target","mark":"Marks target","bonus_guarded":"Bonus against ward","deferred_hit":"Delayed hit","lucid_restore":"Heal + clear disorientation"}.get(effect,"Damage" if effect.is_empty() and int(move.get("power",0))>0 else effect.capitalize()))
func show_technique_library(index:int,in_reserve:bool):
	var roster=state.g.reserve if in_reserve else state.g.party
	if index<0 or index>=roster.size():return
	var u=roster[index]
	var equipped=state.equipped_techniques(u)
	modal=true;new_layer();layer.name="TechniqueLibrary"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),BureauTheme.AMBER,34)
	layer.add_child(label("TECHNIQUE LIBRARY / "+data_name(u.id).to_upper(),Vector2(22,17),Vector2(430,22),15,GOLD))
	layer.add_child(label(str(equipped.size())+"/4 EQUIPPED · SELECT A LEARNED TECHNIQUE TO EQUIP",Vector2(22,44),Vector2(430,18),10,PAPER))
	var sc=ScrollContainer.new();sc.position=Vector2(22,68);sc.size=Vector2(436,168);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;sc.follow_focus=true;layer.add_child(sc)
	var list=VBoxContainer.new();list.custom_minimum_size.x=417;list.add_theme_constant_override("separation",5);sc.add_child(list)
	var ordered=equipped.duplicate()
	for move_id in State.Progression.unlocked(state.data,u):
		if u.moves.has(move_id) and not ordered.has(move_id):ordered.append(move_id)
	for move_id in u.moves:
		if not ordered.has(move_id):ordered.append(move_id)
	for move_name in ordered:
		var move_id=str(move_name);var move=state.data.moves[move_id]
		var pp=int(u.pp.get(move_id,move.get("pp",99)))
		var active=equipped.has(move_id);var procedure=move_id in State.Progression.PROCEDURES
		var panel=PanelContainer.new();panel.custom_minimum_size=Vector2(417,38);panel.add_theme_stylebox_override("panel",style(Color("#253737") if active else Color("#202b32"),GOLD if active else Color("#496b68")));list.add_child(panel)
		var lines=VBoxContainer.new();lines.add_theme_constant_override("separation",2);panel.add_child(lines)
		var command=Button.new();command.text=("EQUIPPED" if active else "PROCEDURE" if procedure else "EQUIP")+"  ·  "+move_id+"    "+str(pp)+"/"+str(int(move.get("pp",99)))+" PP";command.alignment=HORIZONTAL_ALIGNMENT_LEFT;command.add_theme_font_size_override("font_size",11);command.disabled=active or procedure;command.set_meta("technique_name",move_id);command.accessibility_name=command.text
		command.tooltip_text="Already equipped." if active else "Field procedure cannot occupy a technique slot." if procedure else "Equip this learned technique."
		command.pressed.connect(func():show_equip_technique(index,in_reserve,move_id));lines.add_child(command)
		var details=ORC.row([str(move.get("type","Procedure"))],14,true);lines.add_child(details)
		var sub=Label.new();sub.text=" · "+(str(int(move.get("power",0)))+" PWR "+("PHY" if move.get("kind","")=="physical" else "SP")+" · " if int(move.get("power",0))>0 else "")+field_technique_caption(move_id,move)+(" · SIGNATURE" if State.Progression.signature(state.data,str(u.id))==move_id else "");sub.add_theme_font_size_override("font_size",9);sub.add_theme_color_override("font_color",PAPER);sub.tooltip_text="Standard field: "+sub.text.trim_prefix(" · ");details.add_child(sub)
	var back=button("RETURN TO PARTNER",Vector2(22,244),Vector2(436,24),func():show_partner_details(index,in_reserve));back.name="TechniqueLibraryReturn";layer.add_child(back)
func show_recommended_loadout(index:int,in_reserve:bool):
	var u=(state.g.reserve if in_reserve else state.g.party)[index]
	var suggested=State.Progression.recommended_equipped(state.data,u)
	modal=true;new_layer();layer.name="RecommendedTechniqueLoadout"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),BureauTheme.AMBER,34)
	layer.add_child(label("RECOMMENDED TECHNIQUES / "+data_name(u.id).to_upper(),Vector2(22,17),Vector2(430,22),13,GOLD))
	layer.add_child(label("Uses your learned techniques and remaining PP. No resources are spent.",Vector2(22,44),Vector2(430,20),10,PAPER))
	for i in range(suggested.size()):
		var n=str(suggested[i]);var m=state.data.moves[n];var y=75+i*37
		rect(layer,Vector2(22,y),Vector2(436,32),Color("#212b32"))
		layer.add_child(label(n,Vector2(30,y+3),Vector2(280,15),12,PAPER))
		layer.add_child(label(str(m.get("type","NEUTRAL"))+" / "+field_technique_caption(n,m),Vector2(30,y+18),Vector2(290,12),9,GOLD))
		layer.add_child(label(str(int(u.pp.get(n,m.get("pp",0))))+" / "+str(int(m.get("pp",0)))+" PP",Vector2(352,y+7),Vector2(97,15),11,PAPER))
	layer.add_child(button("BACK",Vector2(22,247),Vector2(211,23),func():show_partner_details(index,in_reserve)))
	layer.add_child(button("APPLY",Vector2(244,247),Vector2(214,23),func():
		var result=state.apply_recommended_loadout(index,in_reserve)
		if result.ok:show_partner_details(index,in_reserve)
		else:show_panel("LOADOUT UNCHANGED",str(result.reason),[["RETURN",func():show_partner_details(index,in_reserve)]])))
func show_equip_technique(index:int,in_reserve:bool,name:String):
	var u=(state.g.reserve if in_reserve else state.g.party)[index]
	var current=state.equipped_techniques(u)
	if current.size()<4:
		commit_equip_technique(index,in_reserve,name,"");return
	modal=true;new_layer();layer.name="TechniqueLoadout"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),BureauTheme.RED,34)
	layer.add_child(label("REPLACE A TECHNIQUE",Vector2(22,17),Vector2(430,22),17,GOLD))
	layer.add_child(label("Equip "+name+". Your library and all PP are retained.",Vector2(22,45),Vector2(430,17),11,PAPER))
	for i in range(current.size()):
		var old=str(current[i]);var m=state.data.moves[old];var pp=int(u.pp.get(old,m.get("pp",99)))
		var c=button(old+"    "+str(pp)+"/"+str(int(m.get("pp",99)))+" PP",Vector2(22,76+i*36),Vector2(436,30),func():commit_equip_technique(index,in_reserve,name,old))
		layer.add_child(c)
	layer.add_child(button("CANCEL",Vector2(22,244),Vector2(436,24),func():show_partner_details(index,in_reserve)))
func commit_equip_technique(index:int,in_reserve:bool,name:String,replace_name:String):
	var result=state.equip_technique(index,in_reserve,name,replace_name)
	if not result.ok:show_panel("LOADOUT NOT CHANGED",str(result.reason),[["RETURN",func():show_partner_details(index,in_reserve)]]);return
	show_partner_details(index,in_reserve)
func confirm_manifestation(index:int,in_reserve:bool):
	var d=state.manifestation_details(index,in_reserve)
	if not d.ready:show_partner_details(index,in_reserve);return
	show_panel("PARTNER MANIFESTATION","Manifest as "+data_name(d.next)+"? Your partner retains its level, experience, techniques, PP reserves and current injuries. This physical transformation is permanent.",[["CANCEL",func():show_partner_details(index,in_reserve)],["MANIFEST",func():
		var snapshot=state.g.duplicate(true);var previous=state.last_message
		var result=state.manifest_partner(index,in_reserve)
		if not result.ok:show_partner_details(index,in_reserve);return
		if not state.save_case():state.g=snapshot;state.last_message=previous;show_panel("RECORD NOT SAVED","The manifestation has not been committed.",[["RETURN",func():show_partner_details(index,in_reserve)]]);return
		set_partner();refresh_hud();show_manifestation(result,index,in_reserve)]],d.next+"-icon")
func show_manifestation(result:Dictionary,index:int,in_reserve:bool):
	modal=true;new_layer();layer.name="ManifestationPresentation"
	var panel=layer
	rect(panel,Vector2.ZERO,Vector2(480,288),Color("#0a141c"));rect(panel,Vector2(12,14),Vector2(456,1),GOLD)
	var affinity=str(state.data.entities[result.to].affinities[0]);var reveal_at=4.08
	for row in manifest:
		if row.get("key")=="manifestation":reveal_at=clampf(float(row.get("marker",{}).get("revealSec",4.08)),.1,8.0)
	var effect=ManifestationBackdrop.new();effect.name="ManifestationField";effect.size=Vector2(480,245);panel.add_child(effect);effect.configure(affinity,reveal_at)
	panel.add_child(label("MANIFESTATION",Vector2(23,19),Vector2(230,20),13,GOLD))
	var from_aff=state.data.entities[result.from].affinities;var to_aff=state.data.entities[result.to].affinities
	orc_row(panel,to_aff,Vector2(268 if to_aff.size()>1 else 282,16),"ORCManifestation",16 if to_aff.size()>1 else 20)
	panel.add_child(label("AFFINITY RETAINED" if from_aff==to_aff else "AFFINITY TRANSFORMED",Vector2(365,40),Vector2(100,13),8,PAPER))
	var stage=label("01 / RECOGNITION",Vector2(22,40),Vector2(270,16),10,PAPER);stage.name="ManifestationStage";panel.add_child(stage)
	var before=image(panel,texture(result.from+"-front"),Vector2(128,48),Vector2(224,184));before.name="PreviousForm";before.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var after=image(panel,texture(result.to+"-front"),Vector2(128,48),Vector2(224,184));after.name="ManifestedForm";after.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;after.modulate.a=0.0
	var morph_path="res://assets/sprites/manifestation/"+str(result.from)+"-to-"+str(result.to).trim_prefix("AWE-")+".png"
	var morph:TextureRect
	var frame:AtlasTexture
	if ResourceLoader.exists(morph_path) and str(result.from) not in REDESIGNED_SPECIES:
		frame=AtlasTexture.new();frame.atlas=load(morph_path);frame.region=Rect2(0,0,256,256);frame.filter_clip=true
		morph=image(panel,frame,Vector2(128,48),Vector2(224,184));morph.name="AnatomicalMorph";morph.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;morph.hide()
	var incarnation_film:VideoStreamPlayer
	var incarnation_pairs={"AWE-001>AWE-002":"memetic-1","AWE-002>AWE-003":"memetic-2","AWE-004>AWE-005":"patterned-1","AWE-005>AWE-006":"patterned-2","AWE-007>AWE-008":"astral-1","AWE-008>AWE-009":"astral-2"}
	var film_key=str(incarnation_pairs.get(str(result.from)+">"+str(result.to),""))
	if not film_key.is_empty() and not reduced_scene_motion and DisplayServer.get_name()!="headless":
		var source_path="res://assets/incarnation/films/"+film_key+".ogv"
		if ResourceLoader.exists(source_path):
			var source=load(source_path)
			if source is VideoStream:
				var film=VideoStreamPlayer.new();film.name="IncarnationManifestationFilm";film.stream=source;film.expand=true;film.position=Vector2(96,56);film.size=Vector2(288,172);film.mouse_filter=Control.MOUSE_FILTER_IGNORE;panel.add_child(film)
				film.finished.connect(func():
					if is_instance_valid(film):film.hide()
					if is_instance_valid(before):before.hide()
					if is_instance_valid(after):after.show();after.modulate=Color.WHITE)
				film.play()
				if film.is_playing():incarnation_film=film
				else:film.queue_free()
	var caption=label("RESONANCE COHERING",Vector2(23,230),Vector2(434,17),12,GOLD);caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;caption.name="ManifestationCaption";panel.add_child(caption)
	var mark=ManifestationSeal.new();mark.name="ManifestationSeal";mark.position=Vector2(389,55);mark.size=Vector2(55,55);panel.add_child(mark);mark.configure(affinity,reveal_at)
	var learned=label("",Vector2(25,246),Vector2(430,13),10,PAPER);learned.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;panel.add_child(learned)
	var go=button("SKIP REVEAL",Vector2(25,262),Vector2(430,21),func():pass);panel.add_child(go)
	go.pressed.disconnect(go.get_signal_connection_list("pressed")[0].callable)
	var callback=complete_manifestation.bind(panel,before,after,caption,mark,learned,go,result,index,in_reserve);go.pressed.connect(callback)
	play_one_shot("manifestation")
	if reduced_scene_motion:callback.call();return
	manifestation_tween=create_tween().set_parallel(true)
	var onset=minf(.7,maxf(.05,reveal_at*.22));var span=maxf(.12,reveal_at-onset)
	manifestation_tween.tween_callback(func():if is_instance_valid(stage):stage.text="02 / ISOLATION · "+data_name(result.from).to_upper()).set_delay(onset*.55)
	if is_instance_valid(incarnation_film):
		manifestation_tween.tween_callback(func():if is_instance_valid(stage):stage.text="03 / "+str({"Memetic":"IDENTITY PROPAGATION","Patterned":"RECURSIVE ASSEMBLY","Astral":"PLANAR REALIGNMENT"}.get(affinity,"RESONANCE ESCALATION"))).set_delay(onset)
	elif not reduced_scene_motion and is_instance_valid(morph):
		manifestation_tween.tween_callback(func():if is_instance_valid(morph):morph.show();before.hide()).set_delay(onset)
		manifestation_tween.tween_callback(func():if is_instance_valid(stage):stage.text="03 / "+{"Memetic":"IDENTITY PROPAGATION","Patterned":"RECURSIVE ASSEMBLY","Astral":"PLANAR REALIGNMENT"}.get(affinity,"RESONANCE ESCALATION")).set_delay(onset)
		manifestation_tween.tween_method(func(progress:float):
			if not is_instance_valid(morph):return
			var i=clampi(roundi(progress*19),0,19);frame.region=Rect2((i%5)*256,floori(i/5.0)*256,256,256);morph.set_meta("morph_frame",i)
			,0.0,1.0,span).set_delay(onset)
		manifestation_tween.tween_callback(func():if is_instance_valid(stage):stage.text="04 / ANATOMICAL REORGANIZATION").set_delay(onset+span*.48)
	elif not reduced_scene_motion:
		var modes={"Memetic":0,"Patterned":1,"Astral":2,"Art":3,"Mold":4,"Darkness":5,"Light":6,"Altered":7,"Threshold":2}
		var stages={"Art":"CONTOUR RECOMPOSITION","Mold":"NETWORK GERMINATION","Threshold":"APERTURE REALIGNMENT","Darkness":"SHADOW COALESCENCE","Light":"LIGHT REFRACTION","Altered":"MECHANICAL REASSEMBLY","Memetic":"SIGNAL PROPAGATION","Astral":"PLANAR REALIGNMENT"}
		var source_material=ShaderMaterial.new();source_material.shader=ManifestationTransition
		var target_material=ShaderMaterial.new();target_material.shader=ManifestationTransition
		source_material.set_shader_parameter("family",int(modes.get(from_aff[0],2)));source_material.set_shader_parameter("energy",ORC.tint(str(from_aff[0])))
		target_material.set_shader_parameter("family",int(modes.get(affinity,2)));target_material.set_shader_parameter("energy",ORC.tint(affinity))
		target_material.set_shader_parameter("disintegration",1.0);after.modulate=Color.WHITE;before.material=source_material;after.material=target_material
		var overlay=preload("res://scripts/AffinityImpactAtlas.gd").new()
		if overlay.configure(affinity,false):
			overlay.name="ManifestationAffinityMotion";overlay.position=Vector2(240,140);overlay.scale*=1.48;overlay.modulate.a=0.0;panel.add_child(overlay)
		else:overlay.queue_free();overlay=null
		manifestation_tween.tween_callback(func():if is_instance_valid(stage):stage.text="03 / "+str(stages.get(affinity,"RESONANCE STABILIZING"))).set_delay(onset)
		manifestation_tween.tween_method(func(progress:float):
			if not is_instance_valid(before) or not is_instance_valid(after):return
			var collapse=clampf(progress/0.50,0.0,1.0);var reform=clampf((progress-.33)/.67,0.0,1.0)
			source_material.set_shader_parameter("disintegration",collapse);source_material.set_shader_parameter("articulation",sin(collapse*PI));source_material.set_shader_parameter("choreography",progress*4.0)
			target_material.set_shader_parameter("disintegration",1.0-reform);target_material.set_shader_parameter("articulation",sin(reform*PI));target_material.set_shader_parameter("choreography",progress*4.0)
			if is_instance_valid(overlay):overlay.set_progress(progress);overlay.modulate.a=sin(progress*PI)*.52
			,0.0,1.0,span).set_delay(onset)
		manifestation_tween.tween_callback(func():if is_instance_valid(stage):stage.text="04 / BODY RECONSTRUCTING").set_delay(onset+span*.48)
	else:
		manifestation_tween.tween_callback(func():if is_instance_valid(stage):stage.text="03 / RESONANCE STABILIZING").set_delay(onset)
	manifestation_tween.tween_callback(func():
		if not is_instance_valid(panel):return
		before.hide();before.modulate.a=0.0
		if is_instance_valid(morph):morph.hide()
		if is_instance_valid(incarnation_film):incarnation_film.stop();incarnation_film.hide()
		after.show();after.modulate=Color.WHITE;stage.text="05 / REVEAL";caption.text=data_name(result.to).to_upper()
		).set_delay(reveal_at)
	manifestation_tween.tween_property(after,"scale",Vector2.ONE,.4 if not reduced_scene_motion else .01).from(Vector2(.92,.92)).set_delay(reveal_at).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	manifestation_tween.chain().tween_callback(callback)
func complete_manifestation(panel:Control,before:TextureRect,after:TextureRect,caption:Label,mark:Control,learned:Label,go:Button,result:Dictionary,index:int,in_reserve:bool):
	if not is_instance_valid(panel) or panel!=layer or go.text=="PROFILE":return
	if is_instance_valid(manifestation_tween):manifestation_tween.kill()
	manifestation_tween=null
	if not go.get_signal_connection_list("pressed").is_empty():go.pressed.disconnect(go.get_signal_connection_list("pressed")[0].callable)
	var morph=panel.get_node_or_null("AnatomicalMorph")
	if is_instance_valid(morph):morph.hide()
	var film=panel.get_node_or_null("IncarnationManifestationFilm")
	if is_instance_valid(film):film.stop();film.queue_free()
	var affinity_motion=panel.get_node_or_null("ManifestationAffinityMotion")
	if is_instance_valid(affinity_motion):affinity_motion.hide()
	before.material=null;after.material=null;before.hide();after.show();after.scale=Vector2.ONE;after.position=Vector2(128,48);after.modulate=Color.WHITE;caption.text=data_name(result.to).to_upper();mark.finish();panel.get_node("ManifestationField").settle()
	var stage=panel.get_node_or_null("ManifestationStage")
	if is_instance_valid(stage):stage.text="06 / REGISTRATION · "+str(result.to)
	learned.text="NEW TECHNIQUE: "+", ".join(result.learned) if not result.learned.is_empty() else "PARTNER RECORD UPDATED · ORIGINAL RELATIONSHIP PRESERVED"
	go.text="PROFILE";go.pressed.connect(func():show_partner_details(index,in_reserve),CONNECT_ONE_SHOT)
func show_reserve():
	if not running or battle_animating or state.g.battle!=null:return
	modal=true;new_layer();layer.name="ReserveRoster";bureau_surface(layer,Vector2(18,14),Vector2(444,260),Color("#b2a173"),33)
	layer.add_child(label("RESERVE / "+str(state.g.reserve.size())+" PARTNERS",Vector2(28,20),Vector2(420,20),15,GOLD))
	var sc=ScrollContainer.new();sc.position=Vector2(28,49);sc.size=Vector2(424,182);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var list=VBoxContainer.new();list.custom_minimum_size.x=406;list.add_theme_constant_override("separation",6);sc.add_child(list)
	if state.g.reserve.is_empty():dossier_line(list,"NO RESERVE PARTNERS","Additional entities join the reserve when all six party slots are occupied.")
	for i in range(state.g.reserve.size()):
		var u=state.g.reserve[i];var index=i
		var b=button(data_name(u.id)+" #"+str(int(str(u.specimen_id).trim_prefix("ICS-")))+"  ·  LV "+str(int(u.level))+"  ·  HP "+str(int(u.hp))+"/"+str(int(u.maxHp)),Vector2.ZERO,Vector2(400,32),func():show_partner_details(index,true))
		b.custom_minimum_size=Vector2(400,32);b.icon=texture(u.id+"-icon");b.expand_icon=true;b.add_theme_constant_override("icon_max_width",24);list.add_child(b)
		orc_row(b,state.data.entities[u.id].affinities,Vector2(282,8),"ORCReserveAffinity",14,true)
	layer.add_child(button("BACK TO PARTY",Vector2(28,239),Vector2(424,26),show_party))
func show_exchange():
	if reserve_selected<0 or reserve_selected>=state.g.reserve.size():show_reserve();return
	modal=true;new_layer();layer.name="ReserveExchange";bureau_surface(layer,Vector2(18,14),Vector2(444,260),Color("#b2a173"),33)
	layer.add_child(label("MOVE "+data_name(state.g.reserve[reserve_selected].id).to_upper()+" TO PARTY",Vector2(28,20),Vector2(420,22),15,GOLD))
	for i in range(mini(6,state.g.party.size()+1)):
		var index=i
		var label_text="ADD TO EMPTY SLOT" if i==state.g.party.size() else "EXCHANGE WITH "+data_name(state.g.party[i].id).to_upper()
		var b=button(label_text,Vector2(28,46+30*i),Vector2(424,26),func():
			var prior=state.g.duplicate(true)
			if state.exchange_partner(reserve_selected,index):
				if not state.save_case():state.g=prior;show_panel("RECORD NOT SAVED","The party exchange was not committed.",[["RETURN",show_reserve]]);return
				set_partner();refresh_hud();show_party())
		b.disabled=i==0 and state.g.reserve[reserve_selected].hp<=0 and not state.g.party.is_empty();layer.add_child(b)
	layer.add_child(button("CANCEL",Vector2(28,239),Vector2(424,26),show_reserve))
func show_battle_switch():
	if state.g.battle==null or battle_animating:return
	if is_instance_valid(battle_controls):battle_controls.hide()
	new_layer();rect(layer,Vector2(35,26),Vector2(410,232),Color("#132129fa"))
	var active_anchored=state.encounter_conditions().get("player",{}).get("kind","")=="anchored"
	layer.add_child(label("ANCHORED / SWITCH UNAVAILABLE" if active_anchored else "SWITCH PARTNER",Vector2(45,34),Vector2(390,18),14,GOLD))
	for i in range(state.g.party.size()):
		var u=state.g.party[i];var index=i
		var delay=state.deferred_get(state.g.battle,u,false)
		var pending=" · DUE "+str(int(delay.hp))+" HP" if not delay.is_empty() else ""
		var b=button(data_name(u.id)+"  /  HP "+str(int(u.hp))+"/"+str(int(u.maxHp))+pending+( "   ACTIVE" if i==int(state.g.active) else ""),Vector2(45,58+i*26),Vector2(390,23),func():
			clear(layer);layer=null;modal=true;battle_use("switch",str(index)))
		b.disabled=active_anchored or i==int(state.g.active) or u.hp<=0;b.tooltip_text="Active partner is anchored; wait for the condition to clear." if active_anchored else ("Returning to the active field triggers the pending "+str(int(delay.hp))+" HP event at the end of the round." if not delay.is_empty() else "");b.accessibility_name=b.text+" "+b.tooltip_text;layer.add_child(b)
		orc_row(b,state.data.entities[u.id].affinities,Vector2(265,4),"ORCSwitchAffinity",14,true)
	layer.add_child(button("KEEP ACTIVE",Vector2(45,230),Vector2(390,21),func():clear(layer);layer=null;modal=true;if is_instance_valid(battle_controls):battle_controls.show()))
	call_deferred("focus_battle_commands",layer)
func dossier_line(parent:VBoxContainer,heading:String,body:String,asset:String="",row_name:String="Record"):
	var panel=PanelContainer.new();panel.name=row_name.validate_node_name();panel.add_theme_stylebox_override("panel",style(Color("#1a2b32"),Color("#56716c"),1));parent.add_child(panel)
	var row=HBoxContainer.new();row.add_theme_constant_override("separation",8);panel.add_child(row)
	if not asset.is_empty():
		var im=TextureRect.new();im.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;im.texture=texture(asset);im.custom_minimum_size=Vector2(49,49);im.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;im.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;row.add_child(im)
	var text_box=VBoxContainer.new();text_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL;text_box.add_theme_constant_override("separation",3);row.add_child(text_box)
	var head=Label.new();head.text=heading;head.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;head.add_theme_font_size_override("font_size",12);head.add_theme_color_override("font_color",GOLD);text_box.add_child(head)
	var text=Label.new();text.text=body;text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;text.add_theme_font_size_override("font_size",11);text.add_theme_color_override("font_color",PAPER);text_box.add_child(text)
func show_case_findings():
	modal=true;new_layer();layer.name="CaseFindings"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.RED,34)
	layer.add_child(label("CASE 00-13 / RECONSTRUCTING THE PATTERN",Vector2(22,17),Vector2(436,22),16,PAPER))
	var y=56
	for f in state.case_findings():
		rect(layer,Vector2(22,y),Vector2(436,50),BureauTheme.CHARCOAL)
		layer.add_child(label(f.title+" • "+("FILED" if f.filed else "NOT YET FILED"),Vector2(28,y+3),Vector2(424,17),12,BureauTheme.AMBER if f.filed else BureauTheme.STEEL))
		var text=label(f.summary if f.filed else f.next,Vector2(28,y+21),Vector2(424,26),11,PAPER);text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(text)
		y+=53
	var hint_text=label("Three corroborating experiments unlock a carrier separation protocol during the escalation phase. Observe and Reconcile to align it.",Vector2(24,218),Vector2(432,28),10,BureauTheme.STEEL);hint_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(hint_text)
	layer.add_child(button("RETURN TO CASE BOARD",Vector2(24,249),Vector2(432,22),func():show_case_theory("00-13")))
func show_case_theory(id:String):
	if not running or state.g.battle!=null:return
	var d=state.case_theory_details(id)
	if d.is_empty():return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="CaseTheoryBoard"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),Color("#b45142"),31)
	layer.add_child(label("CASE "+id+"  /  "+str(d.title).to_upper(),Vector2(20,18),Vector2(330,22),15,GOLD))
	if d.has("findings"):layer.add_child(button("OPTIONAL "+str(d.findings.filter(func(f):return f.filed).size())+"/3",Vector2(360,14),Vector2(100,24),show_case_findings))
	layer.add_child(label("EVIDENCE  /  "+str(d.found)+"/"+str(d.required.size())+" · SELECT IMAGE",Vector2(20,44),Vector2(204,15),10,GOLD))
	layer.add_child(label("PROVISIONAL UNDERSTANDING",Vector2(248,44),Vector2(212,15),10,GOLD))
	var y=64
	for e in d.evidence:
		rect(layer,Vector2(20,y),Vector2(204,55),Color("#23383b") if e.available else Color("#192a30"))
		var key=str(e.id)
		if e.available and EVIDENCE_ART.has(key):
			var btn=button("",Vector2(25,y+3),Vector2(48,48),func():inspect_case_evidence(key,func():show_case_theory(id)))
			btn.name="InspectEvidence_"+key;btn.icon=texture(EVIDENCE_ART[key]);btn.expand_icon=true;btn.add_theme_constant_override("icon_max_width",41);btn.tooltip_text="Inspect filed "+str(e.label).to_lower();layer.add_child(btn)
			layer.add_child(label(str(e.label),Vector2(79,y+4),Vector2(141,15),10,GOLD))
			# Short complete captions fit the two-line board. The original
			# record remains intact in the inspection view.
			var captions={"clerk":"Guests sought refuge before Key XIII appeared.","register":"Reverse: Safe. Do not retrieve.","broadcast":"Copied voices. Door followed the signal."}
			var summary=label(str(captions.get(key,e.summary)),Vector2(79,y+20),Vector2(141,33),9,PAPER);summary.name="EvidenceCaption_"+key;summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(summary)
		else:
			layer.add_child(label(str(e.label)+" / MISSING",Vector2(26,y+4),Vector2(192,15),10,GOLD))
			var t=label(str(e.summary),Vector2(26,y+20),Vector2(192,32),9,PAPER);t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(t)
		y+=61
	y=64
	for c in d.conclusions:
		var choice=str(c.id)
		var control=button(("FILED / " if d.record.get("conclusion","")==choice else "")+str(c.label),Vector2(248,y),Vector2(210,24),func():
			if state.submit_case_theory(id,choice):state.save_case();show_case_theory(id))
		control.disabled=not d.can_submit;control.tooltip_text=c.description;decorate_command(control,"dossier",GOLD,d.record.get("conclusion","")==choice);layer.add_child(control)
		var t=label(str(c.description) if d.ready else "Await all three independent records.",Vector2(250,y+25),Vector2(207,33),9,PAPER);t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(t);y+=61
	layer.add_child(button("BACK TO CASE FILE",Vector2(20,253),Vector2(204,22),show_journal))
	layer.add_child(button("RETURN TO FIELD",Vector2(248,253),Vector2(210,22),close_panel))
func show_registry(filter:String="observed",query:String="",selected:String=""):
	if not running or state.g.battle!=null:return
	modal=true;new_layer();layer.name="EntityRegistry"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.RED,34)
	layer.add_child(label("DIRECTORATE / ENTITY REGISTRY",Vector2(22,17),Vector2(310,22),16,PAPER))
	layer.add_child(label(str(state.registry_entries("observed").size())+" / "+str(state.data.entities.size())+" IDENTIFIED",Vector2(342,19),Vector2(116,18),10,BureauTheme.STEEL))
	var search=LineEdit.new();search.name="RegistrySearch";search.placeholder_text="Name, ID or affinity";search.text=query;search.position=Vector2(22,47);search.size=Vector2(190,24);search.add_theme_font_size_override("font_size",12);layer.add_child(search)
	var filters=["observed","bound","all"];var tabs=Control.new();tabs.position=Vector2(22,76);tabs.size=Vector2(190,20);layer.add_child(tabs)
	for i in range(filters.size()):
		var f=filters[i];var tab=button(f.to_upper(),Vector2(i*64,0),Vector2(62,20),func():show_registry(f,search.text,""));decorate_command(tab,"",BureauTheme.STABLE,f==filter);tabs.add_child(tab)
	var affinity_filter=OptionButton.new();affinity_filter.name="ORCAffinityFilter";affinity_filter.position=Vector2(22,101);affinity_filter.size=Vector2(190,20);affinity_filter.add_theme_font_size_override("font_size",10);affinity_filter.add_item("All affinities")
	for id in ORC.ids():affinity_filter.add_item(id)
	affinity_filter.select(0);affinity_filter.fit_to_longest_item=false;affinity_filter.accessibility_name="Filter identified records by affinity";affinity_filter.add_theme_font_override("font",BureauTheme.HEAD);affinity_filter.add_theme_color_override("font_color",PAPER);affinity_filter.add_theme_color_override("font_hover_color",PAPER);affinity_filter.add_theme_stylebox_override("normal",style(BureauTheme.CHARCOAL,BureauTheme.DIVIDER));affinity_filter.add_theme_stylebox_override("hover",style(BureauTheme.CHARCOAL,GOLD));affinity_filter.add_theme_stylebox_override("pressed",style(BureauTheme.CHARCOAL,GOLD));layer.add_child(affinity_filter);affinity_filter.set_deferred("size",Vector2(190,20))
	var scroll=ScrollContainer.new();scroll.position=Vector2(22,125);scroll.size=Vector2(190,113);scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(scroll)
	var list=VBoxContainer.new();list.custom_minimum_size.x=175;list.add_theme_constant_override("separation",3);scroll.add_child(list)
	var detail=Control.new();detail.name="RegistryDetails";detail.position=Vector2(225,47);detail.size=Vector2(233,191);layer.add_child(detail)
	var refresh=func():
		for old in list.get_children():list.remove_child(old);old.queue_free()
		var rows=state.registry_entries(filter,search.text)
		if affinity_filter.selected>0:
			var affinity_id=ORC.ids()[affinity_filter.selected-1];rows=rows.filter(func(rec):return rec.known and state.registry_details(rec.id).get("affinities",[]).has(affinity_id))
		for rec in rows:
			var record_id=str(rec.id)
			var text=record_id+"  "+(str(rec.name) if rec.known else "UNOBSERVED")
			var c=button(text,Vector2.ZERO,Vector2(173,25),func():render_registry_detail(detail,record_id));c.custom_minimum_size=Vector2(173,25);c.alignment=HORIZONTAL_ALIGNMENT_LEFT
			if rec.known:c.icon=texture(record_id+"-icon");c.expand_icon=true;c.add_theme_constant_override("icon_max_width",17)
			list.add_child(c)
		var first=selected if rows.any(func(r):return r.id==selected) else str(rows[0].id) if not rows.is_empty() else ""
		render_registry_detail(detail,first)
	search.text_changed.connect(func(_text):refresh.call())
	affinity_filter.item_selected.connect(func(_index):refresh.call())
	refresh.call()
	layer.add_child(button("BACK TO DOSSIER",Vector2(22,244),Vector2(142,24),func():show_journal("entities")))
	layer.add_child(button("ORC REFERENCE",Vector2(170,244),Vector2(142,24),show_orc_reference))
	layer.add_child(button("RETURN TO FIELD",Vector2(318,244),Vector2(140,24),close_panel))
func show_orc_reference():
	if not running or state.g.battle!=null:return
	modal=true;new_layer();layer.name="ORCReference";bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.RED,34)
	layer.add_child(label("ONTOLOGICAL RESONANCE CLASSIFICATION",Vector2(22,17),Vector2(432,22),15,PAPER))
	var scroll=ScrollContainer.new();scroll.position=Vector2(22,50);scroll.size=Vector2(170,184);scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(scroll)
	var list=VBoxContainer.new();list.custom_minimum_size.x=154;list.add_theme_constant_override("separation",3);scroll.add_child(list)
	var detail=Control.new();detail.position=Vector2(202,50);detail.size=Vector2(255,184);layer.add_child(detail)
	for id in ORC.ids():
		var d=ORC.record(id)
		var entry=button(d.orc_id+"  "+id,Vector2.ZERO,Vector2(154,23),func():render_orc_reference(detail,id))
		entry.custom_minimum_size=Vector2(154,23);entry.icon=ORC.icon(id);entry.expand_icon=true;entry.add_theme_constant_override("icon_max_width",18);entry.alignment=HORIZONTAL_ALIGNMENT_LEFT;list.add_child(entry)
	render_orc_reference(detail,ORC.ids()[0])
	layer.add_child(button("BACK TO REGISTRY",Vector2(22,244),Vector2(215,24),show_registry))
	layer.add_child(button("RETURN TO FIELD",Vector2(244,244),Vector2(214,24),close_panel))
func render_orc_reference(detail:Control,id:String):
	for child in detail.get_children():detail.remove_child(child);child.queue_free()
	var d=ORC.record(id)
	rect(detail,Vector2.ZERO,Vector2(255,184),Color("#191F26"))
	orc_row(detail,[id],Vector2(8,6),"ORCReferenceGlyph",28)
	detail.add_child(label(d.symbol,Vector2(8,38),Vector2(239,16),12,PAPER))
	var description=label(d.ontology,Vector2(8,56),Vector2(239,24),10,PAPER);description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;detail.add_child(description)
	var strengths:Array=[];var resistances:Array=[]
	for target in ORC.ids():
		var f=ORC.forecast(state.data,id,[target],true,true)
		if f.status=="effective":strengths.append(target)
		elif f.status=="resisted":resistances.append(target)
	var strength=label("ATTACK / 2× AGAINST "+(" · ".join(strengths) if not strengths.is_empty() else "NONE"),Vector2(8,84),Vector2(239,32),10,Color("#8ED6AE"));strength.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;detail.add_child(strength)
	var resist=label("ATTACK / ½× AGAINST "+(" · ".join(resistances) if not resistances.is_empty() else "NONE"),Vector2(8,119),Vector2(239,32),10,Color("#E6A17F"));resist.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;detail.add_child(resist)
	var note=label("Other single affinities: 1×. Dual factors multiply. Damage also depends on technique and combat state.",Vector2(8,150),Vector2(239,32),8,PAPER);note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;detail.add_child(note)
func render_registry_detail(panel:Control,id:String):
	for n in panel.get_children():panel.remove_child(n);n.queue_free()
	rect(panel,Vector2.ZERO,Vector2(233,191),BureauTheme.CHARCOAL)
	var d=state.registry_details(id)
	if d.is_empty():panel.add_child(label("NO MATCHING RECORD",Vector2(10,12),Vector2(213,22),14,PAPER));return
	panel.add_child(label(d.id+" / "+("IDENTIFIED" if d.known else "UNOBSERVED"),Vector2(9,8),Vector2(215,18),11,BureauTheme.AMBER))
	if not d.known:
		var stamp=label("IDENTITY WITHHELD",Vector2(10,45),Vector2(212,23),16,BureauTheme.STEEL);panel.add_child(stamp)
		var msg=label("Observe or encounter this entity to establish its record.",Vector2(10,77),Vector2(212,55),12,PAPER);msg.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;panel.add_child(msg);return
	var art=image(panel,texture(id+"-front"),Vector2(7,32),Vector2(105,102));art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	panel.add_child(label(d.name.to_upper(),Vector2(115,32),Vector2(110,23),15,PAPER))
	for i in range(d.affinities.size()):orc_row(panel,[d.affinities[i]],Vector2(115,57+i*17),"ORCRegistry"+str(i),15)
	panel.add_child(label("BOUND" if d.bound else "OBSERVED",Vector2(115,95),Vector2(110,16),11,BureauTheme.STABLE if d.bound else BureauTheme.STEEL))
	panel.add_child(label("RESEARCH "+str(d.level)+"/5",Vector2(115,113),Vector2(110,14),10,PAPER))
	for i in range(5):rect(panel,Vector2(115+i*21,130),Vector2(18,4),BureauTheme.STABLE if i<d.level else BureauTheme.DIVIDER)
	panel.add_child(label(d.protocol.to_upper(),Vector2(9,141),Vector2(215,15),11,GOLD))
	var hint=label(d.hint,Vector2(9,159),Vector2(215,28),10,PAPER);hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;panel.add_child(hint)
func show_journal(mode:String="assignments"):
	if not running or battle_animating or state.g.battle!=null:return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="FieldDossier"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),Color("#ba564b"),34)
	layer.add_child(label("DIRECTORATE  /  FIELD DOSSIER",Vector2(22,17),Vector2(306,22),15,GOLD))
	if mode=="entities":
		layer.add_child(button("REGISTRY",Vector2(300,17),Vector2(74,23),show_registry))
		layer.add_child(button("ARCHIVE",Vector2(378,17),Vector2(80,23),show_research_archive))
	elif state.flag("deployed"):layer.add_child(button("CASE BOARD",Vector2(342,17),Vector2(116,23),func():show_case_theory("00-13")))
	var tabs=Control.new();tabs.name="JournalTabs";tabs.position=Vector2(22,44);tabs.size=Vector2(436,23);layer.add_child(tabs)
	var modes=[["assignments","Assignments","ASSIGNMENTS"],["observations","Observations","OBSERVATIONS  "+str(state.g.observations.size())],["entities","Entities","ENTITY RECORDS  "+str(state.g.research.size())]]
	for i in range(modes.size()):
		var entry=modes[i];var key=str(entry[0]);var tab=button(str(entry[2]),Vector2(i*146,0),Vector2(142,23),func():show_journal(key));tab.name=entry[1];decorate_command(tab,"dossier",GOLD,key==mode);tabs.add_child(tab)
	var sc=ScrollContainer.new();sc.name="DossierScroll";sc.position=Vector2(22,75);sc.size=Vector2(436,159);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var list=VBoxContainer.new();list.custom_minimum_size.x=418;list.add_theme_constant_override("separation",5);sc.add_child(list)
	if mode=="observations":
		for e in Interference.events():
			if state.g.interference.committed.has(e.id):dossier_line(list,"INTERFERENCE / "+e.title,e.record+"\n"+e.ecology,"",e.id)
		if State.AlderBasin.admitted(state.g):
			for id in state.g.alderBasin.records:
				var texts={"receipt":"Voluntary household transfer recorded.","old_address":"Former threshold survives without the house.","current_address":"Resident has since moved. Ownership and location differ."}
				dossier_line(list,"ALDER BASIN / "+str(id).replace("_"," ").to_upper(),str(texts[id]),"archive-folio-road","AlderRecord_"+str(id))
			if state.g.alderBasin.phase=="closed":dossier_line(list,"ORDINARY THINGS / FILED","Disposition: "+str(state.g.alderBasin.disposition)+". The resident retains her property. Independent contact: "+("recorded" if state.g.alderBasin.contact else "not requested"),"archive-folio-road","AlderFiled")
		if State.OrdinaryHours.gate(state.g) and state.g.ordinaryHours.phase!="idle":
			for id in state.g.ordinaryHours.records:
				var txt={"transfer":"Original signature matches the approved transfer.","plan":"The two independent Facilities plans show the same wall.","access":"Access card accepted. Physical opening not established."}[id]
				dossier_line(list,"ORDINARY HOURS / "+id.to_upper(),txt+("\nClassified: "+State.OrdinaryHours.CLASSIFICATION[id] if state.g.ordinaryHours.classified.has(id) else "\nClassification pending."),"archive-folio-directorate","OrdinaryRecord_"+id)
			if state.g.ordinaryHours.phase=="closed":
				dossier_line(list,"ORDINARY HOURS / RESOLUTION","Employee reassigned. Original evidence preserved. Containment outcome: "+str(state.g.ordinaryHours.resolution)+".","archive-folio-directorate","OrdinaryResolution")
		for p in state.coherence.puzzles:
			if state.g.coherence.findings.has(p.id):dossier_line(list,"FIELD STUDY / "+p.title,p.result,"",p.id)
		for site in state.coherence.sites:
			if state.g.coherence.findings.has(site.id):
				var species=state.g.coherence.findings[site.id].species
				dossier_line(list,"PARTNER SURVEY / "+site.title,site.finding+" ("+data_name(species)+")",species+"-icon",site.id)
		for c in state.coherence.cases:
			var history=state.g.coherence.conversations.get(c.id,[])
			for i in range(history.size()):
				for o in c.steps[i].options:
					if o.id==history[i]:dossier_line(list,c.title+" / "+c.steps[i].speaker,o.label+"\n"+o.reply,"map-"+c.steps[i].role,c.id+str(i))
		for key in state.g.fieldReadings:
			var record=state.g.fieldReadings[key];var profile=state.field_phenomena[record.entity]
			dossier_line(list,"FIELD READING / "+str(state.data.entities[record.entity].name).to_upper(),profile.reading+(" Preparation used." if record.used else " "+str(profile.hint)),str(record.entity)+"-front")
		if state.g.rituals.get("key",{}).get("bound",false):dossier_line(list,"KEY XIII / RETURN RELATION","Controlled placement and the staff latch corroborate that the phenomenon preserves a possibility of return. The key remains at reception.","key-thirteen","FindingReturnRelation")
		if state.attachment_status()=="filed":dossier_line(list,"ROOM 04 / SELECTIVE RESTORATION","The unsent postcard returned to the table; the bus ticket did not move. The phenomenon retains personal significance, not chronology.","guest-postcard","FindingAttachment")
		if state.g.antechamber=="filed":dossier_line(list,"ROOM 12 / SHARED REFUGE","The retained note says the guests intended to leave together. Present agreement must come from them, not their belongings.","guest-bird","FindingAntechamber")
		if state.recording_status()=="filed":dossier_line(list,"ROOM 08 / RETAINED INTENTION","The unpowered screen repeated Cal’s request, not the chosen stimulus. Cal’s own tape corroborated it. A recording cannot establish present consent.","guest-tape","FindingRecording")
		if state.g.observations.is_empty():dossier_line(list,"NO OBSERVATIONS FILED","Examine unusual objects while exploring. Your discoveries appear here.")
		for id in state.g.observations:
			if not state.data.environmentStories.has(id):continue
			var o=state.data.environmentStories[id];dossier_line(list,o.title.to_upper()+" · "+str(state.data.maps[o.map].name),o.text,str(EVIDENCE_ART.get(id,o.get("asset",""))),"Observation_"+id)
			if not state.institutional_record(str(id)).is_empty():
				var record_id=str(id);var read_record=button("READ " + str(o.title).to_upper(),Vector2.ZERO,Vector2(418,22),func():show_institutional_record(record_id,func():show_journal("observations"),"RETURN TO DOSSIER"));read_record.name="ReadInstitutional_"+record_id;read_record.custom_minimum_size.y=23;list.add_child(read_record)
	elif mode=="entities":
		if state.g.research.is_empty():dossier_line(list,"NO ENTITY RECORDS","Meet your first compatibility partner to create a field record.")
		for id in state.g.research:
			var rec=state.g.research[id]
			if not bool(rec.get("seen",false)) or not state.data.entities.has(id):continue
			var e=state.data.entities[id]
			var details=" / ".join(e.affinities)+" · RESEARCH "+str(int(rec.level))+"/5 · "+("BOUND" if rec.bound else "OBSERVED")+"
"+str(e.get("hint",""))
			dossier_line(list,e.name.to_upper()+"  /  "+id,details,id+"-front","Entity_"+id)
	else:
		var main=state.main_assignment()
		var chapter=state.liminal_chapter_details()
		if not chapter.is_empty():dossier_line(list,chapter.title,chapter.body,chapter.asset,"LiminalChapter")
		if State.AlderBasin.gate(state.g):
			var later_unstarted=state.g.alderBasin.phase=="idle" and state.g.ordinaryHours.phase!="closed"
			var alder_status="FILED" if state.g.alderBasin.phase=="closed" else "FOLLOW-UP CASE" if later_unstarted else "ALDER BASIN"
			var alder_text="Speak with Rhea about Alder Basin after Ordinary Hours, or revisit this file later." if later_unstarted else State.AlderBasin.objective(state.g)
			dossier_line(list,"ORDINARY THINGS / "+alder_status,alder_text,"archive-folio-road","AlderAssignment")
		if state.g.returnSpine.returned and state.g.liminalChapter.astral_return:
			var witness=button("REVIEW INDEPENDENT THRESHOLD FOOTAGE",Vector2.ZERO,Vector2(418,24),func():
				show_pages([{"speaker":"FIELD RECORD","role":"","crisis_sequence":"independent","music_cue":"vestigia_crisis","text":"Archived independent threshold footage. Original readings preserved."}],close_panel));witness.custom_minimum_size.y=24;witness.name="ReviewIndependentThreshold";list.add_child(witness)
		if EpisodeConclusion.ready(state):
			var earlier_optional=State.OrdinaryHours.earlier_optional(state.g)
			var ordinary_status="FILED" if state.g.ordinaryHours.phase=="closed" else "OPTIONAL EARLIER CASE" if earlier_optional else "DIRECTORATE ASSIGNMENT"
			var ordinary_text=State.OrdinaryHours.objective(state.g)
			if earlier_optional:ordinary_text="Optional earlier investigation. "+ordinary_text
			dossier_line(list,"ORDINARY HOURS / "+ordinary_status,ordinary_text,"archive-folio-directorate","OrdinaryHoursAssignment")
			if not earlier_optional and state.g.ordinaryHours.phase!="closed":list.move_child(list.get_node("OrdinaryHoursAssignment"),0)
			var review=button("REVIEW EPISODE ZERO CONCLUSION",Vector2.ZERO,Vector2(418,24),begin_episode_conclusion);review.custom_minimum_size.y=24;review.name="ReviewEpisodeConclusion";list.add_child(review)
		var local_missing=state.flag("deployed") and state.g.map in ["road","motel","hall","guest04","guest08","guest12","thirteen"]
		if not local_missing and chapter.is_empty():dossier_line(list,"EPISODE 0 / "+str(main.done)+"/"+str(main.total)+" · "+main.title.to_upper(),main.location+"\n"+main.description)
		if state.g.lastCall.accepted:
			dossier_line(list,"THE LAST CALL / "+("COMPLETE" if state.g.lastCall.reported else "FIELD INVESTIGATION"),State.LastCall.objective(state.g),"routework-receiver","LastCallAssignment")
			if State.LastCall.is_map(str(state.g.map)):list.move_child(list.get_node("LastCallAssignment"),0)
		if state.flag("resolved"):
			var tasks=state.aftercare_tasks()
			var local=state.g.map in ["motel","hall","guest04","guest08","guest12","thirteen"]
			var promote_index=0
			for task in tasks:
				dossier_line(list,task.title.to_upper()+" / "+("COMPLETE" if task.stage==3 else "A PERSONAL REQUEST"),task.objective,task.asset,"Aftercare_"+task.id)
				if local and task.stage<3:
					list.move_child(list.get_node("Aftercare_"+task.id),promote_index);promote_index+=1
			if tasks.is_empty() and local:
				dossier_line(list,"AFTER THE RADIO","Talk to Inez, Cal and Noor before leaving. Their requests are optional.","guest-bird","AftercareIntro")
				list.move_child(list.get_node("AftercareIntro"),0)
		if state.flag("register") or state.g.map in ["reception","orientation"]:
			var d=state.orientation_details()
			dossier_line(list,"FILE 00-00 / BRIEFING INCIDENT  ·  "+("COMPLETE" if d.choice!=null else str(d.found)+"/3"),"The doorway closed. All three people in Briefing are safe. June has returned." if d.choice!=null and state.flag("darkReunited") else "The doorway closed. All three people in Briefing are safe. June’s separate search is open." if d.choice!=null else state.attendance_objective(),"map-vale","AttendanceFile")
			if d.choice==null and state.g.map in ["reception","orientation"]:list.move_child(list.get_node("AttendanceFile"),0)
		if state.g.rheaMotivation!=null:dossier_line(list,"RHEA / PERSONAL CONVERSATION",state.rhea_personal_definition.choices[state.g.rheaMotivation].label,"map-rhea")
		var rescue=state.june_search_details()
		if rescue.available:
			dossier_line(list,rescue.title,rescue.body,"map-june" if rescue.stage=="preparation" else "realm-ticket","JuneRescue")
			if rescue.stage=="preparation" or state.g.map=="expedition" or str(state.g.map).begins_with("astral") or str(state.g.map).begins_with("dark_"):
				list.move_child(list.get_node("JuneRescue"),0)
		if state.flag("deployed"):
			var personal=state.rhea_case_details();dossier_line(list,"FIELD FILE 00-14 / EMERGENCY CONTACT · "+str(personal.status).to_upper(),personal.objective,"map-rhea")
		if state.g.observations.has("story-keyrack"):
			var key_record=state.artifact_details("key")
			dossier_line(list,"AI-0003 / THE KEY THAT RETURNS · "+("STABILIZED" if key_record.record.traced else "PROCEDURE"),key_record.progress_text,"key-thirteen","KeyProcedure")
		if state.g.observations.has("story-guest-four-card") and not state.flag("resolved") and state.attachment_status()!="filed":dossier_line(list,"ROOM 04 / CONTROLLED TEST", "Compare the postcard and suitcase. Move the postcard, leave, and return." if state.attachment_status()=="unseen" else "Return to Room 04 to compare the postcard with the suitcase.","guest-postcard")
		if state.g.observations.has("story-guest-eight-tape") and not state.flag("resolved") and state.recording_status()!="filed":dossier_line(list,"ROOM 08 / CONTROLLED TEST","Inspect the disconnected television and compare its response with Cal’s tape.","guest-tape")
		if state.flag("deployed"):
			var missing=state.missing_room_progress()
			var progress=str(missing.records)+"/3 clues · "+str(missing.findings)+"/3 optional findings."
			if local_missing:progress+=" Episode 0: "+str(main.done)+"/"+str(main.total)+"."
			dossier_line(list,"CASE 00-13 / "+str(missing.title).to_upper(),str(missing.next)+"\n"+progress,"","MissingRoomJourney")
			if local_missing and not state.flag("certification") and (not state.flag("resolved") or (state.liminal_strict() and not state.g.liminalChapter.mara)):list.move_child(list.get_node("MissingRoomJourney"),0)
		if state.flag("deployed"):
			for id in state.data.caseEvidence:
				dossier_line(list,id.to_upper(),state.data.caseEvidence[id] if state.g.evidence.has(id) else "Awaiting evidence.",str(EVIDENCE_ART.get(id,"")) if state.g.evidence.has(id) else "")
		for id in state.data.cases:
			var status=state.quest_status(id)
			var q=state.data.cases[id];var details=state.quest_details(id)
			if status=="unassigned":
				if not details.location.is_empty():dossier_line(list,"NEW FIELD FILE / "+details.location,"Speak with the local case contact to accept this investigation.")
				continue
			var progress=" / ".join(details.requirements)
			dossier_line(list,q.name.to_upper()+" · "+status.to_upper(),details.location+"\n"+q.brief+"\n"+progress+"\nReward: "+str(details.reward)+" CR / 2 "+details.anchor+" anchors.")
		if state.relay_status().state!="unread":dossier_line(list,"ARRAY 06 · "+state.relay_status().state.to_upper(),state.phase_text())
		if state.flag("annexAccess"):dossier_line(list,"UNFILED ROOM",state.annex_objective())
		if state.causal_return() and state.g.returnSpine.artifact!="none":dossier_line(list,"AI-0004 / RETURN SWITCH",str(state.g.returnSpine.artifact).to_upper()+" · Platform Three, 11:17. See Altered Items for the physical record.","return-switch","ReturnSwitchRecord")
		if state.flag("astralAccess") and not state.causal_return():
			var count=int(state.flag("astralWest"))+int(state.flag("astralEast"))
			dossier_line(list,"THE UNASSIGNED GEOMETRY · "+("CLOSED" if state.flag("astralFiled") else str(count)+"/2 PLINTHS"),"Case 00-10 / Astral Plane. Return through the crossing to Bureau Expeditions." if state.flag("astralFiled") else "Align the landing bridge, light both crossing plinths, and record the ticket at the heart." if state.flag("darkFiled") else "Launch from the expedition chamber north of Field Operations. Align the landing bridge, light both crossing plinths, and find June at the heart.","astral-transcript")
		if state.flag("darkAccess"):
			var dark_detail="Follow the telephone and ticket to the station. Find June and the source of the repeated announcement."
			if state.flag("darkFiled"):dark_detail=("June is home. File the joint debrief at Field Operations." if state.g.returnSpine.dark_exit else "The speaker is silent. Find June at the real exit.") if state.causal_return() else "The speaker is silent. Return through the station to Bureau Expeditions."
			dossier_line(list,"THE DARK PLACE · "+("CLOSED" if state.flag("darkFiled") else "LAST TRAIN"),dark_detail,"realm-ticket")
		var witness=state.witness_status()
		if state.g.evidence.has("clerk") or witness.found>0:
			var message="Inspect Rooms 04, 08 and 12 off the guest corridor."
			if witness.eligible:message="Speak to the occupant in Room Thirteen and ask their permission."
			if witness.choice!=null:message="Return to Mara with the "+("private message." if witness.choice=="private" else "anonymous note.")
			if witness.reported:message="Mara received the guests’ authorized message. Their privacy remains protected."
			dossier_line(list,"THREE ROOMS, ONE SHELTER / "+("CLOSED" if witness.reported else str(witness.found)+"/3 RECORDS"),message,"guest-bird")
		var correlation=state.correlation_status()
		if correlation.started:dossier_line(list,"ABSENCE IS NOT REMOVAL  /  "+("CLOSED" if correlation.filed else str(correlation.found)+"/3 RECORDS"),"Compare the independent traces at the Archive retention box." if not correlation.filed else "Three independent traces corroborate an unresolved absence.")
		if State.DeadAirChapter.gate(state.g):
			dossier_line(list,main.title+" / "+("FILED" if main.done==main.total else "CURRENT CASE"),main.description,"archive-folio-road","CurrentContinuation")
			list.move_child(list.get_node("CurrentContinuation"),0)
		elif State.AlderBasin.admitted(state.g) or (State.AlderBasin.gate(state.g) and state.g.ordinaryHours.phase=="closed"):
			var alder_row=list.get_node_or_null("AlderAssignment")
			if alder_row!=null:list.move_child(alder_row,0)
	layer.add_child(button("RETURN TO FIELD",Vector2(22,242),Vector2(436,25),close_panel))
# Original vector instrument panels, command glyphs, and containment reticle.
func battle_art(parent:Control,key:String,p:Vector2,extent:Vector2)->TextureRect:
	var n=image(parent,load("res://assets/ui/"+key+".svg"),p,extent)
	n.name=key.validate_node_name();n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;return n
func instrument_style(tint:Color,active=false,disabled=false)->StyleBoxFlat:
	var st=style(Color("#31383b") if active else BureauTheme.CHARCOAL if not disabled else BureauTheme.INK,tint if active else BureauTheme.DIVIDER,0)
	st.border_width_left=3;st.border_width_bottom=2;st.content_margin_left=5;st.content_margin_right=3;st.content_margin_top=1;st.content_margin_bottom=1
	return st
func decorate_command(c:Button,key:String,tint:Color=Color("#b7cdb6"),active=false):
	c.add_theme_stylebox_override("normal",instrument_style(tint,active))
	c.add_theme_stylebox_override("hover",instrument_style(tint,true))
	c.add_theme_stylebox_override("pressed",instrument_style(Color("#e6c48d"),true))
	c.add_theme_stylebox_override("disabled",instrument_style(tint,false,true))
	c.add_theme_color_override("font_color",Color("#e4e5d7"));c.add_theme_color_override("font_disabled_color",Color("#8b9790"))
	if ResourceLoader.exists("res://assets/ui/icon-"+key+".svg"):
		c.icon=load("res://assets/ui/icon-"+key+".svg");c.expand_icon=true;c.add_theme_constant_override("icon_max_width",13);c.alignment=HORIZONTAL_ALIGNMENT_LEFT
# Use real alpha bounds so sparse square production canvases do not shrink
# creatures into tiny floating thumbnails. Never crop opaque anatomy.
func recent_battle_art(key:String)->Texture2D:
	if not battle_sprite_views.has(key):return null
	battle_sprite_recent.erase(key);battle_sprite_recent.append(key)
	return battle_sprite_views[key]
func retain_battle_art(key:String,art:Texture2D)->Texture2D:
	if art==null:return null
	if battle_sprite_views.has(key):battle_sprite_recent.erase(key)
	while battle_sprite_recent.size()>=BATTLE_ART_LIMIT:
		battle_sprite_views.erase(battle_sprite_recent.pop_front())
	battle_sprite_recent.append(key);battle_sprite_views[key]=art
	return art
func shared_battle_crop(id:String,side:String,original:Texture2D)->Rect2i:
	var key=id+":"+side+":shared"
	if not battle_sprite_regions.has(key):
		var region=original.get_image().get_used_rect()
		for stage in ["alert","action"]:
			var p="res://assets/sprites/action/"+id+"-"+side+"-"+stage+".png"
			if ResourceLoader.exists(p):region=region.merge((load(p) as Texture2D).get_image().get_used_rect())
		battle_sprite_regions[key]=region.grow(19 if REGIONAL_ARTICULATION.has(id) else 7).intersection(Rect2i(Vector2i.ZERO,Vector2i(original.get_size())))
	return battle_sprite_regions[key]
func inverse_flame_pose(id:String,side:String,pose:String)->Texture2D:
	# Preserve the common optical crop across poses, independently of residency.
	var key=id+":"+side+":"+pose+":shared"
	var cached=recent_battle_art(key)
	if cached!=null:return cached
	var original=texture(id+"-"+side)
	var region=shared_battle_crop(id,side,original)
	var atlas=original if pose=="idle" else load("res://assets/sprites/action/"+id+"-"+side+"-"+pose+".png") as Texture2D
	var view=AtlasTexture.new();view.atlas=atlas;view.region=region;view.filter_clip=true
	return retain_battle_art(key,view)
func battle_actor_texture(key:String)->Texture2D:
	if key.left(7) in THRESHOLD_POSE_FAMILY or key.left(7) in REDESIGNED_SPECIES or key.left(7) in ["AWE-031","AWE-032","AWE-033","AWE-043","AWE-044","AWE-045","AWE-049","AWE-050","AWE-051","AWE-055","AWE-056","AWE-057","AWE-083","AWE-084","AWE-091","AWE-092"]:
		return inverse_flame_pose(key.left(7),key.get_slice("-",2),"idle")
	var cached=recent_battle_art(key)
	if cached!=null:return cached
	var atlas=texture(key)
	if not battle_sprite_regions.has(key):
		var used=atlas.get_image().get_used_rect()
		if used.size.x<=0 or used.size.y<=0:return atlas
		battle_sprite_regions[key]=used.grow(21 if REGIONAL_ARTICULATION.has(key.left(7)) else 9).intersection(Rect2i(Vector2i.ZERO,Vector2i(atlas.get_size())))
	var view=AtlasTexture.new();view.atlas=atlas;view.region=battle_sprite_regions[key];view.filter_clip=true
	return retain_battle_art(key,view)
func carrier_texture(pose:String)->Texture2D:
	var key="res://assets/sprites/carrier/"+pose+".png"
	var cached=recent_battle_art(key)
	if cached!=null:return cached
	return retain_battle_art(key,load(key))
var morrow_visual=preload("res://scripts/MorrowcallVisual.gd").new()
func boss_phase_texture(b:Dictionary)->Texture2D:
	if b.kind=="morrowcall":return morrow_visual.pose(int(b.phase))
	if b.kind=="occupant":return battle_actor_texture("occupant/phase-"+str(int(b.phase)))
	var id=str(b.enemy.id)
	if b.kind=="boss" and id=="AWE-064":return carrier_texture("inversion" if int(b.phase)==2 else "alert" if b.charging else "manifest")
	if int(b.get("phase",1))==2 and b.get("escalation",false):
		var path="res://assets/sprites/boss-forms/"+id+"-phase2.png"
		if ResourceLoader.exists(path):return load(path)
	return battle_actor_texture(id+"-front")
func set_carrier_pose(pose:String):
	if not is_instance_valid(enemy_view):return
	enemy_view.texture=carrier_texture(pose)
	configure_creature_pose(enemy_view,"AWE-064")
func configure_creature_pose(node,id:String):
	for key in ["KinesisAction","KinesisFrame","KinesisSpecies"]:
		if node.has_meta(key):node.remove_meta(key)
	node.set_meta("CreatureArtId",id)
	# Cache by actual source region, never by cached presentation state.
	var profile=ENTITY_MOTION_PROFILES.get(id,[])
	if profile.is_empty() and REGIONAL_ARTICULATION.has(id):profile=[0,.6]
	if profile.is_empty():
		node.material=null
		if node.has_meta("CreaturePoseKey"):node.remove_meta("CreaturePoseKey")
		return
	var tex:Texture2D=node.texture
	if tex==null:return
	var region=Rect2(Vector2.ZERO,tex.get_size())
	var source_size=tex.get_size()
	if tex is AtlasTexture:
		region=tex.region;source_size=tex.atlas.get_size()
	elif node is Sprite2D and node.region_enabled:region=node.region_rect
	var source_path=tex.atlas.resource_path if tex is AtlasTexture else tex.resource_path
	var key=id+":"+str(source_path)+":"+str(region)
	if node.get_meta("CreaturePoseKey","")==key and node.material is ShaderMaterial:return
	var mat=ShaderMaterial.new();mat.shader=CreatureMotionShader
	mat.set_shader_parameter("uv_rect",Vector4(region.position.x/source_size.x,region.position.y/source_size.y,region.size.x/source_size.x,region.size.y/source_size.y))
	mat.set_shader_parameter("family",profile[0]);mat.set_shader_parameter("appendage_start",profile[1])
	mat.set_shader_parameter("phase",world_time);mat.set_shader_parameter("drive",0.0)
	mat.set_shader_parameter("regional_style",int(REGIONAL_ARTICULATION.get(id,0)))
	mat.set_shader_parameter("regional_back","-back" in source_path)
	mat.set_shader_parameter("regional_enabled",not reduced_scene_motion)
	mat.set_shader_parameter("regional_mode",0)
	node.material=mat;node.set_meta("CreaturePoseKey",key)
func set_creature_phase(node,phase:float):
	if node.material is ShaderMaterial and node.material.shader==CreatureMotionShader:
		node.material.set_shader_parameter("phase",phase)
		if int(node.material.get_shader_parameter("regional_style"))>0:
			node.material.set_shader_parameter("regional_enabled",not reduced_scene_motion)
			if node is Sprite2D:
				node.material.set_shader_parameter("regional_mode",8 if bool(node.get_meta("RoamingMotion",false)) or (node==partner and walk_active) else 0)
func set_creature_drive(node,drive:float,direction:float):
	if node.material is ShaderMaterial and node.material.shader==CreatureMotionShader:
		node.material.set_shader_parameter("drive",drive);node.material.set_shader_parameter("facing",direction)
# The supplied 2.5D anatomy sheets animate only the committed actor view.
# Missing or invalid art falls back to the existing shader and authored poses.
func set_kinesis_frame(view:TextureRect,action:String,elapsed:float)->bool:
	if not is_instance_valid(view):return false
	var id=str(view.get_meta("CreatureArtId",""))
	if id==State.Morrow.ID and view==enemy_view:
		view.texture=morrow_visual.frame(int(view.get_meta("MorrowPhase",1)),action,elapsed,reduced_scene_motion);view.material=null;return true
	var side="front" if view==enemy_view else "back"
	if not kinesis_motion.has_motion(id,side,action):return false
	var frame_index=kinesis_motion.frame_index(id,side,action,elapsed,reduced_scene_motion)
	if frame_index<0:return false
	if view.get_meta("KinesisSpecies","")==id and view.get_meta("KinesisAction","")==action and int(view.get_meta("KinesisFrame",-1))==frame_index:return true
	var tex=kinesis_motion.frame(id,side,action,elapsed,reduced_scene_motion)
	if tex==null:return false
	view.texture=tex;view.material=null
	view.set_meta("KinesisSpecies",id);view.set_meta("KinesisAction",action);view.set_meta("KinesisFrame",frame_index)
	return true
func animate_creature_idle(view:TextureRect,phase:float,charge:bool):
	if set_kinesis_frame(view,"charge" if charge and not reduced_scene_motion else "idle",phase):
		view.scale=Vector2.ONE;return
	if reduced_scene_motion:
		view.scale=Vector2.ONE;set_creature_phase(view,0.0);set_creature_drive(view,0.0,1.0);return
	set_creature_phase(view,phase)
	set_creature_drive(view,.42 if charge else 0.0,-1.0 if view==enemy_view else 1.0)
	# The silhouette shifts very slightly, while the actual anatomy does the
	# expressive work. Anchor contact and telemetry remain stable.
	view.scale=Vector2.ONE if REGIONAL_ARTICULATION.has(str(view.get_meta("CreatureArtId",""))) else Vector2.ONE*(1.0+sin(phase*2.0)*.009)
# The state machine has already committed the action. These original illustrated
# poses are only presentation; they never modify HP, status, or roll outcomes.
func select_battle_pose(view:TextureRect,pose:String)->bool:
	if not is_instance_valid(view):return false
	var id=str(view.get_meta("CreatureArtId",""))
	var side="front" if view==enemy_view else "back"
	if id=="AWE-064" and view==enemy_view and view.get_meta("CarrierVariant",false):
		set_carrier_pose("alert" if pose=="alert" else "inversion")
		view.set_meta("AuthoredBattlePose",pose);return true
	var path="res://assets/sprites/action/"+id+"-"+side+"-"+pose+".png"
	if not ResourceLoader.exists(path):return false
	if id in THRESHOLD_POSE_FAMILY or id in REDESIGNED_SPECIES or id in ["AWE-031","AWE-032","AWE-033","AWE-043","AWE-044","AWE-045","AWE-049","AWE-050","AWE-051","AWE-055","AWE-056","AWE-057","AWE-083","AWE-084","AWE-091","AWE-092"]:
		view.texture=inverse_flame_pose(id,side,pose)
	else:
		var cached=recent_battle_art(path)
		view.texture=retain_battle_art(path,load(path)) if cached==null else cached
	configure_creature_pose(view,id)
	view.set_meta("AuthoredBattlePose",pose)
	return true
func kinesis_actor_gesture(view:TextureRect,kind:String,direction:float)->bool:
	var action=String({"strike":"attack","recoil":"hit","focus":"charge","guard":"guard","bind_reaction":"bind_reaction","victory":"victory","collapse":"collapse"}.get(kind,""))
	if action.is_empty() or not set_kinesis_frame(view,action,0.0):return false
	var home=view.position
	var actor_id=str(view.get_meta("CreatureArtId",""))
	var side="front" if view==enemy_view else "back"
	var duration=.82 if kind=="strike" else .54 if kind=="recoil" else .52 if kind in ["focus","guard"] else .86
	var t=create_tween()
	t.tween_method(func(progress:float):
		if not is_instance_valid(view):return
		var stage_action=action;var phase=progress
		if kind=="strike":
			if progress<.22:stage_action="anticipation";phase=progress/.22
			elif progress>.74:stage_action="recovery";phase=(progress-.74)/.26
			else:phase=(progress-.22)/.52
		elif kind=="recoil":
			if progress>.60:stage_action="recovery";phase=(progress-.60)/.40
			else:phase=progress/.60
		if not set_kinesis_frame(view,stage_action,kinesis_motion.progress_seconds(actor_id,side,stage_action,phase)):
			set_kinesis_frame(view,action,kinesis_motion.progress_seconds(actor_id,side,action,progress))
		var reach=0.0
		if kind=="strike":reach=sin(progress*PI)*direction*18.0
		elif kind=="recoil":reach=sin(progress*PI)*direction*8.0
		view.position=home+Vector2(reach,-sin(progress*PI)*4.0 if kind=="strike" else 0.0)
		,0.0,1.0,duration)
	await t.finished
	if is_instance_valid(view):
		view.position=home
		if kind!="collapse":set_kinesis_frame(view,"idle",0.0)
	return true
func regional_inspection_gesture(view:TextureRect,id:String):
	configure_creature_pose(view,id)
	if not view.material is ShaderMaterial:return
	view.material.set_shader_parameter("regional_mode",5)
	var t=view.create_tween()
	t.tween_method(func(v:float):
		if is_instance_valid(view):
			set_creature_phase(view,v*2.0);set_creature_drive(view,sin(PI*v),1.0)
		,0.0,1.0,.85)
	t.tween_callback(func():
		if is_instance_valid(view):
			set_creature_drive(view,0.0,1.0)
			view.material.set_shader_parameter("regional_mode",0))
func regional_actor_gesture(view:TextureRect,kind:String,direction:float)->bool:
	var id=str(view.get_meta("CreatureArtId",""))
	if not REGIONAL_ARTICULATION.has(id) or not (view.material is ShaderMaterial):return false
	var index=int({"strike":1,"recoil":2,"focus":3,"guard":4,"bind_reaction":5,"victory":6,"collapse":7}.get(kind,0))
	if index==0:return false
	var home=view.position;var original=view.texture
	var has_pose=false
	# Preserve the authored architectural anticipation/action plates on the
	# correct creature. Other species articulate their own canonical drawing.
	if kind=="strike" and id in ["AWE-091","AWE-092"]:
		has_pose=select_battle_pose(view,"alert" if id=="AWE-091" else "action")
	view.material.set_shader_parameter("regional_mode",index)
	view.material.set_shader_parameter("regional_enabled",not reduced_scene_motion)
	var reach=5.0 if id in ["AWE-067","AWE-068","AWE-130"] else 12.0 if id in ["AWE-069","AWE-070"] else 8.0
	var t=create_tween()
	var duration=.58 if kind=="strike" else .39 if kind=="recoil" else .48
	t.tween_method(func(prog:float):
		if not is_instance_valid(view):return
		var strength=sin(prog*PI)
		var action_drive=-strength if kind=="recoil" else strength
		if kind=="strike" and prog<.19:action_drive=-sin(prog/.19*PI)*.44
		set_creature_drive(view,action_drive,direction)
		if kind=="strike":view.position=home+Vector2(direction*reach*strength,0)
		elif kind=="recoil":view.position=home+Vector2(direction*4.0*strength,0)
		,0.0,1.0,duration)
	await t.finished
	if is_instance_valid(view):
		if has_pose:
			view.texture=original;configure_creature_pose(view,id);view.remove_meta("AuthoredBattlePose")
		view.position=home;view.scale=Vector2.ONE;set_creature_drive(view,0.0,direction)
		if view.material is ShaderMaterial:view.material.set_shader_parameter("regional_mode",0)
	return true
func actor_gesture(view:TextureRect,kind:String,direction:float):
	if not is_instance_valid(view) or reduced_scene_motion:return
	if await kinesis_actor_gesture(view,kind,direction):return
	if await regional_actor_gesture(view,kind,direction):return
	var original_texture=view.texture
	var original_id=str(view.get_meta("CreatureArtId",""))
	var has_pose=select_battle_pose(view,"alert")
	var has_action=ResourceLoader.exists("res://assets/sprites/action/"+original_id+("-front-action.png" if view==enemy_view else "-back-action.png"))
	var home=view.position
	var family=int(view.material.get_shader_parameter("family")) if view.material is ShaderMaterial else 0
	var reach=18.0 if family==3 else 11.0 if family==2 else 14.0 if family==9 else 15.0
	var lift=minf(7.0 if family==3 else 3.0 if family==2 else 2.0 if family==9 else 5.0,maxf(0.0,home.y-66.0))
	var t=create_tween()
	if kind=="strike":
		t.tween_property(view,"position",home+Vector2(-direction*5,2),.10).set_trans(Tween.TRANS_SINE)
		t.parallel().tween_method(func(v:float):set_creature_drive(view,v,direction),0.0,-.6,.10)
		if has_pose or has_action:
			t.tween_callback(func():select_battle_pose(view,"action"))
		t.tween_property(view,"position",home+Vector2(direction*reach,-lift),.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.parallel().tween_method(func(v:float):set_creature_drive(view,v,direction),-.6,1.0,.18)
		t.tween_property(view,"position",home,.20).set_trans(Tween.TRANS_SINE)
		t.parallel().tween_method(func(v:float):set_creature_drive(view,v,direction),1.0,0.0,.20)
	elif kind=="recoil":
		t.tween_property(view,"position",home+Vector2(direction*8,-minf(2.0,lift)),.07)
		t.parallel().tween_method(func(v:float):set_creature_drive(view,v,direction),0.0,-.85,.07)
		t.tween_property(view,"position",home,.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_method(func(v:float):set_creature_drive(view,v,direction),-.85,0.0,.18)
	else:
		t.tween_method(func(v:float):set_creature_drive(view,v,direction),0.0,.7,.13)
		t.tween_method(func(v:float):set_creature_drive(view,v,direction),.7,0.0,.20)
	await t.finished
	if not is_instance_valid(view):return
	if has_pose or has_action:
		view.texture=original_texture;configure_creature_pose(view,original_id);view.remove_meta("AuthoredBattlePose")
	view.position=home;set_creature_drive(view,0.0,direction)
func begin_direct_exposure(site:String):
	var snapshot=state.g.duplicate(true)
	if not state.start_direct_exposure(site).get("ok",false):return
	if not state.save_case():
		state.g=snapshot;show_panel("RECORD NOT SAVED","The field record could not be saved. The ritual has not started.",[["RETURN",close_panel]]);return
	play_coherence_sound("anomaly_near","field-scan",true);show_direct_exposure()
const RitualEntityMotion=preload("res://scripts/RitualEntityMotion.gd")
# The authored Return Switch is now a live 3D object, not a selection of ritual actions.
func ritual_meters(d:Dictionary,artifact:bool):
	for i in range(3):
		var k=["physical","psychic","focus"][i];var x=(14 if artifact else 13)+i*155
		var meter=label(k.to_upper()+"   "+str(d[k])+"/100",Vector2(x,31 if artifact else 29),Vector2(142,13),9,PAPER)
		meter.name="RitualMeter_"+k;layer.add_child(meter)
		rect(layer,Vector2(x,44 if artifact else 43),Vector2(142,3),Color("#39424a"))
		var fill=rect(layer,Vector2(x,44 if artifact else 43),Vector2(142*float(d[k])/100.0,3),[Color("#d3aa8e"),Color("#a99bcf"),Color("#8cbca9")][i])
		fill.name="RitualFill_"+k
func ritual_clue_text(d:Dictionary)->String:
	var text=str(d.clue)
	# The onscreen field notes are short, complete observations, not clipped
	# excerpts. Original case clues and native resolution remain unchanged.
	if bool(d.get("evidence",false)):
		if text.begins_with("A /"):
			match str(d.site):
				"thirteen:wild125":return "A: empty chair, outline holds. B: occupied, shifts to empty floor. C: chair removed, same empty space."
				"office:wild62":return "A: woman / office. B: man / hall. C: child / stairwell. All three: two clicks, pause, one click."
				"astral_gallery:gallery-wild24":return "A: office / brass. B: station / iron. C: arch / stone. Every floor mark reads 06."
		if str(d.site)=="astral_archive:wild101" and text.begins_with("The terrace"):
			return "The view follows memory, but the terrace stays fixed. The survey identifies the Archive as its address."
	return text
func ritual_status_text(d:Dictionary,warning:String)->String:
	return warning if not warning.is_empty() else str(d.feedback) if int(d.turn)>0 else "Short or cancelled drags cost no exposure. Step back to withdraw."
func refresh_ritual_receipt(d:Dictionary,warning:String,entity_motion:String)->bool:
	if not is_instance_valid(layer) or layer.name!="DirectExposure":return false
	var artifact=bool(d.get("artifact",false))
	var surface=layer.get_node_or_null("LiveReturnSwitch" if artifact else "LiveEntityRitual")
	if not is_instance_valid(surface) or not surface.ready_model or str(surface.details.get("site",""))!=str(d.site):return false
	surface.refresh_receipt(d)
	for k in ["physical","psychic","focus"]:
		var meter=layer.get_node_or_null("RitualMeter_"+k)
		var fill=layer.get_node_or_null("RitualFill_"+k)
		if is_instance_valid(meter):meter.text=k.to_upper()+"   "+str(d[k])+"/100"
		if is_instance_valid(fill):fill.size.x=142*float(d[k])/100.0
	var progress=layer.get_node_or_null("RitualProgress")
	if is_instance_valid(progress):progress.text=str(d.relations.size())+"/"+str(d.total)+" RELATIONS"
	layer.get_node("RitualInstruction").text=surface.instruction()
	if artifact:
		layer.get_node("LiveRitualReadout").text=warning if not warning.is_empty() else str(d.clue) if int(d.turn)==0 else str(d.feedback)
	else:
		layer.get_node("LiveRitualClue").text=ritual_clue_text(d)
		layer.get_node("LiveRitualReadout").text=ritual_status_text(d,warning)
		# Only the small authored creature pose changes, never the 3D apparatus.
		var old=layer.get_node_or_null("RitualEntity")
		if is_instance_valid(old):layer.remove_child(old);old.queue_free()
		var anomaly=image(layer,battle_actor_texture(str(d.species)+"-front"),Vector2(367,65),Vector2(104,127))
		anomaly.name="RitualEntity";anomaly.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		RitualEntityMotion.attach(anomaly,str(d.species),entity_motion,reduced_scene_motion)
	refresh_music()
	return true
func show_live_return_switch(d:Dictionary,warning:String=""):
	modal=true;queue.clear();wanted_point={};panel_done=Callable();page_queue.clear()
	if is_instance_valid(layer):layer.get_parent().remove_child(layer);layer.queue_free();layer=null
	new_layer();layer.name="DirectExposure"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),Color("#a88c59"),31)
	layer.add_child(label("AI-0004 / RETURN SWITCH",Vector2(14,10),Vector2(342,20),14,GOLD))
	var progress=label(str(d.relations.size())+"/"+str(d.total)+" RELATIONS",Vector2(353,13),Vector2(111,18),8,PAPER);progress.name="RitualProgress";layer.add_child(progress)
	ritual_meters(d,true)
	var surface=preload("res://scripts/LiveReturnSwitch.gd").new()
	surface.name="LiveReturnSwitch";surface.position=Vector2(10,51);surface.size=Vector2(460,164);surface.configure(d,reduced_scene_motion);layer.add_child(surface)
	surface.operated.connect(func(command):
		if is_instance_valid(layer) and layer.get_node_or_null("LiveReturnSwitch")==surface:commit_direct_exposure(command))
	surface.exit_requested.connect(func():commit_direct_exposure("withdraw"))
	var guide=label(surface.instruction(),Vector2(13,218),Vector2(449,15),10,GOLD);guide.name="RitualInstruction";guide.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(guide)
	var text=str(d.clue) if int(d.turn)==0 else str(d.feedback)
	if not warning.is_empty():text=warning
	var readout=label(text,Vector2(13,237),Vector2(345,43),10,PAPER);readout.name="LiveRitualReadout";readout.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(readout)
	var leave=button("STEP BACK",Vector2(366,259),Vector2(100,20),func():commit_direct_exposure("withdraw"));leave.name="LiveRitualExit";layer.add_child(leave)
	refresh_music()
func show_direct_exposure(warning:String="",_motion_action:String="idle",_address_selecting:bool=false,entity_motion:String="idle"):
	var d=state.direct_exposure_details()
	if d.is_empty():return
	# Legacy sequence receipts are rendered from the same canonical profile,
	# without modifying the saved native actions or migrating the case.
	if not State.DirectExposure.uses_relation(str(d.get("mode",""))):
		d.relations=State.DirectExposure.SITES[str(d.site)].sequence.slice(0,int(d.step))
	if refresh_ritual_receipt(d,warning,entity_motion):return
	if bool(d.get("artifact",false)):
		show_live_return_switch(d,warning)
		return
	modal=true;queue.clear();wanted_point={};panel_done=Callable();page_queue.clear()
	if is_instance_valid(layer):layer.get_parent().remove_child(layer);layer.queue_free();layer=null
	new_layer();layer.name="DirectExposure"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),Color("#a88c59"),31)
	layer.add_child(label(str(d.name),Vector2(12,9),Vector2(415,18),12,GOLD))
	var progress=label(str(d.relations.size())+"/"+str(d.total)+" RELATIONS",Vector2(376,13),Vector2(91,13),8,PAPER);progress.name="RitualProgress";layer.add_child(progress)
	ritual_meters(d,false)
	var surface=preload("res://scripts/LiveEntityRitual.gd").new()
	surface.name="LiveEntityRitual";surface.position=Vector2(9,50);surface.size=Vector2(357,156);surface.configure(d,reduced_scene_motion);layer.add_child(surface)
	surface.operated.connect(func(command):
		if is_instance_valid(layer) and layer.get_node_or_null("LiveEntityRitual")==surface:commit_direct_exposure(command))
	surface.exit_requested.connect(func():commit_direct_exposure("withdraw"))
	# Keep the creature’s canonical illustrated identity and articulated reactions; only the interactable environment is 3D.
	var anomaly=image(layer,battle_actor_texture(str(d.species)+"-front"),Vector2(367,65),Vector2(104,127))
	anomaly.name="RitualEntity";anomaly.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	RitualEntityMotion.attach(anomaly,str(d.species),entity_motion,reduced_scene_motion)
	var clue_text=ritual_clue_text(d)
	var guide=label(surface.instruction(),Vector2(13,209),Vector2(451,20),9,GOLD);guide.name="RitualInstruction";guide.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(guide)
	var readout=label(clue_text,Vector2(13,230),Vector2(451,29),9,PAPER)
	readout.name="LiveRitualClue";readout.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(readout)
	var result=ritual_status_text(d,warning)
	var status=label(result,Vector2(13,259),Vector2(345,25),9,Color("#b8c2cc"));status.name="LiveRitualReadout";status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(status)
	var leave=button("STEP BACK",Vector2(366,259),Vector2(100,20),func():commit_direct_exposure("withdraw"));leave.name="LiveRitualExit";layer.add_child(leave)
	refresh_music()
func commit_direct_exposure(command:String):
	var details=state.direct_exposure_details()
	var snapshot=state.g.duplicate(true);var before=state.last_message
	var r=state.direct_exposure_action(command)
	if not r.get("ok",false):
		show_direct_exposure("The operation was unsupported; no exposure was spent.");return
	if not state.save_case():
		state.g=snapshot;state.last_message=before;show_direct_exposure("Could not save. The action was not committed.");return
	if r.status=="active":
		play_action_effect("field-scan")
		var old_r=State.DirectExposure.replay(snapshot.directExposure.active)
		var new_r=state.direct_exposure_details()
		var kind="exposure_physical_impact" if int(new_r.physical)<int(old_r.physical) else "exposure_psychic_impact" if int(new_r.psychic)<int(old_r.psychic) else "exposure_recovery"
		var specimen_action="accept" if command=="attune" and int(new_r.step)>int(old_r.step) else "press" if kind=="exposure_physical_impact" else "signal" if kind=="exposure_psychic_impact" else "accept" if int(new_r.step)>int(old_r.step) else "idle"
		show_direct_exposure("","brace" if command=="shield" or command=="ground" else "stagger" if kind!="exposure_recovery" else "interact",false,specimen_action)
		return
	refresh_music()
	clear(layer);layer=null;modal=false;load_map();refresh_hud()
	if r.status=="bound":
		play_binding_feedback("bind-accepted")
		if not r.get("artifact",false):play_one_shot("acquire")
	show_panel("RESONANCE ESTABLISHED" if r.status=="bound" else "FIELD RECOVERY" if r.status=="blackout" else "WITHDRAWN",str(r.message),[["CONTINUE",close_panel]],"return-switch" if r.get("artifact",false) else str(r.get("species","AWE-061"))+"-front")
	if r.status in ["bound","blackout"]:
		if add_kinesis_overlay(layer,"incarnation_ritual","contained" if r.status=="bound" else "failed",Vector2(240,119),150.0)==null:
			add_kinesis_overlay(layer,"exposure","exposure_binding_seal" if r.status=="bound" else "exposure_blackout",Vector2(240,119),150.0)

# The caller must commit the associated native event before invoking this.
# Existing silent chapter excerpts retain the music director; scored HYBRID films
# temporarily pause regional audio and respect the existing music/master preferences. No state mutation.
func start_story_film(key:String,on_finish:Callable)->bool:
	if reduced_scene_motion or DisplayServer.get_name()=="headless" or is_instance_valid(boss_reveal):return false
	var raw=JSON.parse_string(FileAccess.get_file_as_string("res://data/kinesis-chapters.json"))
	if not raw is Dictionary or not raw.get("clips",{}).has(key):return false
	var row=raw.clips[key];var path="res://"+str(row.path)
	if not ResourceLoader.exists(path):return false
	var stream=load(path)
	if not stream is VideoStream:return false
	story_film_done=on_finish;current_story_film=key
	scored_story_film=bool(row.get("scored",false))
	if scored_story_film:
		if music_fade and music_fade.is_valid():music_fade.kill()
		if is_instance_valid(spare_music):spare_music.stop()
		if is_instance_valid(music):music.stream_paused=true
		if is_instance_valid(ambience):ambience.stream_paused=true
		if is_instance_valid(binding_audio):binding_audio.stop()
		if is_instance_valid(action_audio):action_audio.stop()
		if is_instance_valid(entity_voice):entity_voice.stop()
	queue.clear();wanted_point={};buffered_step=Vector2i.ZERO
	boss_reveal=Control.new();boss_reveal.name="ChapterFilm";boss_reveal.size=Vector2(480,288);boss_reveal.mouse_filter=Control.MOUSE_FILTER_STOP;screen.add_child(boss_reveal)
	rect(boss_reveal,Vector2.ZERO,Vector2(480,288),Color.BLACK)
	boss_video=VideoStreamPlayer.new();boss_video.name="ChapterFilmVideo";boss_video.stream=stream;boss_video.expand=true;boss_video.size=Vector2(480,288);boss_video.mouse_filter=Control.MOUSE_FILTER_IGNORE;boss_reveal.add_child(boss_video)
	if scored_story_film:
		boss_video.position=Vector2(0,9);boss_video.size=Vector2(480,270);boss_video.volume_db=-80.0 if muted else music_volume_db
	var skip=button("SKIP  ·  ESC",Vector2(379,258),Vector2(93,23),finish_boss_reveal);skip.name="SkipChapterFilm";boss_reveal.add_child(skip);skip.grab_focus()
	boss_reveal_timer=Timer.new();boss_reveal_timer.one_shot=true;boss_reveal_timer.wait_time=float(row.duration)+1.5;boss_reveal.add_child(boss_reveal_timer)
	boss_video.finished.connect(finish_boss_reveal);boss_reveal_timer.timeout.connect(finish_boss_reveal)
	boss_video.play()
	if not boss_video.is_playing():
		# Defer fallback so an awaiting caller has subscribed before completion.
		finish_boss_reveal.call_deferred();return true
	boss_video.paused=audio_suspended;boss_reveal_timer.start();boss_reveal_timer.paused=audio_suspended
	return true
func play_story_film_wait(key:String):
	if start_story_film(key,func():story_film_finished.emit()):await story_film_finished
# Only the actual newly committed battle path calls this entry point. Resume
# calls show_battle directly: cinematics never alter combat or replay on restore.
func show_occupant_reveal():
	clear(layer);layer=null;page_queue.clear();panel_done=Callable();modal=true
	queue.clear();wanted_point={};buffered_step=Vector2i.ZERO
	boss_reveal=Control.new();boss_reveal.name="OccupantReveal";boss_reveal.size=Vector2(480,288);boss_reveal.clip_contents=true;boss_reveal.mouse_filter=Control.MOUSE_FILTER_STOP;screen.add_child(boss_reveal)
	var backdrop=image(boss_reveal,load("res://assets/cinematic/illustrations/alder-orchard.webp"),Vector2(-16,-9),Vector2(512,306),true);backdrop.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var displaced=image(boss_reveal,texture("alder-house"),Vector2(190,69),Vector2(161,138));displaced.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;displaced.modulate.a=0.0
	var creature=image(boss_reveal,texture("occupant/phase-1"),Vector2(146,85),Vector2(205,165));creature.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;creature.modulate.a=0.0;creature.pivot_offset=Vector2(creature.size.x*.5,creature.size.y-8)
	var matte=rect(boss_reveal,Vector2(0,0),Vector2(480,20),Color("#091014"))
	rect(boss_reveal,Vector2(0,248),Vector2(480,40),Color("#091014f0"))
	var title=label("THE OCCUPANT",Vector2(14,251),Vector2(346,22),17,GOLD);boss_reveal.add_child(title);title.modulate.a=0.0
	var caption=label("UNIQUE MANIFESTATION / THRESHOLD · ALTERED",Vector2(14,272),Vector2(350,12),9,PAPER);boss_reveal.add_child(caption);caption.modulate.a=0.0
	var skip=button("SKIP  ·  ESC",Vector2(379,258),Vector2(93,23),finish_boss_reveal);boss_reveal.add_child(skip);skip.grab_focus()
	refresh_music()
	play_action_effect("acoustica-crisis-incursion",true)
	var camera_move=boss_reveal.create_tween();camera_move.tween_property(backdrop,"position",Vector2(-25,-12),4.2).set_trans(Tween.TRANS_SINE)
	var assembly=boss_reveal.create_tween()
	assembly.tween_property(displaced,"modulate:a",.88,.85).set_trans(Tween.TRANS_SINE)
	assembly.tween_property(displaced,"position",Vector2(222,51),.7).set_trans(Tween.TRANS_CUBIC)
	assembly.tween_callback(func():play_action_effect("field-impact"))
	assembly.tween_property(displaced,"modulate:a",0.0,.52)
	creature.scale=Vector2(.65,.48)
	assembly.parallel().tween_property(creature,"modulate:a",1.0,.74)
	assembly.parallel().tween_property(creature,"scale",Vector2.ONE,.83).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	assembly.parallel().tween_property(creature,"position",Vector2(135,62),.83).set_trans(Tween.TRANS_CUBIC)
	assembly.tween_property(title,"modulate:a",1.0,.38)
	assembly.parallel().tween_property(caption,"modulate:a",1.0,.47)
	boss_reveal_timer=Timer.new();boss_reveal_timer.one_shot=true;boss_reveal_timer.wait_time=4.8;boss_reveal.add_child(boss_reveal_timer);boss_reveal_timer.timeout.connect(finish_boss_reveal);boss_reveal_timer.start();boss_reveal_timer.paused=audio_suspended
# The live field is the opening shot. Use the actual admitted encounter
# point, never an invented actor or duplicate cutout. No battle is committed
# until one of the original native actions is selected.
func restore_boss_approach():
	if boss_approach_camera.is_empty():return
	var prior=boss_approach_camera;boss_approach_camera={}
	for name in ["camera_tween","actor_tween"]:
		var tw=prior.get(name)
		if tw is Tween and tw.is_valid():tw.kill()
	var actor=prior.get("actor")
	if is_instance_valid(actor) and prior.has("texture"):
		actor.texture=prior.texture;actor.offset=prior.offset;actor.scale=prior.scale;actor.region_enabled=prior.region_enabled
	if prior.get("world")!=world:return
	if is_instance_valid(camera):
		camera.zoom=prior.zoom;camera.position=prior.position
	if is_instance_valid(hud):hud.visible=prior.hud
func show_boss_approach(title:String,body:String,point_id:String,choices:Array,speaker:String="FIELD OBSERVATION"):
	if state.g.battle!=null or not running:return
	restore_boss_approach()
	modal=true;queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;new_layer();layer.name="BossApproach"
	var actor:Sprite2D=world.get_node_or_null("Objects/Point_"+point_id) as Sprite2D if is_instance_valid(world) else null
	if is_instance_valid(actor) and actor.visible and is_instance_valid(camera) and is_instance_valid(player):
		boss_approach_camera={"world":world,"zoom":camera.zoom,"position":camera.position,"hud":hud.visible if is_instance_valid(hud) else true}
		if not reduced_scene_motion and DisplayServer.get_name()!="headless":
			if is_instance_valid(hud):hud.hide()
			var focus=player.position.lerp(actor.position,.62)+Vector2(0,25)
			var tw=create_tween().set_parallel(true);boss_approach_camera.camera_tween=tw
			tw.tween_property(camera,"zoom",camera.zoom*1.20,.46).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tw.tween_property(camera,"position",field_camera_target(focus),.46).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			if point_id=="chapter2-relay-morrowcall" and actor.texture!=null:
				# Reuse the canonical vocal idle animation at its real map scale;
				# keep the original foot anchor instead of bouncing the sprite.
				var original:Texture2D=actor.texture;var old_scale=actor.scale;var old_offset=actor.offset
				boss_approach_camera.merge({"actor":actor,"texture":original,"scale":old_scale,"offset":old_offset,"region_enabled":actor.region_enabled},true)
				var visual=preload("res://scripts/MorrowcallVisual.gd").new()
				var idle=actor.create_tween().set_loops();boss_approach_camera.actor_tween=idle
				idle.tween_method(func(t:float):
					if is_instance_valid(actor) and not audio_suspended and not reduced_scene_motion:
						var frame=visual.frame(1,"idle",t,false)
						if frame!=null:
							var ratio=float(original.get_height())/maxf(1.0,float(frame.get_height()))
							actor.texture=frame;actor.region_enabled=false;actor.scale=old_scale*ratio;actor.offset=old_offset/ratio
					,0.0,.999,1.0)
	var panel_top=163.0
	rect(layer,Vector2(0,panel_top),Vector2(480,125),Color("#14222cf5"));rect(layer,Vector2(0,panel_top),Vector2(480,2),GOLD)
	var heading=label(title,Vector2(10,168),Vector2(460,18),13,GOLD);heading.name="BossApproachHeading";layer.add_child(heading)
	var lead_text="NO PARTNER ASSIGNED"
	if not state.g.party.is_empty():
		var lead=state.g.party[0]
		lead_text=data_name(str(lead.id)).to_upper()+"  •  "+str(int(lead.hp))+"/"+str(int(lead.maxHp))+" HP  •  "+str(state.g.party.size())+" IN PARTY"
	var lead_line=label(speaker+"   /   "+lead_text,Vector2(10,187),Vector2(460,13),9,Color("#b6d2be"));lead_line.name="BossApproachReadiness";layer.add_child(lead_line)
	var sc=ScrollContainer.new();sc.position=Vector2(10,201);sc.size=Vector2(460,35);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;sc.focus_mode=Control.FOCUS_ALL;layer.add_child(sc)
	var message=Label.new();message.text=body;message.custom_minimum_size.x=443;message.add_theme_font_size_override("font_size",10);message.add_theme_color_override("font_color",PAPER);message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;sc.add_child(message)
	var opts=choices.duplicate();opts.append(["CHECK PARTY",func():show_party()]);opts.append(["LEAVE",close_panel])
	for i in range(opts.size()):
		var caption=str(opts[i][0]);var action:Callable=opts[i][1]
		var cmd=button(caption,Vector2(10+(i%2)*233,237+floori(i/2.0)*24),Vector2(226,22),func():
			restore_boss_approach();action.call())
		cmd.name="BossApproachChoice_"+str(i);cmd.set_meta("preferred_focus",caption=="CHECK PARTY");cmd.add_theme_font_size_override("font_size",10);cmd.accessibility_name=caption;layer.add_child(cmd)
func show_committed_battle():
	restore_boss_approach()
	var b=state.g.battle
	if b==null or is_instance_valid(boss_reveal):return
	incarnation_spawn_pending=int(b.turn)==0
	if int(b.turn)==0:play_entity_voice(str(b.enemy.id),"encounter")
	if b.kind=="occupant" and int(b.turn)==0 and not reduced_scene_motion and DisplayServer.get_name()!="headless":
		show_occupant_reveal();return
	if b.kind=="morrowcall" and int(b.turn)==0:
		clear(layer);layer=null;page_queue.clear();panel_done=Callable();modal=true
		for key in ["morrowcall_soloist","morrowcall_ensemble","morrowcall_consensus"]:music_positions.erase(key)
		if start_story_film("morrowcall_reveal",show_battle):return
		show_battle();return
	if b.kind=="rival" and int(b.turn)==0:
		clear(layer);layer=null;page_queue.clear();panel_done=Callable();modal=true
		if start_story_film("rhea",show_battle):return
		show_battle();return
	var list=JSON.parse_string(FileAccess.get_file_as_string("res://data/boss-cinematics.json"))
	var matches=list.filter(func(row):return row.battleKind==b.kind and row.entity==b.enemy.id)
	if matches.size()!=1 or int(b.turn)!=0:
		show_battle();return
	var row=matches[0]
	music_positions.erase(row.battle.key)
	if reduced_scene_motion or DisplayServer.get_name()=="headless":
		show_battle();return
	var path="res://assets/cinematics/kinesis-boss/"+str(row.film.derivative)
	if not ResourceLoader.exists(path):
		show_battle();return
	var stream=load(path)
	if not stream is VideoStream:
		show_battle();return
	clear(layer);layer=null;page_queue.clear();panel_done=Callable();modal=true
	queue.clear();wanted_point={};buffered_step=Vector2i.ZERO
	boss_reveal=Control.new();boss_reveal.name="BossReveal";boss_reveal.size=Vector2(480,288);boss_reveal.mouse_filter=Control.MOUSE_FILTER_STOP;screen.add_child(boss_reveal)
	rect(boss_reveal,Vector2.ZERO,Vector2(480,288),Color.BLACK)
	boss_video=VideoStreamPlayer.new();boss_video.name="BossRevealFilm";boss_video.stream=stream;boss_video.expand=true;boss_video.size=Vector2(480,288);boss_video.mouse_filter=Control.MOUSE_FILTER_IGNORE;boss_reveal.add_child(boss_video)
	var skip=button("SKIP  ·  ESC",Vector2(379,258),Vector2(93,23),finish_boss_reveal);skip.name="SkipBossReveal";boss_reveal.add_child(skip);skip.grab_focus()
	boss_reveal_timer=Timer.new();boss_reveal_timer.one_shot=true;boss_reveal_timer.wait_time=float(row.film.duration)+1.5;boss_reveal.add_child(boss_reveal_timer)
	boss_video.finished.connect(finish_boss_reveal);boss_reveal_timer.timeout.connect(finish_boss_reveal)
	play_one_shot(str(row.reveal.key));boss_video.play()
	if not boss_video.is_playing():
		finish_boss_reveal();return
	boss_video.paused=audio_suspended;boss_reveal_timer.start();boss_reveal_timer.paused=audio_suspended
func finish_boss_reveal():
	if not is_instance_valid(boss_reveal):return
	var prior=boss_reveal;boss_reveal=null
	if is_instance_valid(boss_video):boss_video.stop()
	if is_instance_valid(boss_reveal_timer):boss_reveal_timer.stop()
	boss_video=null;boss_reveal_timer=null;prior.queue_free()
	var continuation=story_film_done;story_film_done=Callable();var was_scored=scored_story_film;var completed_film=current_story_film;current_story_film="";scored_story_film=false
	if was_scored:
		if is_instance_valid(music):
			music.stream_paused=audio_suspended;music.volume_db=-80.0 if muted else music_volume_db
			if completed_film=="hybrid_return":
				music.stop();music_one_shot="";music_key="";music_context_done=true
		if is_instance_valid(ambience):ambience.stream_paused=audio_suspended
	if continuation.is_valid():continuation.call();return
	music_one_shot="";show_battle()
func show_battle():
	refresh_ambience()
	if is_instance_valid(scene_director):scene_director.reset();scene_director=null
	clear(layer);layer=null;page_queue.clear();panel_done=Callable();modal=true;music_context="";music_prelude=false;music_context_done=false;music_one_shot="";refresh_music();battle_menu_mode="commands";selected_anchor="Standard";build_battle()
	var reveal=incarnation_spawn_pending;incarnation_spawn_pending=false
	if reveal and not reduced_scene_motion:play_incarnation_spawn()
func play_incarnation_spawn():
	if state.g.battle==null or battle_animating:return
	var actors:Array=[]
	for view in [ally_view,enemy_view]:
		if set_kinesis_frame(view,"manifestation",0.0):actors.append(view)
	if actors.is_empty():return
	battle_animating=true
	for control in battle_layer.find_children("*","Button",true,false):control.disabled=true
	var t=create_tween()
	t.tween_method(func(q:float):
		for view in actors:
			if is_instance_valid(view):set_kinesis_frame(view,"manifestation",minf(q,.999))
		,0.0,1.0,.65)
	await t.finished
	for view in actors:
		if is_instance_valid(view):set_kinesis_frame(view,"idle",0.0)
	battle_animating=false
	if state.g.battle!=null and is_instance_valid(battle_layer):render_battle_controls(battle_menu_mode)
func build_battle():
	clear(battle_layer);battle_layer=Control.new();battle_layer.name="NativeBattle";battle_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);battle_layer.clip_contents=true;screen.add_child(battle_layer)
	battle_controls=null
	var b=state.g.battle
	if b==null:finish_battle();return
	if b.kind!="morrowcall":morrow_visual.reset()
	var p=state.g.party[int(state.g.active)];var e=b.enemy
	var location_art=str(art_profiles.get(state.g.map,{}).get("battle",""))
	var arena_path="res://assets/encounter/arenas/battle-"+location_art+".webp"
	var arena=load(arena_path) if not location_art.is_empty() and ResourceLoader.exists(arena_path) else texture("battle-"+state.map_data().theme)
	if b.kind=="occupant":
		arena=load("res://assets/cinematic/illustrations/alder-orchard.webp") if int(b.phase)!=2 else texture("occupant/arena-extension")
	var field_art=image(battle_layer,arena,Vector2.ZERO,Vector2(480,288),true);field_art.name="LocationBattlefield";field_art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	if b.kind=="morrowcall" and int(b.phase)==3:
		var aperture=preload("res://scripts/MorrowcallField.gd").new();aperture.configure(reduced_scene_motion);battle_layer.add_child(aperture)
	if b.kind=="last_call":
		var cadence=load("res://scripts/LastCallBattleField.gd").new();cadence.configure(b,reduced_scene_motion);battle_layer.add_child(cadence)
	if b.kind in ["astral_guardian","dark_guardian"]:
		var realm_field=ArenaPresence.new();realm_field.configure(str(b.kind),int(b.phase),reduced_scene_motion);battle_layer.add_child(realm_field)
	if b.kind=="boss":
		var carrier_field=load("res://scripts/CarrierField.gd").new()
		carrier_field.configure(int(b.phase),reduced_scene_motion);battle_layer.add_child(carrier_field)
	# Tangible contact shadows tie the actual creature sprites to the field.
	for stand in [[Vector2(111,174),Vector2(64,9)],[Vector2(368,164),Vector2(59,8)]]:
		var shadow=Polygon2D.new();shadow.position=stand[0];var points=PackedVector2Array()
		for j in range(33):points.append(Vector2(cos(float(j)*TAU/32)*stand[1].x,sin(float(j)*TAU/32)*stand[1].y))
		shadow.polygon=points;shadow.color=Color("#08141a75");battle_layer.add_child(shadow)
	if not State.Phenomena.id(b).is_empty():
		var field_visual=load("res://scripts/EncounterFieldVisual.gd").new();field_visual.configure(b,reduced_scene_motion);battle_layer.add_child(field_visual)
	if b.kind=="astral_guardian" and state.g.map=="astral_tribunal" and state.enemy_intent().get("kind")=="charge":
		var echo=image(battle_layer,battle_actor_texture(e.id+"-front"),Vector2(236,57),Vector2(198,94));echo.name="FarReflection";echo.modulate=Color(.55,.8,.87,.27)
	var named_boss=not State.Bosses.profile(b).is_empty() or b.kind in ["morrowcall","occupant"]
	enemy_view=image(battle_layer,boss_phase_texture(b),Vector2(242,68) if named_boss else Vector2(260,66),Vector2(236,105) if named_boss else Vector2(214,102))
	if b.kind=="boss" and e.id=="AWE-064":enemy_view.set_meta("CarrierVariant",true)
	enemy_view.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	# Keep the real boss's lower contact line, give its expanding vocal
	# silhouette more stage height, and retain readable telemetry above it.
	if b.kind=="morrowcall":
		enemy_view.position=Vector2(233,53);enemy_view.size=Vector2(242,123)
	ally_view=image(battle_layer,battle_actor_texture(p.id+"-back"),Vector2(12,79) if b.kind=="morrowcall" else Vector2(7,67),Vector2(204,92) if b.kind=="morrowcall" else Vector2(218,105))
	ally_view.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	# Reserve the real status rows rather than covering the heads of tall
	# creatures. The bottom contact line stays fixed, and unaffected battles
	# retain their previously authored framing.
	var art_pending=state.encounter_deferred();var art_stages=state.encounter_stages()
	for actor in [[ally_view,"player"],[enemy_view,"enemy"]]:
		var v:TextureRect=actor[0];var side:String=actor[1]
		var rows=int(not art_pending.get(side,{}).is_empty())+int(not art_stages.get(side,{}).is_empty())
		if rows>0:
			var clear_y=84.0+13.0*(rows-1)
			var delta=maxf(0.0,clear_y-v.position.y)
			v.position.y+=delta;v.size.y=maxf(40.0,v.size.y-delta)
	enemy_view.pivot_offset=enemy_view.size*.5;ally_view.pivot_offset=ally_view.size*.5
	configure_creature_pose(enemy_view,str(e.id));configure_creature_pose(ally_view,str(p.id))
	if b.kind=="morrowcall":enemy_view.set_meta("MorrowPhase",int(b.phase))
	battle_art(battle_layer,"incident-header",Vector2.ZERO,Vector2(480,24))
	var header="FIELD ENCOUNTER  /  "+str(b.field).to_upper()
	if b.kind=="training":header="VALE / SUPERVISED CALIBRATION"
	elif b.kind=="rival":header="RHEA / PARTNER EVALUATION"
	elif b.has("trainer_trial"):header=state.TrainerCircuit.owner(b).to_upper()+" / FIELD PRACTICE · "+str(int(b.opponent_index)+1)+"/"+str(b.opponent_count)
	elif b.kind=="last_call":header="THE LAST CALL  /  CARRIER FEEDBACK"
	if b.kind=="occupant":header="THE OCCUPANT / "+str(b.phase)+"/3 · "+State.Occupant.PHASE_NAMES[int(b.phase)-1]
	elif b.kind=="morrowcall":header="MORROWCALL / "+str(b.phase)+"/3 · "+State.Morrow.PHASE_NAMES[int(b.phase)-1]
	elif int(b.get("phase_cap",1))>1:header=State.Bosses.header(b)
	elif int(b.get("opponent_count",1))>1 and not b.has("trainer_trial"):header="RHEA / FOLLOW-UP · "+str(int(b.opponent_index)+1)+"/"+str(b.opponent_count)
	var encounter_header=label(header,Vector2(12,4),Vector2(362,15),10,GOLD);encounter_header.name="EncounterHeader";battle_layer.add_child(encounter_header)
	battle_layer.add_child(label("ROUND "+str(int(b.turn)+1),Vector2(400,3),Vector2(76,15),10,PAPER))
	# Side-correct telemetry: the left instrument belongs to your partner, the
	# right instrument to the opposition, directly above the unobscured stage.
	var enemy_panel=battle_art(battle_layer,"field-enemy-telemetry",Vector2(254,24),Vector2(220,44));enemy_panel.name="enemy-telemetry"
	var enemy_heading=label(data_name(e.id).to_upper()+"  ·  LV "+str(int(e.level)),Vector2(264,25),Vector2(200,17),13,Color("#f2dcc3"));enemy_heading.name="EnemyHeading";battle_layer.add_child(enemy_heading)
	orc_row(battle_layer,state.registry_details(e.id).get("affinities",[]),Vector2(264,40),"ORCEnemyAffinities",13)
	battle_enemy_hp=hp_bar(battle_layer,Vector2(264,54),Vector2(198,5),e.hp,e.maxHp)
	battle_enemy_health=label(str(int(e.hp))+"/"+str(int(e.maxHp))+" HP",Vector2(264,59),Vector2(198,9),8);battle_layer.add_child(battle_enemy_health)
	var ally_panel=battle_art(battle_layer,"field-ally-telemetry",Vector2(6,24),Vector2(220,44));ally_panel.name="ally-telemetry"
	battle_layer.add_child(label(data_name(p.id).to_upper()+"  ·  LV "+str(int(p.level)),Vector2(17,25),Vector2(200,17),13,Color("#d9edce")))
	orc_row(battle_layer,state.data.entities[p.id].affinities,Vector2(17,40),"ORCPartnerAffinities",13)
	battle_ally_hp=hp_bar(battle_layer,Vector2(17,54),Vector2(197,5),p.hp,p.maxHp)
	battle_ally_health=label(str(int(p.hp))+"/"+str(int(p.maxHp))+" HP  ·  "+str(int(p.xp))+" XP",Vector2(17,59),Vector2(196,9),8);battle_layer.add_child(battle_ally_health)
	var status=state.encounter_status();var statuses=[]
	var descriptions={"guard":"BRACED","suppression":"SUPPRESS","fear":"FEAR","mark":"MARK","player_suppression":"ALLY SUPPRESSED","player_fear":"ALLY FEAR","player_mark":"ALLY MARKED","enemy_guard":"ENEMY GUARDED"}
	if State.Rules.modern(b):
		for k in descriptions:
			if int(status.get(k,0))>0:statuses.append(descriptions[k]+" "+str(status[k]))
	var pending=state.encounter_deferred()
	var stages=state.encounter_stages()
	for side in ["player","enemy"]:
		var delayed=pending.get(side,{})
		if delayed.is_empty():continue
		var x=17 if side=="player" else 264
		rect(battle_layer,Vector2(x-3,70),Vector2(201,12),Color("#182029ee"))
		var due="END OF ROUND" if int(delayed.due)<=int(pending.round) else "NEXT ROUND"
		var badge=label("DEFERRED  "+str(int(delayed.hp))+" HP  /  "+due,Vector2(x,70),Vector2(198,12),8,Color("#aabeec"))
		badge.name="Deferred"+side.capitalize();badge.tooltip_text=badge.text;badge.accessibility_name=badge.text;battle_layer.add_child(badge)
	for side in ["player","enemy"]:
		var stages_for=stages.get(side,{})
		if stages_for.is_empty():continue
		var marks=[]
		for key in State.Rules.STAGE_STATS:
			if stages_for.has(key):marks.append(key.to_upper()+" "+("%+d"%int(stages_for[key])))
		var x=17 if side=="player" else 264
		var y=83 if not pending.get(side,{}).is_empty() else 70
		rect(battle_layer,Vector2(x-3,y),Vector2(201,12),Color("#182029ee"))
		var badge=label("STAT STAGES  /  "+" · ".join(marks),Vector2(x,y),Vector2(198,12),8,Color("#d5c2a1"))
		badge.name="Stages"+side.capitalize();badge.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;badge.tooltip_text=badge.text;badge.accessibility_name=badge.text;battle_layer.add_child(badge)
	var field_state=state.encounter_field()
	if field_state.get("dampened",false):statuses.append("FIELD DAMPED "+str(field_state.remaining))
	if b.get("boss_opening",false):statuses.append("OPENING +65%")
	var major=state.encounter_conditions()
	for side in ["player","enemy"]:
		var rec=major.get(side,{})
		if not rec.is_empty():statuses.append(("ALLY " if side=="player" else "FOE ")+str(rec.kind).to_upper()+" "+str(rec.remaining))
	# Explicit forecast from canonical intent, with conditions on the same
	# narrow instrument line instead of overpainting either combatant.
	rect(battle_layer,Vector2(0,173),Vector2(480,14),Color("#152127ed"))
	var forecast=label("INTENT  /  "+state.forecast(),Vector2(8,174),Vector2(247 if not statuses.is_empty() else 464,12),9,GOLD);forecast.name="EnemyIntent";forecast.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;forecast.tooltip_text=forecast.text;forecast.accessibility_name=forecast.text;battle_layer.add_child(forecast)
	var tele=coherence_presentation.telegraph(b,state.enemy_intent())
	var boss_cue=state.boss_guidance()
	if not boss_cue.is_empty():
		tele={"cue":boss_cue}
	if not tele.is_empty():
		forecast.tooltip_text=str(tele.cue);forecast.accessibility_name=forecast.text+" / "+str(tele.cue)
		# The wider Consensus silhouette occupies the right edge of the
		# old tactical cue. Keep the guidance in the actual gap between actors.
		var cue_left=165.0 if b.kind=="morrowcall" else 170.0
		var cue_width=130.0 if b.kind=="morrowcall" else 140.0
		rect(battle_layer,Vector2(cue_left,72),Vector2(cue_width,34),Color("#14202aee"))
		rect(battle_layer,Vector2(cue_left,72),Vector2(cue_width,1),Color("#b99762"))
		var guidance=label(str(tele.cue),Vector2(cue_left+4,74),Vector2(cue_width-8,30),9,Color("#f2dfb5"));guidance.name="BossTacticalCue";guidance.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;guidance.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;guidance.tooltip_text=guidance.text;guidance.accessibility_name=guidance.text;battle_layer.add_child(guidance)
	if b.kind=="rival" and tele.is_empty():
		var lesson=state.evaluation_guidance()
		if not lesson.is_empty():
			rect(battle_layer,Vector2(166,72),Vector2(148,34),Color("#14202aee"))
			rect(battle_layer,Vector2(166,72),Vector2(148,1),GOLD)
			var cue=label(lesson,Vector2(170,76),Vector2(140,27),9,Color("#f2dfb5"))
			cue.name="EvaluationTacticalCue";cue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;cue.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;cue.tooltip_text=lesson;cue.accessibility_name=lesson;battle_layer.add_child(cue)
	if not statuses.is_empty():
		var condition=label("STATUS  /  "+" · ".join(statuses),Vector2(255,174),Vector2(219,12),8,PAPER);condition.name="EncounterConditions";condition.accessibility_name=condition.text;condition.tooltip_text=condition.text;condition.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;battle_layer.add_child(condition)

	var calibration=state.training_details()
	if not calibration.is_empty():
		var badge=label("PRACTICE "+str(calibration.stage)+"/3",Vector2(166,72),Vector2(148,14),10,Color("#b8e9c8") if calibration.ready else GOLD);badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;badge.name="CalibrationStage";badge.tooltip_text=calibration.prompt;battle_layer.add_child(badge)
		var cue=label(calibration.prompt,Vector2(112,87),Vector2(256,14),9,PAPER);cue.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;cue.name="CalibrationPrompt";battle_layer.add_child(cue)
	var phenomenon=State.Phenomena.hint(b)
	if not phenomenon.is_empty():
		var preparation=State.Phenomena.progress(b)
		var indicator=label("BINDING OPEN" if state.protocol_ready() else "PREP %d/%d"%[preparation.complete,preparation.total],Vector2(181,72),Vector2(118,14),9,Color("#b8e9c8") if state.protocol_ready() else GOLD);indicator.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;indicator.name="PhenomenonState";indicator.tooltip_text=phenomenon;battle_layer.add_child(indicator)
	battle_effects=Node2D.new();battle_effects.name="BattleEffects";battle_effects.z_index=4;battle_layer.add_child(battle_effects)
	render_battle_controls(battle_menu_mode)
func hp_bar(parent:Control,p:Vector2,s:Vector2,h:float,maxhp:float)->ColorRect:
	rect(parent,p,s,Color("#35444a"))
	return rect(parent,p,Vector2(s.x*h/maxf(1,maxhp),s.y),Color("#a1c397") if h/maxf(1,maxhp)>.3 else RED)
func battle_button(text:String,p:Vector2,s:Vector2,cb:Callable)->Button:
	var c=button(text,p,s,cb);decorate_command(c,"");battle_controls.add_child(c);return c
func set_battle_detail(text:String):
	if is_instance_valid(battle_detail):
		battle_detail.text=text;battle_detail.tooltip_text=text;battle_detail.accessibility_name=text
func orc_row(parent:Control,affinities:Array,at:Vector2,node_name:String,extent:float=13.0,with_names:bool=true)->HBoxContainer:
	var row=ORC.row(affinities,extent,with_names);row.name=node_name;row.position=at;parent.add_child(row);return row
func battle_affinity_forecast(d:Dictionary)->Dictionary:
	var b=state.g.battle
	if b==null:return ORC.forecast(state.data,str(d.get("type","Neutral")),[],false,int(d.get("power",0))>0)
	var known=state.g.difficulty in ["Narrative","Standard"] or int(state.g.research.get(b.enemy.id,{}).get("level",0))>=2
	return ORC.forecast(state.data,str(d.type),state.registry_details(b.enemy.id).get("affinities",[]),known,int(d.power)>0)
func move_effect_text(d:Dictionary)->String:
	var effects={"lucid_restore":"On hit: restore 1/5 max HP and clear disorientation","deferred_hit":"Store a hit for the following active round; no immediate damage","chronal_shelter":"Cancel own deferred impact and brace","dissolve":"3 later active rounds · 1/10 max HP each","disorient":"2 active rounds · target hit chance ×0.8","anchor":"2 active rounds · blocks voluntary switching","cleanse":"Clear major and adverse volatile conditions","false_signal":"Interrupt repeated announced signal","resonance_field":"+30% damage in anomalous fields","projection":"Brace and clear own major condition","colonize":"3 active rounds · 1/8 max HP each","symbiosis":"Heal 1/4 max HP if target is colonized","drowse":"Cancel next entity action; bosses resist","fracture":"Target takes +25% damage for 2 rounds","consume_mark":"Consume target mark for 50% bonus damage","interrupt_charge":"Cancel a telegraphed charge or charged surge","bonus_charge":"50% bonus against a charging foe","guard_break":"Bypass and remove target ward","strain":"Emergency attack; recoil costs 1/8 maximum HP","observe":"Observe response; advance research","sync":"Synchronize resonance","field":"Scan environment; advance research","guard":"Brace for next hit; appease","suppress":"Suppress response for two turns; interrupt surge","mark":"Mark for next damaging technique","fear":"Weaken two responses","repeat":"Establish recursion","drain":"Restore HP from damage","pierce":"Bypass part of defense"}
	if state.g.battle!=null:
		var b=state.g.battle
		var marked=State.Rules.timer(b,"mark")>0
		effects.consume_mark="MARK READY · +50% damage" if marked else "No mark · normal damage; set one first"
		var condition=state.encounter_conditions().get("enemy",{})
		effects.symbiosis="COLONIZED · restore 1/4 max HP" if condition.get("kind","")=="colonized" else "No colonized target · no healing"
		if not condition.is_empty():
			effects.colonize="Already affected · no additional condition"
			effects.drowse="Already affected · no additional condition"
			effects.fracture="Damage only · target already affected"
			effects.dissolve="Damage only · target already affected"
			effects.disorient="Already affected · no additional condition"
			effects.anchor="Already affected · no additional condition"
		elif b.kind in ["boss","astral_guardian","dark_guardian","last_call"]:
			effects.drowse="This manifestation resists drowsing";effects.disorient="This manifestation resists disorientation";effects.anchor="This manifestation resists anchoring"
		elif int(b.get("conditions",{}).get("drowse_until",{}).get(state.combatant_key(b.enemy,true),0))>int(b.turn):effects.drowse="Recent drowsing · recovery interval active"
		if not b.has("conditions"):
			for key in ["colonize","symbiosis","drowse","fracture"]:effects[key]="Condition system begins with the next encounter"

		effects.bonus_charge="CHARGING · +50% damage" if b.charging else "Normal damage; charge grants +50%"
		effects.bonus_guarded="WARD ACTIVE · +50% before ward resistance" if State.Rules.timer(b,"enemy_guard")>0 else "Normal damage; +50% against a guarded target"
		effects.interrupt_charge="INTERRUPT AVAILABLE" if b.charging or state.enemy_intent().get("kind","")=="charge" else "Interrupts a charge or charged surge"
		effects.guard_break="WARD ACTIVE · bypass it" if State.Rules.timer(b,"enemy_guard")>0 else "Bypasses and removes a target ward"
		var announced=str(state.enemy_intent().get("move",""))
		effects.false_signal="REPEAT IDENTIFIED · interrupt" if not announced.is_empty() and announced==str(b.get("enemy_last_move","")) else "No repeated signal announced"
		effects.resonance_field="ANOMALOUS FIELD · +30% damage" if State.Rules.combat_field(b,str(b.field))!="Standard Environment" else "Normal damage · field neutral"
		var pending=state.encounter_deferred()
		var knows_resistance=state.g.difficulty in ["Narrative","Standard"] or int(state.g.research.get(b.enemy.id,{}).get("level",0))>=2
		effects.deferred_hit="Target already has a pending event · no additional hit" if not pending.get("enemy",{}).is_empty() else ("Schedule "+str(d.get("damage",0))+" HP next active round · no damage now" if knows_resistance else "Schedule a hit next active round · no damage now")
		effects.chronal_shelter="Cancel "+str(pending.player.hp)+" pending HP and brace" if not pending.get("player",{}).is_empty() else "Brace · no pending impact"
	if state.g.battle!=null and state.g.battle.get("episteme",false):
		effects.observe="Read the response; deliberate case evidence only"
		effects.field="Inspect field conditions; deliberate case evidence only"
	var description=str(effects.get(d.effect,"Damaging technique" if int(d.power)>0 else "Support procedure"))
	if d.effect=="living_stroke":description="Alternates PHY/SP by round"
	if d.effect=="field_stabilization":description="Suppress field bonuses · 3 rounds"
	if state.g.battle!=null and state.g.battle.has("stages"):
		var effect_name=str(state.data.moves.get(d.name,{}).get("stage_effect",""))
		var stage_desc={"raise_def":"Own DEF +1","lower_def":"Target DEF −1","invert_negative":"Inverts own penalties","reverse":"Reverses target stages","clear_boosts":"Clears target boosts"}.get(effect_name,"")
		if d.effect=="property_discharge":
			var own=state.encounter_stages().get("player",{})
			stage_desc="Defense stage bonus +"+str(25*maxi(0,int(own.get("def",0))))+"%"
		if not str(stage_desc).is_empty():
			if d.effect=="mark":description="Mark for next hit"
			if d.effect=="suppress":description="Suppress"
			description+=" · "+str(stage_desc)
		if state.data.moves.get(d.name,{}).get("ignore_defense_stage",false):description+=" · Ignores defense stage"
	return description
func move_hint(d:Dictionary)->String:
	var f=battle_affinity_forecast(d)
	var category=str(d.kind).capitalize()
	var pp="No PP · recoil" if d.name=="Strain" else "Unlimited" if d.utility else str(d.pp)+"/"+str(d.max_pp)+" PP · cost 1"
	var status=str(d.get("reason","")) if not str(d.get("reason","")).is_empty() else "UNAVAILABLE · No remaining PP" if not d.allowed and int(d.pp)<=0 else "UNAVAILABLE · Not equipped" if not d.allowed else ""
	var initiative_tip=""
	if d.get("order","procedure")!="procedure":
		initiative_tip=" · Priority +"+str(d.get("priority",0)) if int(d.get("priority",0))>0 else ""
		if not str(d.get("order_hint","")).is_empty():initiative_tip+=" · "+str(d.order_hint)
	if int(d.power)>0:
		if state.g.battle!=null and state.g.battle.get("boss_opening",false):initiative_tip+=" · OPENING +65%"
		var trait_caption=str(d.get("trait_caption",""))
		var hit_tip=" · "+str(d.get("accuracy",100))+"% HIT" if int(d.get("accuracy",100))<100 else ""
		# Prioritize an active contextual trait on the first visible line of
		# the compact command inspector, rather than clipping it after a long effect.
		if not trait_caption.is_empty():
			return "%s · %s PWR · %s%s\n%s · %s%s"%[trait_caption,d.power,f.caption,hit_tip,pp,move_effect_text(d)+initiative_tip,(" · "+status) if not status.is_empty() else ""]
		return "%s / %s · %s PWR · %s%s\n%s · %s%s"%[d.type,category,d.power,f.caption,hit_tip,pp,move_effect_text(d)+initiative_tip,(" · "+status) if not status.is_empty() else ""]
	var target=support_target(str(d.get("effect","")),false)
	var recipient="Shared field" if target==null else "Partner" if target==ally_view else "Opponent"
	return "%s · %s\n%s · %s%s"%[category,recipient,pp,move_effect_text(d),(" · "+status) if not status.is_empty() else ""]
func configure_orc_move(c:Button,d:Dictionary,quick:bool=false,show_forecast:bool=true):
	var f=battle_affinity_forecast(d)
	c.set_meta("move_id",d.name);c.set_meta("affinity_forecast",f);c.set_meta("affinity_id",d.type)
	var glyph=ORC.icon(str(d.type))
	decorate_command(c,"protocol" if int(d.power)==0 else "technique" if glyph==null else "",ORC.tint(str(d.type)))
	if glyph!=null:
		c.icon=glyph;c.expand_icon=true;c.add_theme_constant_override("icon_max_width",14);c.alignment=HORIZONTAL_ALIGNMENT_LEFT
	c.disabled=not d.allowed;c.tooltip_text=move_hint(d) if not d.allowed else ""
	c.accessibility_name=str(d.name)+" · "+str(d.type)+" · "+str(d.kind)+" · "+str(f.caption)
	c.accessibility_description=move_hint(d)
	c.add_theme_font_size_override("font_size",9 if quick else 10);c.alignment=HORIZONTAL_ALIGNMENT_LEFT
	c.mouse_entered.connect(func():set_battle_detail(move_hint(d)))
	c.focus_entered.connect(func():set_battle_detail(move_hint(d)))
	if show_forecast:
		var short=str(f.short) if int(d.power)>0 else "—"
		var badge_width=26.0
		for key in ["normal","hover","pressed","disabled"]:
			var st=c.get_theme_stylebox(key).duplicate();st.content_margin_right=badge_width+3;c.add_theme_stylebox_override(key,st)
		var indicator=Label.new();indicator.text=short;indicator.name="ORCEffectiveness";indicator.mouse_filter=Control.MOUSE_FILTER_IGNORE
		indicator.add_theme_font_override("font",BureauTheme.font_for(10,short));indicator.add_theme_font_size_override("font_size",10);indicator.add_theme_color_override("font_color",Color(f.color));indicator.clip_text=true
		indicator.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;indicator.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;indicator.accessibility_name=str(f.caption);c.add_child(indicator)
		indicator.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE);indicator.offset_left=-badge_width;indicator.offset_right=-2;indicator.offset_top=0;indicator.offset_bottom=0
		c.set_meta("forecast_text",short)
func battle_move_button(name:String,index:int,protocol=false,compact=false):
	var d=state.move_details(name);if d.is_empty():return
	var short={"Observe":"Observe · research","Reconcile":"Reconcile · sync","Scan Field":"Scan Field · trace","Guard":"Guard · brace"}
	if state.g.battle.get("episteme",false):
		short.Observe="Observe · read";short["Scan Field"]="Scan Field · inspect"
	var txt="Strain · recoil" if name=="Strain" else short.get(name,name) if protocol else ("%s · %s PP"%[name,d.pp] if compact else "%s · %s · %s/%s PP"%[name,d.type,d.pp,d.max_pp])
	var at=Vector2(8+(index%2)*120,204+floor(index/2.0)*26) if compact else Vector2(8,204+index*20)
	var c=battle_button(txt,at,Vector2(116,25) if compact else Vector2(237,19),func():battle_use("move",name))
	configure_orc_move(c,d,compact,not protocol)
func render_battle_controls(mode:String="commands"):
	if state.g.battle==null or battle_animating:return
	battle_menu_mode=mode
	clear(battle_controls);battle_controls=Control.new();battle_controls.name="BattleCommands";battle_controls.size=Vector2(480,288);battle_controls.mouse_filter=Control.MOUSE_FILTER_IGNORE;battle_layer.add_child(battle_controls)
	call_deferred("focus_battle_commands",battle_controls)
	var b=state.g.battle
	var panel_y=172.0 if mode=="bind" else 188.0
	battle_art(battle_controls,"containment-deck" if mode=="bind" else "command-deck",Vector2(0,panel_y),Vector2(480,288-panel_y))
	var title=state.last_message
	if mode=="commands":
		# The first surface is the actual action surface, not a nested list of
		# commands. All owned ordinary techniques are one press away.
		var calibration=state.training_details()
		battle_controls.add_child(label("GUIDED PRACTICE" if not calibration.is_empty() else "QUICK TECHNIQUES",Vector2(10,189),Vector2(294,15),10,GOLD))
		battle_controls.add_child(label("FIELD OPERATIONS",Vector2(312,189),Vector2(158,15),10,GOLD))
		if not calibration.is_empty():
			# Present the three real procedural actions immediately. Players can
			# still open full techniques and practice damaging moves if desired.
			var lesson_actions=["Observe","Reconcile","Guard"]
			var lesson_labels=["Observe · read response","Reconcile · build resonance","Guard · brace partner"]
			for i in range(3):
				var name=lesson_actions[i];var d=state.move_details(name)
				var c=battle_button(lesson_labels[i],Vector2(8,203+i*18),Vector2(296,17),func():battle_use("move",name))
				c.name="Lesson_"+name;c.set_meta("move_id",name);c.set_meta("preferred_focus",name==calibration.next and not calibration.ready);c.disabled=not d.allowed
				decorate_command(c,"protocol",GOLD if name==calibration.next else BureauTheme.STABLE if i<int(calibration.stage) else BureauTheme.STEEL,name==calibration.next)
				c.add_theme_font_size_override("font_size",10);c.tooltip_text=move_hint(d)
				c.mouse_entered.connect(func():set_battle_detail(move_hint(d)));c.focus_entered.connect(func():set_battle_detail(move_hint(d)))
		else:
			var names=state.battle_techniques(state.g.party[int(state.g.active)])
			var tall=names.size()<=4
			for i in range(mini(6,names.size())):
				var name=str(names[i]);var d=state.move_details(name)
				var f=battle_affinity_forecast(d)
				var category="PHY" if d.kind=="physical" else "SP" if d.kind=="special" else "SUP"
				var text="Strain\nNEUTRAL · RECOIL" if name=="Strain" else ("%s\n%s · %s · %s/%s PP"%[name,d.type,category,d.pp,d.max_pp]) if tall else "%s · %s PP"%[name,d.pp] if int(d.power)>0 else name+" · SUPPORT"
				var row_height=24.0 if tall else 17.0
				var c=battle_button(text,Vector2(8+(i%2)*149,203+floor(i/2.0)*row_height),Vector2(145,row_height-1),func():battle_use("move",name))
				configure_orc_move(c,d,true);c.name="Quick_"+name.validate_node_name();c.set_meta("quick_move",name)
		var guidance=calibration.prompt if not calibration.is_empty() else state.evaluation_guidance() if b.kind=="rival" else State.Phenomena.hint(b)
		if not state.boss_guidance().is_empty():guidance=state.boss_guidance()
		var signal_case=state.last_call_combat()
		if not signal_case.is_empty():guidance=signal_case.hint
		# Dedicated inspector: no command can sit beneath its readable text.
		rect(battle_controls,Vector2(8,255),Vector2(296,31),Color("#151e25"))
		rect(battle_controls,Vector2(8,255),Vector2(296,1),BureauTheme.DIVIDER)
		battle_detail=label(guidance if not guidance.is_empty() else "Select a technique or review its effect.",Vector2(11,257),Vector2(290,28),8,PAPER)
		battle_detail.name="QuickTechniqueInspector";battle_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;battle_detail.max_lines_visible=3
		battle_controls.add_child(battle_detail)
		var choices=[["PROTOCOL","protocol",func():render_battle_controls("protocol")],["BIND","bind",func():render_battle_controls("bind")],["FIELD KIT","bind",func():render_battle_controls("items")],["PARTY","party",show_battle_switch],["DOSSIER","dossier",func():render_battle_controls("dossier")],["WITHDRAW","withdraw",func():battle_use("retreat","")],["TECHNIQUES","technique",func():render_battle_controls("techniques")],["LOG","dossier",func():render_battle_controls("log")]]
		if b.trainer and calibration.is_empty():
			choices[1]=["GUARD","protocol",func():battle_use("move","Guard")]
		var counter=str(state.enemy_intent().get("counter","")) if b.get("boss_tactics",false) else ""
		if not counter.is_empty() and state.move_details(counter).get("allowed",false):choices[5]=[counter.to_upper(),"protocol",func():battle_use("move",counter)]
		if not calibration.is_empty():choices[5]=["FINISH LESSON","protocol",func():battle_use("calibrate","complete")]
		if not signal_case.is_empty():choices[5]=["RELEASE SIGNAL","protocol",func():battle_use("last_call","release")]
		for i in range(choices.size()):
			var c=battle_button(choices[i][0],Vector2(310+(i%2)*83,204+floor(i/2.0)*20),Vector2(80,19),choices[i][2]);decorate_command(c,choices[i][1],Color("#dfc080") if choices[i][0]=="BIND" else Color("#9fcab5"));c.add_theme_font_size_override("font_size",9)
			if choices[i][0] in ["BIND","WITHDRAW"]:
				c.disabled=b.trainer or (b.kind in ["morrowcall","occupant"] and choices[i][0]=="BIND");c.tooltip_text="Unique manifestation; normal anchors cannot bind it." if b.kind in ["morrowcall","occupant"] and choices[i][0]=="BIND" else "Unavailable during a supervised or formal encounter." if c.disabled else c.text
			if choices[i][0]=="PARTY":c.disabled=state.g.party.size()<2;c.tooltip_text="No other partner in the party." if c.disabled else c.text
			if choices[i][0]=="FINISH LESSON":c.name="CalibrationComplete";c.disabled=not calibration.ready;c.set_meta("preferred_focus",calibration.ready);c.tooltip_text=calibration.prompt
			if choices[i][0]=="RELEASE SIGNAL":c.name="LastCallRelease";c.disabled=not signal_case.ready;c.tooltip_text=signal_case.hint
			if not counter.is_empty() and i==5 and choices[i][0]==counter.to_upper():
				c.name="BossCounterAction";c.tooltip_text=state.boss_guidance();c.accessibility_name=counter+" · announced counter";c.accessibility_description=c.tooltip_text;decorate_command(c,"protocol",GOLD,true)
		return
	if mode=="log":
		battle_controls.add_child(label("FIELD OPERATIONS  /  RECENT EVENTS",Vector2(10,191),Vector2(350,16),11,GOLD))
		battle_button("BACK",Vector2(402,191),Vector2(70,20),func():render_battle_controls())
		var log_scroll=ScrollContainer.new();log_scroll.position=Vector2(10,213);log_scroll.size=Vector2(460,70);log_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;battle_controls.add_child(log_scroll)
		var l=Label.new();l.text="\n".join(state.g.log);l.custom_minimum_size.x=443;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;l.add_theme_font_size_override("font_size",11);l.add_theme_color_override("font_color",PAPER);log_scroll.add_child(l)
		await get_tree().process_frame
		if is_instance_valid(log_scroll):log_scroll.scroll_vertical=int(log_scroll.get_v_scroll_bar().max_value)
		return
	if mode=="items":
		battle_controls.add_child(label("FIELD KIT  /  USING AN ITEM SPENDS A TURN",Vector2(10,194),Vector2(388,19),11,GOLD))
		battle_button("BACK",Vector2(403,192),Vector2(68,20),func():render_battle_controls())
		var i=0
		for id in State.SUPPLIES:
			var d=state.supply_details(id,int(state.g.active));var x=8+i*156
			var c=battle_button(d.name+" ×"+str(d.quantity),Vector2(x,218),Vector2(151,30),func():battle_use("item",id))
			c.set_meta("supply_id",id);c.disabled=not d.usable;c.icon=texture(d.asset);c.expand_icon=true;c.add_theme_constant_override("icon_max_width",19);c.tooltip_text=d.description if d.usable else d.reason
			c.mouse_entered.connect(func():set_battle_detail(d.description if d.usable else d.reason));c.focus_entered.connect(func():set_battle_detail(d.description if d.usable else d.reason))
			i+=1
		battle_detail=label("Choose a supply. The active partner uses it immediately.",Vector2(10,255),Vector2(460,25),10,PAPER);battle_controls.add_child(battle_detail)
		return
	if mode=="techniques" or mode=="protocol":
		var names=state.battle_techniques(state.g.party[int(state.g.active)]) if mode=="techniques" else ["Observe","Reconcile","Scan Field","Guard"]
		if mode=="techniques":names=names.filter(func(n):return n!="Guard")
		battle_controls.add_child(label("TECHNIQUES" if mode=="techniques" else "CONTAINMENT PROCEDURES",Vector2(12,190),Vector2(320,15),11,GOLD))
		var inspector_back=battle_button("BACK",Vector2(403,191),Vector2(68,20),func():render_battle_controls());inspector_back.name="InspectorBack"
		var field_hint=State.Phenomena.hint(b)
		var calibration=state.training_details()
		if not calibration.is_empty():field_hint=calibration.prompt
		var special_procedure=mode=="protocol" and (not calibration.is_empty() or b.kind in ["last_call","astral_guardian","boss"])
		var has_field_tip=mode=="protocol" and not field_hint.is_empty() and not special_procedure
		var inspector_panel=rect(battle_controls,Vector2(250,204),Vector2(222,81),Color("#151e25"));inspector_panel.name="ExpandedInspectorPanel"
		rect(battle_controls,Vector2(250,204),Vector2(1,81),BureauTheme.DIVIDER)
		battle_controls.add_child(label("FOCUSED PROCEDURE" if mode=="protocol" else "TECHNIQUE INSPECTOR",Vector2(255,205),Vector2(146,13),9,GOLD))
		var detail_height=44 if special_procedure or has_field_tip else 66
		battle_detail=label(field_hint if mode=="protocol" and not field_hint.is_empty() else move_hint(state.move_details(names[0])) if not names.is_empty() else "No techniques available",Vector2(255,219),Vector2(211,detail_height),9,PAPER)
		battle_detail.name="ExpandedTechniqueInspector";battle_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;battle_detail.max_lines_visible=4 if special_procedure or has_field_tip else 6;battle_controls.add_child(battle_detail)
		if has_field_tip:
			var field_tip=label(field_hint,Vector2(255,265),Vector2(211,20),8,GOLD);field_tip.name="PhenomenonGuidance";field_tip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;field_tip.max_lines_visible=2;field_tip.tooltip_text=field_hint;battle_controls.add_child(field_tip)
		for i in range(mini(6,names.size())):battle_move_button(names[i],i,mode=="protocol",names.size()>4)
		if mode=="protocol" and not calibration.is_empty():
			var finish=battle_button("FINISH LESSON  ·  "+str(calibration.stage)+"/3",Vector2(255,265),Vector2(211,19),func():battle_use("calibrate","complete"));finish.name="CalibrationComplete";finish.disabled=not calibration.ready;finish.tooltip_text=calibration.prompt;decorate_command(finish,"protocol",BureauTheme.STABLE,calibration.ready)
		if mode=="protocol" and b.kind=="last_call":
			var contract=state.last_call_combat()
			battle_detail.text="CYCLES "+str(contract.cycles)+"/2 · "+contract.hint
			var c=battle_button("RELEASE SIGNAL  ·  "+str(contract.cycles)+"/2",Vector2(255,265),Vector2(211,19),func():battle_use("last_call","release"));c.name="LastCallRelease";c.disabled=not contract.ready;decorate_command(c,"protocol",BureauTheme.STABLE,contract.ready)
		if mode=="protocol" and b.kind=="astral_guardian":
			var ready=state.guardian_ready()
			var next=[]
			if not b.observed:next.append("OBSERVE")
			if not b.scanned:next.append("SCAN FIELD")
			if not b.synced:next.append("RECONCILE")
			battle_detail.text="Establish the reflection without pinning Phantaxis in place."
			var c=battle_button("STABILIZE ANGLE" if ready else "NEXT: "+" + ".join(next),Vector2(255,265),Vector2(211,19),func():battle_use("guardian","stabilize"));c.name="GuardianStabilize";c.disabled=not ready;decorate_command(c,"protocol",BureauTheme.STABLE,ready)
		if mode=="protocol" and b.kind=="boss":
			var evidence=state.carrier_protocol()
			var first_phase=int(b.phase)==1
			var enabled=evidence.isolate_ready if first_phase else evidence.ready
			var procedure="isolate" if first_phase else "separate"
			var guidance=evidence.isolate_hint if first_phase else evidence.reason
			battle_detail.text=guidance
			var steps=[]
			if not b.observed:steps.append("OBSERVE")
			if first_phase and not b.scanned:steps.append("SCAN")
			if not b.synced:steps.append("RECONCILE")
			var caption=("ISOLATE CARRIER" if first_phase else "SEPARATE SIGNAL")+" · "+str(evidence.count)+"/3 FINDINGS"
			if evidence.count==3 and not enabled and not steps.is_empty():caption="NEXT: "+" + ".join(steps)
			var c=battle_button(caption,Vector2(255,265),Vector2(211,19),func():battle_use("carrier",procedure));c.disabled=not enabled;c.tooltip_text=guidance
			c.set_meta("carrier_protocol",true);decorate_command(c,"protocol",BureauTheme.STABLE,enabled)
		# Keep the full Back affordance above the neutral inspector backdrop.
		battle_controls.move_child(inspector_back,battle_controls.get_child_count()-1)
		return
	if mode=="dossier":
		var e=State.Morrow.definition(state.data,str(b.enemy.id));var d=state.bind_details("Standard")
		battle_controls.add_child(label("FIELD DOSSIER / "+e.name.to_upper(),Vector2(9,203),Vector2(385,16),11,GOLD))
		battle_button("BACK",Vector2(403,202),Vector2(68,20),func():render_battle_controls())
		orc_row(battle_controls,state.registry_details(e.id).get("affinities",[]),Vector2(10,220),"ORCAnalysisAffinities",16)
		battle_controls.add_child(label("RESEARCH "+str(d.research)+"/5 · "+d.protocol+" · "+("READY" if d.ready else "NOT YET READY"),Vector2(10,238),Vector2(460,14),10,PAPER))
		var info=label(d.hint,Vector2(10,252),Vector2(460,20),9,PAPER);info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;info.accessibility_name=d.hint;battle_controls.add_child(info)
		var preview=state.battle_techniques(state.g.party[int(state.g.active)]).filter(func(n):return int(state.data.moves[n].get("power",0))>0)
		var relation:Array=[]
		for name in preview:
			var f=battle_affinity_forecast(state.move_details(name));relation.append(name+" "+str(f.short))
		var text=label("AFFINITY / "+" · ".join(relation),Vector2(10,271),Vector2(460,14),9,Color("#B8C2CC"));battle_controls.add_child(text)
		return
	if mode=="bind":
		var d=state.bind_details(selected_anchor)
		if d.is_empty():selected_anchor="Standard";d=state.bind_details(selected_anchor)
		var status="TRAINER ENCOUNTER" if d.trainer else "PROTOCOL ALIGNED" if d.ready else "PROTOCOL BLOCKED" if d.hard_block else "PROTOCOL INCOMPLETE"
		var reticle=battle_art(battle_controls,"containment-reticle",Vector2(309,81),Vector2(116,81));reticle.modulate.a=.26
		var selected_art=encounter_asset("anchor",selected_anchor)
		if selected_art!=null:
			var artifact_view=image(battle_controls,selected_art,Vector2(207,110),Vector2(57,57));artifact_view.name="SelectedAnchorArtifact";artifact_view.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			battle_controls.add_child(label("SELECTED ANCHOR",Vector2(189,98),Vector2(92,12),8,Color("#b3e5bf")))
		battle_controls.add_child(label("CONTAINMENT / "+data_name(b.enemy.id).to_upper(),Vector2(12,175),Vector2(298,16),12,GOLD))
		var req=label(status+" · "+d.protocol.to_upper(),Vector2(12,192),Vector2(298,12),9,Color("#a6e5c8") if d.ready else Color("#ebbc91"));req.name="BindingRequirements";battle_controls.add_child(req)
		var research=label("RESEARCH "+str(d.research)+"/5 · TARGET HP "+str(roundi(100.0*float(b.enemy.hp)/b.enemy.maxHp))+"%",Vector2(12,205),Vector2(210,12),9,PAPER);research.name="BindingResearch";battle_controls.add_child(research)
		orc_row(battle_controls,state.registry_details(b.enemy.id).get("affinities",[]),Vector2(234,201),"ORCBindingAffinity",16,false)
		var case_art=encounter_asset("anchor","Case")
		if case_art!=null:
			var vault=image(battle_controls,case_art,Vector2(315,176),Vector2(37,37));vault.name="AnchorCaseArtifact";vault.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		var probability=chance_caption(d)
		battle_controls.add_child(label(probability,Vector2(355,176),Vector2(115,34),20,Color("#b8edd0") if d.can_attempt else RED))
		battle_detail=label(d.hint,Vector2(12,217),Vector2(456,11),8,PAPER);battle_controls.add_child(battle_detail)

		var anchors=["Standard","Harmonic","Isolation","Dimensional","Material"]
		for i in range(anchors.size()):
			var id=anchors[i];var item=state.bind_details(id)
			var x=8+i*94
			var c=battle_button(id+"
"+str(item.quantity)+"×  "+chance_caption(item),Vector2(x,231),Vector2(90,30),func():selected_anchor=id;render_battle_controls("bind"))
			decorate_command(c,id.to_lower(),Color("#a1e2c2") if item.compatible else Color("#baab80"),id==selected_anchor)
			var artifact=encounter_asset("anchor",id)
			if artifact!=null:c.icon=artifact;c.expand_icon=true;c.add_theme_constant_override("icon_max_width",17)
			c.set_meta("anchor_id",id);c.tooltip_text=("Affinity match · " if item.compatible else "No affinity bonus · ")+chance_caption(item)+" estimated binding chance."
			c.add_theme_font_size_override("font_size",9)
		battle_button("BACK",Vector2(8,265),Vector2(64,19),func():render_battle_controls())
		var prepare=battle_button("PREPARE",Vector2(76,265),Vector2(91,19),func():render_battle_controls("techniques" if d.protocol=="Suppression" else "protocol"));prepare.name="PrepareProtocol";prepare.tooltip_text=d.hint
		battle_controls.add_child(label("MATCH" if d.compatible else "NO MATCH BONUS",Vector2(172,269),Vector2(140,14),9,PAPER))
		var seal=battle_button("ATTEMPT  "+chance_caption(d),Vector2(320,264),Vector2(150,22),func():battle_use("bind",selected_anchor));decorate_command(seal,"bind",Color("#d9c184"),true);seal.disabled=not d.can_attempt;seal.tooltip_text="Spend exactly one "+selected_anchor+" anchor." if d.can_attempt else "This procedure is not currently available."
func chance_caption(d:Dictionary)->String:
	if d.hard_block or d.trainer:return "0%"
	if state.g.difficulty in ["Narrative","Standard"] or d.research>=2 or d.ready:return str(roundi(d.chance*100))+"%"
	return "LOW" if d.chance<.35 else "FAIR" if d.chance<.65 else "HIGH"
func focus_battle_commands(panel):
	if not is_instance_valid(panel) or battle_animating or state.g.battle==null or (panel!=battle_controls and panel!=layer):return
	var buttons=panel.find_children("*","Button",true,false)
	# Follow the current guided step before falling back to ordinary move focus.
	for n in buttons:
		if n.visible and not n.disabled and n.get_meta("preferred_focus",false):n.grab_focus();return
	var first:Button
	for n in buttons:
		if not n.visible or n.disabled:continue
		if first==null:first=n
		if n.has_meta("move_id") or (n.has_meta("anchor_id") and n.get_meta("anchor_id")==selected_anchor):
			n.grab_focus();return
	if is_instance_valid(first):first.grab_focus()
func encounter_asset(group:String,id:String)->Texture2D:
	var key=group+"-"+id.to_lower().replace(" ","-")
	var path="res://assets/encounter/"+key+".png"
	if ResourceLoader.exists(path):return load(path)
	return null
func encounter_sprite(parent:Node,group:String,id:String,visual_size:float)->Sprite2D:
	var tex=encounter_asset(group,id)
	if tex==null:return null
	var sprite=Sprite2D.new();sprite.name=(group+"_"+id).validate_node_name();sprite.texture=tex;sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;sprite.scale=Vector2.ONE*(visual_size/maxf(tex.get_width(),tex.get_height()));parent.add_child(sprite);return sprite
func affinity_tint(affinity:String)->Color:
	if not ORC.record(affinity).is_empty():return ORC.tint(affinity)
	return Color("#9edbca") if affinity in ["Resonance","Broadcast"] else Color("#e1d4b4")
func add_kinesis_overlay(parent:Node,group:String,key:String,point:Vector2,extent:float)->Sprite2D:
	var effect=KinesisOverlay.new()
	if not effect.configure(group,key,reduced_scene_motion,extent):effect.free();return null
	effect.position=point;parent.add_child(effect)
	return effect
# Supplemental authored motion; lifetime tied to the owning scene.
func coherence_cue(parent:Node,key:String,at:Vector2,duration:float,extent:float=92.0,alpha:float=.72):
	if not is_instance_valid(parent) or key.is_empty():return null
	var motion=preload("res://scripts/CoherenceCue.gd").new()
	if not motion.configure(key,reduced_scene_motion):motion.free();return null
	motion.name="CoherenceCue_"+key;motion.position=at;motion.scale=Vector2.ONE*extent/192.0
	motion.modulate.a=alpha;parent.add_child(motion)
	var tween=motion.create_tween();tween.tween_method(motion.set_progress,0.0,1.0,duration)
	tween.finished.connect(motion.queue_free)
	return tween
func affinity_charge_cue(at:Vector2,affinity:String):
	var authored=coherence_cue(battle_effects,affinity.to_lower(),at,.22 if not reduced_scene_motion else .08)
	if authored!=null:
		await authored.finished
		return
	var cue=coherence_presentation.effect(affinity,"charge",at,92.0,reduced_scene_motion)
	if cue==null:return
	cue.set_process(false);battle_effects.add_child(cue)
	var tween=create_tween()
	tween.tween_method(cue.seek,0.0,.65,.22 if not reduced_scene_motion else .08)
	await tween.finished
	if is_instance_valid(cue):cue.queue_free()
# Visual recipient of a committed relationship. It is purely a view
# lookup; native State and encounter-specific Rules remain authoritative.
func support_target(effect:String,enemy_side:bool)->TextureRect:
	if effect in ["field","field_stabilization","sync"]:return null
	if effect in ["guard","projection","chronal_shelter","cleanse","symbiosis","drain","lucid_restore"]:return enemy_view if enemy_side else ally_view
	return ally_view if enemy_side else enemy_view
func support_center(effect:String,enemy_side:bool)->Vector2:
	var actor=support_target(effect,enemy_side)
	return actor.position+actor.size*.5 if is_instance_valid(actor) else Vector2(240,123)
func begin_tactical_effect(move:String,effect:String,affinity:String,enemy_side:bool)->Node2D:
	if not is_instance_valid(battle_effects):return null
	var actor=support_target(effect,enemy_side)
	var target="field" if actor==null else "partner" if actor==ally_view else "opponent"
	var fx=TacticalTechniqueVisual.new()
	fx.configure(move,effect,target,affinity_tint(affinity),reduced_scene_motion)
	fx.position=support_center(effect,enemy_side);battle_effects.add_child(fx)
	# Keep the actual supplied affinity atlas present behind native semantic
	# telemetry; do not substitute unrelated placeholders or duplicate assets.
	var material_cue=coherence_presentation.effect(affinity,"impact",Vector2.ZERO,87.0,reduced_scene_motion)
	if material_cue!=null:
		material_cue.modulate.a=.36;material_cue.z_index=-1;fx.add_child(material_cue)
	return fx
func present_tactical_move(move:String,effect:String,affinity:String,enemy_side:bool,feedback:String):
	var acting=enemy_view if enemy_side else ally_view
	# Deferred enemy moves previously bypassed the original creature voice
	# event entirely. Keep the canonical VOX vocal when Standing Ovation is
	# announced, not merely at an eventual impact.
	if enemy_side and effect=="deferred_hit" and is_instance_valid(acting):
		play_entity_voice(str(acting.get_meta("CreatureArtId","")),voice_technique_event(move))
	play_coherence_sound(affinity+":charge","field-scan")
	var fx=begin_tactical_effect(move,effect,affinity,enemy_side)
	await actor_gesture(acting,"guard" if effect in ["guard","projection","chronal_shelter"] else "focus",-1.0 if enemy_side else 1.0)
	if is_instance_valid(fx):await finish_signature(fx)
	await battle_pulse(support_center(effect,enemy_side),affinity_tint(affinity),feedback if not feedback.is_empty() else move.to_upper(),affinity,true)

func present_confirmed_condition(move:String,effect:String,affinity:String,enemy_side:bool,feedback:String):
	var accepted=str({"colonize":"COLONIZED","drowse":"DROWSING","fracture":"FRACTURED","dissolve":"DISSOLVING","disorient":"DISORIENTED","anchor":"ANCHORED"}.get(effect,""))
	if accepted.is_empty() or not feedback.begins_with(accepted):return
	var fx=begin_tactical_effect(move,effect,affinity,enemy_side)
	if is_instance_valid(fx):
		fx.duration=.25 if reduced_scene_motion else .40
		await finish_signature(fx)

func begin_signature(move:String,origin:Vector2,target:Vector2,tint:Color)->Node2D:
	if not SignatureTechnique.TECHNIQUES.has(move):return null
	var fx=SignatureTechnique.new();fx.configure(move,origin,target,tint,reduced_scene_motion);battle_effects.add_child(fx)
	var overlay=add_kinesis_overlay(fx,"moves",move.to_lower().replace(" ","_"),target-origin,112.0)
	if overlay!=null:overlay.modulate.a=.78
	return fx
func finish_signature(fx:Node2D):
	while is_instance_valid(fx) and not fx.settled:await get_tree().process_frame
	clear(fx)
func battle_fx(origin:Vector2,destination:Vector2,tint:Color,anchor=false,visual_id:String="Neutral")->Node2D:
	var fx=Node2D.new();fx.name="AnchorFlight" if anchor else "TechniquePulse";fx.position=origin;battle_effects.add_child(fx)
	var asset=encounter_sprite(fx,"anchor" if anchor else "vfx",visual_id,42 if anchor else 49)
	if asset==null and not anchor and ORC.icon(visual_id)!=null:
		asset=Sprite2D.new();asset.texture=ORC.icon(visual_id);asset.scale=Vector2.ONE*.40;fx.add_child(asset)
	if asset==null:
		var diamond=Polygon2D.new();diamond.polygon=PackedVector2Array([Vector2(0,-7),Vector2(6,0),Vector2(0,7),Vector2(-6,0)]);diamond.color=tint;fx.add_child(diamond)
	var ring=Line2D.new();var points=PackedVector2Array();for j in range(25):points.append(Vector2(cos(float(j)*TAU/24),sin(float(j)*TAU/24))*9)
	ring.points=points;ring.width=1.5;ring.default_color=tint;fx.add_child(ring)
	# A trajectory is purely cosmetic, calculated from committed battle input.
	# The selected physical anchor follows a gravity-like arc; technique arcs
	# and particle trails vary by affinity rather than reusing one linear slide.
	var trail=Line2D.new();trail.name="FlightTrail";trail.width=2.4 if anchor else 3.4;trail.default_color=Color(tint.r,tint.g,tint.b,.65);trail.antialiased=true;trail.z_index=-1;fx.add_child(trail)
	var arc=34.0 if anchor else (17.0 if visual_id in ["Astral","Patterned","Dream","Telekinetic"] else 7.0)
	var path_points:Array[Vector2]=[origin]
	var t=create_tween().set_parallel(true)
	t.tween_method(func(progress:float):
		if not is_instance_valid(fx):return
		var position_now=origin.lerp(destination,progress)+Vector2(0,-sin(progress*PI)*arc)
		if not anchor and not reduced_scene_motion:position_now+=ORC.motion_offset(visual_id,progress)
		fx.position=position_now;path_points.append(position_now)
		if path_points.size()>7:path_points.pop_front()
		var local=PackedVector2Array()
		for q in path_points:local.append(q-position_now)
		trail.points=local
		if is_instance_valid(asset):asset.rotation=progress*TAU*(1.25 if anchor else .55)
		,.0,1.0,.24).set_trans(Tween.TRANS_LINEAR)
	t.tween_property(ring,"scale",Vector2(.65,.65),.24)
	await t.finished
	return fx
func battle_pulse(at:Vector2,tint:Color,caption:String,visual_id:String="Neutral",subdued=false):
	var fx=Node2D.new();fx.position=at;battle_effects.add_child(fx)
	var atlas
	var alternative=coherence_presentation.effect(visual_id,"impact",Vector2.ZERO,76.0,reduced_scene_motion) if subdued else null
	if alternative!=null:
		alternative.set_process(false);alternative.modulate.a=.82;alternative.z_index=-1;fx.add_child(alternative)
	if alternative==null and not ORC.record(visual_id).is_empty():
		var candidate=AffinityImpact.new()
		if candidate.configure(visual_id,reduced_scene_motion):
			atlas=candidate;atlas.modulate.a=.84;atlas.z_index=-1;fx.add_child(atlas)
		else:candidate.free()
	var graphic=encounter_sprite(fx,"vfx",visual_id,86) if atlas==null and alternative==null else null
	if graphic!=null:graphic.scale*=.55;graphic.modulate.a=.9
	var ring=Line2D.new();var points=PackedVector2Array();for j in range(33):points.append(Vector2(cos(float(j)*TAU/32),sin(float(j)*TAU/32))*15)
	ring.points=points;ring.width=2;ring.default_color=tint;fx.add_child(ring)
	var msg=label(caption,Vector2(-86,-28),Vector2(172,18),10,tint);msg.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;fx.add_child(msg)
	var shards=Node2D.new();shards.name="ImpactShards";fx.add_child(shards)
	var t=create_tween().set_parallel(true)
	var count=0 if reduced_scene_motion or atlas!=null or alternative!=null else 10 if visual_id in ["Patterned","Resonance","Astral"] else 7
	if alternative!=null:
		t.tween_method(alternative.seek,0.0,.65,.42)
		t.tween_property(alternative,"modulate:a",0.0,.42)
	if atlas!=null:
		t.tween_method(atlas.set_progress,0.0,1.0,.42)
		t.tween_property(atlas,"modulate:a",0.0,.42)
	for i in range(count):
		var direction=Vector2.from_angle(float(i)*TAU/count+0.27)
		var shard=Polygon2D.new();shard.color=tint;shard.polygon=PackedVector2Array([Vector2(0,-3),Vector2(1.4,0),Vector2(0,3),Vector2(-1.4,0)])
		shard.rotation=direction.angle()+PI/2.0;shard.position=direction*10.0;shards.add_child(shard)
		t.tween_property(shard,"position",direction*(28.0+float(i%3)*7.0),.33).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(shard,"modulate:a",0.0,.33)
	t.tween_property(ring,"scale",Vector2(2.4,2.4),.33);t.tween_property(ring,"modulate",Color(tint.r,tint.g,tint.b,0),.33);t.tween_property(msg,"position",Vector2(-86,-43),.33)
	if graphic!=null:
		t.tween_property(graphic,"scale",graphic.scale*2.1,.42);t.tween_property(graphic,"modulate:a",0.0,.42)
	await t.finished
	fx.queue_free()
func animate_health(meter:ColorRect,health:Label,hp:float,maxhp:float,width:float,suffix=" HP"):
	if not is_instance_valid(meter):return
	var t=create_tween();t.tween_property(meter,"size:x",width*hp/maxf(1,maxhp),.24).set_trans(Tween.TRANS_SINE);await t.finished
	meter.color=Color("#a1c397") if hp/maxf(1,maxhp)>.3 else RED
	if is_instance_valid(health):health.text=str(int(hp))+"/"+str(int(maxhp))+suffix
func present_incoming_action(r:Dictionary,p:Dictionary,ally_before:int,committed_ally:int):
	var incoming_damage=int(r.get("enemy_damage",maxi(0,ally_before-committed_ally-int(r.get("player_condition_damage",0))-int(r.get("player_deferred_damage",0)))))
	if not r.get("bound",false) and (incoming_damage>0 or (r.get("lost",false) and r.get("enemy_action","")=="attack")):
		var enemy_type=str(r.get("enemy_type","Neutral"));play_entity_voice(str(state.g.battle.enemy.id) if state.g.battle!=null else str(enemy_view.get_meta("CreatureArtId","")),voice_technique_event(str(r.get("enemy_move",""))));play_coherence_sound(enemy_type+":charge","technique-"+({"Memetic":"memetic","Patterned":"patterned","Astral":"astral"}.get(enemy_type,"neutral")))
		await affinity_charge_cue(enemy_view.position+enemy_view.size*.5,enemy_type)
		var signature=begin_signature(str(r.get("enemy_move","")),enemy_view.position+enemy_view.size*.5,ally_view.position+ally_view.size*.5,affinity_tint(enemy_type))
		await actor_gesture(enemy_view,"strike",-1.0)
		if signature!=null:await finish_signature(signature)
		else:
			var impact=await battle_fx(enemy_view.position+enemy_view.size*.5,ally_view.position+ally_view.size*.5,affinity_tint(enemy_type),false,enemy_type);clear(impact)
		play_coherence_sound(enemy_type+":impact","field-impact");play_entity_voice(str(p.id),"impact_heavy" if incoming_damage>=maxi(10,int(p.maxHp*.25)) else "impact_light");ally_view.modulate=Color("#ffbfb4");await actor_gesture(ally_view,"recoil",-1.0);await battle_pulse(ally_view.position+ally_view.size*.5,Color("#f9b3a1"),"FIELD RECOVERY" if r.get("lost",false) else "-"+str(incoming_damage)+" HP",enemy_type);ally_view.modulate=Color.WHITE
		await animate_health(battle_ally_hp,battle_ally_health,0 if r.get("lost",false) and int(r.get("player_condition_damage",0))==0 and int(r.get("player_deferred_damage",0))==0 else committed_ally if r.get("enemy_first",false) else mini(int(p.maxHp),committed_ally+int(r.get("player_condition_damage",0))+int(r.get("player_deferred_damage",0))),p.maxHp,197)
func enemy_condition_effect(feedback:String)->String:
	var conditions={"colonize":"COLONIZED","drowse":"DROWSING","fracture":"FRACTURED","dissolve":"DISSOLVING","disorient":"DISORIENTED","anchor":"ANCHORED"}
	for ef in conditions:
		var caption=conditions[ef]
		if feedback.begins_with(caption):return ef
	return ""
func present_initiative_first(r:Dictionary,p:Dictionary,ally_before:int):
	await battle_pulse(enemy_view.position+enemy_view.size*.5,GOLD,"FASTER RESPONSE","Neutral")
	await present_incoming_action(r,p,ally_before,int(r.ally_hp_after_enemy))
	if r.get("enemy_missed",false):
		play_entity_voice(str(enemy_view.get_meta("CreatureArtId","")),voice_technique_event(str(r.get("enemy_move",""))))
		await actor_gesture(enemy_view,"strike",-1.0)
		await battle_pulse(ally_view.position+ally_view.size*.5,Color("#c7c8c4"),"MISSED","Neutral")
	if r.get("enemy_action","")=="drowsing":
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#b6a7e3"),"DROWSING · ACTION SKIPPED","Dream")
	if r.get("enemy_action","")=="defer":
		await present_tactical_move(str(r.get("enemy_move","")),"deferred_hit",str(r.get("enemy_type","Temporal")),true,str(r.get("enemy_tactical_feedback","")))
	elif r.get("enemy_action","")=="attack" and not str(r.get("enemy_tactical_feedback","")).is_empty():
		await present_confirmed_condition(str(r.get("enemy_move","")),enemy_condition_effect(str(r.enemy_tactical_feedback)),str(r.get("enemy_type","Neutral")),true,str(r.enemy_tactical_feedback))
		await battle_pulse(ally_view.position+ally_view.size*.5,Color("#e6c98d"),str(r.enemy_tactical_feedback),str(r.get("enemy_type","Neutral")))
	if not str(r.get("enemy_stage_feedback","")).is_empty():
		var stage_actor=enemy_view if r.get("enemy_stage_target","")=="enemy" else ally_view
		await battle_pulse(stage_actor.position+stage_actor.size*.5,Color("#d5c2a1"),str(r.enemy_stage_feedback),str(r.get("enemy_type","Neutral")))
func battle_use(kind:String,arg:String,roll:float=-1.0):
	if state.g.battle==null or battle_animating:return
	var b=state.g.battle;var e=b.enemy;var p=state.g.party[int(state.g.active)]
	if kind=="switch" and int(arg)>=0 and int(arg)<state.g.party.size():p=state.g.party[int(arg)]
	var enemy_before=int(e.hp);var ally_before=int(p.hp);var enemy_id=str(e.id)
	var committed_detail=state.move_details(arg) if kind=="move" and state.data.moves.has(arg) else {}
	var committed_forecast=battle_affinity_forecast(committed_detail) if not committed_detail.is_empty() else {}
	# Lock before the single mechanical resolution; animations never roll or
	# spend anything. Capture the committed result for its presentation.
	battle_animating=true
	enemy_view.scale=Vector2.ONE;ally_view.scale=Vector2.ONE
	set_creature_drive(enemy_view,0.0,-1.0);set_creature_drive(ally_view,0.0,1.0)
	for node in battle_layer.find_children("*","Button",true,false):node.disabled=true
	var r=state.action(kind,arg,roll)
	if not r.get("ok",false):
		battle_animating=false;build_battle();return
	if b.kind=="morrowcall":
		if r.get("phase_shift",false):play_action_effect("morrowcall-polyphonic-swell")
		elif r.get("enemy_tactical_feedback","")=="PREDICTION BROKEN":play_action_effect("morrowcall-broken-consensus")
		elif r.get("won",false):play_action_effect("morrowcall-exhaustion")
		else:play_action_effect(["morrowcall-plosive","morrowcall-ensemble-answer","morrowcall-consensus-strike"][int(b.phase)-1])
	var committed_enemy=int(r.get("enemy_hp_after_player",e.hp));var committed_ally=int(r.get("player_hp_after_round",p.hp))
	state.save_case()
	if r.get("enemy_first",false):
		await present_initiative_first(r,p,ally_before)
		ally_before=int(r.ally_hp_after_enemy);enemy_before=int(r.enemy_hp_after_enemy)
	if r.get("player_action_cancelled",false):
		await battle_pulse(ally_view.position+ally_view.size*.5,Color("#f9b3a1"),"ACTION CANCELLED · NO PP SPENT","Neutral")
	elif kind=="bind":
		# This is an instrument deployment, not a capture projectile. The anchor
		# rises into the between-space, opens a directed alignment field, and
		# remains visible as the relationship settles. Result was committed once.
		var instrument=Node2D.new();instrument.name="BindingInstrument";instrument.position=Vector2(238,127);battle_effects.add_child(instrument)
		var hardware=encounter_sprite(instrument,"anchor",arg,55)
		if hardware==null:
			var mark=Polygon2D.new();mark.polygon=PackedVector2Array([Vector2(0,-12),Vector2(9,0),Vector2(0,12),Vector2(-9,0)]);mark.color=Color("#a5c4b3");instrument.add_child(mark)
		var phase_label=label("ANCHOR DEPLOYMENT",Vector2(-88,-39),Vector2(176,14),10,GOLD);phase_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;instrument.add_child(phase_label)
		var unfold=instrument.create_tween().set_parallel(true);unfold.tween_property(instrument,"scale",Vector2.ONE,.23).from(Vector2(.18,.18)).set_trans(Tween.TRANS_BACK);unfold.tween_property(instrument,"modulate:a",1.0,.24).from(.15)
		if not reduced_scene_motion:await actor_gesture(ally_view,"focus",1.0)
		else:await get_tree().process_frame
		var phenotype=str(state.data.entities[enemy_id].affinities[0]);phase_label.text="ALIGN / "+phenotype.to_upper()
		var seal=BindingField.new();seal.configure(arg,phenotype,reduced_scene_motion);seal.position=enemy_view.position+enemy_view.size*.5;battle_effects.add_child(seal)
		var tether=Line2D.new();tether.name="ResonanceTether";tether.default_color=Color("#8ad8c196");tether.width=1.5;tether.antialiased=true;tether.points=PackedVector2Array([Vector2.ZERO,seal.position-instrument.position]);instrument.add_child(tether)
		play_binding_feedback("bind-field")
		var original=enemy_view.modulate
		var scan=create_tween();scan.tween_property(enemy_view,"modulate",Color("#b3eadb"),.50 if not reduced_scene_motion else .12).from(original);await scan.finished
		var accepted=bool(r.get("bound",false))
		if not reduced_scene_motion:
			var side="front";var art_id=str(enemy_view.get_meta("CreatureArtId",""))
			if (REGIONAL_ARTICULATION.has(art_id) or kinesis_motion.has_motion(art_id,side,"bind_reaction")) and (accepted or art_id not in ["AWE-061","AWE-062","AWE-024","AWE-101"]):await actor_gesture(enemy_view,"bind_reaction",-1.0)
		phase_label.text="RELATIONSHIP ESTABLISHED" if accepted else "FIELD UNSTABLE";seal.resolve_success(accepted)
		play_binding_feedback("bind-accepted" if accepted else "bind-rejected")
		play_entity_voice(enemy_id,"bind_success" if accepted else "bind_reject")
		if accepted:
			if available_music.has("acquire"):play_one_shot("acquire")
			# Identity is retained rather than shrinking into an imitation capsule.
			# Transform the visual projection into a stable registration field.
			var register=create_tween().set_parallel(true);register.tween_property(enemy_view,"modulate",Color("#d0f2df"),.23);register.tween_property(instrument,"modulate",Color("#d9e4d0"),.23);await register.finished
			await get_tree().create_timer(.24 if not reduced_scene_motion else .05).timeout
		else:
			enemy_view.modulate=original
			if not reduced_scene_motion:await actor_gesture(enemy_view,"recoil",1.0)
			await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#f4a295"),"ALIGNMENT REJECTED","Entropy")
		clear(seal);clear(instrument)

	elif kind=="move" and r.get("player_missed",false):
		play_entity_voice(str(p.id),voice_technique_event(arg))
		await actor_gesture(ally_view,"strike",1.0)
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#c7c8c4"),"MISSED","Neutral")
	elif kind=="move" and r.get("player_action_skipped",false):
		await battle_pulse(ally_view.position+ally_view.size*.5,Color("#b6a7e3"),"DROWSING · ACTION SKIPPED","Dream")
	elif kind=="move":
		var visual=state.data.moves.get(arg,{})
		if int(visual.get("power",0))>0:
			var tint=affinity_tint(str(visual.get("type","Neutral")))
			var player_type=str(visual.get("type","Neutral"))
			play_entity_voice(str(p.id),voice_technique_event(arg))
			play_coherence_sound(player_type+":charge","technique-"+({"Memetic":"memetic","Patterned":"patterned","Astral":"astral"}.get(player_type,"neutral")))
			await affinity_charge_cue(ally_view.position+ally_view.size*.5,player_type)
			var deferred=str(committed_detail.get("effect",""))=="deferred_hit"
			var signature=begin_tactical_effect(arg,"deferred_hit",player_type,false) if deferred else begin_signature(arg,ally_view.position+ally_view.size*.5,enemy_view.position+enemy_view.size*.5,tint)
			await actor_gesture(ally_view,"strike",1.0)
			if signature!=null:await finish_signature(signature)
			else:
				var hit=await battle_fx(ally_view.position+ally_view.size*.5,enemy_view.position+enemy_view.size*.5,tint,false,str(visual.get("type","Neutral")));clear(hit)
			if committed_enemy<enemy_before:
				play_coherence_sound(player_type+":impact","field-impact")
				play_entity_voice(enemy_id,"impact_heavy" if enemy_before-committed_enemy>=maxi(10,int(e.maxHp*.25)) else "impact_light")
				enemy_view.modulate=Color("#ffc7a8");await actor_gesture(enemy_view,"recoil",1.0);await battle_pulse(enemy_view.position+enemy_view.size*.5,tint,"-"+str(enemy_before-committed_enemy)+" HP"+(" · "+str(committed_forecast.short) if committed_forecast.get("status","") in ["effective","resisted"] else ""),str(visual.get("type","Neutral")),committed_forecast.get("status","")=="resisted");enemy_view.modulate=Color.WHITE
				await animate_health(battle_enemy_hp,battle_enemy_health,committed_enemy,e.maxHp,198)
		else:
			var property=str(committed_detail.get("effect",visual.get("effect","")))
			var effect_art=str(committed_detail.get("type","Neutral"))
			if effect_art=="Procedure":effect_art={"observe":"Memetic","sync":"Resonance","field":"Broadcast","guard":"Altered"}.get(property,"Neutral")
			play_entity_voice(str(p.id),voice_technique_event(arg))
			await present_tactical_move(arg,property,effect_art,false,str(r.get("tactical_feedback","MARK ESTABLISHED" if property=="mark" else "")))
	elif kind=="last_call":
		await actor_gesture(ally_view,"focus",1.0);await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#b5e7da"),"VOICE RELEASED","Broadcast")
	elif kind=="calibrate":
		play_action_effect("field-scan");await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#b9e9cd"),"LESSON COMPLETE","Resonance")
	elif kind=="carrier" and arg=="isolate":
		play_action_effect("field-scan")
		await actor_gesture(ally_view,"focus",1.0)
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#d2e3cd"),"CARRIER ISOLATED","Broadcast")
	elif kind=="carrier":
		await actor_gesture(ally_view,"focus",1.0)
		var carrier_field=battle_layer.get_node_or_null("CarrierPreservationField")
		if is_instance_valid(carrier_field):
			if reduced_scene_motion:carrier_field.separate(1.0)
			else:
				var unravel=create_tween();unravel.tween_method(carrier_field.separate,0.0,1.0,.95).set_trans(Tween.TRANS_SINE);await unravel.finished
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#d2e3cd"),"SIGNAL SEPARATED","Broadcast")
		var fade=create_tween();fade.tween_property(enemy_view,"modulate:a",0.0,.65);await fade.finished
	elif kind=="item":
		var healed=int(r.get("item_healed",0));play_action_effect("field-recover")
		await battle_pulse(ally_view.position+ally_view.size*.5,Color("#a4dfbc"),str(r.get("item_name","SUPPLY")).to_upper(),"Resonance")
		if healed>0:
			ally_before+=healed
			await animate_health(battle_ally_hp,battle_ally_health,ally_before,p.maxHp,197)
	elif kind=="switch":
		ally_view.texture=battle_actor_texture(p.id+"-back");configure_creature_pose(ally_view,str(p.id))
		if is_instance_valid(battle_ally_hp):battle_ally_hp.size.x=197*ally_before/maxf(1,p.maxHp)
		if is_instance_valid(battle_ally_health):battle_ally_health.text=str(ally_before)+"/"+str(int(p.maxHp))+" HP"
		await battle_pulse(ally_view.position+ally_view.size*.5,Color("#b5e8cf"),"PARTNER SWITCH")
	if int(r.get("player_healed",0))>0:
		ally_before=int(r.player_hp_after_player)
		await battle_pulse(ally_view.position+ally_view.size*.5,Color("#a4dfbc"),"+"+str(r.player_healed)+" HP","Mold")
		await animate_health(battle_ally_hp,battle_ally_health,ally_before,p.maxHp,197)
	if int(r.get("player_recoil",0))>0:
		ally_before=int(r.player_hp_after_player)
		await battle_pulse(ally_view.position+ally_view.size*.5,Color("#f9b3a1"),"STRAIN · -"+str(r.player_recoil)+" HP","Neutral")
		await animate_health(battle_ally_hp,battle_ally_health,ally_before,p.maxHp,197)
	if not r.get("enemy_first",false):
		await present_incoming_action(r,p,ally_before,committed_ally)
	if int(r.get("enemy_recoil",0))>0:
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#f9b3a1"),"STRAIN · -"+str(r.enemy_recoil)+" HP","Neutral")
		await animate_health(battle_enemy_hp,battle_enemy_health,maxi(0,committed_enemy-int(r.enemy_recoil)),e.maxHp,198)
	if not str(r.get("tactical_feedback","")).is_empty() and (kind!="move" or int(committed_detail.get("power",0))>0):
		var applied_effect=str(committed_detail.get("effect",""))
		await present_confirmed_condition(arg,applied_effect,str(committed_detail.get("type","Neutral")),false,str(r.tactical_feedback))
		await battle_pulse(support_center(applied_effect,false),Color("#e6c98d"),str(r.tactical_feedback),str(committed_detail.get("type","Neutral")))
	if not str(r.get("stage_feedback","")).is_empty():
		var stage_actor=ally_view if r.get("stage_target","")=="ally" else enemy_view
		await battle_pulse(stage_actor.position+stage_actor.size*.5,Color("#d5c2a1"),str(r.stage_feedback),str(state.data.moves.get(arg,{}).get("type","Neutral")))
	if not r.get("enemy_first",false) and not str(r.get("enemy_stage_feedback","")).is_empty():
		var stage_actor=enemy_view if r.get("enemy_stage_target","")=="enemy" else ally_view
		await battle_pulse(stage_actor.position+stage_actor.size*.5,Color("#d5c2a1"),str(r.enemy_stage_feedback),str(r.get("enemy_type","Neutral")))
	if r.get("enemy_action","")=="interrupted":
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#e6c98d"),str(r.get("enemy_tactical_feedback","CHARGE INTERRUPTED")),"Memetic" if r.has("enemy_tactical_feedback") else "Telekinetic")
	if r.get("enemy_action","")=="support":
		var enemy_technique=str(r.get("enemy_move",""))
		var enemy_property=State.Rules.technique_effect(b,enemy_technique,state.data.moves.get(enemy_technique,{}))
		play_entity_voice(enemy_id,voice_technique_event(enemy_technique))
		await present_tactical_move(enemy_technique,enemy_property,str(r.get("enemy_type","Neutral")),true,str(r.get("enemy_tactical_feedback",""))+" · "+enemy_technique.to_upper())
	if not r.get("enemy_first",false):
		if r.get("enemy_action","")=="defer":
			await present_tactical_move(str(r.get("enemy_move","")),"deferred_hit",str(r.get("enemy_type","Temporal")),true,str(r.get("enemy_tactical_feedback","")))
		elif r.get("enemy_action","")=="attack" and not str(r.get("enemy_tactical_feedback","")).is_empty():
			await present_confirmed_condition(str(r.get("enemy_move","")),enemy_condition_effect(str(r.enemy_tactical_feedback)),str(r.get("enemy_type","Neutral")),true,str(r.enemy_tactical_feedback))
			await battle_pulse(ally_view.position+ally_view.size*.5,Color("#e6c98d"),str(r.enemy_tactical_feedback),str(r.get("enemy_type","Neutral")))
	if not r.get("enemy_first",false) and r.get("enemy_missed",false):
		play_entity_voice(enemy_id,voice_technique_event(str(r.get("enemy_move",""))))
		await actor_gesture(enemy_view,"strike",-1.0)
		await battle_pulse(ally_view.position+ally_view.size*.5,Color("#c7c8c4"),"MISSED","Neutral")
	if not r.get("enemy_first",false) and r.get("enemy_action","")=="drowsing":
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#b6a7e3"),"DROWSING · ACTION SKIPPED","Dream")
	if int(r.get("player_condition_damage",0))>0:
		await battle_pulse(ally_view.position+ally_view.size*.5,Color("#a2bd80"),str(r.get("player_condition_kind","colonized")).to_upper()+" · -"+str(r.player_condition_damage)+" HP","Entropy" if r.get("player_condition_kind","")=="dissolving" else "Mold")
		await animate_health(battle_ally_hp,battle_ally_health,mini(int(p.maxHp),committed_ally+int(r.get("player_deferred_damage",0))),p.maxHp,197)
	if int(r.get("enemy_condition_damage",0))>0:
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#a2bd80"),str(r.get("enemy_condition_kind","colonized")).to_upper()+" · -"+str(r.enemy_condition_damage)+" HP","Entropy" if r.get("enemy_condition_kind","")=="dissolving" else "Mold")
		await animate_health(battle_enemy_hp,battle_enemy_health,mini(int(e.maxHp),int(r.get("enemy_hp_after_round",e.hp))+int(r.get("enemy_deferred_damage",0))),e.maxHp,198)
	if int(r.get("player_deferred_damage",0))>0:
		await battle_pulse(ally_view.position+ally_view.size*.5,Color("#aabeec"),"DEFERRED IMPACT · -"+str(r.player_deferred_damage)+" HP","Temporal")
		await animate_health(battle_ally_hp,battle_ally_health,committed_ally,p.maxHp,197)
	if int(r.get("enemy_deferred_damage",0))>0:
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#aabeec"),"DEFERRED IMPACT · -"+str(r.enemy_deferred_damage)+" HP","Temporal")
		await animate_health(battle_enemy_hp,battle_enemy_health,int(r.get("enemy_hp_after_round",e.hp)),e.maxHp,198)
	if r.get("opponent_changed",false):
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#a9d7cf"),"PARTNER WITHDRAWN","Resonance")
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#a9d7cf"),"NEW PARTNER INCOMING","Resonance")
	if r.get("phase_shift",false):
		var title=str(r.get("phase_label","CARRIER INVERSION"))
		var affinity=str(r.get("phase_affinity","Memetic"))
		if r.get("reborn",false) and state.g.battle!=null:
			# The real committed phase controls the actual art, arena, header,
			# level and health. Preserve the running boss composition.
			var committed=state.g.battle
			var key_before=music_key
			if not reduced_scene_motion and is_instance_valid(music) and not muted:
				music.create_tween().tween_property(music,"volume_db",music_volume_db-5.0,.24)
			play_coherence_sound(affinity+":charge","field-impact",false)
			if committed.kind=="morrowcall":
				coherence_cue(battle_effects,["listener","choir","reply"][clampi(int(committed.phase)-1,0,2)],enemy_view.position+enemy_view.size*.5,1.1,115.0,.7)
			if committed.kind=="occupant":
				var field_view=battle_layer.get_node_or_null("LocationBattlefield") as TextureRect
				if is_instance_valid(field_view):
					var next_art=texture("occupant/arena-extension") if int(committed.phase)==2 else load("res://assets/cinematic/illustrations/alder-orchard.webp")
					if reduced_scene_motion:field_view.texture=next_art
					else:
						var after=field_view.duplicate() as TextureRect;after.name="OccupantArenaTransition";after.texture=next_art;after.modulate.a=0.0;battle_layer.add_child(after);battle_layer.move_child(after,1)
						var dissolve=after.create_tween();dissolve.tween_property(after,"modulate:a",1.0,.75)
						await dissolve.finished
						field_view.texture=next_art;after.queue_free()
			if committed.kind=="morrowcall":
				await PhasePerformance.perform_morrowcall(battle_layer,enemy_view,boss_phase_texture(committed),int(committed.phase),reduced_scene_motion)
			else:await PhasePerformance.perform(battle_layer,enemy_view,boss_phase_texture(committed),str(committed.kind),reduced_scene_motion)
			configure_creature_pose(enemy_view,str(committed.enemy.id))
			if committed.kind=="morrowcall":
				enemy_view.set_meta("MorrowPhase",int(committed.phase));refresh_music()
			var environment=battle_layer.get_node_or_null("BossArenaPresence")
			if is_instance_valid(environment):environment.set_phase(int(committed.phase))
			var carrier=battle_layer.get_node_or_null("CarrierPreservationField")
			if is_instance_valid(carrier):carrier.phase=int(committed.phase);carrier.queue_redraw()
			var heading=battle_layer.get_node_or_null("EncounterHeader") as Label
			if is_instance_valid(heading):heading.text="MORROWCALL / "+str(committed.phase)+"/3 · "+State.Morrow.PHASE_NAMES[int(committed.phase)-1] if committed.kind=="morrowcall" else "THE OCCUPANT / "+str(committed.phase)+"/3 · "+State.Occupant.PHASE_NAMES[int(committed.phase)-1] if committed.kind=="occupant" else State.Bosses.header(committed)
			var enemy_heading=battle_layer.get_node_or_null("EnemyHeading") as Label
			if is_instance_valid(enemy_heading):enemy_heading.text=data_name(committed.enemy.id).to_upper()+" · LV "+str(int(committed.enemy.level))
			if is_instance_valid(music) and music_key==key_before:
				if muted:music.volume_db=-80.0
				else:music.create_tween().tween_property(music,"volume_db",music_volume_db,.42)
			play_coherence_sound(affinity+":impact","field-impact",false)
			await animate_health(battle_enemy_hp,battle_enemy_health,float(r.phase_hp),float(r.phase_max_hp),197)
			await battle_pulse(enemy_view.position+enemy_view.size*.5,affinity_tint(affinity),title,affinity,true)
		else:
			# An evidence-led separation preserves its own phase and outcome.
			if enemy_view.get_meta("CarrierVariant",false):set_carrier_pose("inversion")
			var carrier=battle_layer.get_node_or_null("CarrierPreservationField")
			if is_instance_valid(carrier):carrier.phase=2;carrier.queue_redraw()
			await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#e5a46b"),title,affinity)

	if r.get("enemy_action","")=="settle":await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#b5e8cf"),"PREDICTION BROKEN" if r.get("enemy_tactical_feedback","")=="PREDICTION BROKEN" else "PROTOCOL RESPONSE","Resonance")
	if r.get("enemy_action","")=="ward":await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#c6d7a9"),"WARD ESTABLISHED","Patterned")
	if r.get("enemy_action","")=="ward_blocked" and not r.get("boss_opening",false):await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#e0b0a0"),"WARD PREVENTED","Entropy")
	if r.get("enemy_action","") in ["reframe","reconnect"] and not r.get("false_departure",false):await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#efb37f"),"OUTLINE SHIFTED" if r.enemy_action=="reframe" else "ROOTS RECONNECTED","Patterned" if r.enemy_action=="reframe" else "Mold")
	if r.get("false_departure",false):await battle_pulse(ally_view.position+ally_view.size*.5,Color("#efb37f"),"FALSE DEPARTURE · FEAR","Dream")
	if r.get("enemy_action","") in ["reframe_blocked","reconnect_blocked"] and not r.get("boss_opening",false):await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#b5e8cf"),"READING PRESERVED","Resonance")
	if r.get("recovery_attempt",false) and int(r.get("enemy_healed",0))==0 and not r.get("boss_opening",false):await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#e0b0a0"),"RECONSTRUCTION BLOCKED","Entropy")
	if r.get("boss_opening",false):await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#e6d2a1"),"OPENING EXPOSED · +65%","Resonance")
	if r.get("enemy_healed",0)>0 and state.g.battle!=null:
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#b7e3ba"),"+"+str(r.enemy_healed)+" HP","Mold")
		await animate_health(battle_enemy_hp,battle_enemy_health,state.g.battle.enemy.hp,state.g.battle.enemy.maxHp,198)
	if state.g.battle!=null and state.g.battle.charging:await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#ffd6a0"),"GATHER RESONANCE","Resonance")
	if enemy_view.get_meta("CarrierVariant",false) and state.g.battle==null and r.get("won",false):
		enemy_view.modulate=Color.WHITE
		set_carrier_pose("quiet")
		var carrier_visual=battle_layer.get_node_or_null("CarrierPreservationField")
		if is_instance_valid(carrier_visual):carrier_visual.separate(1.0)
		await battle_pulse(enemy_view.position+enemy_view.size*.5,Color("#b9ddca"),"QUIET INTERVAL","Broadcast")
	battle_animating=false;battle_menu_mode="commands"
	if state.g.battle==null:
		if r.get("won",false) and not r.get("bound",false):play_entity_voice(str(p.id),"victory")
		elif r.get("lost",false):play_entity_voice(str(p.id),"defeat")
		if not reduced_scene_motion and r.get("won",false) and not r.get("bound",false):
			if str(b.kind)=="morrowcall" or REGIONAL_ARTICULATION.has(str(enemy_view.get_meta("CreatureArtId",""))) or kinesis_motion.has_motion(str(enemy_view.get_meta("CreatureArtId","")),"front","collapse"):await actor_gesture(enemy_view,"collapse",1.0)
			if REGIONAL_ARTICULATION.has(str(ally_view.get_meta("CreatureArtId",""))) or kinesis_motion.has_motion(str(ally_view.get_meta("CreatureArtId","")),"back","victory"):await actor_gesture(ally_view,"victory",1.0)
		elif not reduced_scene_motion and r.get("lost",false) and (REGIONAL_ARTICULATION.has(str(ally_view.get_meta("CreatureArtId",""))) or kinesis_motion.has_motion(str(ally_view.get_meta("CreatureArtId","")),"back","collapse")):await actor_gesture(ally_view,"collapse",-1.0)
		finish_battle(r,enemy_id,kind)
		if r.get("won",false) and not r.get("bound",false):play_one_shot("victory")
	else:build_battle()
func present_phantaxis_withdrawal():
	if not is_instance_valid(world) or state.g.map!="astral_tribunal" or state.g.liminalChapter.guardian==null:return
	var objects=world.get_node("Objects")
	var original=objects.get_node_or_null("Point_tribunal-guardian") as Sprite2D
	if original==null:return
	original.hide()
	var marker=objects.get_node_or_null("Marker_tribunal-guardian")
	if marker:marker.hide()
	# There is no repeatable enemy after the native result. The temporary actor
	# has no point metadata, collision, interaction or durable authority.
	if reduced_scene_motion or DisplayServer.get_name()=="headless":return
	if objects.has_node("PhantaxisWithdrawal"):return
	var departing=Sprite2D.new()
	departing.name="PhantaxisWithdrawal"
	departing.set_script(preload("res://scripts/PhantaxisRig.gd"))
	departing.texture=original.texture;departing.position=original.position;departing.scale=original.scale;departing.offset=original.offset
	departing.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	objects.add_child(departing)
	busy=true;modal=true;queue.clear();wanted_point={}
	var motion=departing.animate_withdrawal(1.60)
	await motion.finished
	if is_instance_valid(departing):departing.queue_free()
	busy=false;modal=false
# Native victory has already been committed: quiet the actual field
# manifestation and then frame the actual newly available warning terminal.
# This presentation never runs on reload, retreat or a lost encounter.
func present_morrowcall_aftermath():
	if state.g.map!="relay_gorge" or state.g.deadAirChapter.relay.phase!="resolved" or state.g.battle!=null or not is_instance_valid(world):return
	if reduced_scene_motion or DisplayServer.get_name()=="headless":return
	var owner=world
	var actor=owner.get_node_or_null("Objects/Point_chapter2-relay-morrowcall") as Sprite2D
	var route=owner.get_node_or_null("Objects/Point_chapter2-relay-route") as Sprite2D
	if not is_instance_valid(actor) or actor.texture==null or not is_instance_valid(route) or not route.visible or not is_instance_valid(camera):return
	var prior_zoom=camera.zoom;var prior_position=camera.position
	var hud_was=hud.visible if is_instance_valid(hud) else true
	var art=actor.texture;var art_scale=actor.scale;var art_offset=actor.offset;var art_region=actor.region_enabled;var art_modulate=actor.modulate
	busy=true;modal=true;queue.clear();wanted_point={};buffered_step=Vector2i.ZERO
	if is_instance_valid(hud):hud.hide()
	var hidden=[]
	for n in owner.get_node("Objects").get_children():
		if n is Label and n.has_meta("portal_label") and n.visible:n.hide();hidden.append(n)
	var visual=preload("res://scripts/MorrowcallVisual.gd").new()
	actor.show()
	morrow_aftermath_stage="collapse"
	var focus=create_tween().set_parallel(true)
	focus.tween_property(camera,"zoom",prior_zoom*1.16,.50).set_trans(Tween.TRANS_SINE)
	focus.tween_property(camera,"position",field_camera_target(actor.position+Vector2(0,5)),.50).set_trans(Tween.TRANS_SINE)
	await focus.finished
	if owner!=world or not is_instance_valid(actor):morrow_aftermath_stage="";busy=false;modal=false;return
	var fall=actor.create_tween()
	fall.tween_method(func(t:float):
		if not is_instance_valid(actor):return
		var frame=visual.frame(3,"collapse",t,false)
		if frame!=null:
			var ratio=float(art.get_height())/maxf(1.0,float(frame.get_height()))
			actor.texture=frame;actor.region_enabled=false;actor.scale=art_scale*ratio;actor.offset=art_offset/ratio
		actor.modulate.a=art_modulate.a*(1.0-smoothstep(.55,1.0,t))
		,0.0,.999,1.15)
	await fall.finished
	if owner!=world or not is_instance_valid(actor):morrow_aftermath_stage="";busy=false;modal=false;return
	actor.hide();actor.texture=art;actor.scale=art_scale;actor.offset=art_offset;actor.region_enabled=art_region;actor.modulate=art_modulate
	morrow_aftermath_stage="warning_terminal"
	var pan=create_tween().set_parallel(true)
	pan.tween_property(camera,"position",field_camera_target(route.position-Vector2(0,8)),.86).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pan.tween_property(camera,"zoom",prior_zoom*1.10,.86).set_trans(Tween.TRANS_SINE)
	await pan.finished
	await get_tree().create_timer(.72).timeout
	if owner!=world:morrow_aftermath_stage="";busy=false;modal=false;return
	var back=create_tween().set_parallel(true)
	back.tween_property(camera,"position",prior_position,.56).set_trans(Tween.TRANS_SINE)
	back.tween_property(camera,"zoom",prior_zoom,.56).set_trans(Tween.TRANS_SINE)
	await back.finished
	if owner==world:
		camera.zoom=prior_zoom;camera.position=prior_position
		for n in hidden:
			if is_instance_valid(n):n.show()
		if is_instance_valid(hud):hud.visible=hud_was
		project_chapter2(owner.get_node("Objects"))
	morrow_aftermath_stage="";busy=false;modal=false
func finish_battle(result:Dictionary={},enemy_id:String="",kind:String=""):
	clear(battle_layer);battle_layer=null;battle_controls=null;kinesis_motion.reset();morrow_visual.reset();modal=false;if shown_map!=state.g.map:load_map()
	# Show the committed field outcome immediately, even behind the result sheet.
	if is_instance_valid(world):
		var objects=world.get_node("Objects")
		refresh_habitat(objects);refresh_authored_population(objects)
		if state.g.map in State.DeadAirChapter.MAPS:
			project_chapter2(objects)
			var loops=world.get_node_or_null("CoherenceFieldLoops")
			if loops:loops.refresh()
	if enemy_id=="AWE-110" and state.g.liminalChapter.guardian!=null and state.g.map=="astral_tribunal":
		await present_phantaxis_withdrawal()
	set_partner();refresh_music();refresh_ambience()
	if enemy_id==State.Morrow.ID and result.get("won",false):
		await present_morrowcall_aftermath()
	var title="THE HOME RELEASED" if enemy_id==State.Occupant.ID and result.get("won",false) else "THE CONSENSUS BROKEN" if enemy_id==State.Morrow.ID and result.get("won",false) else "ANGLE STABILIZED" if result.get("guardian_stabilized",false) else "VOICE RELEASED" if result.get("last_call_release",false) else "CALIBRATION COMPLETE" if result.get("training_calibrated",false) else "FIELD PRACTICE COMPLETE" if not str(result.get("trainer_trial_completed","")).is_empty() else "EVALUATION COMPLETE" if result.get("evaluation_completed",false) else "CARRIER SEPARATED" if result.get("evidence_resolution",false) else "RESONANCE ESTABLISHED" if result.get("bound",false) else "INCIDENT RESOLVED" if result.get("won",false) else "FIELD RECOVERY" if result.get("lost",false) else "WITHDRAWAL" if kind=="retreat" else "PROCEDURE"
	if result.get("bound",false) and not enemy_id.is_empty():show_containment_report(enemy_id,result)
	else:
		var report=state.last_message
		if result.get("won",false) and result.get("growth_records",[]).is_empty():
			report+="\n+"+str(result.get("xp",0))+" XP  /  +"+str(result.get("credits",0))+" CR"
			if result.get("level_after",0)>result.get("level_before",0):report+="  /  LEVEL "+str(result.level_after)
			if not result.get("learned",[]).is_empty():report+="\nNew technique: "+", ".join(result.learned)
			var shared: Array=result.get("team_xp",[])
			if not shared.is_empty():report+="\nTeam XP: "+", ".join(shared.map(func(a):return str(a.name)+" +"+str(a.xp)))
		var options=[["CONTINUE",close_panel]]
		if result.get("training_calibrated",false):
			var lead=state.g.party[0]
			if lead.hp<lead.maxHp:report+="\n"+data_name(str(lead.id))+" has "+str(int(lead.hp))+"/"+str(int(lead.maxHp))+" HP. The left recovery station restores HP and PP."
			report+="\nRhea is at the right evaluation station. Review your techniques or the handbook before the match."
			options.append(["PARTNER PROFILE",func():show_partner_details(int(state.g.active),false)])
			options.append(["FIELD HANDBOOK",show_tactical_manual])
		if state.g.map=="thirteen" and state.flag("boss") and enemy_id=="AWE-064" and result.get("won",false):
			options=[["CONTINUE",func():
				show_pages([{"speaker":"FIELD RECORD","role":"","text":"The radio falls silent. The room remains intact; every doorway stays open."},{"speaker":"NOOR","role":"occupant","pose":"talk","sceneAction":"noor_first","text":"It stopped. I can hear Cal breathing, not the recording."},{"speaker":"AGENT RHEA","role":"rhea","pose":"talk","expression":"relieved","sceneAction":"rhea_anchor","text":"We stopped the carrier, not the room. Speak to the guests at the Room Anchor before we leave."}],close_panel)]]
		if state.g.map in ["astral","astral_tribunal"] and enemy_id=="AWE-110" and result.get("won",false) and state.g.liminalChapter.guardian!=null:
			options=[[ "CONTINUE",func():show_pages([{"speaker":"VALE / COMMS","role":"vale","expression":"excited","vitalityBeat":"delight","text":"Oh! It withdrew, but both positions are still here! We didn't have to erase either one to keep the route. That means June's destination may still be recorded in the Heart."},{"speaker":"RHEA / COMMS","role":"rhea","expression":"concern","text":"Go north. Whatever you find, bring it home with you. June needs a way out, not another theory."}],close_panel)]]
		if enemy_id==State.Morrow.ID and result.get("won",false):
			options=[["CONTINUE",func():show_pages([{"speaker":"VALE / COMMS","role":"vale","expression":"relieved","vitalityBeat":"realization","text":"The voice has stopped. Remember the chamber: it made a prediction, you changed the response, and the corridor changed. We have evidence that tomorrow isn't an order."},{"speaker":"RHEA / COMMS","role":"rhea","expression":"concern","text":"We won, but the people down the hill still need to know when to leave. This is the part we do for them. Let's preserve the warning or give them a safe replacement."}],close_panel)]]
		if state.g.map=="dark_platform" and state.flag("darkFiled") and result.get("won",false):options=[["CONTINUE",func():handle(state.realm_page("JUNE","june",state.realm_story.dark.confront))]]
		if state.flag("rival") and state.g.rheaMotivation==null and state.g.map=="lab" and state.nearby("rival"):
			options.append(["TALK TO RHEA",func():handle(state.interact("rival"))])
		if not str(result.get("trainer_trial_completed","")).is_empty():
			var trial=state.TrainerCircuit.profile(str(result.trainer_trial_completed));var role=str(trial.role)
			options=[["CONTINUE",func():show_pages([{"speaker":"VALE" if role=="vale" else "RHEA","role":role,"text":"Oh, that's a result! I want to compare our partners' responses after they've rested. Thank you." if role=="vale" else "Good match. You made your own decisions, not just the ones I expected. Let's recover and get back to work.","vitalityBeat":"delight" if role=="vale" else "relief"}],close_panel)]]
		if result.get("manifestation_ready",false):
			report+="\nManifestation available. Inspect your developed partner after the debrief."
		if result.get("won",false) and not result.get("growth_records",[]).is_empty():show_battle_growth(title,report,result,options)
		else:show_panel(title,report,options)
	# The result already reflects committed State. Keep the still-visible field HUD in sync;
	# refresh after the modal opens so world interaction controls stay suppressed.
	refresh_hud()
# The result page only renders the earned receipt returned by State.victory.
# No XP, registration, campaign or save mutation occurs on paging.
func complete_growth_report()->bool:
	if not is_instance_valid(layer) or layer.name!="BattleGrowthReport":return false
	var callback:Callable=layer.get_meta("result_primary",Callable())
	if not callback.is_valid():return false
	layer.remove_meta("result_primary")
	callback.call()
	return true
func show_battle_growth(title:String,body:String,result:Dictionary,options:Array,page:int=0,note_mode=false,page_focus=""):
	var receipts:Array=result.get("growth_records",[])
	if receipts.is_empty():
		show_panel(title,body,options);return
	page=clampi(page,0,receipts.size()-1)
	var row:Dictionary=receipts[page]
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="BattleGrowthReport"
	layer.set_meta("result_primary",options[0][1])
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),Color("#80b6a4"),39)
	layer.add_child(label("DIRECTORATE  /  FIELD REPORT",Vector2(20,12),Vector2(282,12),8,Color("#cbb78c")))
	var heading=label(title,Vector2(20,25),Vector2(319,24),15,GOLD);heading.name="RewardTitle";layer.add_child(heading)
	var cred=label("CREDITS  +"+str(int(result.get("credits",0))),Vector2(338,22),Vector2(118,24),12,Color("#b8e9c8"));cred.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT;cred.name="RewardCredits";layer.add_child(cred)
	# The field note retains the authored outcome and tutorial guidance. A
	# dedicated expanded view makes long notes accessible without obscuring the card.
	var note_text=Label.new();note_text.name="RewardFieldNote";note_text.text=body
	if note_mode:
		note_text.text+="\n\n"+str(row.name)+" · "+str(int(row.xp))+" XP"
		if not row.get("learned",[]).is_empty():note_text.text+="\nLearned: "+", ".join(row.learned)
		if row.get("manifestation_ready",false):note_text.text+="\nManifestation ready. Inspect this partner in Party."
	note_text.add_theme_font_size_override("font_size",12 if note_mode else 10)
	note_text.add_theme_color_override("font_color",PAPER);note_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var sc=ScrollContainer.new();sc.position=Vector2(20,55);sc.size=Vector2(438,160) if note_mode else Vector2(349,41);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	note_text.custom_minimum_size.x=sc.size.x-13;sc.add_child(note_text);layer.add_child(sc)
	var note=button("BACK TO GROWTH" if note_mode else "FIELD NOTE",Vector2(358,55) if not note_mode else Vector2(305,220),Vector2(103,20) if not note_mode else Vector2(150,23),func():show_battle_growth(title,body,result,options,page,not note_mode));note.name="RewardNoteToggle";note.add_theme_font_size_override("font_size",9);layer.add_child(note)
	if not note_mode:
		rect(layer,Vector2(17,100),Vector2(446,140),Color("#192d34"))
		rect(layer,Vector2(17,100),Vector2(446,1),Color("#547a72"))
		var art=image(layer,texture(str(row.species)+"-front"),Vector2(23,111),Vector2(110,101));art.name="RewardSpecimenArt";art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		orc_row(layer,state.data.entities[str(row.species)].affinities,Vector2(26,216),"RewardAffinity",12,false)
		var role={"finisher":"ACTIVE PARTNER","participant":"PARTICIPATED","shared":"SHARED EXPERIENCE"}.get(str(row.role),"PARTNER")
		layer.add_child(label(role,Vector2(139,107),Vector2(207,12),9,Color("#c8b995")))
		var recipient=label(str(row.name),Vector2(139,121),Vector2(208,25),18,PAPER);recipient.name="RewardRecipient";layer.add_child(recipient)
		var gain=label("+"+str(int(row.xp))+" XP",Vector2(345,123),Vector2(108,23),15,Color("#b8e9c8"));gain.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT;gain.name="RewardAward";layer.add_child(gain)
		var levels="LV "+str(int(row.level_before))
		if row.level_after>row.level_before:levels+="  >  LV "+str(int(row.level_after))
		var level_label=label(levels,Vector2(139,149),Vector2(207,16),11,GOLD if row.level_after>row.level_before else PAPER);level_label.name="RewardLevel";layer.add_child(level_label)
		if row.level_after>row.level_before:
			var up=label("LEVEL UP",Vector2(345,149),Vector2(108,16),10,Color("#e7d49b"));up.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT;layer.add_child(up)
		var capped=int(row.level_after)>=int(row.max_level)
		var fraction=1.0 if capped else clampf(float(row.xp_after)/maxf(1.0,float(row.xp_step)),0,1)
		rect(layer,Vector2(139,168),Vector2(314,7),Color("#405155"))
		var fill=rect(layer,Vector2(139,168),Vector2(314*fraction,7),Color("#95c6b2"));fill.name="RewardXpFill";fill.set_meta("final_fraction",fraction)
		# Brief optional progress motion; immediately actionable buttons and
		# reduced-motion mode retain the exact final value without a wait.
		if not reduced_scene_motion and int(row.xp_applied)>0:
			fill.size.x=314*clampf(float(row.xp_before)/maxf(1.0,float(row.xp_step)),0,1)
			var motion=fill.create_tween()
			if row.level_after>row.level_before:
				motion.tween_property(fill,"size:x",314.0,.18)
				motion.tween_property(fill,"size:x",0.0,0.0)
			motion.tween_property(fill,"size:x",314*fraction,.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		var xp_text="MAX LEVEL  /  "+str(int(row.xp_applied))+" XP applied" if capped else str(int(row.xp_after))+" / "+str(int(row.xp_step))+" XP to next level"
		var tracker=label(xp_text,Vector2(139,177),Vector2(315,15),9,PAPER);tracker.name="RewardXpProgress";layer.add_child(tracker)
		var learned=Array(row.get("learned",[]))
		var line="NEW TECHNIQUE  /  "+", ".join(learned) if not learned.is_empty() else "No new technique this encounter."
		var tech=label(line,Vector2(139,193),Vector2(312,25),10,Color("#e7d49b") if not learned.is_empty() else Color("#98b2b0"));tech.name="RewardLearned";tech.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;tech.tooltip_text=line;layer.add_child(tech)
		if row.get("manifestation_ready",false):layer.add_child(label("MANIFESTATION READY  /  inspect partner in Party",Vector2(139,220),Vector2(316,15),9,Color("#b8e9c8")))
		var back=button("<",Vector2(359,103),Vector2(24,18),func():show_battle_growth(title,body,result,options,page-1,false,"previous"));back.name="RewardPagePrevious";back.disabled=page==0;back.accessibility_name="Previous partner";back.set_meta("preferred_focus",page_focus=="previous" and not back.disabled or page_focus=="next" and page+1>=receipts.size());layer.add_child(back)
		var counter=label("%d / %d"%[page+1,receipts.size()],Vector2(387,105),Vector2(38,13),9,PAPER);counter.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;layer.add_child(counter)
		var next=button(">",Vector2(429,103),Vector2(24,18),func():show_battle_growth(title,body,result,options,page+1,false,"next"));next.name="RewardPageNext";next.disabled=page+1>=receipts.size();next.accessibility_name="Next partner";next.set_meta("preferred_focus",page_focus=="next" and not next.disabled or page_focus=="previous" and page==0 and not next.disabled);layer.add_child(next)
	for i in range(options.size()):
		var w=440.0/options.size()
		var action:Callable=complete_growth_report if i==0 else options[i][1]
		var c=button(str(options[i][0]),Vector2(20+i*w,250),Vector2(w-4,24),action)
		c.name="RewardContinue" if i==0 else "RewardOption"+str(i)
		if i==0:c.set_meta("preferred_focus",page_focus.is_empty());decorate_command(c,"dossier",Color("#9dc7b8"),true)
		layer.add_child(c)

func show_containment_report(id:String,result:Dictionary={}):
	modal=true;new_layer();rect(layer,Vector2.ZERO,Vector2(480,288),Color("#09141cea"))
	battle_art(layer,"result-plate",Vector2(13,21),Vector2(454,246))
	battle_art(layer,"containment-reticle",Vector2(31,53),Vector2(178,178))
	var creature=image(layer,texture(id+"-front"),Vector2(44,62),Vector2(152,152));creature.name="ConfirmedSpecimen"
	layer.add_child(label("RESONANCE ESTABLISHED",Vector2(225,41),Vector2(230,28),18,Color("#c8efd0")))
	layer.add_child(label(id+" / "+data_name(id).to_upper(),Vector2(225,73),Vector2(221,24),15,GOLD))
	orc_row(layer,state.data.entities[id].affinities,Vector2(225,101),"ORCConfirmedAffinity",17)
	var in_party=str(result.get("bound_destination",""))=="party" if result.has("bound_destination") else state.g.party.any(func(p):return p.id==id)
	layer.add_child(label("RECORD UPDATED  /  "+("PARTY" if in_party else "RESERVE"),Vector2(225,128),Vector2(220,21),12,Color("#a6e5c8")))
	var growth_note="\nLearned "+", ".join(result.get("learned",[])) if not result.get("learned",[]).is_empty() else ""
	var signature=str(result.get("bound_signature",""))
	var report_y=153 if signature.is_empty() else 172
	if not signature.is_empty():
		var feature=label("SIGNATURE / "+signature.to_upper(),Vector2(225,151),Vector2(216,18),10,GOLD);feature.name="BoundSignature";layer.add_child(feature)
	var extra_growth: Array=result.get("team_xp",[])
	if not extra_growth.is_empty():growth_note+="\nShared XP: "+str(extra_growth.size())+" partner(s)"
	var msg=label(state.last_message+"\n+"+str(result.get("xp",0))+" XP / +"+str(result.get("credits",0))+" CR"+growth_note,Vector2(225,report_y),Vector2(216,214-report_y),10 if not signature.is_empty() else 11,PAPER);msg.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(msg)
	var has_growth=not result.get("growth_records",[]).is_empty()
	var c=button("CONTINUE",Vector2(225,222),Vector2(108 if has_growth else 220,30),close_panel);decorate_command(c,"dossier",Color("#d9d4a0"),true);layer.add_child(c)
	if has_growth:
		var growth=button("VIEW GROWTH",Vector2(337,222),Vector2(108,30),func():show_battle_growth("RESONANCE ESTABLISHED",state.last_message,result,[["CONTINUE",close_panel],["SPECIMEN RECORD",func():show_containment_report(id,result)]]))
		growth.name="GrowthReceiptButton";growth.tooltip_text="Experience, levels and techniques for each awarded partner.";layer.add_child(growth)

func finish_dead_air(choice:String):
	var result=state.choose_dead_air(choice)
	if result.is_empty():close_panel();return
	refresh_field_objects();handle(result)

func coherence_list(title:String,body:String)->VBoxContainer:
	modal=true;queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;new_layer();layer.name="CoherenceStudy"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),Color("#81a99b"),34)
	layer.add_child(label(title,Vector2(22,17),Vector2(436,23),14,GOLD))
	var t=label(body,Vector2(22,44),Vector2(436,35),11,PAPER);t.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(t)
	var sc=ScrollContainer.new();sc.position=Vector2(22,83);sc.size=Vector2(436,157);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var list=VBoxContainer.new();list.custom_minimum_size.x=416;list.add_theme_constant_override("separation",4);sc.add_child(list)
	return list
func coherence_row(list:VBoxContainer,title:String,action:Callable):
	var b=button(title,Vector2.ZERO,Vector2(416,28),action);b.custom_minimum_size=Vector2(416,28);list.add_child(b)
func show_coherence_field():
	if not running or modal or busy or bond_animating or battle_animating or field_transitioning:return
	var p=field_context_action().point
	if p.is_empty():return
	if p.id=="interstice-resonance":show_coherence_gallery();return
	show_coherence_offers(str(p.id))
func show_coherence_offers(point:String):
	var offers=state.coherence_offers(point)
	if offers.is_empty():close_panel();return
	var list=coherence_list("FIELD STUDY / OPTIONAL","Investigate a separate detail. These observations do not complete or change the current assignment.")
	for row in offers:
		var title={"puzzle":"Study: ","survey":"Partner survey: ","conversation":"Talk: "}.get(row.kind,"")+row.title
		coherence_row(list,title,func():open_coherence_offer(point,row))
	layer.add_child(button("RETURN TO FIELD",Vector2(22,246),Vector2(436,25),close_panel))
func open_coherence_offer(point:String,row:Dictionary):
	if not state.coherence_offers(point).any(func(r):return r.id==row.id):close_panel();return
	match row.kind:
		"puzzle":
			for p in state.coherence.puzzles:
				if p.id!=row.id:continue
				show_live_optional_study(point,p);return
		"survey":
			for site in state.coherence.sites:
				if site.id==row.id:show_coherence_survey(site,point);return
		"conversation":
			var step=state.coherence_conversation(row.id,point)
			if step.is_empty():close_panel();return
			modal=true;new_layer();layer.name="OptionalConversation"
			bureau_surface(layer,Vector2(12,10),Vector2(456,268),Color("#81a99b"),34)
			layer.add_child(label(step.speaker+" / "+row.title,Vector2(22,17),Vector2(436,23),14,GOLD))
			var face=speaker_portrait(step.role,"neutral")
			var portrait:TextureRect=null
			if face!=null:portrait=image(layer,face,Vector2(22,45),Vector2(137,133),true)
			var line=label(step.line,Vector2(170,45),Vector2(286,121),12,PAPER);line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(line)
			var sprite=image(layer,texture("map-"+step.role),Vector2(126,129),Vector2(25,42))
			var rate=float(TEXT_RATES[text_speed]);line.visible_ratio=1.0 if rate<=0 else 0.0
			if portrait!=null:SynthesisPersonaMotion.attach(portrait,step.role,reduced_scene_motion,"res://assets/synthesis/persona",line)
			if SynthesisSpeakerMotion.attach(sprite,line,step.role,"talk",{},reduced_scene_motion)==null:animate_speaker(sprite,step.role,"talk")
			if rate>0:dialogue_reveal=line.create_tween();dialogue_reveal.tween_property(line,"visible_ratio",1.0,clampf(float(line.text.length())/rate,.2,3.5))
			for i in range(step.options.size()):
				var option=step.options[i]
				var b=button(option.label,Vector2(22,179+i*29),Vector2(436,26),func():
					var r=state.coherence_choose(row.id,point,option.id)
					if r.get("ok",false):show_pages([{"speaker":step.speaker,"role":step.role,"text":r.reply,"expression":"neutral"}],func():show_coherence_offers(point))
					else:close_panel());layer.add_child(b)
			layer.add_child(button("LEAVE",Vector2(22,246),Vector2(436,25),func():show_coherence_offers(point)))
# Optional studies keep their existing AnomalyRules; the player now directly
# handles the physical object instead of choosing named menu actions.
func show_live_optional_study(point:String,p:Dictionary):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="PhysicalFieldStudy"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),BureauTheme.STABLE,31)
	layer.add_child(label("FIELD STUDY / "+str(p.title).to_upper(),Vector2(14,11),Vector2(452,20),13,GOLD))
	var tool=preload("res://scripts/LiveParadoxInstrument.gd").new();tool.name="LiveParadoxInstrument"
	tool.configure(p,reduced_scene_motion);tool.position=Vector2(10,32);tool.size=Vector2(460,174);layer.add_child(tool)
	var detail=label(str(p.brief),Vector2(14,207),Vector2(452,34),9,PAPER);detail.name="PhysicalStudyBrief";detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(detail)
	var hint=label("Use the instrument's actual parts; the reference contact gives a clue.",Vector2(14,243),Vector2(343,31),8,GOLD);hint.name="PhysicalStudyCue";hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(hint)
	tool.cue_changed.connect(func(t):if is_instance_valid(hint):hint.text=t)
	tool.completed.connect(func(id,finding,inputs):
		if state.coherence_file_puzzle(id,point,inputs):
			play_coherence_sound("file_confirm","field-scan");show_panel("OBSERVATION FILED",finding,[["RETURN TO STUDIES",func():show_coherence_offers(point)]])
		else:show_panel("NOT FILED","Return to the original study location and try again.",[["RETURN TO FIELD",close_panel]]))
	tool.dismissed.connect(func():show_coherence_offers(point))
	layer.add_child(button("STEP BACK",Vector2(366,253),Vector2(100,22),func():show_coherence_offers(point)))
	call_deferred("focus_memetic_workbench",tool)

func show_coherence_relationship(zone:String,sid:String,feedback:String=""):
	if not state.coherence_specimen_allowed(zone,sid):show_interstice_habitat(zone);return
	var u=state.g.reserve[state.interstice_reserve_index(sid)];var db=state.coherence.relationships
	if not db.species.has(u.id):show_interstice_specimen(zone,sid);return
	var entry=state.g.coherence.relationships.get(sid,{"actions":[],"peers":[]})
	var list=coherence_list(data_name(u.id)+" / SPEND TIME",feedback if not feedback.is_empty() else "Temperament: "+db.species[u.id].temperament+". Familiar actions: "+str(entry.actions.size())+". No combat rewards.")
	for action in db.archetypes:
		coherence_row(list,db.archetypes[action]+(" / OBSERVED" if entry.actions.has(action) else ""),func():
			var r=state.coherence_specimen_interact(zone,sid,action)
			if r.is_empty():show_coherence_relationship(zone,sid,"The reaction could not be recorded.");return
			play_coherence_sound("specimen_accept" if r.accepted else "specimen_rest","field-scan");show_coherence_relationship(zone,sid,r.line))
	for other in state.interstice_specimens(zone):
		var peer=str(other.specimen_id)
		if peer==sid or not state.coherence_specimen_allowed(zone,peer):continue
		if not db.pairs.any(func(p):return (p[0]==u.id and p[1]==other.species) or (p[1]==u.id and p[0]==other.species)):continue
		coherence_row(list,"Observe together: "+other.name+" / "+peer,func():
			if state.coherence_specimen_pair(zone,sid,peer):show_coherence_relationship(zone,sid,"They settle beside each other without prompting.")
			else:show_coherence_relationship(zone,sid,"Give both specimens room for now."))
	layer.add_child(button("BACK TO SPECIMEN",Vector2(22,246),Vector2(436,25),func():show_interstice_specimen(zone,sid)))

func show_coherence_gallery(feedback:String=""):
	var pairs=state.coherence_gallery_pairs()
	if pairs.is_empty():close_panel();return
	var list=coherence_list("RESONANCE GALLERY / SHARED INTERVAL",feedback if not feedback.is_empty() else "Compare two occupied habitats. Neither specimen leaves its own enclosure.")
	for row in pairs:
		coherence_row(list,row.name+" · "+row.a+" / "+row.b,func():
			if state.coherence_gallery_pair(row.a,row.b):show_coherence_gallery("The two signals hold the same quiet interval. Both remain in their own habitats.")
			else:show_coherence_gallery("The comparison could not be recorded."))
	layer.add_child(button("RETURN TO FIELD",Vector2(22,246),Vector2(436,25),close_panel))

func coherence_survey_instrument(capability:String,active:bool)->Texture2D:
	if capability not in ["align","trace","sense","echo","isolate","fold"]:return null
	var path="res://coherence/PASSAGE/assets/"+capability+("-active.png" if active else "-rest.png")
	return load(path) if ResourceLoader.exists(path) else null
func show_coherence_survey(site:Dictionary,point:String):
	if not state.coherence_offers(point).any(func(r):return r.id==site.id):close_panel();return
	modal=true;new_layer();layer.name="PartnerSurvey"
	bureau_surface(layer,Vector2(12,10),Vector2(456,268),Color("#81a99b"),34)
	layer.add_child(label(site.title,Vector2(22,17),Vector2(436,23),14,GOLD))
	var instrument=coherence_survey_instrument(site.capability,false)
	if instrument!=null:
		var visual=image(layer,instrument,Vector2(22,50),Vector2(152,152));visual.name="SurveyInstrumentRest";visual.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	layer.add_child(label("DIAGNOSTIC / "+str(site.capability).to_upper(),Vector2(25,206),Vector2(147,20),10,BureauTheme.STEEL))
	var body=label("Choose a conscious partner, then operate the physical survey instrument. The site itself remains unchanged.",Vector2(184,48),Vector2(267,42),11,PAPER);body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(body)
	var sc=ScrollContainer.new();sc.position=Vector2(184,97);sc.size=Vector2(270,141);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var list=VBoxContainer.new();list.custom_minimum_size.x=250;sc.add_child(list)
	for u in State.CoherenceLedger.Capability.eligible(site,state.g.party,state.data.entities):
		var b=button(u.name+"  /  "+" · ".join(state.data.entities[u.id].affinities),Vector2.ZERO,Vector2(250,29),func():
			show_coherence_survey_workbench(site,point,int(u.index)));b.custom_minimum_size=Vector2(250,29);b.name="SurveyPartner"+str(u.index);b.icon=texture(u.id+"-icon");b.expand_icon=true;b.add_theme_constant_override("icon_max_width",23);list.add_child(b)
	layer.add_child(button("BACK",Vector2(22,246),Vector2(436,25),func():show_coherence_offers(point)))
func show_coherence_survey_workbench(site:Dictionary,point:String,partner_index:int):
	# Selection only opens the apparatus. A conscious, eligible, identical
	# partner must still be at the real site when the physical study completes.
	if not state.coherence_offers(point).any(func(r):return r.id==site.id):close_panel();return
	var eligible=State.CoherenceLedger.Capability.eligible(site,state.g.party,state.data.entities)
	if not eligible.any(func(u):return int(u.index)==partner_index):show_coherence_survey(site,point);return
	var unit=state.g.party[partner_index];var species=str(unit.id);var specimen=str(unit.get("specimen_id",""))
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="LivePartnerSurvey"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),BureauTheme.STABLE,31)
	layer.add_child(label("PARTNER SURVEY / "+str(site.title).to_upper(),Vector2(13,11),Vector2(454,20),12,GOLD))
	var tool=preload("res://scripts/LiveSpecimenStimulus.gd").new()
	tool.name="LiveSurveyStimulus";tool.position=Vector2(10,33);tool.size=Vector2(339,174);tool.configure_survey(str(site.capability),reduced_scene_motion);layer.add_child(tool)
	# The player's actual companion is shown, not a generic equipment icon.
	var partner=image(layer,battle_actor_texture(species+"-front"),Vector2(357,50),Vector2(108,119));partner.name="SurveyPartnerPortrait";partner.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var title=label(data_name(species),Vector2(351,171),Vector2(117,20),10,PAPER);title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;layer.add_child(title)
	var affinity=label(" · ".join(state.data.entities[species].affinities),Vector2(350,191),Vector2(118,16),8,GOLD);affinity.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;affinity.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;layer.add_child(affinity)
	var cue=label(tool.current_text(),Vector2(14,211),Vector2(451,37),9,PAPER);cue.name="SurveyPhysicalCue";cue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(cue)
	var notice=label("Use the actual components. The site's topology remains unchanged.",Vector2(14,251),Vector2(338,25),8,GOLD);notice.name="SurveyPhysicalNotice";notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(notice)
	var back=button("STEP BACK",Vector2(366,252),Vector2(100,23),func():
		if state.g.coherence.findings.has(str(site.id)):show_coherence_offers(point)
		else:show_coherence_survey(site,point))
	back.name="SurveyPhysicalExit";layer.add_child(back)
	tool.cue_changed.connect(func(t):if is_instance_valid(cue):cue.text=t)
	tool.contact.connect(func(kind):
		if kind=="tap:ST_PadL":play_action_effect("aftervoice/echo012",true)
		elif kind=="tap:ST_PadR":play_action_effect("aftervoice/echo210",true)
		elif kind!="hold":play_coherence_sound("alignment","field-scan",true)
		if is_instance_valid(partner) and not partner.has_meta("SurveyReactionShown"):
			partner.set_meta("SurveyReactionShown",true);FieldPerformance.panel_display(partner,species,reduced_scene_motion or audio_suspended,kinesis_motion);play_entity_voice(species,"observe"))
	tool.completed.connect(func():
		if not is_instance_valid(layer) or layer.get_node_or_null("LiveSurveyStimulus")!=tool:return
		# Exact native identity and eligibility rechecked; State commits and
		# saves atomically. Temporary physical gestures never grant a finding.
		var current=state.g.party
		if partner_index>=current.size() or str(current[partner_index].id)!=species or str(current[partner_index].get("specimen_id",""))!=specimen or not state.coherence_file_survey(site.id,point,partner_index):
			cue.text="The observation could not be filed. Verify the original location and partner, then try again.";notice.text="NOT FILED";back.grab_focus();return
		cue.text=str(site.finding);notice.text="SURVEY FILED / INDEPENDENT OBSERVATION";tool.caption.text="PHYSICAL SURVEY FILED";back.text="RETURN";back.grab_focus()
		play_coherence_sound("file_confirm","field-scan");play_entity_voice(species,"observe");refresh_hud())
	tool.exit_requested.connect(func():show_coherence_survey(site,point))
	call_deferred("focus_memetic_workbench",tool)

# HUMANITY III: characters are the entry point, not the optional study terminal.
func show_crisis_prop_inspection(changed:Dictionary):
	# Compare the exact source and the settled variant rendered on this map.
	# Inspection never writes the intervention ledger a second time.
	if not is_instance_valid(world):return
	var node=world.get_node_or_null("Objects/"+str(changed.node)) as Sprite2D
	if node==null or str(node.get_meta("crisis_prop_state",""))!=changed.state or node.texture==null:return
	var original=CrisisInspection.tex(changed.family,"base")
	if original==null:return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="CrisisPropInspection"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),Color("#aa8c58"),31)
	layer.add_child(label(str(changed.title),Vector2(18,15),Vector2(442,20),14,GOLD))
	rect(layer,Vector2(18,43),Vector2(214,122),Color("#202d32"));rect(layer,Vector2(248,43),Vector2(214,122),Color("#202d32"))
	layer.add_child(label("ORIGINAL MATERIAL",Vector2(25,47),Vector2(200,14),10,GOLD))
	layer.add_child(label("COMMITTED LOCAL TRACE",Vector2(255,47),Vector2(200,14),10,GOLD))
	var previous=image(layer,original,Vector2(25,63),Vector2(200,97));previous.name="OriginalProp";previous.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var current=image(layer,node.texture,Vector2(255,63),Vector2(200,97));current.name="AlteredProp";current.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var body=label(changed.description,Vector2(18,171),Vector2(444,38),10,PAPER);body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(body)
	var f=label(changed.finding,Vector2(18,216),Vector2(444,25),10,GOLD);f.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(f)
	layer.add_child(button("RETURN TO FIELD",Vector2(18,251),Vector2(444,23),close_panel))

func project_switchback_refuge(objects:Node2D,points:Array):
	var refuge=State.SwitchbackRefuge
	var house=objects.get_node_or_null("Obstacle_0") as Sprite2D
	var kit=objects.get_node_or_null("Point_"+refuge.KIT_POINT) as Sprite2D
	var kit_points=points.filter(func(p):return p.id==refuge.KIT_POINT)
	var porch_points=points.filter(func(p):return p.id==refuge.PORCH_POINT)
	if house!=null:
		if not house.has_meta("refuge_original"):house.set_meta("refuge_original",house.texture)
		if refuge.opened(state.g):
			if not house.has_meta("refuge_open_texture"):house.set_meta("refuge_open_texture",refuge.art(refuge.PORCH_ART))
			house.texture=house.get_meta("refuge_open_texture")
		else:house.texture=house.get_meta("refuge_original")
		if porch_points.is_empty():
			if house.has_meta("point") and house.get_meta("point").id==refuge.PORCH_POINT:house.remove_meta("point")
		else:house.set_meta("point",porch_points[0])
	if not kit_points.is_empty():
		var p=kit_points[0]
		if kit==null:
			kit=Sprite2D.new();kit.name="Point_"+refuge.KIT_POINT;kit.texture=refuge.art(refuge.KIT_ART)
			kit.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			kit.scale=Vector2.ONE*24.0/kit.texture.get_width()
			kit.offset=Vector2(0,-kit.texture.get_height()*.5);objects.add_child(kit)
		kit.position=foot(Vector2i(p.x,p.y));kit.set_meta("point",p);kit.show()
	elif kit!=null:kit.hide()
	if is_instance_valid(player):
		var carry=player.get_node_or_null("RefugeBlankets") as Sprite2D
		if refuge.carrying(state.g):
			if carry==null:
				carry=Sprite2D.new();carry.name="RefugeBlankets";carry.texture=refuge.art(refuge.KIT_ART)
				carry.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;carry.z_index=1;player.add_child(carry)
			carry.position=Vector2(8,-13)/player.scale
			carry.scale=Vector2.ONE*12.0/carry.texture.get_width()/player.scale
			carry.show()
		elif carry!=null:carry.hide()

# A real resident walks to the borrowed porch to witness delivery. The
# original quest actor returns to her existing native gauge/warning point;
# presentation never creates a duplicate NPC or moves the quest contract.
func stage_switchback_refuge(result:Dictionary):
	var owner=world
	var actor=world.get_node_or_null("Objects/Point_chapter2-relay-lena") as Sprite2D
	var porch=state.field_points().filter(func(p):return p.id==State.SwitchbackRefuge.PORCH_POINT)
	var route=[];var back=[];var origin=Vector2i.ZERO;var dest=Vector2i.ZERO
	var authored_position=actor.position if is_instance_valid(actor) else Vector2.ZERO
	if actor!=null and actor.visible and not porch.is_empty() and not reduced_scene_motion:
		var pp=porch[0];var start=actor.get_meta("point",{})
		if not start.is_empty():
			origin=Vector2i(start.x,start.y)
			var blocked=state.navigation_point_index()
			for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
				var cell=Vector2i(pp.x,pp.y)+offset
				if cell==state.position() or blocked.has(cell) or not state.valid_cell(cell,state.map_data()):continue
				var walk=State.DirectorateContinuity.walk_route(state,origin,cell)
				var retreat=State.DirectorateContinuity.walk_route(state,cell,origin)
				if not walk.is_empty() and not retreat.is_empty():dest=cell;route=walk;back=retreat;break
	if not route.is_empty():
		# Stop normal player movement while Lena physically traverses the map.
		# The native delivery was already saved atomically before this staged beat.
		await play_directorate_handoff([{"point":"chapter2-relay-lena","role":"lena","path":route}],false,true)
		if world!=owner:return
	refresh_field_objects();refresh_hud(false)
	show_pages(result.pages,func():
		close_panel()
		if world!=owner or back.is_empty() or not is_instance_valid(actor):return
		await play_directorate_handoff([{"point":"chapter2-relay-lena","role":"lena","path":back}],false,false)
		if world==owner and is_instance_valid(actor):actor.position=authored_position
		refresh_field_objects())
func interact_world(point:String):
	if point=="return-radio" and state.causal_return() and state.point_available(point) and state.nearby(point):
		show_live_tactility_radio();return
	if point in [State.SwitchbackRefuge.KIT_POINT,State.SwitchbackRefuge.PORCH_POINT]:
		var opened_before=State.SwitchbackRefuge.opened(state.g)
		var result=state.interact(point)
		if not result.is_empty():
			if not opened_before and State.SwitchbackRefuge.opened(state.g):
				await stage_switchback_refuge(result);return
			refresh_field_objects();refresh_hud(false)
			show_pages(result.pages,close_panel)
		return
	if point=="story-quality-false-distance" and state.g.observations.has(point):
		var altered=CrisisInspection.inspect_near(state)
		if altered.get("id","")=="road-survey-sign":show_crisis_prop_inspection(altered);return
	if point==State.MERIDIAN_OVERSIGHT_POINT:
		show_meridian_oversight();return
	if point=="interstice-return" and state.meridian_anchor_offer():
		await present_meridian_anchor();return
	if point=="meridian-visitor-tray":
		if not state.meridian_visitor_offer().is_empty():show_meridian_visitor_receipt()
		return
	if point.begins_with("crisis-prop:"):
		var changed=CrisisInspection.inspect_near(state)
		if not changed.is_empty() and point=="crisis-prop:"+changed.id:show_crisis_prop_inspection(changed)
		return
	if point=="materialis-desk":
		if MaterialisDamage.near_desk(state):show_panel("TWELVE PINES / WRITING DESK","The varnish has lifted on the underside. The lamp is still lit. The ledger is dry.",[["RETURN",close_panel]])
		return
	if state.g.map=="lab" and point in ["briefing","training"] and is_instance_valid(world):
		var vitality=world.get_node_or_null("VitalityField")
		if vitality:vitality.cue_paper()
	if point.begins_with("interference:"):
		var e=Interference.inspect_event(state)
		if not e.is_empty() and point=="interference:"+e.id:
			if e.id=="INT-10" and not state.crisis_comparison_offer().is_empty():show_crisis_comparison(close_panel)
			elif e.id=="INT-13" and not state.relay_warning_comparison_offer().is_empty():show_relay_warning_comparison(close_panel)
			else:show_panel(e.title.to_upper(),e.record+"\n\n"+e.ecology,[["RETURN",close_panel]])
		return
	if field_study_offer(point):
		show_field_reading(point);return
	if point.begins_with("vestigia-witness-"):
		handle(state.interact(point));return
	if point=="story-caseboard" and state.meridian_petition_at_board():
		show_panel("INCIDENT BOARD / CURRENT CASE", "The signed Meridian petition is pinned beside the original return record. Both still exist. Mercer’s refusal accompanies Rao’s request.", [["READ PETITION",func():show_institutional_record(State.MERIDIAN_OVERSIGHT_ID,close_panel,"RETURN TO FIELD")],["ORIGINAL BOARD",func():handle(state.interact(point))],["LEAVE",close_panel]])
		return
	if point=="story-caseboard" and state.causal_return() and state.g.liminalChapter.debrief and not state.g.returnSpine.future:
		var previous=state.g.duplicate(true)
		var event=state.interact(point)
		if event.get("kind","")=="episodeConclusion":
			if not state.save_case():
				state.g=previous;show_panel("RETURN RECORD NOT SAVED","The entry is still available at the board. Please try again.",[["RETURN",close_panel]]);return
			begin_episode_conclusion();return
		handle(event);return
	if not state.personhood_topics(point).is_empty() or not state.trainer_offer(point).is_empty():
		show_personhood_topics(point)
	else:handle(state.interact(point))
func personhood_contact_role(point:String)->String:
	match point:
		"briefing","training":return "vale"
		"register","deploy":return "officer"
		"return-june","realm-june-return":return "june"
		"clerk":return "mara"
		"occupant":return "occupant"
		"ordinary-employee":return "maren"
		"alder-resident":return "elsie"
		"alder-theo":return "theo"
		"chapter2-compare":return "lena"
		"inez","cal":return point
		"rival","rhea-field","rhea-closing","rhea-thirteen","rhea-midpoint":return "rhea"
	return ""
func personhood_contact_name(point:String)->String:
	var role=personhood_contact_role(point)
	return {"vale":"VALE","officer":"ADRIAN MERCER","june":"JUNE","mara":"MARA","occupant":"NOOR","inez":"INEZ","cal":"CAL","rhea":"RHEA","maren":"MAREN ELLIS","elsie":"ELSIE HUDSON","theo":"THEO BELL","lena":"LENA ORTIZ"}.get(role,"PERSONNEL")
func clear_personhood_guest():
	if not is_instance_valid(world):return
	var container=world.get_node_or_null("Objects")
	if not is_instance_valid(container):return
	var old=container.get_node_or_null("PersonhoodGuest")
	if is_instance_valid(old):container.remove_child(old);old.queue_free()
func personhood_guest(role:String)->bool:
	clear_personhood_guest()
	if role.is_empty():return true
	if not is_instance_valid(world):return false
	var choices:Array=[]
	if role=="officer" and state.g.map=="lab":choices=[Vector2i(12,9),Vector2i(12,8),Vector2i(11,8)]
	elif role=="vale" and state.g.map=="operations":choices=[Vector2i(8,5),Vector2i(9,5),Vector2i(13,5)]
	elif role=="vale" and state.g.map=="expedition":return false
	else:return false
	for cell in choices:
		if cell==state.position() or not state.valid_cell(cell,state.map_data()) or not state.point_at(cell).is_empty() or not state.door_at(cell).is_empty():continue
		var spot=foot(cell)
		if is_instance_valid(partner) and partner.position.distance_to(spot)<10.0:continue
		var actor=Sprite2D.new();actor.name="PersonhoodGuest";actor.position=spot;actor.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		world.get_node("Objects").add_child(actor)
		if PoseLibrary.has(role):PoseLibrary.set_world_pose(actor,role,"idle",38.0,reduced_scene_motion)
		else:
			actor.texture=texture("map-"+role)
			actor.scale=Vector2.ONE*38.0/actor.texture.get_height();actor.offset=Vector2(0,-actor.texture.get_height()*.5)
		return true
	return false
func show_personhood_topics(point:String):
	clear_personhood_guest()
	if MusicPolicy.FINITE_CONTEXT.has(music_context):clear_music_context()
	var offers=state.personhood_topics(point)
	var trial=state.trainer_offer(point)
	if offers.is_empty() and trial.is_empty():close_panel();return
	modal=true;queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;new_layer();layer.name="PersonhoodTopics"
	var role=personhood_contact_role(point)
	bureau_surface(layer,Vector2(8,86),Vector2(464,198),Color("#819f98"),28)
	var face=speaker_portrait(role,"neutral")
	if face!=null:
		var portrait=image(layer,face,Vector2(18,99),Vector2(116,116),true);portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		var profile=dialogue_profile(role)
		if not profile.is_empty():portrait.material=RecruitAppearance.material(profile,true)
	elif not role.is_empty():
		image(layer,texture("map-"+role),Vector2(36,116),Vector2(76,94),true)
	layer.add_child(label(personhood_contact_name(point),Vector2(146,96),Vector2(309,18),14,GOLD))
	layer.add_child(label("CONVERSATION / FIELD PRACTICE" if not trial.is_empty() else "OPTIONAL CONVERSATIONS / "+str(offers.size())+(" TOPIC" if offers.size()==1 else " TOPICS"),Vector2(146,117),Vector2(310,15),10,PAPER))
	var sc=ScrollContainer.new();sc.position=Vector2(146,136);sc.size=Vector2(310,115);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var list=VBoxContainer.new();list.custom_minimum_size.x=292;list.add_theme_constant_override("separation",3);sc.add_child(list)
	if not trial.is_empty():
		var spar=button("SPAR / "+str(trial.title),Vector2.ZERO,Vector2(292,24),func():show_trainer_trial(point,str(trial.id)))
		spar.name="TrainerTrialOffer";spar.custom_minimum_size=Vector2(292,24);spar.set_meta("preferred_focus",true);list.add_child(spar)
	for i in range(offers.size()):
		var row:Dictionary=offers[i]
		# Joint scenes require their visiting character to be physically present in the existing scene.
		if row.get("guest","")=="vale" and state.g.map=="expedition":continue
		var b=button(str(row.label).to_upper(),Vector2.ZERO,Vector2(292,24),func():play_personhood_topic(point,str(row.id),str(row.token)))
		b.custom_minimum_size=Vector2(292,24);b.set_meta("preferred_focus",i==0);list.add_child(b)
	layer.add_child(button("CHECK IN" if role in ["maren","elsie","theo","lena"] else "CASE BUSINESS",Vector2(18,258),Vector2(218,22),func():clear_personhood_guest();handle(state.interact(point))))
	layer.add_child(button("LEAVE",Vector2(244,258),Vector2(210,22),close_panel))
func show_trainer_trial(point:String,id:String):
	var trial=state.trainer_offer(point)
	if trial.is_empty() or trial.id!=id:close_panel();return
	var role=str(trial.role);var speaker="INSTRUCTOR VALE" if role=="vale" else "AGENT RHEA"
	var roster=state.TrainerCircuit.roster(state,trial)
	var pages=[{"speaker":speaker,"role":role,"text":trial.line,"vitalityBeat":"delight" if role=="vale" else "competitive","leitmotif_cue":"rv_hypothesis" if role=="vale" else ""}]
	show_pages(pages,func():show_scene_choice(speaker,role,"Supervised practice: "+str(roster.size())+" partners, lead level "+str(trial.level)+". Your field assignment is not affected.",[["BEGIN MATCH",func():
		var prior=state.g.duplicate(true)
		if state.begin_trainer_trial(point,id) and state.save_case():show_battle()
		else:state.g=prior;show_panel("MATCH UNAVAILABLE","Recover your partners first, or try again after the current case.",[["RETURN",close_panel]])],["NOT YET",func():show_personhood_topics(point)]]))
func play_personhood_topic(point:String,id:String,token:String):
	for row in state.personhood_topics(point):
		if row.id!=id or row.token!=token:continue
		if not personhood_guest(str(row.get("guest",""))):
			show_panel("NOT AVAILABLE","They are not both available here yet.",[["BACK",func():show_personhood_topics(point)]])
			return
		var pages=row.pages.duplicate(true)
		show_pages(pages,func():
			clear_personhood_guest()
			if state.personhood_complete(point,id,token):show_personhood_topics(point)
			else:close_panel())
		return
	close_panel()

# Episode Zero's conclusion is a presentation of the already committed return
# entry. A replay from the dossier never changes, awards or advances the case.
func begin_episode_conclusion():
	if not EpisodeConclusion.ready(state) or state.g.battle!=null or state.direct_exposure_active():return
	episode_conclusion_presenting=true
	if available_music.has("vestigia_tomorrow"):request_narrative_music("vestigia_tomorrow")
	else:
		music_context="ending";music_context_done=false;music_prelude=false;play_one_shot("ending")
	refresh_hud();show_episode_record()
func show_episode_record():
	var result=EpisodeConclusion.record(state)
	if result.is_empty():close_panel();return
	modal=true;queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;new_layer();layer.name="EpisodeReturnRecord"
	if state.g.map=="operations":apply_scene_beat({"sceneAction":"episode_record"})
	rect(layer,Vector2.ZERO,Vector2(480,288),Color("#0b1018bd"))
	var printer=image(layer,load("res://assets/cinematic/illustrations/crisis-record-printer.webp"),Vector2.ZERO,Vector2(480,270),true);printer.name="TemporalRecordBackdrop";printer.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;printer.modulate=Color(.42,.42,.45,1)
	var film:VideoStreamPlayer
	var path="res://assets/cinematics/meridian/temporal-record.ogv"
	if not reduced_scene_motion and ResourceLoader.exists(path):
		var source=load(path)
		if source is VideoStream:
			film=VideoStreamPlayer.new();film.name="TemporalRecordFilm";film.stream=source;film.expand=true;film.position=Vector2.ZERO;film.size=Vector2(480,270);film.mouse_filter=Control.MOUSE_FILTER_IGNORE;layer.add_child(film);film.play()
	rect(layer,Vector2.ZERO,Vector2(480,35),Color("#10171fee"))
	rect(layer,Vector2(0,34),Vector2(480,1),GOLD)
	layer.add_child(label("EPISODE ZERO  /  FIELD OPERATIONS",Vector2(22,9),Vector2(436,20),13,GOLD))
	var holder=Control.new();holder.name="PhysicalReturnRecord";holder.position=Vector2(72,40);holder.size=Vector2(336,202);layer.add_child(holder)
	var paper=image(holder,load("res://assets/world/dressing/future-return-slip-inspect.png"),Vector2.ZERO,Vector2(336,202));paper.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;Parallax.record_edge(paper,reduced_scene_motion)
	var subject_text=str(result.subject).to_upper()
	var subject_font=14
	var face=BureauTheme.font_for(subject_font,subject_text)
	while subject_font>8 and face.get_string_size(subject_text,HORIZONTAL_ALIGNMENT_LEFT,-1,subject_font).x>173.0:subject_font-=1
	var subject=label(subject_text,Vector2(136,63),Vector2(177,20),subject_font,Color("#152831"));subject.name="ReturnSubject";subject.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;subject.tooltip_text=result.subject;holder.add_child(subject)
	var date=label(str(result.date),Vector2(136,106),Vector2(177,21),14,Color("#98372f"));date.name="ReturnDate";holder.add_child(date)
	if is_instance_valid(film):holder.modulate.a=0.0
	elif not reduced_scene_motion:
		holder.modulate.a=0.0;holder.position.y+=11
		var motion=holder.create_tween().set_parallel(true);motion.tween_property(holder,"modulate:a",1.0,.55);motion.tween_property(holder,"position:y",40.0,.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var settle=func():
		if not is_instance_valid(holder):return
		if is_instance_valid(film):film.stop();film.hide()
		holder.modulate.a=1.0
		var b=layer.get_node_or_null("ReadEpisodeEntry") if is_instance_valid(layer) else null
		if b is Button:b.text="READ RETURN ENTRY";b.tooltip_text="Read the original printed record"
	var proceed=button("SKIP PRINTING" if is_instance_valid(film) else "READ RETURN ENTRY",Vector2(23,252),Vector2(286,25),func():
		if is_instance_valid(film) and film.visible:settle.call();return
		show_episode_pages());proceed.name="ReadEpisodeEntry";proceed.set_meta("preferred_focus",true);layer.add_child(proceed)
	if is_instance_valid(film):film.finished.connect(settle)
	var skip=button("SKIP TO CONCLUSION",Vector2(316,252),Vector2(141,25),show_episode_summary);skip.name="SkipToEpisodeConclusion";layer.add_child(skip)
func show_episode_pages():
	var pages=EpisodeConclusion.pages(state)
	if pages.is_empty():close_panel();return
	show_pages(pages,play_episode_coda)
var ordinary_employee_arrival_seen=false
var after_return_bleed=false
var episode_conclusion_presenting=false
var post_return_quiet_seen=false
var post_return_quiet_cast:Array=[]
func play_episode_coda():
	if not EpisodeConclusion.ready(state):close_panel();return
	# The prologue's authentic scored credits remain the emotional payoff.
	# Continuing from the dedicated credits menu commits the next incident.
	if start_story_film("hybrid_return",show_episode_summary):return
	show_episode_summary()
# A genuine homecoming earns a single quiet beat before the first emergency.
# No second quest or save flag: the existing native INT-10 receipt prevents
# replay after the incident has been committed. The scene never admits actors
# who are absent from the actual post-return Operations map.
func return_quiet_cast()->Array:
	if not state.next_chapter_available("ordinary") or state.g.map!="operations" or not is_instance_valid(world):return []
	var actors:Array=[]
	for row in [["return-june","june"],["rhea-closing","rhea"],["deploy","officer"]]:
		if not state.point_available(str(row[0])):continue
		var actor=world.get_node_or_null("Objects/Point_"+str(row[0])) as Sprite2D
		if not is_instance_valid(actor) or not actor.is_visible_in_tree():continue
		actors.append({"role":str(row[1]),"actor":actor})
	if not actors.any(func(row):return row.role=="june") or not actors.any(func(row):return row.role=="rhea"):return []
	return actors
func restore_post_return_quiet():
	for row in post_return_quiet_cast:
		var actor=row.actor as Sprite2D
		if not is_instance_valid(actor):continue
		if str(actor.get_meta("ActorMotionKey","")).begins_with(str(row.role)+"/"):
			PoseLibrary.set_world_pose(actor,str(row.role),"idle",36.0,reduced_scene_motion)
	post_return_quiet_cast.clear()
func finish_post_return_quiet():
	restore_post_return_quiet()
	if is_instance_valid(camera) and is_instance_valid(player):camera.position=field_camera_target(player.position)
	begin_postcredits()
func present_post_return_quiet(cast:Array):
	post_return_quiet_seen=true;post_return_quiet_cast=cast.duplicate()
	var owner=world
	modal=true;busy=true;queue.clear();wanted_point={};held=Vector2i.ZERO;stick=Vector2i.ZERO
	if is_instance_valid(layer):clear(layer);layer=null
	var midpoint=Vector2.ZERO;var count=0
	for row in cast:
		if row.role in ["june","rhea"]:
			midpoint+=row.actor.position;count+=1
			PoseLibrary.set_world_pose(row.actor,row.role,"talk" if row.role=="june" else "concern",36.0,reduced_scene_motion)
	if count>0 and is_instance_valid(camera):
		var target=field_camera_target(midpoint/float(count)-Vector2(0,10))
		if reduced_scene_motion or DisplayServer.get_name()=="headless":camera.position=target
		else:
			var pan=create_tween();pan.tween_property(camera,"position",target,.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			await pan.finished
	if not is_instance_valid(world) or world!=owner or not running or post_return_quiet_cast.is_empty():restore_post_return_quiet();busy=false;return
	busy=false
	var pages=[
		{"speaker":"JUNE","role":"june","portrait":"concern","text":"Would you leave the door open a little longer? I know I'm home. I just want to be able to see the hallway."},
		{"speaker":"RHEA","role":"rhea","portrait":"concern","text":"Of course. I'm staying here with you."}]
	if cast.any(func(row):return row.role=="officer"):
		pages.append({"speaker":"MERCER","role":"officer","portrait":"relieved","text":"Your report can wait until tomorrow. Take a minute. You're not on duty."})
	show_pages(pages,finish_post_return_quiet)
func begin_postcredits():
	if not state.next_chapter_available("ordinary"):close_panel();return
	episode_conclusion_presenting=true
	refresh_hud(false)
	if not state.g.interference.pending.is_empty():
		var pending=State.Interference.by_id(str(state.g.interference.pending[0]))
		if not pending.is_empty() and pending.map==state.g.map:
			after_return_bleed=true;begin_interference(pending,false);return
		if not pending.is_empty():
			show_panel("WITNESS RECORD PENDING","Return to the earlier incident and acknowledge its witness record before starting the next chapter.",[["RETURN",close_panel]])
			return
	if not state.g.interference.committed.has("INT-10"):
		if not post_return_quiet_seen:
			var cast=return_quiet_cast()
			if not cast.is_empty():
				await present_post_return_quiet(cast);return
		var event=state.interference_postcredits()
		if event.is_empty():
			show_panel("CRISIS RECORD NOT SAVED","The previous record remains intact. Retry the story continuation.",[["RETRY",begin_postcredits],["RETURN",close_panel]])
			return
		after_return_bleed=true;begin_interference(event,true);return
	postcredit_exposition()
func postcredit_exposition():
	if not state.next_chapter_available("ordinary"):close_panel();return
	request_narrative_music("vestigia_crisis")
	if start_story_film("crisis_interlude",func():start_next_chapter("ordinary")):return
	start_next_chapter("ordinary")
func show_episode_summary():
	if not EpisodeConclusion.ready(state):close_panel();return
	if music_context in ["vestigia_tomorrow","leitmotif_june"] and not music_context_done:
		music_context_done=true;music_one_shot="";refresh_music()
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="EpisodeZeroConclusion"
	# The actual field remains behind the closing typography, not a false map.
	rect(layer,Vector2.ZERO,Vector2(480,288),Color("#0a1018ed"))
	rect(layer,Vector2(20,20),Vector2(2,210),Color("#a23b38"))
	var header=label("GREENKAPPA LABS  /  AWENTITIES: IRREGULAR",Vector2(35,19),Vector2(417,17),10,Color("#c5bfa9"));layer.add_child(header)
	layer.add_child(label("EPISODE ZERO / THE RETURN",Vector2(35,42),Vector2(410,24),15,GOLD))
	layer.add_child(label("THE RIGHT OF RETURN",Vector2(35,69),Vector2(414,37),26,PAPER))
	rect(layer,Vector2(35,108),Vector2(406,1),Color("#697a78"))
	layer.add_child(label("TWELVE PINES  /  THE MISSING ROOM",Vector2(35,117),Vector2(400,18),13,PAPER))
	layer.add_child(label("Inez, Cal and Noor were found.",Vector2(35,135),Vector2(400,16),10,Color("#a8bab8")))
	layer.add_child(label("THE ASTRAL PLANE  /  THE RETURN SWITCH",Vector2(35,156),Vector2(400,18),13,PAPER))
	layer.add_child(label("A way home was established.",Vector2(35,174),Vector2(400,16),10,Color("#a8bab8")))
	layer.add_child(label("THE DARK PLACE  /  THE LAST DEPARTURE",Vector2(35,194),Vector2(400,18),13,PAPER))
	layer.add_child(label("June is home. Your next return is dated tomorrow.",Vector2(35,212),Vector2(400,16),10,Color("#a8bab8")))
	rect(layer,Vector2(35,233),Vector2(406,1),Color("#697a78"))
	layer.add_child(label("NEXT / ORDINARY HOURS · THE CRISIS SPREADS",Vector2(35,237),Vector2(406,15),10,GOLD))
	var stay=button("CONTINUE THE STORY" if state.next_chapter_available("ordinary") else "CONTINUE CAMPAIGN",Vector2(22,257),Vector2(215,24),begin_postcredits);stay.name="ContinueAfterEpisode";stay.set_meta("preferred_focus",true);layer.add_child(stay)
	var title=button("SAVE & RETURN TO TITLE",Vector2(244,257),Vector2(214,24),finish_episode_title);title.name="EpisodeReturnToTitle";layer.add_child(title)
func finish_episode_title():
	if state.save_case():episode_conclusion_presenting=false;show_title()
	else:show_panel("CASE NOT SAVED","Your case remains open. You can continue exploring or retry saving.",[["RETURN",show_episode_summary]])

# SPECIMENS archive: all private passages are replaced in State's projection
# before they reach the interface or its accessibility tree.
func archive_paper_line(parent:VBoxContainer,text:String,size_in:int,ink:Color,heading:bool=false,width:int=235):
	if width==235 and parent.has_meta("paper_width"):width=int(parent.get_meta("paper_width"))
	var l=Label.new()
	l.text=text;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x=width;l.add_theme_font_override("font",BureauTheme.HEAD if heading else BureauTheme.BODY)
	l.add_theme_font_size_override("font_size",size_in);l.add_theme_color_override("font_color",ink)
	parent.add_child(l)
func render_archive_study(body:VBoxContainer,d:Dictionary,ink:Color,stamp:Color):
	var study:Dictionary=d.get("study",{})
	if study.is_empty():return
	var divider=ColorRect.new();divider.color=Color("#9F998D");divider.custom_minimum_size=Vector2(int(body.get_meta("paper_width",235)),1);body.add_child(divider)
	archive_paper_line(body,"INDEPENDENT EVIDENCE",13,stamp,true)
	archive_paper_line(body,"Your own observations and individual studies, separate from the recovered report.",10,ink)
	# Put the actionable controlled experiment first, not below a long dossier.
	var trial:Dictionary=study.get("interstice",{})
	if not trial.is_empty():
		archive_paper_line(body,"CONTROLLED STUDY · "+("FILED" if trial.filed else "AVAILABLE" if trial.owned else "NO HELD SPECIMEN"),11,stamp,true)
		if trial.filed or trial.owned:archive_paper_line(body,str(trial.zone)+" / "+str(trial.method),11,ink,true)
		if trial.filed:
			archive_paper_line(body,str(trial.finding),12,ink)
			var witnesses:Array=trial.get("specimens",[])
			if not witnesses.is_empty():
				for i in range(mini(3,witnesses.size())):
					var specimen=witnesses[i]
					archive_paper_line(body,"Witness "+str(specimen.id)+" · now "+str(specimen.current_form),10,ink)
				if witnesses.size()>3:archive_paper_line(body,"+"+str(witnesses.size()-3)+" other recorded individuals",10,ink)
			else:archive_paper_line(body,"Historical species-level receipt; no matching individual is presently recorded.",10,ink)
		elif not trial.owned:archive_paper_line(body,"No individual of this exact form is currently held. Registration alone does not establish ownership or a completed experiment.",12,ink)
		elif not trial.conscious:archive_paper_line(body,"The study can be recorded in its Interstice habitat; restore this specimen’s health to earn observation XP.",12,ink)
		else:archive_paper_line(body,"No result filed. After projection clearance, deposit a specimen in its Interstice habitat and perform this study.",12,ink)
	var field:Dictionary=study.get("field",{})
	if not field.is_empty():
		archive_paper_line(body,"FIELD OBSERVATION · "+("FILED" if field.filed else "NOT RECORDED"),11,stamp,true)
		if field.get("regions",[]).is_empty():archive_paper_line(body,str(field.finding) if field.filed else "No independent observation is retained for this form.",12,ink)
		else:
			for local in field.regions:
				archive_paper_line(body,str(local.location).to_upper(),10,stamp,true)
				archive_paper_line(body,str(local.finding),12,ink)
	for ritual in study.get("rituals",[]):
		archive_paper_line(body,"DIRECT RITUAL · CONTAINED",11,stamp,true)
		archive_paper_line(body,str(ritual.location)+" / Specimen "+str(ritual.specimen),12,ink)
func select_archive_document_view(panel:Control,id:String,view:String):
	render_archive_document(panel,id,view)
	var tab=panel.get_node_or_null("ArchiveStudyTab" if view=="study" else "ArchiveFileTab") as Button
	if tab!=null:tab.call_deferred("grab_focus")
func render_archive_document(panel:Control,id:String,view:String="file"):
	for old in panel.get_children():panel.remove_child(old);old.queue_free()
	ArchiveVisual.backing(panel,id if not id.is_empty() else "AWE-000",Vector2.ZERO,panel.size)
	var d=state.dossier_record(id)
	var full:bool=panel.size.x>350
	var file_tab=button("DOSSIER",Vector2(9,5),Vector2(81 if not full else 128,21),func():select_archive_document_view(panel,id,"file"));file_tab.name="ArchiveFileTab";decorate_command(file_tab,"",BureauTheme.AMBER,view=="file");panel.add_child(file_tab)
	var research_tab=button("RESEARCH LOG",Vector2(94 if not full else 142,5),Vector2(97 if not full else 128,21),func():select_archive_document_view(panel,id,"study"));research_tab.name="ArchiveStudyTab";decorate_command(research_tab,"",BureauTheme.AMBER,view=="study");panel.add_child(research_tab)
	research_tab.disabled=d.is_empty()
	if panel.has_meta("expand_archive"):
		var expand=button("READ",Vector2(195,5),Vector2(66,21),func():panel.get_meta("expand_archive").call(id,view));expand.name="ArchiveReadFull";expand.disabled=d.is_empty();expand.accessibility_name="Read full page";panel.add_child(expand)
	var scroll=ScrollContainer.new();scroll.name="SpecimenDocumentScroll";scroll.position=Vector2(9,30);scroll.size=panel.size-Vector2(18,37);scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;panel.add_child(scroll)
	var body=VBoxContainer.new();body.custom_minimum_size.x=int(panel.size.x)-35;body.set_meta("paper_width",int(panel.size.x)-35);body.add_theme_constant_override("separation",8 if full else 6);scroll.add_child(body)
	var ink=Color("#252621");var stamp=ArchiveVisual.accent("AWE-000")
	archive_paper_line(body,"DIRECTORATE  /  RESEARCH DIVISION    ·    ENT",11,stamp,true)
	if d.is_empty():
		archive_paper_line(body,"NO RECOVERED DOCUMENT",20,ink,true)
		archive_paper_line(body,"Look for marked research packets in the field. Optional records do not alter your case assignments.",12,ink)
		return
	if view=="study":
		archive_paper_line(body,d.id+"  /  PERSONAL RESEARCH LOG",11,stamp,true)
		var study_head=HBoxContainer.new();study_head.add_theme_constant_override("separation",6);body.add_child(study_head)
		var study_info=VBoxContainer.new();study_info.custom_minimum_size.x=285 if full else 177;study_head.add_child(study_info)
		archive_paper_line(study_info,str(d.name).to_upper(),21 if full else 18,ink,true,285 if full else 177)
		archive_paper_line(study_info," / ".join(d.affinities)+" · "+("REGISTERED" if d.registered else "RESTRICTED"),11 if full else 10,stamp,false,285 if full else 177)
		if not d.art.is_empty():
			var study_art=TextureRect.new();study_art.texture=texture(id+"-front");study_art.custom_minimum_size=Vector2(105,65) if full else Vector2(46,37);study_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;study_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;study_art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;study_head.add_child(study_art)
		if d.get("classification_only",false):
			archive_paper_line(body,"SITE CLASSIFICATION / NOT A PARTY ENTITY",14,stamp,true)
			archive_paper_line(body,"The actual case disposition files this architecture. There is no individual containment or evolution record.",12,ink)
		elif not d.registered:
			archive_paper_line(body,"RESEARCH LOG RESTRICTED",14,stamp,true)
			archive_paper_line(body,"Register this specimen before opening its individual research log.",12,ink)
		elif d.study.is_empty():
			archive_paper_line(body,"NO STUDIES FILED",14,stamp,true)
			archive_paper_line(body,"No independent observation or controlled study is currently recorded for this form.",12,ink)
		else:render_archive_study(body,d,ink,stamp)
		return
	archive_paper_line(body,d.id+"  /  SPECIMEN REPORT",11,stamp,true)
	var heading=HBoxContainer.new();heading.add_theme_constant_override("separation",8);body.add_child(heading)
	var info=VBoxContainer.new();info.custom_minimum_size.x=260 if full else 145;info.add_theme_constant_override("separation",3);heading.add_child(info)
	archive_paper_line(info,str(d.name).to_upper(),26 if full else 23,ink,true,260 if full else 145)
	for affinity in d.affinities:
		var ar=HBoxContainer.new();ar.add_theme_constant_override("separation",4);info.add_child(ar)
		var glyph=TextureRect.new();glyph.texture=ORC.icon(str(affinity));glyph.custom_minimum_size=Vector2(15,15);glyph.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;glyph.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;ar.add_child(glyph)
		var classified=Label.new();classified.text=str(affinity);classified.add_theme_font_size_override("font_size",11);classified.add_theme_color_override("font_color",ink);ar.add_child(classified)
	archive_paper_line(info,"DECLASSIFIED" if d.recovered and d.registered else "RESTRICTED" if d.recovered else "FILE NOT RECOVERED",12,Color("#326548") if d.recovered and d.registered else stamp,true,145)
	if d.classification!="TBD":archive_paper_line(info,str(d.classification),10,ink,false,145)
	if d.get("classification_only",false):archive_paper_line(info,"CASE SITE · NOT BINDABLE",10,stamp,true,145)
	if d.study.get("filed",false):archive_paper_line(info,"EVIDENCE FILED",11,Color("#326548"),true,145)
	if not d.art.is_empty():
		var portrait=TextureRect.new();portrait.name="RegisteredSpecimenIllustration";portrait.texture=texture(id+"-front");portrait.custom_minimum_size=Vector2(120,100) if full else Vector2(82,76);portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;heading.add_child(portrait)
	elif d.recovered:
		var withheld=VBoxContainer.new();withheld.custom_minimum_size.x=82;heading.add_child(withheld)
		archive_paper_line(withheld,"FIELD IMAGE",10,stamp,true,82)
		var seal=ColorRect.new();seal.color=Color("#343730");seal.custom_minimum_size=Vector2(82,27);withheld.add_child(seal)
		archive_paper_line(withheld,"WITHHELD",10,stamp,true,82)
	var rule=ColorRect.new();rule.color=Color("#9F998D");rule.custom_minimum_size=Vector2(int(body.get_meta("paper_width",235)),1);body.add_child(rule)
	if not d.recovered:
		archive_paper_line(body,"This classification is registered. Recover its research document in the field to open the complete file. Your own observations are available in the Research Log.",12,ink)
		var lead:Dictionary=d.get("recovery_lead",{})
		if not lead.is_empty():
			archive_paper_line(body,"KNOWN RECOVERY LEAD",11,stamp,true)
			archive_paper_line(body,str(lead.kind)+" / "+str(lead.map),12,ink)
			if not str(lead.context).is_empty():archive_paper_line(body,str(lead.context),11,ink)
		return
	if not str(d.file_source).is_empty():archive_paper_line(body,"Recovered from: "+str(d.file_source),10,ink)
	for passage in d.passages:
		archive_paper_line(body,str(passage.heading).to_upper(),12,stamp,true)
		if passage.redacted:
			var bar=ColorRect.new();bar.color=ink;bar.custom_minimum_size=Vector2(int(body.get_meta("paper_width",235)),8);body.add_child(bar)
			var bar2=ColorRect.new();bar2.color=ink;bar2.custom_minimum_size=Vector2(int(body.get_meta("paper_width",235)*0.72),8);body.add_child(bar2)
			archive_paper_line(body,"Registration required for declassification.",11,stamp)
		else:archive_paper_line(body,str(passage.text),12,ink)
func show_archive_reader(id:String,view:String,filter:String,query:String,affinity:String):
	modal=true;new_layer();layer.name="ResearchArchiveReader"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.RED,34)
	layer.add_child(label("DIRECTORATE  /  DOCUMENT READER",Vector2(22,17),Vector2(436,22),15,PAPER))
	var panel=Control.new();panel.name="ArchiveDocument";panel.position=Vector2(22,46);panel.size=Vector2(436,192);layer.add_child(panel)
	render_archive_document(panel,id,view)
	var up=button("PAGE UP",Vector2(300,50),Vector2(73,21),func():
		var sc=panel.get_node_or_null("SpecimenDocumentScroll") as ScrollContainer
		if sc!=null:sc.scroll_vertical=maxi(0,sc.scroll_vertical-120))
	up.name="ArchivePageUp";layer.add_child(up)
	var down=button("PAGE DOWN",Vector2(377,50),Vector2(77,21),func():
		var sc=panel.get_node_or_null("SpecimenDocumentScroll") as ScrollContainer
		if sc!=null:sc.scroll_vertical+=120)
	down.name="ArchivePageDown";layer.add_child(down)
	var back=button("RETURN TO ARCHIVE",Vector2(22,244),Vector2(436,24),func():show_research_archive(filter,query,id,affinity));back.name="ArchiveReaderReturn";back.set_meta("preferred_focus",true);layer.add_child(back)
func show_research_archive(filter:String="recovered",query:String="",selected:String="",affinity_selected:String=""):
	if not running or battle_animating or state.g.battle!=null:return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="ResearchArchive"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.RED,34)
	layer.add_child(label("DIRECTORATE  /  RESEARCH ARCHIVE",Vector2(22,17),Vector2(300,22),15,PAPER))
	var counts=state.dossier_counts()
	layer.add_child(label(str(counts.recovered)+"/"+str(counts.total)+" FILED  ·  "+str(counts.declassified)+" OPEN",Vector2(322,19),Vector2(136,18),10,BureauTheme.STEEL))
	var search=LineEdit.new();search.name="ArchiveSearch";search.placeholder_text="Search known files";search.text=query;search.position=Vector2(22,46);search.size=Vector2(156,23);search.add_theme_font_size_override("font_size",11);layer.add_child(search)
	var filters=["recovered","awaiting","studied","all"]
	var filter_names=["FILES","FIND","STUDY","ALL"]
	var filter_descriptions=["Recovered documents","Registered specimens with documents still to find","Specimens with committed study evidence","All known records"]
	for i in range(filters.size()):
		var f=filters[i];var tab=button(filter_names[i],Vector2(22+i*39,73),Vector2(37,20),func():show_research_archive(f,search.text,""));decorate_command(tab,"",BureauTheme.STABLE,f==filter);layer.add_child(tab)
		tab.tooltip_text=filter_descriptions[i];tab.accessibility_name=filter_descriptions[i]
	var aff=OptionButton.new();aff.name="ArchiveAffinity";aff.position=Vector2(22,98);aff.size=Vector2(156,22);aff.add_theme_font_size_override("font_size",10);aff.add_item("All affinities")
	for a in ORC.ids():aff.add_item(a)
	aff.select(ORC.ids().find(affinity_selected)+1 if affinity_selected in ORC.ids() else 0);aff.fit_to_longest_item=false;aff.accessibility_name="Filter recovered or registered documents by affinity";aff.add_theme_font_override("font",BureauTheme.HEAD);aff.add_theme_color_override("font_color",PAPER);aff.add_theme_stylebox_override("normal",style(BureauTheme.CHARCOAL,BureauTheme.DIVIDER));layer.add_child(aff);aff.set_deferred("size",Vector2(156,22))
	var list_scroll=ScrollContainer.new();list_scroll.position=Vector2(22,125);list_scroll.size=Vector2(156,113);list_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(list_scroll)
	var list=VBoxContainer.new();list.custom_minimum_size.x=142;list.add_theme_constant_override("separation",3);list_scroll.add_child(list)
	var detail=Control.new();detail.name="ArchiveDocument";detail.position=Vector2(187,46);detail.size=Vector2(270,192);layer.add_child(detail)
	detail.set_meta("expand_archive",func(id:String,view:String):
		var current_affinity=str(ORC.ids()[aff.selected-1]) if aff.selected>0 else ""
		show_archive_reader(id,view,filter,search.text,current_affinity))
	var refresh=func():
		for old in list.get_children():list.remove_child(old);old.queue_free()
		var affinity=str(ORC.ids()[aff.selected-1]) if aff.selected>0 else ""
		var rows=state.dossier_rows(filter,search.text,affinity)
		for rec in rows:
			var record_id=str(rec.id);var title=record_id+"  "+str(rec.name)
			var item=button(str(rec.name)+(" · OPEN" if rec.registered and rec.recovered else " · LOCKED" if rec.recovered else " · FIND"),Vector2.ZERO,Vector2(142,28),func():
				render_archive_document(detail,record_id,"study" if filter=="studied" else "file")
				for row_button in list.get_children():
					if row_button is Button:decorate_command(row_button,"",BureauTheme.STEEL,str(row_button.get_meta("record_id"))==record_id))
			item.set_meta("record_id",record_id);item.name="ArchiveIndex_"+record_id
			item.custom_minimum_size=Vector2(142,28);item.add_theme_font_size_override("font_size",10);item.alignment=HORIZONTAL_ALIGNMENT_LEFT
			var status="Declassified" if rec.recovered and rec.registered else "Restricted" if rec.recovered else "File not recovered"
			if rec.study.get("filed",false):status+=" / Evidence filed"
			item.tooltip_text=title+" / "+status;item.accessibility_name=title+" / "+status;item.icon=ORC.icon(str(rec.affinities[0])) if rec.has("affinities") and not rec.affinities.is_empty() else null;item.expand_icon=true;item.add_theme_constant_override("icon_max_width",14);list.add_child(item)
		var first=selected if rows.any(func(row):return row.id==selected) else str(rows[0].id) if not rows.is_empty() else ""
		render_archive_document(detail,first,"study" if filter=="studied" else "file")
		for row_button in list.get_children():
			if row_button is Button:decorate_command(row_button,"",BureauTheme.STEEL,str(row_button.get_meta("record_id"))==first)
		if rows.is_empty():archive_paper_line(list,"No matching files.",11,PAPER,false,130)
	search.text_changed.connect(func(_text):refresh.call());aff.item_selected.connect(func(_index):refresh.call());refresh.call()
	layer.add_child(button("CASE RECORDS",Vector2(22,244),Vector2(108,24),show_institutional_archive))
	layer.add_child(button("FIELD DOSSIER",Vector2(132,244),Vector2(108,24),func():show_journal("entities")))
	layer.add_child(button("ENTITY REGISTRY",Vector2(242,244),Vector2(108,24),show_registry))
	layer.add_child(button("RETURN",Vector2(352,244),Vector2(106,24),close_panel))
func show_institutional_archive(query:String="",category:String=""):
	if not running or battle_animating or state.g.battle!=null:return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="InstitutionalArchiveIndex"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.AMBER,34)
	layer.add_child(label("DIRECTORATE  /  CASE RECORDS",Vector2(22,17),Vector2(436,23),15,PAPER))
	# Project ONLY the existing authoritative recovered records; an unseen
	# identifier cannot leak through filtering, search results or counts.
	var records=[]
	for id in state.g.get("observations",[]):
		var row=state.institutional_record(str(id))
		if not row.is_empty():records.append(row)
	records.sort_custom(func(a,b):return str(a.id)<str(b.id))
	layer.add_child(label(str(records.size())+" RECOVERED INSTITUTIONAL RECORDS",Vector2(22,43),Vector2(436,18),10,GOLD))
	var search=LineEdit.new();search.name="InstitutionalSearch";search.placeholder_text="Search recovered titles, text or department";search.text=query;search.position=Vector2(22,65);search.size=Vector2(275,23);search.add_theme_font_size_override("font_size",11);layer.add_child(search)
	var categories=OptionButton.new();categories.name="InstitutionalCategory";categories.position=Vector2(304,65);categories.size=Vector2(154,23);categories.add_theme_font_size_override("font_size",10);categories.add_item("All recovered records")
	var codes=[]
	for row in records:
		var code=ArchiveVisual.template_code(str(row.id))
		if not codes.has(code):codes.append(code)
	codes.sort()
	for code in codes:categories.add_item(code)
	categories.select(codes.find(category)+1 if codes.has(category) else 0);categories.fit_to_longest_item=false;categories.accessibility_name="Filter recovered institutional records by document class";layer.add_child(categories)
	var sc=ScrollContainer.new();sc.name="InstitutionalIndexScroll";sc.position=Vector2(22,96);sc.size=Vector2(436,142);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var list=VBoxContainer.new();list.custom_minimum_size.x=420;list.add_theme_constant_override("separation",4);sc.add_child(list)
	var refresh=func():
		for old in list.get_children():list.remove_child(old);old.queue_free()
		var term=search.text.strip_edges().to_lower();var code=codes[categories.selected-1] if categories.selected>0 else ""
		for row in records:
			var record_id=str(row.id);var identified=ArchiveVisual.template_code(record_id)
			if not code.is_empty() and code!=identified:continue
			if not term.is_empty() and not term in (str(row.title)+" "+str(row.department)+" "+str(row.public_body)+" "+identified).to_lower():continue
			var b=button(identified+"    /    "+str(row.title).to_upper()+"     ·     "+str(row.department),Vector2.ZERO,Vector2(420,27),func():
				var last_query=search.text;var last_code=code
				show_institutional_record(record_id,func():show_institutional_archive(last_query,last_code),"RETURN TO CASE RECORDS"))
			b.name="Index_"+record_id;b.custom_minimum_size=Vector2(420,27);b.alignment=HORIZONTAL_ALIGNMENT_LEFT;b.accessibility_name=str(row.title)+", "+ArchiveVisual.title(record_id);b.tooltip_text=b.accessibility_name;decorate_command(b,"dossier",ArchiveVisual.accent(record_id).lightened(.35));list.add_child(b)
		if list.get_child_count()==0:archive_paper_line(list,"No matching recovered records. Inspect optional physical records in the field.",12,PAPER,false,404)
	search.text_changed.connect(func(_value):refresh.call());categories.item_selected.connect(func(_index):refresh.call());refresh.call()
	layer.add_child(button("SPECIMEN ARCHIVE",Vector2(22,244),Vector2(142,24),show_research_archive))
	layer.add_child(button("FIELD DOSSIER",Vector2(170,244),Vector2(142,24),func():show_journal("observations")))
	layer.add_child(button("RETURN TO FIELD",Vector2(318,244),Vector2(140,24),close_panel))

# Recovery is already durably committed by State. This brief, interruptible
# world-space presentation never awards a file, changes registration, or owns progress.
func present_recovered_folio(r:Dictionary):
	var specimen=str(r.ids[0]);var point=str(r.get("point",""))
	var source=world.get_node_or_null("Objects/Point_"+point) as Sprite2D if is_instance_valid(world) else null
	if reduced_scene_motion or not is_instance_valid(source) or source.texture==null:
		refresh_field_objects();show_research_archive("recovered","",specimen);return
	modal=true;queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;held=Vector2i.ZERO;stick=Vector2i.ZERO
	var owner=world;var folio=Sprite2D.new();folio.name="RecoveredFolioVisual";folio.texture=source.texture;folio.texture_filter=source.texture_filter;folio.scale=source.scale;folio.offset=source.offset;folio.position=owner.to_local(source.global_position);folio.z_index=25;owner.add_child(folio)
	refresh_field_objects();play_action_effect("field-scan",true)
	var move=folio.create_tween().set_parallel(true);move.tween_property(folio,"position",folio.position+Vector2(0,-11),.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT);move.tween_property(folio,"scale",folio.scale*1.20,.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT);move.tween_property(folio,"modulate:a",0.0,.22).set_delay(.10)
	await move.finished
	if is_instance_valid(folio):folio.queue_free()
	if is_instance_valid(owner) and world==owner and modal and running:show_research_archive("recovered","",specimen)

# The field packet is a real visible optional object, not a hidden coordinate.
# Region-specific physical folios use original illustrated art; bespoke narrative records retain their own props. The dossier indicator remains discoverable.
func refresh_research_packets(objects:Node,projected:Variant=null):
	var live={}
	for p in (state.field_points() if projected==null else projected):
		if not p.get("research_packet",false):continue
		live[p.id]=p
		var n=objects.get_node_or_null("Point_"+str(p.id))
		var anchor=foot(Vector2i(p.x,p.y))
		if not is_instance_valid(n):
			var art=texture(str(p.asset));var sheet=Sprite2D.new();sheet.name="Point_"+str(p.id);sheet.texture=art;sheet.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;sheet.position=anchor;var folio=str(p.asset).begins_with("archive-folio-");sheet.scale=Vector2.ONE*minf((25.0 if folio else 20.0)/art.get_width(),(19.0 if folio else 16.0)/art.get_height());sheet.offset=Vector2(0,-art.get_height()*.5);sheet.set_meta("point",p);objects.add_child(sheet)
			var marker=Sprite2D.new();marker.name="Marker_"+str(p.id);marker.texture=load("res://assets/ui/icon-dossier.svg");marker.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;marker.position=anchor-Vector2(0,22 if folio else 19);marker.scale=Vector2.ONE*(8.0 if folio else 10.0)/marker.texture.get_width();marker.modulate=Color("#F1C980");marker.z_index=3;objects.add_child(marker)
	for node in objects.get_children():
		var n=str(node.name)
		if not (n.begins_with("Point_research-packet-") or n.begins_with("Marker_research-packet-") or n.begins_with("Point_vestigia-packet-") or n.begins_with("Marker_vestigia-packet-")):continue
		var id=n.trim_prefix("Point_").trim_prefix("Marker_")
		if not live.has(id):objects.remove_child(node);node.queue_free()


# INTERSTITIUM: physical, state-projected interaction anchors; no map replacement.
func set_ordinary_employee_pose(actor:Sprite2D,direction:String="down",action:String="idle",elapsed:float=0.0):
	var profile=State.OrdinaryHours.EMPLOYEE_PROFILE
	var frame=KinesisActors.recruit_frame(int(profile.base),direction,action,KinesisActors.recruit_index(int(profile.base),action,elapsed,reduced_scene_motion))
	if frame==null:
		actor.texture=RecruitAppearance.sprite_texture(profile,direction,0)
		actor.material=RecruitAppearance.material(profile,false);PoseLibrary.fit_static_world(actor,36.0);return
	actor.texture=frame
	if actor.get_meta("maren_action","")!=action:
		actor.material=RecruitAppearance.motion_material(profile,action);actor.set_meta("maren_action",action)
	actor.scale=Vector2.ONE*(36.0/164.0);actor.offset=Vector2(0,104-188)
# An actual authored directional gesture, not universal bobbing. The visible
# workplace actor uses immutable cached frames and never alters collision or
# its native point. Near the recruit she turns to acknowledge them.
func tick_maren_workstation():
	if busy or field_transitioning or not is_instance_valid(world):return
	var actor=world.get_node_or_null("Objects/Point_ordinary-employee") as Sprite2D
	if not is_instance_valid(actor) or not actor.get_meta("maren_workstation",false):return
	var profile=State.OrdinaryHours.EMPLOYEE_PROFILE;var phase=fposmod(world_time,5.2)
	var direction="up";var action="interact" if phase<.67 else "idle";var elapsed=phase if action=="interact" else phase-.67
	var low=reduced_scene_motion or audio_suspended or modal
	if is_instance_valid(player) and actor.position.distance_to(player.position)<=45.0:
		var d=player.position-actor.position;direction=("down" if d.y>=0 else "up") if absf(d.y)>=absf(d.x) else ("right" if d.x>=0 else "left")
		action="idle";elapsed=world_time
	if low:action="idle";elapsed=0.0
	var frame=KinesisActors.recruit_index(int(profile.base),action,elapsed,low)
	var token=direction+":"+action+":"+str(frame)
	if actor.get_meta("maren_work_frame","")==token:return
	actor.set_meta("maren_work_frame",token);set_ordinary_employee_pose(actor,direction,action,elapsed)
func play_ordinary_employee_arrival():
	var actor=world.get_node_or_null("Objects/Point_ordinary-employee") as Sprite2D
	if not is_instance_valid(actor):return
	var pt=actor.get_meta("point");var destination=Vector2i(pt.x,pt.y)
	var doors=state.map_data().doors.filter(func(d):return d.to=="orientation")
	if doors.is_empty():return
	var origin=Vector2i(doors[0].x,doors[0].y)
	var route=State.DirectorateContinuity.walk_route(state,origin,destination)
	if route.is_empty():return
	busy=true;actor.position=foot(origin)
	var elapsed=0.0
	for cell in route:
		if not is_instance_valid(actor):break
		var a=actor.position;var b=foot(cell);var delta=b-a
		var direction="down" if delta.y>0 else "up" if delta.y<0 else "right" if delta.x>0 else "left"
		var motion=actor.create_tween();motion.tween_method(func(t:float):
			if is_instance_valid(actor):actor.position=a.lerp(b,t);set_ordinary_employee_pose(actor,direction,"walk",elapsed+t*.20)
		,0.0,1.0,.20)
		await motion.finished;elapsed+=.20
	if is_instance_valid(actor):set_ordinary_employee_pose(actor,"up" if pt.get("workstation",false) else "down")
	busy=false
func project_ordinary_hours(objects:Node2D,projected:Variant=null):
	var seen={}
	for p in (state.field_points() if projected==null else projected):
		if not p.get("ordinary_hours",false):continue
		var id=str(p.id);seen[id]=true
		var sprite=objects.get_node_or_null("Point_"+id) as Sprite2D
		if sprite==null:
			sprite=Sprite2D.new();sprite.name="Point_"+id;sprite.texture=texture(str(p.asset));sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			if sprite.texture==null:continue
			sprite.position=foot(Vector2i(p.x,p.y));sprite.scale=Vector2.ONE*minf(float(p.width)/sprite.texture.get_width(),float(p.height)/sprite.texture.get_height())
			sprite.offset=Vector2(0,-sprite.texture.get_height()*.5);sprite.set_meta("point",p);sprite.set_meta("ordinary_hours",true);objects.add_child(sprite)
			if id=="ordinary-employee":
				set_ordinary_employee_pose(sprite,"up" if p.get("workstation",false) else "down")
				sprite.set_meta("maren_workstation",bool(p.get("workstation",false)))
			if id=="ordinary-manifestation":
				configure_creature_pose(sprite,State.OrdinaryHours.SPECIES)
				if state.g.ordinaryHours.badge_removed:
					sprite.position+=Vector2(9,-10);sprite.rotation=0.0 if reduced_scene_motion else -.07;sprite.set_meta("ordinary_follow_badge",true)
				elif not reduced_scene_motion:
					sprite.modulate.a=0.0;sprite.create_tween().tween_property(sprite,"modulate:a",1.0,.8)
		sprite.visible=true
	for child in objects.get_children():
		if child.has_meta("ordinary_hours") and not seen.has(str(child.name).trim_prefix("Point_")):
			objects.remove_child(child);child.queue_free()
	project_ordinary_office(objects)
	project_ordinary_badge(objects)

# The credential remains visible on the existing reader only while the native
# case is active. The actor follows the credential, not the employee. This is
# visual-only; nearby checks retain the original authored interaction anchor.
func project_ordinary_badge(objects:Node2D):
	if state.g.map!="orientation":return
	var c=state.g.ordinaryHours
	var badge=objects.get_node_or_null("OrdinaryBadgeOnTray") as Sprite2D
	var active=c.phase=="manifested" and c.badge_removed
	if not active:
		if is_instance_valid(badge):objects.remove_child(badge);badge.queue_free()
		return
	if not is_instance_valid(badge):
		badge=Sprite2D.new();badge.name="OrdinaryBadgeOnTray"
		badge.texture=texture("ordinary-badge");badge.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		badge.position=foot(Vector2i(14,7))+Vector2(10,-16)
		badge.scale=Vector2.ONE*(18.0/badge.texture.get_width());badge.rotation=-.10;badge.z_index=4;objects.add_child(badge)
	var entity=objects.get_node_or_null("Point_ordinary-manifestation") as Sprite2D
	if is_instance_valid(entity) and not entity.get_meta("ordinary_follow_badge",false):
		entity.set_meta("ordinary_follow_badge",true)
		var target=foot(Vector2i(14,8))+Vector2(9,-10)
		if reduced_scene_motion:entity.position=target
		else:
			var move=entity.create_tween();move.tween_property(entity,"position",target,.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
			move.parallel().tween_property(entity,"rotation",-.07,.55)

# The disputed office is an architectural aperture, not a new traversable
# room. Its shape is cropped from the canonical painted scene, including the
# original cracked masonry, desk, luggage and nested window. State remains
# the sole authority for the reader, consent, passage and case outcomes.
func project_ordinary_office(objects:Node2D):
	if state.g.map!="orientation":return
	var phase=str(state.g.ordinaryHours.phase)
	var opened=phase=="manifested"
	var group=objects.get_node_or_null("OrdinaryOfficeThreshold") as Node2D
	if not is_instance_valid(group):
		if phase not in ["ready","controlled","manifested"]:return
		var art=load("res://assets/cinematic/illustrations/ordinary-office-reveal.webp") as Texture2D
		if art==null:return
		group=Node2D.new();group.name="OrdinaryOfficeThreshold"
		# Anchor against the east masonry above the real lab doorway. The full
		# opening stays below the HUD and clear of June’s workstation.
		group.position=Vector2(18.6*24.0,4.9*24.0)
		var aperture=Polygon2D.new();aperture.name="OfficeAperture";aperture.texture=art;aperture.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;aperture.antialiased=true
		var source=PackedVector2Array([Vector2(1140,0),Vector2(850,104),Vector2(796,171),Vector2(753,276),Vector2(730,363),Vector2(716,452),Vector2(697,545),Vector2(1046,649),Vector2(1063,564),Vector2(1079,453),Vector2(1096,349),Vector2(1111,235),Vector2(1128,117)])
		var cut=PackedVector2Array()
		for v in source:cut.append(Vector2((v.x-918.0)*.142,(v.y-649.0)*.107))
		aperture.polygon=cut;aperture.uv=source;group.add_child(aperture)
		# Warm reflected light belongs to the aperture and vanishes with it.
		var grad=Gradient.new();grad.colors=PackedColorArray([Color(.97,.73,.36,.17),Color(.97,.73,.36,.0)])
		var splash=GradientTexture2D.new();splash.gradient=grad;splash.fill=GradientTexture2D.FILL_RADIAL;splash.fill_from=Vector2(.5,.5);splash.fill_to=Vector2(1,.5);splash.width=96;splash.height=64
		var lamp=Sprite2D.new();lamp.name="OfficeLightSpill";lamp.texture=splash;lamp.position=Vector2(0,5);lamp.scale=Vector2(.75,.38);lamp.z_index=-1;group.add_child(lamp)
		objects.add_child(group);group.visible=opened;group.set_meta("office_open",opened);group.set_meta("office_art",true)
		return
	var was_open=bool(group.get_meta("office_open",false))
	if reduced_scene_motion:
		var active_tween=group.get_meta("office_tween") if group.has_meta("office_tween") else null
		if active_tween is Tween and active_tween.is_valid():active_tween.kill()
		group.visible=opened;group.scale=Vector2.ONE;group.modulate.a=1.0;group.set_meta("office_open",opened);return
	if opened==was_open:return
	group.set_meta("office_open",opened)
	var old=group.get_meta("office_tween") if group.has_meta("office_tween") else null
	if old is Tween and old.is_valid():old.kill()
	group.show()
	if opened:group.scale.x=.04;group.modulate.a=.2
	var transition=group.create_tween().set_parallel(true)
	group.set_meta("office_tween",transition)
	transition.tween_property(group,"scale:x",1.0 if opened else .04,.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	transition.tween_property(group,"modulate:a",1.0 if opened else .0,.48)
	transition.chain().tween_callback(func():
		if is_instance_valid(group) and not bool(group.get_meta("office_open",false)):group.hide())

# The player touches the actual rendered reader's power control. Both the
# accessibility action and the ordinary mouse target use the existing native
# commit function. No alternate state owner or fake success path.
func make_ordinary_object(mode:String,powered:bool,enabled:bool)->Control:
	var tool=preload("res://scripts/LiveObservationInstrument.gd").new()
	tool.name="PhysicalOrdinary";tool.position=Vector2(9,32);tool.size=Vector2(462,191);tool.configure(mode,powered,enabled,reduced_scene_motion);layer.add_child(tool)
	tool.exit_requested.connect(close_panel)
	return tool
func show_ordinary_designation_instrument(offer:Dictionary,feedback:String=""):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="OrdinaryDesignationInstrument"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.AMBER,31)
	var c=state.g.ordinaryHours
	var active=c.phase=="manifested"
	var can_test=c.phase=="controlled" and c.control and c.consent and c.return_verified
	layer.add_child(label("ORDINARY HOURS / PORTABLE DESIGNATION READER",Vector2(14,10),Vector2(452,20),13,GOLD))
	var tool=make_ordinary_object("panel",active,active or can_test)
	var conditions="CONTROL "+("VERIFIED" if c.control else "PENDING")+" / CONSENT "+("GIVEN" if c.consent else "PENDING")+" / RETURN "+("VERIFIED" if c.return_verified else "PENDING")
	layer.add_child(label(conditions,Vector2(14,224),Vector2(452,17),9,GOLD))
	var line=label(feedback if not feedback.is_empty() else "Power contact: "+("disconnect the reader" if active else "energize the disputed designation" if can_test else "locked until independent conditions are met"),Vector2(14,244),Vector2(345,33),9,PAPER);line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(line)
	tool.readout.connect(func(t):if is_instance_valid(line):line.text=t)
	tool.operated.connect(func(action):
		if is_instance_valid(layer) and layer.get_node_or_null("PhysicalOrdinary")==tool:commit_ordinary_hours("ordinary-panel",action))
	layer.add_child(button("STEP BACK",Vector2(366,253),Vector2(100,22),close_panel))
func show_ordinary_badge_experiment(offer:Dictionary,feedback:String=""):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="OrdinaryBadgeExperiment"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.AMBER,31)
	layer.add_child(label("ORDINARY HOURS / VOLUNTARY BADGE TEST",Vector2(14,10),Vector2(452,20),13,GOLD))
	var tool=make_ordinary_object("badge",true,true)
	var portrait=image(layer,speaker_portrait("maren"),Vector2(16,51),Vector2(64,66));portrait.material=RecruitAppearance.material(State.OrdinaryHours.EMPLOYEE_PROFILE,true);portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(label("MAREN",Vector2(19,118),Vector2(70,13),9,GOLD))
	var clue=label("Maren can set the credential down voluntarily. It remains hers.",Vector2(14,226),Vector2(452,18),9,PAPER);clue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(clue)
	var line=label(feedback if not feedback.is_empty() else "Move the badge onto the independent tray, then press its physical record contact.",Vector2(14,247),Vector2(345,30),9,GOLD);line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(line)
	tool.readout.connect(func(t):if is_instance_valid(line):line.text=t)
	tool.operated.connect(func(action):
		if is_instance_valid(layer) and layer.get_node_or_null("PhysicalOrdinary")==tool:commit_ordinary_hours("ordinary-employee",action))
	layer.add_child(button("STEP BACK",Vector2(366,253),Vector2(100,22),close_panel))
func show_ordinary_badge_observation(offer:Dictionary,feedback:String=""):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="OrdinaryBadgeObservation"
	bureau_surface(layer,Vector2(4,4),Vector2(472,280),BureauTheme.AMBER,31)
	layer.add_child(label("ORDINARY HOURS / INDEPENDENT OPTICAL COMPARISON",Vector2(14,10),Vector2(452,20),12,GOLD))
	var resolved_evidence=state.g.ordinaryHours.response_observed
	var tool=make_ordinary_object("resolve" if resolved_evidence else "observe",true,true)
	var portrait=image(layer,speaker_portrait("maren"),Vector2(13,50),Vector2(65,68));portrait.material=RecruitAppearance.material(State.OrdinaryHours.EMPLOYEE_PROFILE,true);portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var sprite=image(layer,battle_actor_texture("AWE-022-front"),Vector2(402,48),Vector2(65,70));sprite.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(label("MAREN",Vector2(17,120),Vector2(68,13),9,GOLD))
	layer.add_child(label("TRAY / ENTITY",Vector2(388,120),Vector2(88,13),9,GOLD))
	var clue=label("Both witnesses agree. Pull the independent isolation connector, or disconnect the power to retreat." if resolved_evidence else "Slide the actual optical carriage to both witnesses, then press the record contact.",Vector2(14,226),Vector2(452,18),9,PAPER);clue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(clue)
	var line=label(feedback if not feedback.is_empty() else "The witness relation is established." if resolved_evidence else "Two independent observations required.",Vector2(14,248),Vector2(243,30),9,GOLD);line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(line)
	tool.readout.connect(func(t):if is_instance_valid(line):line.text=t)
	tool.operated.connect(func(action):
		if is_instance_valid(layer) and layer.get_node_or_null("PhysicalOrdinary")==tool:commit_ordinary_hours("ordinary-manifestation",action))
	var battle=button("ENCOUNTER",Vector2(258,253),Vector2(101,22),func():commit_ordinary_hours("ordinary-manifestation","battle"));battle.name="OrdinaryBadgeBattle";layer.add_child(battle)
	layer.add_child(button("STEP BACK",Vector2(366,253),Vector2(100,22),close_panel))

# Take the native evidence categories out of miscellaneous text buttons.
# Only the duplicate annotation is manipulated; actual documents stay intact.
func show_ordinary_document_desk(offer:Dictionary,feedback:String=""):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="OrdinaryDocumentDesk"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),BureauTheme.AMBER,30)
	var id=str(offer.id);var read_only=offer.get("options",[]).any(func(o):return str(o[1])=="inspect")
	layer.add_child(label("ORDINARY HOURS / PRESERVED EVIDENCE",Vector2(14,12),Vector2(452,20),13,GOLD))
	var source:Array[Texture2D]=[]
	if id=="ordinary-plan":source=[texture("ordinary-evidence-003"),texture("ordinary-evidence-004")]
	else:source=[texture("ordinary-evidence-001" if id=="ordinary-transfer" else "ordinary-evidence-002")]
	var tool=preload("res://scripts/LiveArchiveInstrument.gd").new();tool.name="LiveArchiveInstrument"
	tool.configure("ordinary",source,read_only,reduced_scene_motion);tool.position=Vector2(10,34);tool.size=Vector2(460,170);layer.add_child(tool)
	var body_text=str(offer.message);var boundary=body_text.find(". ")
	if boundary>=0:body_text=body_text.substr(0,boundary+1)+"\n"+body_text.substr(boundary+2)
	var message=label(body_text,Vector2(14,207),Vector2(452,34),9,PAPER);message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(message)
	var initial="Examine the mounted original pages, then press the record contact." if read_only else "Drag the category tag to the annotation copy, then press record."
	var hint=label(feedback if not feedback.is_empty() else initial,Vector2(14,243),Vector2(344,30),9,GOLD);hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(hint)
	tool.cue_changed.connect(func(t):if is_instance_valid(hint):hint.text=t)
	tool.submitted.connect(func(payload):commit_ordinary_hours(id,str(payload[0])))
	tool.exit_requested.connect(close_panel)
	layer.add_child(button("STEP BACK",Vector2(366,253),Vector2(100,22),close_panel))
	call_deferred("focus_memetic_workbench",tool)

func show_ordinary_hours_panel(offer:Dictionary,feedback:String=""):
	if offer.is_empty():close_panel();return
	if offer.get("kind")=="dialogue":handle(offer);return
	if str(offer.get("id",""))=="ordinary-panel":show_ordinary_designation_instrument(offer,feedback);return
	var o_id=str(offer.get("id",""));var o_actions=offer.get("options",[])
	if o_id in ["ordinary-transfer","ordinary-access","ordinary-plan"] and o_actions.any(func(o):return str(o[1]) in ["inspect","authorization"]):show_ordinary_document_desk(offer,feedback);return
	if o_id=="ordinary-employee" and o_actions.any(func(o):return str(o[1])=="separate_badge"):show_ordinary_badge_experiment(offer,feedback);return
	if o_id=="ordinary-manifestation" and o_actions.any(func(o):return str(o[1]) in ["observe","separate"]):show_ordinary_badge_observation(offer,feedback);return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="OrdinaryHoursCase"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.AMBER,30)
	layer.add_child(label("ORDINARY HOURS / "+str(offer.speaker),Vector2(19,17),Vector2(440,18),13,GOLD))
	var id=str(offer.id);var pt=state.field_points().filter(func(p):return str(p.id)==id)
	if id=="ordinary-lab" and state.g.ordinaryHours.phase=="ready" and available_music.has("rv_hypothesis"):request_narrative_music("rv_hypothesis")
	if id=="ordinary-plan":
		for i in range(2):
			var draw=image(layer,texture("ordinary-evidence-00"+str(3+i)),Vector2(20+i*73,50),Vector2(71,116));draw.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	elif id in ["ordinary-transfer","ordinary-access"]:
		var draw=image(layer,texture("ordinary-evidence-001" if id=="ordinary-transfer" else "ordinary-evidence-002"),Vector2(20,49),Vector2(148,126));draw.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	elif id=="ordinary-employee":
		var art=image(layer,speaker_portrait("maren"),Vector2(20,49),Vector2(148,126));art.material=RecruitAppearance.material(State.OrdinaryHours.EMPLOYEE_PROFILE,true);art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	elif not pt.is_empty():
		var art=image(layer,texture(str(pt[0].asset)),Vector2(20,49),Vector2(148,126));art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var sc=ScrollContainer.new();sc.position=Vector2(177,46);sc.size=Vector2(272,135);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var next_goal=State.OrdinaryHours.objective(state.g)
	var body=Label.new();body.text=feedback+"\n\nNEXT: "+next_goal if not feedback.is_empty() else str(offer.message);body.custom_minimum_size.x=260;body.add_theme_font_size_override("font_size",12);body.add_theme_color_override("font_color",PAPER);body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;sc.add_child(body)
	var opts=offer.get("options",[]).duplicate(true);opts.append(["CONTINUE" if not feedback.is_empty() and opts.is_empty() else "LEAVE",""])
	for i in range(opts.size()):
		var action_id=str(opts[i][1]);var x=20+float(i%2)*222;var y=189+int(i/2)*27
		var b=button(str(opts[i][0]),Vector2(x,y),Vector2(215,24),func():
			if action_id.is_empty():close_panel();return
			commit_ordinary_hours(id,action_id))
		b.name="OrdinaryAction_"+action_id;b.set_meta("preferred_focus",i==0);layer.add_child(b)
func commit_ordinary_hours(id:String,action_id:String):
	if id=="ordinary-start" and action_id=="start" and state.next_chapter_available("ordinary") and not state.g.interference.committed.has("INT-10"):
		begin_postcredits();return
	var result=state.ordinary_hours_action(id,action_id)
	if not result.get("ok",false):show_ordinary_hours_panel(state.ordinary_hours_offer(id),str(result.get("message","Conditions changed.")));return
	close_panel();refresh_field_objects();refresh_hud()
	if action_id=="close" and result.kind=="dialogue" and state.next_chapter_available("alder"):
		show_pages(result.pages,func():next_chapter_scene("alder"));return
	if result.kind=="ordinaryHoursResult":
		var next=state.ordinary_hours_offer(id)
		if next.is_empty():show_panel("ORDINARY HOURS",str(result.message),[["CONTINUE",close_panel]])
		else:show_ordinary_hours_panel(next,str(result.message))
	else:handle(result)

# The authored Meridian kit remains a world-visible object. The status lamp
# projects a native observation receipt instead of a separate animation state.
func ensure_meridian_field_case(objects:Node2D,p:Dictionary)->Sprite2D:
	var n=objects.get_node_or_null("Point_"+p.id) as Sprite2D
	if n==null:
		n=Sprite2D.new();n.name="Point_"+p.id;n.position=foot(Vector2i(p.x,p.y));n.set_meta("point",p);objects.add_child(n)
		var marker=Polygon2D.new();marker.name="Marker_"+p.id;marker.position=n.position+Vector2(0,-31);marker.color=GOLD;marker.polygon=PackedVector2Array([Vector2(0,-3),Vector2(3,0),Vector2(0,3),Vector2(-3,0)]);objects.add_child(marker)
	return n

func project_meridian_field_case(n:Sprite2D,paused:bool):
	if n==null:return
	if not n.has_meta("meridian_field_case"):
		n.texture=texture("meridian-equipment-case");n.region_enabled=false;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		n.scale=Vector2.ONE*minf(34.0/n.texture.get_width(),27.0/n.texture.get_height());n.offset=Vector2(0,-n.texture.get_height()*.5)
		var seal=Sprite2D.new();seal.name="MeridianSeal";seal.texture=load("res://assets/ui/meridian/meridian-primary.png");seal.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		seal.position=Vector2(3,-80);seal.scale=Vector2.ONE*86.0/seal.texture.get_width();n.add_child(seal)
		var lamp=Polygon2D.new();lamp.name="MeridianStatusLamp";lamp.position=Vector2(142,-78);lamp.polygon=PackedVector2Array([Vector2(-16,-5),Vector2(16,-5),Vector2(16,5),Vector2(-16,5)]);n.add_child(lamp)
		n.set_meta("meridian_field_case",true)
	var status=n.get_node_or_null("MeridianStatusLamp") as Polygon2D
	if status!=null:status.color=Color("#353b3d") if paused else Color("#82cdbb")
	n.set_meta("meridian_status","PAUSED" if paused else "PASSIVE MONITORING")

func project_alder_basin(objects:Node2D,projected:Variant=null):
	var dynamic=objects.get_node_or_null("Point_alder-assignment") as Sprite2D
	var pts=(state.field_points() if projected==null else projected).filter(func(p):return str(p.id).begins_with("alder-"))
	var ids=pts.map(func(p):return p.id)
	if pts.any(func(p):return p.id=="alder-assignment"):
		var p=pts.filter(func(q):return q.id=="alder-assignment")[0]
		if dynamic==null:
			dynamic=Sprite2D.new();dynamic.name="Point_alder-assignment";dynamic.texture=texture(p.asset);dynamic.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;dynamic.position=foot(Vector2i(p.x,p.y));dynamic.scale=Vector2.ONE*minf(27.0/dynamic.texture.get_width(),23.0/dynamic.texture.get_height());dynamic.offset=Vector2(0,-dynamic.texture.get_height()*.5);objects.add_child(dynamic)
		dynamic.set_meta("point",p);dynamic.visible=true
	elif dynamic!=null:dynamic.visible=false
	if state.g.map not in State.AlderBasin.MAPS:return
	for p in state.map_data().points:
		if p.get("alder_legacy",false):
			var old=objects.get_node_or_null("Point_"+p.id)
			if old!=null:old.visible=false
			var marker=objects.get_node_or_null("Marker_"+p.id)
			if marker!=null:marker.visible=false
			continue
		if not str(p.id).begins_with("alder-"):continue
		var n=objects.get_node_or_null("Point_"+p.id) as Sprite2D
		if p.id=="alder-meridian-case" and p.id in ids:n=ensure_meridian_field_case(objects,p)
		var mark=objects.get_node_or_null("Marker_"+p.id)
		if n!=null:
			n.visible=p.id in ids
			if p.id=="alder-meridian-case" and n.visible:project_meridian_field_case(n,state.g.observations.has("vestigia-meridian-alder-pause"))
			if p.id=="alder-guardian" and n.visible and not n.has_meta("alder_pose"):
				n.texture=battle_actor_texture("occupant/phase-1");n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
				n.scale=Vector2.ONE*minf(72.0/n.texture.get_width(),68.0/n.texture.get_height());n.offset=Vector2(0,-n.texture.get_height()*.5);n.set_meta("point",p)
				configure_creature_pose(n,State.Occupant.ID);n.set_meta("alder_pose",true)
			if p.id in ["alder-theo","alder-resident"]:
				n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
				n.scale=Vector2.ONE*minf(float(p.get("width",24))/n.texture.get_width(),float(p.get("height",34))/n.texture.get_height());n.offset=Vector2(0,-n.texture.get_height()*.5)
			if p.id=="alder-trail-test" and not n.has_meta("ordinary_survey_equipment"):
				var survey_art=texture("routework-survey")
				n.texture=survey_art;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;n.scale=Vector2.ONE*minf(36.0/survey_art.get_width(),34.0/survey_art.get_height());n.offset=Vector2(0,-survey_art.get_height()*.5);n.set_meta("ordinary_survey_equipment",true)
			if p.id=="alder-old-address":
				var step_texture=texture("alder-empty-step" if state.g.alderBasin.phase in ["resolved","closed"] else "alder-kettle-step")
				n.texture=step_texture;n.scale=Vector2.ONE*minf(30.0/step_texture.get_width(),20.0/step_texture.get_height());n.offset=Vector2(0,-step_texture.get_height()*.5);n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
			if p.id=="alder-current-address":
				var returned=objects.get_node_or_null("AlderReturnedKettle") as Sprite2D
				if state.g.alderBasin.phase in ["resolved","closed"]:
					if returned==null:
						returned=Sprite2D.new();returned.name="AlderReturnedKettle";returned.texture=texture("alder-kettle-step")
						returned.scale=Vector2.ONE*minf(30.0/returned.texture.get_width(),20.0/returned.texture.get_height());returned.offset=Vector2(0,-returned.texture.get_height()*.5);returned.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
						returned.position=n.position+Vector2(-22,-17);objects.add_child(returned)
					returned.visible=true
				elif returned!=null:returned.visible=false
		if mark!=null:
			var c=state.g.alderBasin
			var archived={"alder-receipt":c.records.has("receipt"),"alder-old-address":c.records.has("old_address"),"alder-current-address":c.records.has("current_address"),"alder-square-report":state.g.observations.has("alder_square_report"),"alder-square-theo":state.g.observations.has("alder_square_commit"),"alder-trail-a":state.g.observations.has("alder_trail_a"),"alder-trail-b":state.g.observations.has("alder_trail_b"),"alder-trail-test":state.g.observations.has("alder_trail_commit"),"alder-marker":c.marker,"alder-rhea":c.rhea,"alder-resident":c.phase=="closed"}
			var relay=state.g.deadAirChapter.relay
			for key in ["flood_log","rain_gauge","retained_phrase"]:archived["chapter2-relay-"+key]=relay.records.has(key)
			archived["chapter2-relay-lena"]=relay.consent
			archived["chapter2-relay-compare"]=relay.phase!="collecting"
			archived["chapter2-relay-recorder"]=relay.phase in ["resolved","closed"]
			archived["chapter2-relay-route"]=not str(relay.route).is_empty()
			archived["chapter2-relay-return"]=state.g.interference.committed.has("INT-13")
			mark.visible=p.id in ids and not archived.get(p.id,false)
			if p.id=="alder-guardian" and n!=null and n.texture!=null:mark.position=n.position-Vector2(0,n.texture.get_height()*n.scale.y+7)
	# The unique manifestation withdraws entirely after either resolution.
	# A completed historical Latchling receipt remains valid in the save but
	# never projects a recycled species into the redesigned orchard.
	var settled=objects.get_node_or_null("AlderSettledGuardian") as Sprite2D
	if settled!=null:settled.visible=false

# Physical manipulation is a presentation path to the same chapter actions.
# Leaving before submission never records anything.
func show_memetic_workbench(offer:Dictionary,mode:String,phase:String="handle",feedback:String=""):
	var id=str(offer.id);var row=State.DeadAirChapter.Domain.spec_for_point(id)
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="MemeticWorkbenchCase"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),BureauTheme.AMBER,30)
	layer.add_child(label("DEAD AIR / "+str(row.title).to_upper(),Vector2(15,12),Vector2(450,20),13,GOLD))
	var tool=preload("res://scripts/LiveDeadAirWorkbench.gd").new()
	tool.name="LiveDeadAirWorkbench";tool.configure(mode,int(row.points.find(id)),reduced_scene_motion,phase)
	tool.position=Vector2(10,42);tool.size=Vector2(460,185);layer.add_child(tool)
	if mode=="woods" and is_instance_valid(action_audio):
		var audition=preload("res://scripts/AftervoiceAudition.gd").new();audition.attach(tool,self)
		layer.add_child(button("REPLAY SOURCE",Vector2(14,254),Vector2(132,22),func():audition.sound("echo012")))
		layer.add_child(button("REPLAY DRAFT",Vector2(152,254),Vector2(132,22),func():audition.audition(tool.order)))
	var sample={"studio":"slip","archive":"reel"+str(tool.stage_index),"chamber":"plug"}.get(mode,"") if phase=="handle" else ""
	tool.operated.connect(func(action):commit_alder_case(id,action,str(sample)))
	var instructions={"woods":"Rearrange the three echo carriers to match Lena’s original phrase. Press the brass COMPARE contact.","studio":"Look at the dark lamp. Drag the statement that matches what you see to the microphone.","archive":"Keep the recording separate. Lift its original reel into its evidence sleeve.","chamber":"Compare the two rhythms. Move the shared-clock lead to the independent battery."}
	var phase_hint={"verify":"Compare both statements. Press the physical record contact.","attest":"The independent records are complete. Press the physical record contact.","sync":"Move the plug to the shared clock socket to test synchronization."}
	var hint=label(feedback if not feedback.is_empty() else phase_hint.get(phase,instructions[mode]),Vector2(14,229),Vector2(452,23),9,PAPER);hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(hint)
	tool.cue_changed.connect(func(t):if is_instance_valid(hint):hint.text=t)
	tool.exit_requested.connect(close_panel)
	layer.add_child(button("STEP BACK",Vector2(366,254),Vector2(100,22),close_panel))
	call_deferred("focus_memetic_workbench",tool)
func focus_memetic_workbench(tool:Control):
	if is_instance_valid(tool) and is_instance_valid(layer) and layer.is_ancestor_of(tool):tool.grab_focus()

func show_memetic_intervention(offer:Dictionary,mode:String,feedback:String=""):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="MemeticInterventionCase"
	var id=str(offer.id);var row=State.DeadAirChapter.Domain.spec_for_point(id)
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),BureauTheme.AMBER,30)
	layer.add_child(label("DEAD AIR / "+str(row.title).to_upper(),Vector2(15,12),Vector2(450,20),13,GOLD))
	var tool=preload("res://scripts/LiveMemeticIntervention.gd").new()
	tool.name="LiveMemeticIntervention";tool.configure(mode,reduced_scene_motion);tool.position=Vector2(10,42);tool.size=Vector2(460,185);layer.add_child(tool)
	if mode=="assembly":tool.configure_audio(effects_volume_db,audio_suspended)
	var instructions={"approach":"Slide the frame until the scratches match. Compare the sign distances to Theo’s road survey.","assembly":"Lower the chorus until the lone witness is clear. Press RECORD.","threshold":"Move the probe between the two terminals. Which still reads with the main cutout open?","interior":"Move the transit pin. Watch which aperture reveals a usable platform."}
	var hint=label(feedback if not feedback.is_empty() else instructions[mode],Vector2(14,229),Vector2(452,24),9,PAPER);hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;hint.max_lines_visible=2;layer.add_child(hint)
	tool.cue_changed.connect(func(t):if is_instance_valid(hint):hint.text=t)
	tool.operated.connect(func(action):
		if mode=="assembly" and tool.tactility_chorus and action=="memetic_wrong":
			var bad=state.chapter2_action(id,action)
			if not bad.get("ok",false):tool.recover_wrong(str(bad.get("message","The witness is still masked.")));return
		commit_alder_case(id,action))
	tool.exit_requested.connect(close_panel)
	layer.add_child(button("STEP BACK",Vector2(366,254),Vector2(100,22),close_panel))
	call_deferred("focus_memetic_workbench",tool)
func show_alder_evidence(offer:Dictionary):
	show_live_field_evidence(offer,"evidence")
func show_alder_survey(offer:Dictionary,feedback:String=""):
	show_live_field_evidence(offer,"survey",feedback)
func show_relay_warning_workbench(offer:Dictionary):
	show_live_field_evidence(offer,"warning")
func show_live_field_evidence(offer:Dictionary,kind:String,feedback:String=""):
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="LiveFieldEvidenceCase"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),BureauTheme.AMBER,30)
	var titles={"evidence":"THEO / THREE INDEPENDENT RECORDS","survey":"ALDER BASIN / TWO SURVEYS","warning":"RELAY 06 / WARNING CIRCUIT"}
	layer.add_child(label(titles[kind],Vector2(15,12),Vector2(450,20),13,GOLD))
	var tool=preload("res://scripts/LiveFieldEvidence.gd").new();tool.name="LiveFieldEvidence"
	tool.configure(kind,reduced_scene_motion,state.map_data() if kind=="survey" else {})
	tool.position=Vector2(10,42);tool.size=Vector2(460,185);layer.add_child(tool)
	var instructions={"evidence":"Place each recovered record under the fact it supports. Press the record contact.","survey":"Place both markers at their measured E/S bearings. Pin the stable reference.","warning":"Connect the upper monitor or the lower advisory. File using the physical contact."}
	var hint=label(feedback if not feedback.is_empty() else instructions[kind],Vector2(14,229),Vector2(452,23),9,PAPER);hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(hint)
	tool.cue_changed.connect(func(t):if is_instance_valid(hint):hint.text=t)
	tool.operated.connect(func(action):commit_alder_case(str(offer.id),action))
	tool.exit_requested.connect(close_panel)
	layer.add_child(button("STEP BACK",Vector2(366,254),Vector2(100,22),close_panel))
	call_deferred("focus_memetic_workbench",tool)
func show_alder_case(offer:Dictionary,feedback:String=""):
	if offer.is_empty():close_panel();return
	if str(offer.id)=="chapter2-relay-morrowcall" and offer.get("options",[]).any(func(o):return str(o[1])=="relay_battle"):
		show_boss_approach("MORROWCALL / THE LAST CALLER",str(offer.message) if feedback.is_empty() else feedback,"chapter2-relay-morrowcall",[["APPROACH THE MANIFESTATION",func():commit_alder_case("chapter2-relay-morrowcall","relay_battle")]],"VALE / COMMS");return
	if str(offer.id)=="chapter2-relay-route" and offer.get("options",[]).any(func(o):return str(o[1])=="relay_preserve"):
		show_relay_warning_workbench(offer);return
	if str(offer.id)=="alder-theo" and offer.get("options",[]).any(func(o):return str(o[1])=="compare"):
		show_alder_evidence(offer);return
	if str(offer.id)=="alder-trail-test" and offer.get("options",[]).any(func(o):return str(o[1])=="region_commit"):
		show_alder_survey(offer,feedback);return
	var chapter2=str(offer.id).begins_with("chapter2-")
	if chapter2 and offer.get("options",[]).any(func(o):return str(o[1])=="memetic_commit"):
		var row=State.DeadAirChapter.Domain.spec_for_point(str(offer.id))
		if str(row.get("id","")) in ["approach","assembly","threshold","interior"]:
			show_memetic_intervention(offer,str(row.id),feedback);return
		if str(row.get("id","")) in ["studio","archive","chamber"]:
			show_memetic_workbench(offer,str(row.id),"attest",feedback);return
	if chapter2:
		var row=State.DeadAirChapter.Domain.spec_for_point(str(offer.id))
		if str(row.get("id",""))=="studio" and offer.get("options",[]).any(func(o):return str(o[1])=="memetic_verify_transcript"):
			show_memetic_workbench(offer,"studio","verify",feedback);return
		if str(row.get("id",""))=="chamber" and offer.get("options",[]).any(func(o):return str(o[1])=="memetic_wrong"):
			show_memetic_workbench(offer,"chamber","sync",feedback);return
	var memetic_mode=preload("res://scripts/MemeticWorkbench.gd").mode_for(offer.get("options",[]),str(offer.id)) if chapter2 else ""
	if not memetic_mode.is_empty():
		show_memetic_workbench(offer,memetic_mode,"handle",feedback);return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="DeadAirChapterCase" if chapter2 else "AlderCase"
	bureau_surface(layer,Vector2(10,10),Vector2(460,268),BureauTheme.AMBER,30)
	layer.add_child(label(("DEAD AIR / " if chapter2 else "ORDINARY THINGS / ")+str(offer.speaker),Vector2(19,17),Vector2(440,18),13,GOLD))
	var id=str(offer.id)
	if id in ["alder-receipt","alder-old-address","alder-current-address"] and state.g.alderBasin.phase=="investigating" and available_music.has("rv_object_affection"):
		if music_context!="rv_object_affection":music_context="rv_object_affection";music_context_done=false;refresh_music()
	var role=str(offer.role);var pts=state.field_points().filter(func(p):return str(p.id)==id);var art=speaker_portrait(role)
	if art==null and not pts.is_empty():art=texture(str(pts[0].asset))
	if id=="alder-current-address" and state.g.observations.has(State.MeridianEvidence.ALDER_NOTICE) and not state.g.observations.has(State.MeridianEvidence.ALDER_WITHDRAWN):
		var posted_art=MeridianEscalationField.notice_texture()
		if posted_art!=null:art=posted_art
	if offer.has("comparison"):
		var paper=Panel.new();paper.name="IndependentTranscript";paper.position=Vector2(25,48);paper.size=Vector2(137,132)
		paper.add_theme_stylebox_override("panel",style(Color("#d7c8a3"),Color("#887b62")));layer.add_child(paper)
		paper.add_child(label("RELAY 06 / TRANSCRIPT",Vector2(7,7),Vector2(123,15),9,Color("#423a31")))
		paper.add_child(label("ORIGINAL FORECAST",Vector2(7,28),Vector2(123,13),9,Color("#704441")))
		paper.add_child(label(str(offer.comparison.prediction),Vector2(7,42),Vector2(123,17),11,Color("#27251f")))
		var line=ColorRect.new();line.position=Vector2(7,67);line.size=Vector2(123,1);line.color=Color("#9a8b6e");paper.add_child(line)
		paper.add_child(label("INDEPENDENT RECORD",Vector2(7,75),Vector2(123,13),9,Color("#315b4d")))
		var independent=label(str(offer.comparison.independent),Vector2(7,90),Vector2(123,32),11,Color("#27251f"))
		independent.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;paper.add_child(independent)
	elif art!=null:
		var view=image(layer,art,Vector2(20,46),Vector2(148,136));view.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	if offer.has("meridian_status"):
		var badge=image(layer,load("res://assets/ui/meridian/meridian-primary.png"),Vector2(22,47),Vector2(27,27));badge.name="MeridianFieldCaseEmblem";badge.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		var status=label(str(offer.meridian_status),Vector2(20,165),Vector2(148,14),10,Color("#b8c2cc") if offer.meridian_status=="PAUSED" else Color("#e1bf80") if offer.meridian_status=="INDEPENDENT COPY HELD" else Color("#8ed6ae"));status.name="MeridianFieldCaseStatus";status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;layer.add_child(status)
	var sc=ScrollContainer.new();sc.position=Vector2(177,46);sc.size=Vector2(272,135);sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layer.add_child(sc)
	var next_goal=State.DeadAirChapter.objective(state.g) if chapter2 else State.AlderBasin.objective(state.g)
	var body=Label.new();body.text=feedback+"\n\nNEXT: "+next_goal if not feedback.is_empty() else str(offer.message);body.custom_minimum_size.x=260;body.add_theme_font_size_override("font_size",12);body.add_theme_color_override("font_color",PAPER);body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;sc.add_child(body)
	if not memetic_mode.is_empty() and not feedback.is_empty():
		layer.add_child(button("TRY THE INSTRUMENT AGAIN",Vector2(20,190),Vector2(440,26),func():show_memetic_workbench(offer,memetic_mode)))
		layer.add_child(button("LEAVE",Vector2(20,249),Vector2(440,23),close_panel));return
	var opts=offer.get("options",[]).duplicate(true);opts.append(["CONTINUE" if not feedback.is_empty() and opts.is_empty() else "LEAVE",""])
	for i in range(opts.size()):
		var action_id=str(opts[i][1]);var x=20+float(i%2)*222;var y=189+int(i/2)*27
		var b=button(str(opts[i][0]),Vector2(x,y),Vector2(215,24),func():
			if action_id.is_empty():close_panel();return
			commit_alder_case(id,action_id))
		b.name=("Chapter2Action_" if chapter2 else "AlderAction_")+action_id;b.set_meta("preferred_focus",i==0);layer.add_child(b)

func commit_alder_case(id:String,action_id:String,physical_sample:String=""):
	if id==State.MeridianEvidence.RIDGE_POINT and action_id=="meridian_pair":
		show_meridian_clock_comparison();return
	var physical_seconds=0.0
	if not physical_sample.is_empty() and effects_volume_db>-60 and not audio_suspended:
		var path="res://assets/sfx/aftervoice/"+physical_sample+".wav"
		if ResourceLoader.exists(path):
			action_audio.stream=load(path);action_audio.volume_db=effects_volume_db-9.0;action_audio.play();action_audio.set_meta("last_neutral_sample",path)
			physical_seconds=action_audio.stream.get_length()
	var previous=str(state.g.map)
	var chapter2=id.begins_with("chapter2-")
	var lena_before=previous=="broadcast_ridge" and state.point_available("chapter2-lena")
	var result=state.chapter2_action(id,action_id) if chapter2 else state.alder_action(id,action_id)
	if not result.get("ok",false):show_alder_case(state.chapter2_offer(id) if chapter2 else state.alder_offer(id),str(result.get("message","Conditions changed.")));return
	if chapter2 and action_id=="relay_consent" and state.g.map=="switchback_village" and not reduced_scene_motion and DisplayServer.get_name()!="headless":
		var cabin=MeridianEscalationField.cabin(world)
		if is_instance_valid(cabin):cabin.set_meta("meridian_cabin_pending",true)
	var relocating=not chapter2 and id=="alder-guardian" and action_id=="relocate"
	close_panel(not relocating)
	if relocating:
		await present_alder_relocation()
	if not str(result.get("manifestation","")).is_empty():
		var event=State.Interference.by_id(str(result.manifestation))
		if not event.is_empty():
			if previous!=state.g.map:
				music_context="";music_context_done=false;music_one_shot=""
				# The destination map projects all earlier residues, but this newly
				# committed manifestation must unfold from its intact source prop.
				interference_active_id=event.id;load_map();interference_active_id="";refresh_music()
			refresh_hud();begin_interference(event,true);return
	if previous!=state.g.map:
		music_context="";music_context_done=false;music_one_shot="";load_map();refresh_music()
		if action_id=="depart" and result.kind=="dialogue":
			refresh_hud();present_chapter_arrival("dead_air" if chapter2 else "alder",result.pages);return
	else:refresh_field_objects()
	# The witness moves once the last independent record has actually been
	# filed. Her destination is derived from the same native case on reload.
	if lena_before and state.g.map=="broadcast_ridge" and not state.point_available("chapter2-lena") and state.point_available("chapter2-compare") and not reduced_scene_motion and DisplayServer.get_name()!="headless":
		var from=Vector2i(7,17);var to=Vector2i(20,16)
		var route=State.DirectorateContinuity.walk_route(state,from,to)
		if not route.is_empty():await play_directorate_handoff([{"point":"chapter2-compare","role":"lena","origin":from,"path":route}],false,true)
	refresh_hud()
	if chapter2 and action_id=="conditional" and state.g.map=="broadcast_ridge":
		var reel=RidgeMaterialWitness.reel(world)
		if reel!=null and not reduced_scene_motion and DisplayServer.get_name()!="headless":
			busy=true;modal=true
			# Keep the focused environmental shot free from clipped floating
			# door labels and the normal field-control strip. Restore exactly.
			var previous_hud_vis=hud.visible if is_instance_valid(hud) else false
			if is_instance_valid(hud):hud.hide()
			var hidden_route_labels:Array=[]
			for node in world.get_node("Objects").get_children():
				if node is Label and node.has_meta("portal_label") and node.visible:
					node.hide();hidden_route_labels.append(node)
			var normal_zoom=camera.zoom if is_instance_valid(camera) else Vector2.ONE
			if is_instance_valid(camera):
				# A motivated physical close shot. The large overworld camera
				# otherwise cannot center a small prop near the map edge.
				var focus=create_tween().set_parallel(true)
				focus.tween_property(camera,"zoom",normal_zoom*2.23,.52).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				focus.tween_property(camera,"position",reel.position-Vector2(0,13),.52).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				await focus.finished
			play_action_effect("acoustica-crisis-incursion",true)
			RidgeMaterialWitness.unfold(world,state,false)
			await get_tree().create_timer(1.72).timeout
			if is_instance_valid(camera) and is_instance_valid(player):
				# Return to the normal player camera. Reduced motion never zooms.
				var back=create_tween().set_parallel(true)
				back.tween_property(camera,"zoom",normal_zoom,.42).set_trans(Tween.TRANS_SINE)
				back.tween_property(camera,"position",player.position,.42).set_trans(Tween.TRANS_SINE)
				await back.finished
				camera.zoom=normal_zoom;camera.position=field_camera_target(player.position)
			for route_label in hidden_route_labels:
				if is_instance_valid(route_label):route_label.show()
			if is_instance_valid(hud):hud.visible=previous_hud_vis
			busy=false;modal=false
		else:RidgeMaterialWitness.restore(world,state)
	if chapter2 and action_id=="relay_consent" and state.g.map=="switchback_village" and state.g.observations.has(State.MeridianEvidence.COUNTY_TRIAL):
		await present_switchback_trial()
	if not chapter2 and action_id=="compare" and state.g.map=="alder_town" and state.g.observations.has(State.MeridianEvidence.ALDER_NOTICE):
		await present_alder_notice()
	if id=="alder-meridian-case" and action_id=="meridian_pause" and result.kind=="dialogue" and state.g.observations.has(State.MeridianEvidence.PAUSE):
		if show_meridian_pause_response(result.pages):return
	if action_id=="memetic_read":play_action_effect("acoustica-vox-broadcast",true)
	if action_id in ["memetic_speak_dark","memetic_verify_transcript","memetic_seal_tape","memetic_isolate_receiver"]:
		if physical_seconds>0.0 and DisplayServer.get_name()!="headless":
			busy=true;await get_tree().create_timer(minf(.6,physical_seconds)).timeout;busy=false
		# Native committed-world sonic response is sequential, never a
		# success hint layered over the neutral handling sound.
		play_action_effect("acoustica-vox-replication" if action_id=="memetic_seal_tape" else "acoustica-vox-intrusion",true)
		if not reduced_scene_motion and DisplayServer.get_name()!="headless":
			var row=State.DeadAirChapter.Domain.spec_for_point(id)
			var instrument=world.get_node_or_null("Objects/Point_"+id) as Node2D
			if instrument!=null:coherence_cue(world,str(row.get("id","")),instrument.position-Vector2(0,18),.78,48.0,.8)
			busy=true;await get_tree().create_timer(maxf(.15,.78-physical_seconds)).timeout;busy=false
	if action_id=="memetic_commit":
		var domain_row=State.DeadAirChapter.Domain.spec_for_point(id)
		var source_cue="acoustica-vox-collapse" if str(domain_row.get("id")) in ["threshold","interior"] else "acoustica-vox-replication" if str(domain_row.get("id")) in ["approach","archive","assembly"] else "acoustica-vox-intrusion"
		play_action_effect(source_cue)
	if action_id=="memetic_commit" and not reduced_scene_motion and DisplayServer.get_name()!="headless":
		var row=State.DeadAirChapter.Domain.spec_for_point(id)
		var instrument=world.get_node_or_null("Objects/Point_"+id) as Node2D
		if instrument!=null:coherence_cue(world,str(row.get("id","")),instrument.position-Vector2(0,20),1.24,60.0,.72)
		busy=true;await get_tree().create_timer(1.42).timeout;busy=false
	if result.kind=="dialogue" and not chapter2 and action_id=="return" and state.next_chapter_available("dead_air"):
		show_pages(result.pages,func():next_chapter_scene("dead_air"));return
	if result.kind=="dialogue" and chapter2 and action_id in ["sealed","anonymized"] and state.next_chapter_available("relay"):
		show_pages(result.pages,func():next_chapter_scene("relay"));return
	if chapter2 and action_id=="check" and not reduced_scene_motion and DisplayServer.get_name()!="headless":
		show_refrain_witness(result);return
	if result.kind in ["alderResult","chapter2Result"]:
		var next=state.chapter2_offer(id) if chapter2 else state.alder_offer(id)
		if next.is_empty():show_panel("DEAD AIR" if chapter2 else "ORDINARY THINGS",str(result.message),[["CONTINUE",close_panel]])
		else:show_alder_case(next,str(result.message))
	else:handle(result)

# A real cabin on the actual map changes. Existing HUD and camera restore
# after the close observation; reduced motion receives the settled witness.
# The native peaceful disposition has already committed. Follow the actual
# guardian into the existing empty foundation and let its borrowed rooms
# contract there. No replacement actor, collision, location or extra receipt.
func present_alder_relocation():
	if state.g.map!="alder_habitat" or state.g.alderBasin.disposition!="relocated" or reduced_scene_motion or DisplayServer.get_name()=="headless" or not is_instance_valid(world):return
	var actor=world.get_node_or_null("Objects/Point_alder-guardian") as Sprite2D
	var foundation=world.get_node_or_null("Objects/Obstacle_8") as Sprite2D
	if not is_instance_valid(actor) or not actor.visible or not is_instance_valid(foundation) or foundation.texture==null or not foundation.texture.resource_path.ends_with("alder-foundation.png"):return
	var source=actor.position;var start_scale=actor.scale;var start_modulate=actor.modulate
	var target=foundation.position+Vector2(0,-4)
	if source.distance_to(target)>64.0:return
	var owner=world
	busy=true;modal=true;queue.clear();wanted_point={}
	var mark=owner.get_node_or_null("Objects/Marker_alder-guardian")
	if is_instance_valid(mark):mark.hide()
	# Withdraw toward the verified, empty physical location; there is no
	# jump, fake teleport or screen-filling effect. Settle onto the slab.
	var first=actor.create_tween()
	first.tween_property(actor,"position",target,.92).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await first.finished
	if not is_instance_valid(actor) or not is_instance_valid(owner) or world!=owner:
		busy=false;modal=false;return
	var fold=actor.create_tween().set_parallel(true)
	fold.tween_property(actor,"scale",Vector2(start_scale.x*.36,start_scale.y*.22),.74).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	fold.tween_property(actor,"modulate:a",0.0,.40).set_delay(.34)
	await fold.finished
	if is_instance_valid(actor):
		actor.hide();actor.position=source;actor.scale=start_scale;actor.modulate=start_modulate
	busy=false;modal=false

# An authorized pause is an actual concession from Meridian: show the
# real recorder going dark between Rao's agreement and Theo's response.
# Native receipt is already saved; no presentation work can grant consent.
func show_meridian_pause_response(pages:Array)->bool:
	if pages.size()<3 or not is_instance_valid(world) or reduced_scene_motion or DisplayServer.get_name()=="headless":return false
	var kit=world.get_node_or_null("Objects/Point_alder-meridian-case") as Sprite2D
	var lamp=kit.get_node_or_null("MeridianStatusLamp") as Polygon2D if is_instance_valid(kit) else null
	if lamp==null or kit.get_meta("meridian_status","")!="PAUSED":return false
	var active_color=Color("#82cdbb")
	var paused_color=Color("#353b3d")
	# Restore only a momentary visible starting pose for the authored exchange.
	lamp.color=active_color
	show_pages(pages.slice(0,2),func():
		if await present_meridian_pause_lamp(kit,lamp,paused_color):show_pages(pages.slice(2),close_panel))
	return true
func present_meridian_pause_lamp(kit:Sprite2D,lamp:Polygon2D,paused_color:Color)->bool:
	if not is_instance_valid(lamp) or not is_instance_valid(kit):return false
	if not state.g.observations.has(State.MeridianEvidence.PAUSE):
		lamp.color=Color("#82cdbb");return false
	if reduced_scene_motion or not is_instance_valid(camera) or not running:
		lamp.color=paused_color;return running
	modal=true;busy=true;queue.clear();wanted_point={}
	var normal_zoom=camera.zoom
	var had_hud=hud.visible if is_instance_valid(hud) else false
	if is_instance_valid(hud):hud.hide()
	var hidden:Array=[]
	for node in world.get_node("Objects").get_children():
		if (node is Label and node.has_meta("portal_label") or node is CanvasItem and str(node.name).begins_with("Marker_")) and node.visible:
			node.hide();hidden.append(node)
	new_layer();layer.name="MeridianPauseWitness"
	var witness_layer=layer;var owner=world
	rect(layer,Vector2(0,239),Vector2(480,49),Color("#101419e8"))
	layer.add_child(label("MERIDIAN / AB-04",Vector2(10,244),Vector2(450,14),10,GOLD))
	var status=label("ACQUISITION ACTIVE",Vector2(10,258),Vector2(450,20),14,PAPER);status.name="MeridianPauseStatus";layer.add_child(status)
	var shot=create_tween().set_parallel(true)
	shot.tween_property(camera,"zoom",normal_zoom*2.55,.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	shot.tween_property(camera,"position",kit.position-Vector2(0,15),.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await shot.finished
	if is_instance_valid(lamp):
		if is_instance_valid(witness_layer) and layer==witness_layer and world==owner:
			var off=create_tween();off.tween_property(lamp,"color",paused_color,.45);await off.finished
		else:lamp.color=paused_color
		if is_instance_valid(status):status.text="ACQUISITION PAUSED"
		play_action_effect("field-scan",true)
	if is_instance_valid(witness_layer) and layer==witness_layer and world==owner:await get_tree().create_timer(.7).timeout
	if is_instance_valid(camera) and is_instance_valid(player) and world==owner:
		var back=create_tween().set_parallel(true);back.tween_property(camera,"zoom",normal_zoom,.4);back.tween_property(camera,"position",field_camera_target(player.position),.4);await back.finished
		camera.zoom=normal_zoom;camera.position=field_camera_target(player.position)
	for node in hidden:
		if is_instance_valid(node):node.show()
	if is_instance_valid(hud):hud.visible=had_hud
	busy=false
	var still_valid=is_instance_valid(witness_layer) and layer==witness_layer and world==owner and running
	if still_valid:modal=true
	return still_valid
func present_alder_notice():
	var mailbox=MeridianEscalationField.mailbox(world)
	if mailbox==null or reduced_scene_motion or DisplayServer.get_name()=="headless":
		MeridianEscalationField.restore_notice(world,state);return
	busy=true;modal=true;queue.clear();wanted_point={}
	var previous_hud_vis=hud.visible if is_instance_valid(hud) else false
	if is_instance_valid(hud):hud.hide()
	var hidden:Array=[]
	for node in world.get_node("Objects").get_children():
		if (node is Label and node.has_meta("portal_label") or node is CanvasItem and str(node.name).begins_with("Marker_")) and node.visible:
			node.hide();hidden.append(node)
	var normal_zoom=camera.zoom if is_instance_valid(camera) else Vector2.ONE
	if is_instance_valid(camera):
		# An ordinary official paper already fastened to the actual mailbox,
		# not a magical occurrence. Close on it, then return to Theo.
		var focus=create_tween().set_parallel(true)
		focus.tween_property(camera,"zoom",normal_zoom*2.65,.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		focus.tween_property(camera,"position",mailbox.position-Vector2(0,13),.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await focus.finished
	await get_tree().create_timer(.95).timeout
	# Hold on the actual resident who bears this institutional cost. Do not
	# spawn a witness or slide an unarticulated actor from an unrelated location.
	var resident=world.get_node_or_null("Objects/Point_alder-resident") as Sprite2D
	if is_instance_valid(camera) and is_instance_valid(resident) and resident.is_visible_in_tree() and state.point_available("alder-resident"):
		var midpoint=resident.position-Vector2(0,14)
		if resident.position.distance_to(mailbox.position)<72.0:midpoint=(resident.position+mailbox.position)*.5-Vector2(0,13)
		var human=create_tween().set_parallel(true)
		human.tween_property(camera,"zoom",normal_zoom*1.72,.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		human.tween_property(camera,"position",midpoint,.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await human.finished
		await get_tree().create_timer(.75).timeout
	if is_instance_valid(camera) and is_instance_valid(player):
		var back=create_tween().set_parallel(true)
		back.tween_property(camera,"zoom",normal_zoom,.42).set_trans(Tween.TRANS_SINE)
		back.tween_property(camera,"position",player.position,.42).set_trans(Tween.TRANS_SINE);await back.finished
		camera.zoom=normal_zoom;camera.position=field_camera_target(player.position)
	for node in hidden:
		if is_instance_valid(node):node.show()
	if is_instance_valid(hud):hud.visible=previous_hud_vis
	busy=false;modal=false

func present_switchback_trial():
	var cabin=MeridianEscalationField.cabin(world)
	if cabin==null or reduced_scene_motion or DisplayServer.get_name()=="headless":
		MeridianEscalationField.restore(world,state);return
	busy=true;modal=true;queue.clear();wanted_point={}
	var previous_hud_vis=hud.visible if is_instance_valid(hud) else false
	if is_instance_valid(hud):hud.hide()
	var hidden_route_labels:Array=[]
	for node in world.get_node("Objects").get_children():
		if (node is Label and node.has_meta("portal_label") or node is CanvasItem and str(node.name).begins_with("Marker_")) and node.visible:
			node.hide();hidden_route_labels.append(node)
	var normal_zoom=camera.zoom if is_instance_valid(camera) else Vector2.ONE
	# Motivated witness cut: close on the existing roof and whole facade;
	# no replacement map, altered collision or new route.
	if is_instance_valid(camera):
		var focus=create_tween().set_parallel(true)
		focus.tween_property(camera,"zoom",normal_zoom*1.85,.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		focus.tween_property(camera,"position",cabin.position-Vector2(0,25),.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await focus.finished
	await get_tree().create_timer(.30).timeout
	play_action_effect("acoustica-crisis-incursion",true)
	MeridianEscalationField.unfold(world,state,false)
	await get_tree().create_timer(2.45).timeout
	if is_instance_valid(camera) and is_instance_valid(player):
		var back=create_tween().set_parallel(true)
		back.tween_property(camera,"zoom",normal_zoom,.48).set_trans(Tween.TRANS_SINE)
		back.tween_property(camera,"position",player.position,.48).set_trans(Tween.TRANS_SINE)
		await back.finished
		camera.zoom=normal_zoom;camera.position=field_camera_target(player.position)
	for route_label in hidden_route_labels:
		if is_instance_valid(route_label):route_label.show()
	if is_instance_valid(hud):hud.visible=previous_hud_vis
	busy=false;modal=false


# The original Operations bank transformations are shown in separate,
# deliberate in-engine close shots using native field geometry and authored
# material animation. No new state, scenes, collisions, or replacement film.
func stage_crisis_camera(tween:Tween):
	if not is_instance_valid(world) or not is_instance_valid(camera):return
	var props=[]
	for name in ["Obstacle_0","Obstacle_2","Obstacle_1"]:
		var n=world.get_node_or_null("Objects/"+name) as Sprite2D
		if n==null:return
		props.append(n)
	crisis_camera_zoom=camera.zoom;crisis_camera_hud=hud.visible if is_instance_valid(hud) else false;crisis_camera_hidden.clear()
	if is_instance_valid(hud):hud.hide()
	for n in world.get_node("Objects").get_children():
		if (n is Label and n.has_meta("portal_label") or n is CanvasItem and str(n.name).begins_with("Marker_")) and n.visible:
			n.hide();crisis_camera_hidden.append(n)
	var original_position=camera.position
	var witness_center=Vector2.ZERO
	var witness_count=0
	for row in crisis_actor_reactions.values():
		if is_instance_valid(row.actor) and row.role in ["rhea","june"]:
			witness_center+=row.actor.position;witness_count+=1
	if witness_count>0:witness_center=witness_center/float(witness_count)-Vector2(0,10)
	else:witness_center=player.position if is_instance_valid(player) else original_position
	var positions=[props[0].position-Vector2(0,17),props[1].position-Vector2(0,16),props[2].position-Vector2(0,17),witness_center]
	var headings=["WEST BANK / MINERAL FOLD","CENTRE BANK / WATER WITHOUT AN INLET","EAST BANK / MATERIAL FRACTURE","WITNESSES / THE RAIN CAME HERE" if witness_count>0 else "ONE CIRCUIT / THREE DIFFERENT PHYSICAL STATES"]
	var close_zoom=crisis_camera_zoom*1.96
	var starts=[0.0,2.25,4.50,6.94]
	var shot_title=layer.get_node_or_null("InterferenceShotTitle") as Label
	crisis_camera_stage=0
	tween.parallel().tween_method(func(t:float):
		if interference_active_id!="INT-10" or not is_instance_valid(camera):return
		var idx=0
		for i in range(1,4):
			if t>=starts[i]:idx=i
		crisis_camera_stage=idx
		var blend=smoothstep(0.0,.40 if idx<3 else .55,t-float(starts[idx]))
		var from_pos=original_position if idx==0 else positions[idx-1]
		var from_zoom=crisis_camera_zoom if idx==0 else close_zoom
		var to_zoom=crisis_camera_zoom*1.42 if idx==3 and witness_count>0 else crisis_camera_zoom if idx==3 else close_zoom
		camera.zoom=Vector2(from_zoom).lerp(Vector2(to_zoom),blend)
		camera.position=field_camera_target(Vector2(from_pos).lerp(Vector2(positions[idx]),blend))
		if is_instance_valid(shot_title):
			shot_title.text=headings[idx]
			shot_title.add_theme_font_size_override("font_size",11 if idx==1 or idx==3 else 13)
	,0.0,9.20,9.20)
func stage_lab_crisis_camera(tween:Tween,event_id:String="INT-01"):
	if not is_instance_valid(world) or not is_instance_valid(camera):return
	var monitor=world.get_node_or_null("Objects/"+("Point_vestigia-witness-home" if event_id=="INT-02" else "Point_story-quality-false-distance" if event_id=="INT-05" else "CrossDomainMonitoringConsole")) as Sprite2D
	if monitor==null:return
	crisis_camera_zoom=camera.zoom;crisis_camera_hud=hud.visible if is_instance_valid(hud) else false;crisis_camera_hidden.clear()
	if is_instance_valid(hud):hud.hide()
	for n in world.get_node("Objects").get_children():
		if (n is Label or n is CanvasItem and str(n.name).begins_with("Marker_")) and n.visible:n.hide();crisis_camera_hidden.append(n)
	var normal=camera.zoom;var start=camera.position;var goal=monitor.position-Vector2(0,17)
	var close_zoom=normal*2.45
	var shot=layer.get_node_or_null("InterferenceShotTitle") as Label
	tween.parallel().tween_method(func(t:float):
		if interference_active_id!=event_id or not is_instance_valid(camera):return
		var blend=smoothstep(0.0,.46,t)
		camera.zoom=normal.lerp(close_zoom,blend)
		camera.position=field_camera_target(start.lerp(goal,blend))
		if is_instance_valid(shot):shot.text="WAITING BENCH / UNOCCUPIED" if event_id=="INT-02" else "SURVEY MARKER / FIXED POSTS" if event_id=="INT-05" else "MONITOR / TWO PHYSICAL STATES"
	,0.0,3.1,3.1)
# Native present cast only: a physical reaction to the witnessed event.
# No new actor, path, state transaction, camera hold or implied arrival.
func stage_crisis_witnesses(event_id:String):
	if not is_instance_valid(world):return
	var rows:Array=[]
	match event_id:
		"INT-10","INT-13":
			rows=[["return-june","june"],["rhea-closing","rhea"],["deploy","officer"]]
		"INT-01","INT-02":
			rows=[["training","vale"],["briefing","vale"],["register","officer"]]
		"INT-05":
			rows=[["rhea-field","rhea"],["alder-rhea","rhea"]]
	for row in rows:
		if not state.point_available(str(row[0])):continue
		var actor=world.get_node_or_null("Objects/Point_"+str(row[0])) as Sprite2D
		if not is_instance_valid(actor) or not actor.is_visible_in_tree():continue
		if not PoseLibrary.has(str(row[1])) or crisis_actor_reactions.has(actor.get_instance_id()):continue
		var key=str(actor.get_meta("ActorMotionKey",""))
		# Do not interfere with other authored choreography or custom actors.
		if not key.begins_with(str(row[1])+"/idle/"):continue
		crisis_actor_reactions[actor.get_instance_id()]={"actor":actor,"role":str(row[1]),"position":actor.position}
		PoseLibrary.set_world_pose(actor,str(row[1]),"concern",36.0,reduced_scene_motion)
func settle_crisis_witnesses():
	for row in crisis_actor_reactions.values():
		var actor=row.actor as Sprite2D
		if not is_instance_valid(actor):continue
		if str(actor.get_meta("ActorMotionKey","")).begins_with(str(row.role)+"/concern/"):
			PoseLibrary.set_world_pose(actor,str(row.role),"idle",36.0,reduced_scene_motion)
	crisis_actor_reactions.clear()

func restore_crisis_camera():
	settle_crisis_witnesses()
	if crisis_camera_zoom==Vector2.ZERO:return
	if is_instance_valid(camera):
		camera.zoom=crisis_camera_zoom
		if is_instance_valid(player):camera.position=field_camera_target(player.position)
	for node in crisis_camera_hidden:
		if is_instance_valid(node):node.show()
	crisis_camera_hidden.clear()
	if is_instance_valid(hud):hud.visible=crisis_camera_hud
	crisis_camera_zoom=Vector2.ZERO;crisis_camera_stage=-1

# A committed local incident is durable before presentation. Replaying a pending
# witness on resume only repeats the unread conversation, never the world mutation.
func begin_interference(e:Dictionary,animate:bool):
	if not interference_active_id.is_empty():return
	interference_active_id=e.id;modal=true;queue.clear();wanted_point={};buffered_step=Vector2i.ZERO;held=Vector2i.ZERO;stick=Vector2i.ZERO
	InterferenceField.restore(world,state,e.id)
	if animate:
		play_action_effect("acoustica-crisis-onset" if e.id=="INT-10" else "acoustica-crisis-incursion",e.id!="INT-10")
		# Preserve the original Dark Place cue for Dark Place; use the
		# newly recovered incident-specific recordings for cross-domain witnesses.
		var cue={"INT-10":"rv_emergency","INT-11":"rv_truths","INT-12":"rv_master_clock","INT-13":"rv_emergency"}.get(e.id,{"astral":"rv_foreign_geometry","dark":"rv_uninvited","pattern":"rv_pattern","threshold":"rv_two_places","displaced":"rv_wasnt_here","convergence":"rv_uninvited"}.get(e.domain,""))
		if not str(cue).is_empty() and available_music.has(cue):request_narrative_music(str(cue))
		elif e.domain=="convergence" and available_music.has("rv_uninvited"):request_narrative_music("rv_uninvited")
		elif available_music.has("rv_borrowed_threshold") and e.domain in ["threshold","displaced"]:request_narrative_music("rv_borrowed_threshold")
	if not animate or reduced_scene_motion or DisplayServer.get_name()=="headless":
		if e.id in ["INT-10","INT-13"] and is_instance_valid(camera):camera.position=field_camera_target(InterferenceField.anchor(e)+Vector2(0,4))
		interference_dialogue(e);return
	new_layer();layer.name="InterferenceManifestation"
	rect(layer,Vector2(0,233),Vector2(480,55),Color("#101419e8"))
	layer.add_child(label("LOCAL INTERFERENCE",Vector2(10,237),Vector2(360,14),10,GOLD))
	var incident_title=label(str(e.title),Vector2(10,251),Vector2(360,25),16,PAPER);incident_title.name="InterferenceShotTitle";layer.add_child(incident_title)
	layer.add_child(button("SKIP",Vector2(390,252),Vector2(82,26),func():interference_dialogue(e)))
	interference_tween=create_tween()
	var event_cue={"INT-03":"key","INT-04":"rain","INT-06":"fault","INT-07":"clock","INT-10":"concordance","INT-11":"rain","INT-12":"assembly","INT-13":"concordance"}.get(str(e.id),"")
	if not str(event_cue).is_empty():
		coherence_cue(world,str(event_cue),InterferenceField.anchor(e)-Vector2(0,22),.85,72.0,.48)
	stage_crisis_witnesses(str(e.id))
	InterferenceField.unfold(world,e,interference_tween)
	preload("res://scripts/CrisisPhysicalProps.gd").unfold(world,state,str(e.id),interference_tween)
	preload("res://scripts/AlderBoundaryField.gd").unfold(world,str(e.id),interference_tween)
	if e.id=="INT-10" and is_instance_valid(camera):
		stage_crisis_camera(interference_tween)
	elif e.id in ["INT-01","INT-02","INT-05"] and is_instance_valid(camera):
		stage_lab_crisis_camera(interference_tween,str(e.id))
	elif e.id=="INT-13" and is_instance_valid(camera):
		interference_tween.parallel().tween_property(camera,"position",field_camera_target(InterferenceField.anchor(e)+Vector2(0,4)),.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if e.id=="INT-04":MaterialisDamage.unfold(world,state,interference_tween)
	if e.id=="INT-09":MaterialisDamage.unfold_terminal(world,state,interference_tween)
	if is_instance_valid(partner) and partner.visible:FieldPerformance.cue(partner,str(partner.get_meta("CreatureArtId","")),"bleed",world_time)
	var witness:Sprite2D=null;var nearest=72.0
	for row in idle_field:
		var n=row.node as Sprite2D
		if not is_instance_valid(n) or not n.visible:continue
		var pt=n.get_meta("point",{});var species=str(pt.get("entity",""))
		if not FieldPerformance.supports(species) or species=="AWE-023":continue
		var distance=n.position.distance_to(InterferenceField.anchor(e))
		if distance<nearest:witness=n;nearest=distance
	if witness:FieldPerformance.cue(witness,str(witness.get_meta("point").entity),"bleed",world_time)
	interference_tween.finished.connect(func():
		if interference_active_id!=e.id:return
		play_action_effect("acoustica-crisis-collapse" if e.id=="INT-10" else "acoustica-crisis-reconcile",true)
		var film={"INT-01":"interference-angle","INT-04":"interference-weather","INT-07":"interference-address"}.get(e.id,"")
		if not str(film).is_empty():
			clear(layer);layer=null
			if start_story_film(film,func():interference_dialogue(e)):return
		interference_dialogue(e))
# Physical original external log comparison, using the existing rendered
# GLB read-only rail. A native commit rejects missing/duplicate source reads.
func show_meridian_clock_comparison():
	var offer=state.meridian_pair_offer()
	if offer.is_empty():close_panel();return
	if offer.recorded:show_institutional_record(State.MeridianEvidence.COMP,close_panel,"RETURN TO FIELD");return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="MeridianClockComparison"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),BureauTheme.AMBER,30)
	layer.add_child(label("MERIDIAN / INDEPENDENT EXTERNAL LOGS",Vector2(14,12),Vector2(452,19),13,GOLD))
	layer.add_child(label("ALDER / AB-04",Vector2(25,33),Vector2(210,14),10,PAPER))
	var right_label=label("RIDGE / BR-02",Vector2(240,33),Vector2(215,14),10,PAPER);right_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT;layer.add_child(right_label)
	var tool=preload("res://scripts/LiveArchiveInstrument.gd").new();tool.name="LiveMeridianClockReader"
	tool.configure_pair(offer.segments,offer.lines,reduced_scene_motion);tool.position=Vector2(10,50);tool.size=Vector2(460,156);layer.add_child(tool)
	var readouts=[]
	for i in range(2):
		var reading=label("UNREAD",Vector2(22+float(i)*225.0,212),Vector2(214,15),10,BureauTheme.STEEL)
		reading.name="MeridianReadout"+str(i);layer.add_child(reading);readouts.append(reading)
	var hint=label("Drag the brass head or tap each physical stop. Press the record contact; do not connect the clocks.",Vector2(14,228),Vector2(452,30),9,PAPER);hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(hint)
	tool.cue_changed.connect(func(t):if is_instance_valid(hint):hint.text=t)
	tool.record_read.connect(func(index):
		if index>=0 and index<readouts.size() and is_instance_valid(readouts[index]):
			readouts[index].text="11:17  /  NEXT DAY";readouts[index].add_theme_color_override("font_color",GOLD)
		play_action_effect("acoustica-vox-broadcast",true))
	tool.submitted.connect(func(samples):
		var result=state.file_meridian_pair(samples)
		if not result.get("ok",false):tool.retry(str(result.message));return
		play_coherence_sound("alignment","field-scan")
		# Return to the original field for a localized physical material
		# manifestation before the genuine witness exchange.
		close_panel();refresh_field_objects();refresh_hud()
		modal=true;busy=true
		if is_instance_valid(world):
			MeridianEvidenceField.manifest(world,state,reduced_scene_motion)
			var kit=world.get_node_or_null("Objects/Point_"+State.MeridianEvidence.RIDGE_POINT)
			if kit!=null and not reduced_scene_motion:coherence_cue(world,"astral",kit.position-Vector2(0,15),.9,38.0,.65)
		if not reduced_scene_motion and DisplayServer.get_name()!="headless":await get_tree().create_timer(.94).timeout
		busy=false;modal=false
		show_pages(result.pages,func():show_alder_case(state.chapter2_offer(State.MeridianEvidence.RIDGE_POINT))))
	tool.exit_requested.connect(close_panel)
	layer.add_child(button("STEP BACK",Vector2(350,258),Vector2(113,20),close_panel))
	call_deferred("focus_memetic_workbench",tool)

func show_crisis_comparison(done:Callable,post_return:bool=false):
	var offer=state.crisis_comparison_offer()
	if offer.is_empty():done.call();return
	if offer.recorded:show_institutional_record(State.CRISIS_COMPARISON_ID,done,"CONTINUE" if post_return else "RETURN TO FIELD");return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="CrisisComparison"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),BureauTheme.AMBER,30)
	layer.add_child(label("OPERATIONS / INDEPENDENT PHOTOGRAPHS",Vector2(14,12),Vector2(452,20),13,GOLD))
	var art=[]
	var physical=preload("res://scripts/CrisisPhysicalProps.gd")
	for station in offer.stations:
		var n=world.get_node_or_null("Objects/"+str(station.node)) as Sprite2D if is_instance_valid(world) else null
		art.append(n.texture if is_instance_valid(n) and n.get_meta("crisis_prop_state","")==station.variant else physical.tex("terminals",station.variant))
	var tool=preload("res://scripts/LiveArchiveInstrument.gd").new();tool.name="LiveArchiveInstrument"
	tool.configure("crisis",art,false,reduced_scene_motion);tool.position=Vector2(10,38);tool.size=Vector2(460,185);layer.add_child(tool)
	var hint=label("Move each reading under its original photograph. The three banks shared one circuit.",Vector2(14,229),Vector2(452,24),10,PAPER);hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(hint)
	tool.cue_changed.connect(func(t):if is_instance_valid(hint):hint.text=t)
	tool.submitted.connect(func(readings):
		var result=state.file_crisis_comparison(readings)
		if not result.get("ok",false):tool.retry(str(result.message));return
		play_coherence_sound("alignment","field-scan")
		show_pages(result.pages,done))
	tool.exit_requested.connect(done)
	layer.add_child(button("CONTINUE STORY" if post_return else "STEP BACK",Vector2(306,254),Vector2(160,22),done))
	call_deferred("focus_memetic_workbench",tool)

# The native independent warning evidence is read without energizing it.
func show_relay_warning_comparison(done:Callable):
	var offer=state.relay_warning_comparison_offer()
	if offer.is_empty():done.call();return
	if offer.recorded:show_institutional_record(State.RELAY_WARNING_ID,done,"RETURN TO FIELD");return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="RelayWarningComparison"
	bureau_surface(layer,Vector2(8,8),Vector2(464,272),BureauTheme.AMBER,30)
	layer.add_child(label("OPERATIONS / INDEPENDENT WARNING",Vector2(14,12),Vector2(452,20),13,GOLD))
	var tool=preload("res://scripts/LiveArchiveInstrument.gd").new();tool.name="LiveArchiveInstrument"
	tool.configure("return",[],false,reduced_scene_motion);tool.position=Vector2(10,38);tool.size=Vector2(460,178);layer.add_child(tool)
	var hint=label("Slide the read-only head to both original records. Neither reading energizes the receiver.",Vector2(14,220),Vector2(452,33),9,PAPER);hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(hint)
	tool.cue_changed.connect(func(t):if is_instance_valid(hint):hint.text=t)
	tool.record_read.connect(func(_index):play_action_effect("acoustica-vox-broadcast",true))
	tool.submitted.connect(func(samples):
		var result=state.file_relay_warning_comparison(samples)
		if not result.get("ok",false):tool.retry(str(result.message));return
		play_coherence_sound("alignment","field-scan")
		show_pages(result.pages,done))
	tool.exit_requested.connect(done)
	layer.add_child(button("STEP BACK",Vector2(366,254),Vector2(100,22),done))
	call_deferred("focus_memetic_workbench",tool)

func interference_dialogue(e:Dictionary):
	if interference_active_id!=e.id:return
	if interference_tween and interference_tween.is_valid():interference_tween.kill()
	restore_crisis_camera()
	InterferenceField.restore(world,state)
	MaterialisDamage.restore(world,state)
	preload("res://scripts/CrisisPhysicalProps.gd").restore(world,state)
	preload("res://scripts/AlderBoundaryField.gd").restore(world,state)
	interference_duck=true
	show_pages(Interference.pages(state,e),func():finish_interference(e))
	if is_instance_valid(music):
		if music_fade and music_fade.is_valid():music_fade.kill();spare_music.stop()
		music.volume_db=field_music_gain()
func finish_interference(e:Dictionary):
	if not state.interference_acknowledge(e.id):
		show_panel("WITNESS RECORD NOT SAVED","Your observation is safe. Retry to acknowledge the conversation.",[["RETRY",func():finish_interference(e)]])
		return
	interference_duck=false
	if is_instance_valid(music):music.volume_db=field_music_gain()
	interference_active_id="";close_panel()
	if e.id=="INT-13" and not state.relay_warning_comparison_offer().is_empty() and not state.relay_warning_comparison_offer().get("recorded",false):
		show_relay_warning_comparison(close_panel);return
	if after_return_bleed:
		after_return_bleed=false
		if e.id=="INT-10" and not state.crisis_comparison_offer().get("recorded",false):show_crisis_comparison(begin_postcredits,true)
		else:begin_postcredits()

# Authored physical reveal: after actual independent receipt, presentation only.
func show_refrain_witness(result:Dictionary):
	var arena=load("res://assets/encounter/arenas/battle-broadcast-station.webp") as Texture2D
	var first=kinesis_motion.frame(State.DeadAirChapter.SPECIES,"front","manifestation",0.0,true)
	if arena==null or first==null:handle(result);return
	modal=true;queue.clear();wanted_point={};new_layer();layer.name="RefrainWitness"
	var panel=layer
	image(panel,arena,Vector2.ZERO,Vector2(480,288),true)
	rect(panel,Vector2.ZERO,Vector2(480,288),Color("#0a12252e"))
	var echo=image(panel,first,Vector2(225,49),Vector2(158,158));echo.modulate=Color("#94d7db00")
	var subject=image(panel,first,Vector2(172,66),Vector2(158,158));subject.modulate.a=0.0
	rect(panel,Vector2(0,233),Vector2(480,55),Color("#101419e8"))
	panel.add_child(label("INDEPENDENT RECEIVER",Vector2(12,238),Vector2(360,14),10,GOLD))
	panel.add_child(label("A CONVERSATION THAT HASN'T ENDED",Vector2(12,251),Vector2(365,26),15,PAPER))
	var timeline=create_tween()
	chapter2_reveal_finish=func():
		if not is_instance_valid(panel) or layer!=panel:return
		if timeline.is_valid():timeline.kill()
		chapter2_reveal_finish=Callable();handle(result)
	panel.add_child(button("SKIP",Vector2(392,252),Vector2(80,26),chapter2_reveal_finish))
	request_narrative_music("rv_frequency")
	timeline.tween_method(func(t:float):
		if not is_instance_valid(panel) or layer!=panel:return
		var action="manifestation" if t<1.0 else "idle"
		var elapsed=t if t<1.0 else fmod(t-1.0,1.0)
		subject.texture=kinesis_motion.frame(State.DeadAirChapter.SPECIES,"front",action,elapsed,false)
		echo.texture=kinesis_motion.frame(State.DeadAirChapter.SPECIES,"front",action,maxf(0.0,elapsed-.18),false)
		subject.modulate.a=minf(1.0,t*1.1);echo.modulate.a=.42*sin(clampf(t/2.5,0.0,1.0)*PI)
		echo.position=Vector2(172+53*maxf(0.0,1.0-t/2.5),66-17*maxf(0.0,1.0-t/2.5))
		,0.0,2.5,2.5)
	timeline.tween_callback(func():
		if chapter2_reveal_finish.is_valid():chapter2_reveal_finish.call())

func project_chapter2(objects:Node2D,projected:Variant=null):
	var dynamic=objects.get_node_or_null("Point_chapter2-assignment") as Sprite2D
	var points=(state.field_points() if projected==null else projected).filter(func(p):return str(p.id).begins_with("chapter2-"))
	var ids=points.map(func(p):return str(p.id))
	if ids.has("chapter2-assignment"):
		var p=points.filter(func(q):return q.id=="chapter2-assignment")[0]
		if dynamic==null:
			dynamic=Sprite2D.new();dynamic.name="Point_chapter2-assignment";dynamic.texture=texture(p.asset);dynamic.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;dynamic.position=foot(Vector2i(p.x,p.y));dynamic.scale=Vector2.ONE*minf(27.0/dynamic.texture.get_width(),23.0/dynamic.texture.get_height());dynamic.offset=Vector2(0,-dynamic.texture.get_height()*.5);objects.add_child(dynamic)
		dynamic.set_meta("point",p);dynamic.visible=true
	elif dynamic!=null:dynamic.visible=false
	if state.g.map not in State.DeadAirChapter.MAPS:return
	if state.g.map=="relay_gorge":
		var cutoff=objects.get_node_or_null("RelayUpperPassageCutoff")
		if state.flag("deadAirRelayQuiet"):
			if cutoff==null:
				cutoff=Node2D.new();cutoff.name="RelayUpperPassageCutoff";objects.add_child(cutoff)
				for x in [25,27,29]:
					var stone=Sprite2D.new();stone.texture=texture("vox-fold-dormant");stone.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
					stone.position=foot(Vector2i(x,5));stone.scale=Vector2.ONE*36.0/stone.texture.get_width();stone.offset=Vector2(0,-stone.texture.get_height()*.5);cutoff.add_child(stone)
			cutoff.visible=true
		elif cutoff!=null:cutoff.visible=false
	if state.g.map=="broadcast_station":
		var receiver=objects.get_node_or_null("Point_chapter2-receiver")
		var check=objects.get_node_or_null("Point_chapter2-check")
		if receiver and not objects.has_node("BroadcastRadio"):
			var radio=preload("res://scripts/BroadcastRadio.gd").new();objects.add_child(radio);radio.configure(self,receiver.position)
		if check and not objects.has_node("BroadcastField"):
			var monitor=preload("res://scripts/BroadcastField.gd").new();objects.add_child(monitor);monitor.configure(self,check.position)
	for p in state.map_data().points:
		if not str(p.id).begins_with("chapter2-"):continue
		var n=objects.get_node_or_null("Point_"+p.id) as Sprite2D
		if p.id=="chapter2-meridian-case" and p.id in ids:n=ensure_meridian_field_case(objects,p)
		var mark=objects.get_node_or_null("Marker_"+p.id)
		if n!=null:
			if p.asset=="vox-microphone" and not n.texture is AtlasTexture:
				var mic=texture("vox-microphone")
				n.texture=mic;n.scale=Vector2.ONE*minf(float(p.get("width",42))/mic.get_width(),float(p.get("height",42))/mic.get_height());n.offset=Vector2(0,-mic.get_height()*.5)
			n.visible=p.id in ids
			if p.id=="chapter2-relay-morrowcall" and n.visible and not n.has_meta("morrow_field_scale"):
				# A unique manifestation has a larger grounded silhouette than
				# the recruit's partner. Collision and canonical field point remain.
				n.scale*=1.65;n.set_meta("morrow_field_scale",true)
			if p.id in ["chapter2-lena","chapter2-compare"] and n!=field_focus_actor:
				n.position=foot(Vector2i(p.x,p.y))
			if p.id=="chapter2-meridian-case" and n.visible:project_meridian_field_case(n,false)
			if p.id in ["chapter2-isolate","chapter2-check","chapter2-tone","chapter2-receiver","chapter2-custody","chapter2-rest"]:
				n.modulate.a=.49 if Vector2i(p.x,p.y)==Vector2i(state.g.x,state.g.y) else 1.0
			if p.id=="chapter2-relay-route":
				var route_art=texture("vox-receiver-rack" if state.g.deadAirChapter.relay.route=="preserve" else "vox-copper-terminal")
				n.texture=route_art;n.scale=Vector2.ONE*minf(30.0/route_art.get_width(),29.0/route_art.get_height());n.offset=Vector2(0,-route_art.get_height()*.5)
			if p.id=="chapter2-refrain" and n.visible and not n.has_meta("chapter2_pose"):
				configure_creature_pose(n,State.DeadAirChapter.SPECIES);n.set_meta("chapter2_pose",true)
				var tex=kinesis_motion.frame(State.DeadAirChapter.SPECIES,"front","idle",0.0,true)
				if tex:
					n.texture=tex;n.material=null;n.region_enabled=false;n.scale=Vector2.ONE*42.0/320.0;n.offset=Vector2(0,-104)
					n.set_meta("chapter2_motion",true)
					if not reduced_scene_motion:
						var tw=n.create_tween().set_loops();tw.tween_method(func(t:float):
							if is_instance_valid(n) and n.visible and not audio_suspended and not reduced_scene_motion:
								n.texture=kinesis_motion.frame(State.DeadAirChapter.SPECIES,"front","idle",t,false)
						,0.0,.999,1.0)
		if mark!=null:
			var c=state.g.deadAirChapter
			var archived={"chapter2-lena":c.consent,"chapter2-programme":c.records.has("programme"),"chapter2-maintenance":c.records.has("maintenance"),"chapter2-copy":c.records.has("copy"),"chapter2-compare":c.phase!="collecting","chapter2-marker":c.marker,"chapter2-isolate":c.isolated,"chapter2-check":c.independent,"chapter2-tone":c.tone,"chapter2-custody":c.phase=="closed"}
			mark.visible=p.id in ids and not archived.get(p.id,false)
			if p.id=="alder-guardian" and n!=null and n.texture!=null:mark.position=n.position-Vector2(0,n.texture.get_height()*n.scale.y+7)
			if p.id=="chapter2-relay-morrowcall" and n!=null and n.texture!=null:mark.position=n.position-Vector2(0,n.texture.get_height()*n.scale.y+7)

func next_chapter_scene(which:String):
	if not state.next_chapter_available(which):close_panel();return
	var speaker="RHEA" if which=="alder" else "LENA ORTIZ"
	var lines={"alder":"Let's meet Theo while it's still light. Want to go together?","dead_air":"I can meet you by the receiver on the ridge. Bring whoever you feel safe with.","relay":"The people down the hill are waiting for a new warning. Come and meet them when you're ready."}
	show_panel(speaker,str(lines.get(which,"Mercer needs us at Reception.")),[["LET'S GO",func():start_next_chapter(which)],["NOT YET",close_panel]],"map-rhea" if which=="alder" else "map-lena")
func start_next_chapter(which:String):
	episode_conclusion_presenting=false
	var previous=str(state.g.map);var result=state.start_next_chapter(which)
	if not result.get("ok",false):close_panel();return
	close_panel()
	if previous!=state.g.map:
		music_context="";music_context_done=false;music_one_shot="";load_map();refresh_music()
	refresh_field_objects();refresh_hud()
	if which in ["alder","dead_air","relay"]:present_chapter_arrival(which,result.pages)
	else:show_pages(result.pages,close_panel)


# Brief live-map chapter presentation; never a second progression gate.
# The traveling Rhea is a transient presentation actor, never a duplicate
# interactable or a new durable NPC. Pick an unobstructed pair of native cells.
func stage_chapter_rhea()->Sprite2D:
	if not is_instance_valid(world) or state.g.map not in ["alder_square","broadcast_ridge"]:return null
	if state.field_points().any(func(p):return str(p.id).begins_with("rhea-")):return null
	var at=state.position()
	for delta in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP,Vector2i.LEFT]:
		var target=at+delta;var origin=target+delta
		if not state.valid_cell(target,state.map_data()) or not state.valid_cell(origin,state.map_data()):continue
		if not state.point_at(target).is_empty() or not state.point_at(origin).is_empty() or not state.door_at(target).is_empty() or not state.door_at(origin).is_empty():continue
		if is_instance_valid(partner) and (partner.position.distance_to(foot(target))<14.0 or partner.position.distance_to(foot(origin))<14.0):continue
		var actor=Sprite2D.new();actor.name="PersonhoodGuest";actor.position=foot(target) if reduced_scene_motion else foot(origin);world.get_node("Objects").add_child(actor)
		actor.set_meta("ChapterGuestOrigin",foot(origin));actor.set_meta("ChapterGuestTarget",foot(target))
		PoseLibrary.set_world_pose(actor,"rhea","idle",36.0,reduced_scene_motion)
		return actor
	return null
func chapter_rhea_walk(actor:Sprite2D,arriving:bool):
	if not is_instance_valid(actor) or reduced_scene_motion:return
	var start=actor.position;var end=actor.get_meta("ChapterGuestTarget" if arriving else "ChapterGuestOrigin") as Vector2;var distance=start.distance_to(end)
	if distance<=0.1:return
	var walk=actor.create_tween()
	walk.tween_method(func(t:float):
		if is_instance_valid(actor):
			actor.position=start.lerp(end,t);PoseLibrary.set_world_walk(actor,"rhea",end-start,t*distance,36.0,false)
		,0.0,1.0,maxf(.20,distance/80.0))
	await walk.finished
	if is_instance_valid(actor):PoseLibrary.set_world_pose(actor,"rhea","idle",36.0,reduced_scene_motion)
func finish_chapter_arrival(actor:Sprite2D):
	if is_instance_valid(actor):
		busy=true
		await chapter_rhea_walk(actor,false)
		busy=false
	close_panel()
func present_chapter_arrival(which:String,pages:Array):
	if DisplayServer.get_name()=="headless" or not is_instance_valid(screen):
		show_pages(pages,close_panel);return
	var rhea_guest=stage_chapter_rhea()
	if reduced_scene_motion:
		show_pages(pages,func():finish_chapter_arrival(rhea_guest));return
	var titles={"alder":"CHAPTER I  /  ORDINARY THINGS","dead_air":"CHAPTER II  /  DEAD AIR","relay":"DEAD AIR  /  THE LAST CALLER"}
	var places={"alder":"ALDER BASIN  ·  STILLWATER COUNTY","dead_air":"BROADCAST RIDGE  ·  LISTENING GORGE","relay":"BROADCAST RIDGE  ·  RELAY 06"}
	modal=true;busy=true;field_transitioning=true;queue.clear();wanted_point={};buffered_step=Vector2i.ZERO
	var show_hud=is_instance_valid(hud) and hud.visible
	if show_hud:hud.hide()
	var card=Control.new();card.name="ChapterArrival";card.size=Vector2(480,288);card.mouse_filter=Control.MOUSE_FILTER_STOP;screen.add_child(card)
	var veil=ColorRect.new();veil.color=Color("#111c22");veil.size=Vector2(480,288);veil.mouse_filter=Control.MOUSE_FILTER_IGNORE;card.add_child(veil)
	var ribbon=Control.new();ribbon.position=Vector2(0,93);ribbon.size=Vector2(480,86);ribbon.mouse_filter=Control.MOUSE_FILTER_IGNORE;card.add_child(ribbon)
	rect(ribbon,Vector2.ZERO,Vector2(480,86),Color("#101820d9"))
	rect(ribbon,Vector2(32,13),Vector2(416,1),GOLD)
	var title=label(titles.get(which,"FIELD OPERATIONS"),Vector2(24,24),Vector2(432,28),20,PAPER);title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;ribbon.add_child(title)
	var place=label(places.get(which,"DIRECTORATE"),Vector2(24,58),Vector2(432,15),11,GOLD);place.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;ribbon.add_child(place)
	var tween=card.create_tween();tween.tween_property(veil,"modulate:a",0.0,.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_interval(.42);tween.tween_property(ribbon,"modulate:a",0.0,.28)
	if is_instance_valid(rhea_guest):chapter_rhea_walk(rhea_guest,true)
	await tween.finished
	if is_instance_valid(card):card.queue_free()
	if show_hud and is_instance_valid(hud):hud.show()
	busy=false;field_transitioning=false
	show_pages(pages,func():finish_chapter_arrival(rhea_guest))
