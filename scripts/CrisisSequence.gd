extends Control
## A finite, presentation-only witnessed reconstruction of already earned facts.
## Uses canonical painterly artwork, physical terminal and return slip.
## Never creates observations, alters geography or changes a case receipt.
const ThemeRef=preload("res://scripts/BureauTheme.gd")
const WindowEffect=preload("res://scripts/CrisisWindow.gdshader")
const OfficeEffect=preload("res://scripts/OfficeReveal.gdshader")
const RelayReturnEffect=preload("res://scripts/RelayReturnWitness.gdshader")
const AlignmentEffect=preload("res://scripts/NuminaAlignment.gdshader")
const Trace=preload("res://scripts/ManifestationPerformance.gd")
const PLATE="res://assets/cinematic/illustrations/cross-domain-divergence.webp"
const MONITOR="res://assets/world/dressing/cross-domain-monitor.png"
const SLIP="res://assets/world/dressing/future-return-slip-inspect.png"
const INDEPENDENT_PLATE="res://assets/cinematic/illustrations/meridian-crisis.webp"
const INDEPENDENT_FILM="res://assets/cinematics/meridian/independent-divergence.ogv"
signal settled
var stage=""
var phase=0.0
var finished=false
var movement:Tween
var shader_material:ShaderMaterial
var left_note:Control
var right_note:Control
var result_note:Control
var status_text:Label
var record:Control
var date:Label
var bridge:TextureRect
var primordial_reveal:TextureRect
var primordial_film:VideoStreamPlayer
var independent_film:VideoStreamPlayer
var retained_film:VideoStreamPlayer
var registry_trace:TextureRect
var registry_film:VideoStreamPlayer
var registry_started=false
var boundary_origin:TextureRect
var boundary_echo:TextureRect
var reduction=false
const GOLD=Color("#d7b87b")
const PAPER=Color("#eef0e9")
const COOL=Color("#a0d1cc")

func block(p:Vector2,s:Vector2,c:Color,host:Control=null)->ColorRect:
 if host==null:host=self
 var r=ColorRect.new();r.mouse_filter=Control.MOUSE_FILTER_IGNORE;r.color=c;host.add_child(r);r.position=p;r.size=s;return r

func text_box(value:String,p:Vector2,s:Vector2,px:int,color:Color=PAPER,host:Control=null)->Label:
 if host==null:host=self
 var l=Label.new();l.text=value;l.position=p;l.size=s;l.clip_text=true
 l.add_theme_font_override("font",ThemeRef.font_for(px,value));l.add_theme_font_size_override("font_size",px)
 l.add_theme_color_override("font_color",color);l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 host.add_child(l);return l

func art(path:String,p:Vector2,s:Vector2,host:Control=null)->TextureRect:
 if host==null:host=self
 var t=TextureRect.new();t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 t.texture=load(path) as Texture2D;t.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;t.mouse_filter=Control.MOUSE_FILTER_IGNORE
 host.add_child(t);t.position=p;t.size=s;return t

func card(p:Vector2,s:Vector2,title:String,value:String,border:Color)->Control:
 var c=Control.new();c.position=p;c.size=s;c.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(c)
 block(Vector2.ZERO,s,Color("#101b20ee"),c);block(Vector2.ZERO,Vector2(2,s.y),border,c)
 text_box(title,Vector2(8,4),Vector2(s.x-12,12),9,border,c)
 text_box(value,Vector2(8,17),Vector2(s.x-12,16),12,PAPER,c)
 return c

func configure(which:String,subject:String,reduced:bool):
 stage=which;reduction=reduced;name="CosmologicalCrisisSequence";mouse_filter=Control.MOUSE_FILTER_IGNORE;size=Vector2(480,288)
 block(Vector2.ZERO,size,Color("#0b1016"))
 match stage:
  "route":
   bridge=art(PLATE,Vector2(0,12),Vector2(480,270));bridge.name="RelationalWindow"
   shader_material=ShaderMaterial.new();shader_material.shader=WindowEffect;shader_material.set_shader_parameter("reduced",reduced);bridge.material=shader_material
   block(Vector2.ZERO,Vector2(480,24),Color("#101719f4"))
   text_box("J–00  /  ASTRAL ARCHIVE",Vector2(12,5),Vector2(453,15),12,GOLD)
   left_note=card(Vector2(13,38),Vector2(214,38),"DEPARTURE  J–00","EXPECTED: COMPATIBILITY LAB",GOLD)
   right_note=card(Vector2(253,38),Vector2(214,38),"DEPARTURE  J–00","OBSERVED: STATION",COOL)
   result_note=card(Vector2(13,216),Vector2(454,37),"RELATIONAL DISAGREEMENT","One departure. Two incompatible destinations.",GOLD)
   block(Vector2(9,190),Vector2(462,19),Color("#10171be0"))
   status_text=text_box("Tracing original route…",Vector2(14,192),Vector2(450,17),12,PAPER)
  "independent":
   # Witness the actual threshold response before reading the two results.
   # This is a presentation-only dramatization of the already earned
   # independent measurements, never an extra source of state or evidence.
   bridge=art(INDEPENDENT_PLATE,Vector2(0,0),Vector2(480,270));bridge.name="IndependentDivergencePlate"
   if not reduced and ResourceLoader.exists(INDEPENDENT_FILM):
    var clip=load(INDEPENDENT_FILM)
    if clip is VideoStream:
     independent_film=VideoStreamPlayer.new();independent_film.name="IndependentDivergenceFilm";independent_film.stream=clip
     independent_film.expand=true;independent_film.position=Vector2.ZERO;independent_film.size=Vector2(480,270);independent_film.mouse_filter=Control.MOUSE_FILTER_IGNORE
     add_child(independent_film);independent_film.play()
   block(Vector2.ZERO,Vector2(480,19),Color("#101719d9"))
   text_box("COMPATIBILITY LAB / INDEPENDENT TEST",Vector2(10,4),Vector2(453,13),10,GOLD)
   left_note=card(Vector2(10,215),Vector2(216,37),"DIRECTORATE TRACE","LAB ≠ STATION",GOLD)
   right_note=card(Vector2(254,215),Vector2(216,37),"MERIDIAN TRACE","TWO VALID DESTINATIONS",COOL)
   result_note=Control.new();result_note.position=Vector2(10,196);result_note.size=Vector2(460,17);result_note.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(result_note)
   block(Vector2.ZERO,Vector2(460,16),Color("#101719e6"),result_note)
   text_box("BOTH SYSTEMS ACCEPT PASSAGE. THE ENDPOINTS DISAGREE.",Vector2(5,2),Vector2(450,13),10,PAPER,result_note)
  "primordial_hint":
   # The county/Operations incident produces a brief partial camera capture.
   # Crop to the original unclassified articulated form; the second-domain
   # relation is deliberately left for the later controlled observation.
   bridge=art(PLATE,Vector2.ZERO,Vector2(480,270));bridge.name="PostcreditOpticalBaseline"
   var base_crop=AtlasTexture.new();base_crop.atlas=bridge.texture
   base_crop.region=Rect2(bridge.texture.get_width()*.09,bridge.texture.get_height()*.04,bridge.texture.get_width()*.61,bridge.texture.get_height()*.61)
   bridge.texture=base_crop
   var revised_plate="res://assets/cinematic/numina-painterly/crisis-reveal.webp"
   var revised_texture:Texture2D=null
   if ResourceLoader.exists(revised_plate):revised_texture=load(revised_plate) as Texture2D
   if revised_texture==null and FileAccess.file_exists(revised_plate):
    var raw=Image.load_from_file(revised_plate)
    if raw!=null and not raw.is_empty():revised_texture=ImageTexture.create_from_image(raw)
   if revised_texture!=null:
    primordial_reveal=TextureRect.new();primordial_reveal.texture=revised_texture;primordial_reveal.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    primordial_reveal.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;primordial_reveal.mouse_filter=Control.MOUSE_FILTER_IGNORE
    primordial_reveal.position=Vector2.ZERO;primordial_reveal.size=Vector2(480,270);add_child(primordial_reveal)
    var clip_path="res://assets/cinematic/numina-painterly/crisis-reveal.ogv"
    if not reduced and ResourceLoader.exists(clip_path):
     var clip=load(clip_path)
     if clip is VideoStream:
      primordial_film=VideoStreamPlayer.new();primordial_film.name="PainterlyOperationsOpticalFilm";primordial_film.stream=clip
      primordial_film.expand=true;primordial_film.position=Vector2.ZERO;primordial_film.size=Vector2(480,270);primordial_film.mouse_filter=Control.MOUSE_FILTER_IGNORE
      primordial_film.modulate.a=0.0;primordial_film.volume_db=-80.0;add_child(primordial_film);primordial_film.play()
   else:
    primordial_reveal=art("res://assets/cinematic/illustrations/primordial-window.webp",Vector2.ZERO,Vector2(480,270))
    var figure_crop=AtlasTexture.new();figure_crop.atlas=primordial_reveal.texture
    figure_crop.region=Rect2(primordial_reveal.texture.get_width()*.09,primordial_reveal.texture.get_height()*.04,primordial_reveal.texture.get_width()*.61,primordial_reveal.texture.get_height()*.61)
    primordial_reveal.texture=figure_crop
   primordial_reveal.name="UnclassifiedCoherenceTrace";primordial_reveal.modulate.a=0.0
   block(Vector2.ZERO,Vector2(480,19),Color("#101719e4"))
   text_box("OPERATIONS  /  EMERGENCY CAMERA RELAY",Vector2(10,4),Vector2(458,14),10,GOLD)
   result_note=card(Vector2(14,217),Vector2(452,36),"UNCLASSIFIED OPTICAL TRACE","Independent camera. Articulated motion. Scale unknown.",COOL)
  "primordial":
   # A second camera observes the already established incompatible window
   # after June's return and during the controlled office experiment.
   # The entities are NOT registered or named by this presentation.
   bridge=art(PLATE,Vector2(0,0),Vector2(480,270));bridge.name="IndependentBaselineWindow"
   primordial_reveal=art("res://assets/cinematic/illustrations/primordial-window.webp",Vector2(0,0),Vector2(480,270))
   primordial_reveal.name="UnclassifiedManifestation";primordial_reveal.modulate.a=0
   block(Vector2(0,0),Vector2(480,19),Color("#101719d9"))
   text_box("COMPATIBILITY LAB  /  SECOND OPTICAL CHANNEL",Vector2(10,4),Vector2(458,14),10,GOLD)
   left_note=card(Vector2(10,215),Vector2(216,37),"OBSERVATORY","STRUCTURES REALIGN",GOLD)
   right_note=card(Vector2(254,215),Vector2(216,37),"STATION","INDEPENDENT GEOMETRY",COOL)
   result_note=Control.new();result_note.position=Vector2(10,196);result_note.size=Vector2(460,17);result_note.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(result_note)
   block(Vector2.ZERO,Vector2(460,16),Color("#101719e6"),result_note)
   text_box("NO SPECIMEN IDENTIFICATION  /  PRESERVE BOTH RECORDS",Vector2(5,2),Vector2(450,13),10,PAPER,result_note)
  "archival_alignment":
   # A reconstruction of the optical trace, not an extra location or
   # species identification. Both plates share the fixed human-scale desk.
   bridge=art("res://assets/cinematic/illustrations/numina-optical/archive-aligned.webp",Vector2.ZERO,Vector2(480,270))
   bridge.name="ArchivalAlignmentOpticalPlate"
   shader_material=ShaderMaterial.new();shader_material.shader=AlignmentEffect
   shader_material.set_shader_parameter("original",load("res://assets/cinematic/illustrations/numina-optical/archive-baseline.webp"))
   shader_material.set_shader_parameter("reduced",reduced);bridge.material=shader_material
   # Intercut a second optical reading from an actual articulated 3D render.
   # Its production identity is not disclosed to the player.
   registry_trace=art("res://assets/cinematic/illustrations/numina-optical/registry-trace.webp",Vector2.ZERO,Vector2(480,270))
   registry_trace.name="UnclassifiedRegistryOpticalTrace";registry_trace.modulate.a=0.0
   var registry_path="res://assets/cinematics/numina/registry-trace.ogv"
   if not reduced and ResourceLoader.exists(registry_path):
    var registry_clip=load(registry_path)
    if registry_clip is VideoStream:
     registry_film=VideoStreamPlayer.new();registry_film.name="RegistryOpticalFilm";registry_film.stream=registry_clip
     registry_film.expand=true;registry_film.position=Vector2.ZERO;registry_film.size=Vector2(480,270);registry_film.mouse_filter=Control.MOUSE_FILTER_IGNORE;registry_film.modulate.a=0.0
     add_child(registry_film)
   block(Vector2.ZERO,Vector2(480,19),Color("#101719d9"))
   text_box("EMERGENCY OPTICAL RELAY / DEPTH RECONSTRUCTION",Vector2(10,4),Vector2(458,14),10,GOLD)
   left_note=card(Vector2(10,215),Vector2(216,37),"REFERENCE MARKER","FOREGROUND STABLE",GOLD)
   right_note=card(Vector2(254,215),Vector2(216,37),"DISTANT ARCHITECTURE","REGISTERS REALIGN",COOL)
   result_note=Control.new();result_note.position=Vector2(10,196);result_note.size=Vector2(460,17);result_note.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(result_note)
   block(Vector2.ZERO,Vector2(460,16),Color("#101719e6"),result_note)
   text_box("RECONSTRUCTED OPTICAL FIELD / IDENTITY UNCONFIRMED",Vector2(5,2),Vector2(450,13),10,PAPER,result_note)
  "choral_trace":
   # Assembly is a production-only asset identity. The player sees an
   # unclassified comparison image, not a registered specimen or new battle.
   bridge=art("res://assets/cinematic/illustrations/numina-optical/choral-trace.webp",Vector2.ZERO,Vector2(480,270));bridge.name="ChoralTracePlate"
   var clip_path="res://assets/cinematic/numina-painterly/relay-reveal.ogv"
   var settled_path="res://assets/cinematic/numina-painterly/relay-reveal.webp"
   if ResourceLoader.exists(settled_path):bridge.texture=load(settled_path)
   elif FileAccess.file_exists(settled_path):
    var settled_image=Image.load_from_file(settled_path)
    if settled_image!=null:bridge.texture=ImageTexture.create_from_image(settled_image)
   if not ResourceLoader.exists(clip_path):clip_path="res://assets/cinematics/numina/choral-trace.ogv"
   if not reduced and ResourceLoader.exists(clip_path):
    var clip=load(clip_path)
    if clip is VideoStream:
     retained_film=VideoStreamPlayer.new();retained_film.name="ChoralTraceFilm";retained_film.stream=clip
     retained_film.expand=true;retained_film.position=Vector2.ZERO;retained_film.size=Vector2(480,270);retained_film.mouse_filter=Control.MOUSE_FILTER_IGNORE
     add_child(retained_film);retained_film.play()
   block(Vector2.ZERO,Vector2(480,19),Color("#101719d9"))
   text_box("RELAY 06 / OPTICAL RECONSTRUCTION",Vector2(10,4),Vector2(458,14),10,GOLD)
   result_note=card(Vector2(14,217),Vector2(452,36),"UNCLASSIFIED FIGURE","Three independent outlines. No confirmed identities.",COOL)
  "retained":
   # The already-observed echo in the gallery: one moment, incompatible
   # positions. This presentation cannot establish a new observation or route.
   bridge=art("res://assets/cinematic/illustrations/crisis-retained-image.webp",Vector2(0,0),Vector2(480,270));bridge.name="RetainedImagePlate"
   var path="res://assets/cinematics/meridian/retained-image.ogv"
   if not reduced and ResourceLoader.exists(path):
    var clip=load(path)
    if clip is VideoStream:
     retained_film=VideoStreamPlayer.new();retained_film.name="RetainedImageFilm";retained_film.stream=clip
     retained_film.expand=true;retained_film.position=Vector2.ZERO;retained_film.size=Vector2(480,270);retained_film.mouse_filter=Control.MOUSE_FILTER_IGNORE
     add_child(retained_film);retained_film.play()
   block(Vector2.ZERO,Vector2(480,19),Color("#101719d9"))
   text_box("ASTRAL GALLERY / RETAINED IMAGE",Vector2(10,4),Vector2(453,13),10,GOLD)
   left_note=card(Vector2(10,215),Vector2(216,37),"OBSERVED","SAME MOMENT",GOLD)
   right_note=card(Vector2(254,215),Vector2(216,37),"OBSERVED","TWO POSITIONS",COOL)
   result_note=Control.new();result_note.position=Vector2(10,196);result_note.size=Vector2(460,17);result_note.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(result_note)
   block(Vector2.ZERO,Vector2(460,16),Color("#101719e6"),result_note)
   text_box("THE IMAGE REPEATS. IT DOES NOT RESPOND TO YOU.",Vector2(5,2),Vector2(450,13),10,PAPER,result_note)
  "office":
   bridge=art("res://assets/cinematic/illustrations/ordinary-office-reveal.webp",Vector2(0,12),Vector2(480,270));bridge.name="DisputedOfficeWindow"
   shader_material=ShaderMaterial.new();shader_material.shader=OfficeEffect;shader_material.set_shader_parameter("closed_wall",load("res://assets/cinematic/illustrations/ordinary-office-control.webp"));shader_material.set_shader_parameter("reduced",reduced);bridge.material=shader_material
   block(Vector2.ZERO,Vector2(480,24),Color("#101719f4"))
   text_box("PORTABLE DESIGNATION PANEL / SUPERVISED TEST",Vector2(12,5),Vector2(453,15),12,GOLD)
   left_note=card(Vector2(13,34),Vector2(214,38),"CONTROL","KNOWN ROOM / VERIFIED",GOLD)
   right_note=card(Vector2(253,34),Vector2(214,38),"DISPUTED DESIGNATION","DESTINATION REGISTERED",COOL)
   result_note=card(Vector2(13,216),Vector2(454,37),"MANIFESTATION AT BOUNDARY","The office appears. Corridor measurements remain unchanged.",GOLD)
   block(Vector2(9,190),Vector2(462,19),Color("#10171be0"))
   status_text=text_box("Comparing with the independent marker…",Vector2(14,194),Vector2(450,16),11,PAPER)
  "alder":
   var orchard=art("res://assets/cinematic/illustrations/alder-orchard.webp",Vector2(0,0),Vector2(480,288));orchard.name="OrchardBoundaryPlate";orchard.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;orchard.clip_contents=true
   boundary_origin=art("res://assets/world/dressing/alder-foundation.png",Vector2(40,92),Vector2(150,100));boundary_origin.name="OriginalFoundation"
   boundary_echo=art("res://assets/world/dressing/alder-foundation.png",Vector2(290,92),Vector2(150,100));boundary_echo.name="DisplacedFoundation"
   var marker=art("res://assets/world/dressing/alder-address-mailbox.png",Vector2(260,125),Vector2(27,44));marker.name="FixedAddressMarker"
   block(Vector2.ZERO,Vector2(480,23),Color("#14211be8"))
   text_box("ALDER BASIN / ORCHARD BOUNDARY",Vector2(12,4),Vector2(453,16),12,GOLD)
   left_note=card(Vector2(17,38),Vector2(189,38),"FORMER ADDRESS","Original threshold",GOLD)
   right_note=card(Vector2(276,38),Vector2(188,38),"INDEPENDENT MARKER","Stable reference",COOL)
   block(Vector2(9,197),Vector2(462,19),Color("#10171be2"))
   status_text=text_box("Compare the foundation with fixed survey coordinates…",Vector2(14,199),Vector2(450,17),12,PAPER)
   result_note=card(Vector2(13,219),Vector2(454,34),"FIELD OBSERVATION","The guardian responds to a stable boundary.",GOLD)
  "relay_return":
   # The receiver has already physically replaced a terminal in Operations.
   # This original close view is an optical witness, not an additional event.
   bridge=art("res://assets/cinematic/illustrations/crisis-relay-return.webp",Vector2.ZERO,Vector2(480,270))
   bridge.name="RelayReturnOpticalPlate"
   shader_material=ShaderMaterial.new();shader_material.shader=RelayReturnEffect;shader_material.set_shader_parameter("reduced",reduced);bridge.material=shader_material
   block(Vector2.ZERO,Vector2(480,19),Color("#101719d9"))
   text_box("DIRECTORATE / OPERATIONS OPTICAL RELAY",Vector2(10,4),Vector2(458,14),10,GOLD)
   left_note=card(Vector2(10,215),Vector2(216,37),"PHYSICAL RECEIVER","NO CABLE CONNECTED",GOLD)
   right_note=card(Vector2(254,215),Vector2(216,37),"DISTANT STRUCTURE","SAME OPTICAL OUTLINE?",COOL)
   result_note=Control.new();result_note.position=Vector2(10,196);result_note.size=Vector2(460,17);result_note.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(result_note)
   block(Vector2.ZERO,Vector2(460,16),Color("#101719e6"),result_note)
   text_box("ORIGINAL MATERIAL AND INDEPENDENT FIELD RECORD BOTH PRESENT",Vector2(5,2),Vector2(450,13),9,PAPER,result_note)
  "time":
   var backdrop=art("res://assets/cinematic/illustrations/crisis-record-printer.webp",Vector2(0,0),Vector2(480,270));backdrop.modulate=Color(.58,.58,.60,1)
   block(Vector2.ZERO,Vector2(480,24),Color("#101719f4"))
   text_box("FIELD OPERATIONS / RETURN ENTRY",Vector2(12,5),Vector2(453,15),12,GOLD)
   record=Control.new();record.position=Vector2(72,31);record.size=Vector2(336,202);record.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(record)
   art(SLIP,Vector2.ZERO,Vector2(336,202),record)
   var nm=text_box(subject.to_upper(),Vector2(136,63),Vector2(177,20),12,Color("#152831"),record)
   nm.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;nm.tooltip_text=subject
   date=text_box("TOMORROW",Vector2(136,106),Vector2(177,21),14,Color("#98372f"),record);date.name="CrisisReturnDate"
   left_note=card(Vector2(13,34),Vector2(116,39),"PRINTED","TODAY",GOLD)
   right_note=card(Vector2(351,34),Vector2(116,39),"DATE FIELD","TOMORROW",COOL)
   result_note=card(Vector2(13,216),Vector2(454,37),"TEMPORAL DISAGREEMENT","A real record. A date that has not happened.",GOLD)
   block(Vector2(9,190),Vector2(462,19),Color("#10171be0"))
   status_text=text_box("Preserving original paper…",Vector2(14,193),Vector2(450,16),11,PAPER)
  _:
   finish_now();return
 if reduced:finish_now()
 else:
  set_phase(0.0)
  movement=create_tween()
  movement.tween_method(set_phase,0.0,1.0,7.5 if stage=="independent" and is_instance_valid(independent_film) else 10.4 if stage=="primordial_hint" and is_instance_valid(primordial_film) else 8.1 if stage=="archival_alignment" else 9.8 if stage=="choral_trace" and is_instance_valid(retained_film) else 3.4 if stage=="choral_trace" else 5.5 if stage=="retained" and is_instance_valid(retained_film) else 6.2 if stage in ["primordial","primordial_hint","relay_return","archival_alignment","choral_trace"] else 4.6).set_trans(Tween.TRANS_LINEAR)
  movement.tween_callback(finish_now)

func set_phase(v:float):
 phase=clampf(v,0.0,1.0)
 if shader_material!=null:shader_material.set_shader_parameter("progress",phase)
 if stage=="archival_alignment" and is_instance_valid(registry_trace):
  var visibility=smoothstep(.70,.83,phase)
  registry_trace.modulate.a=visibility
  if is_instance_valid(registry_film):
   if phase>=.67 and not registry_started and phase<.99:
    registry_started=true;registry_film.play()
   registry_film.modulate.a=visibility
 if stage=="relay_return" and is_instance_valid(bridge):
  var scale_now=1.0 if reduction else lerpf(1.065,1.0,smoothstep(0.0,1.0,phase))
  bridge.scale=Vector2.ONE*scale_now;bridge.position=Vector2(480,270)*(1.0-scale_now)*Vector2(.72,.36)
 if is_instance_valid(primordial_film):primordial_film.modulate.a=smoothstep(.04,.15,phase)
 if is_instance_valid(primordial_reveal):
  primordial_reveal.modulate.a=smoothstep(.11,.42,phase) if stage=="primordial_hint" else smoothstep(.14,.62,phase)
 if is_instance_valid(left_note):left_note.modulate.a=smoothstep(.64,.78,phase) if stage in ["independent","retained","primordial","primordial_hint","relay_return","archival_alignment","choral_trace"] else smoothstep(.0,.19,phase)
 if is_instance_valid(right_note):right_note.modulate.a=smoothstep(.77,.90,phase) if stage in ["independent","retained","primordial","primordial_hint","relay_return","archival_alignment","choral_trace"] else smoothstep(.45,.69,phase)
 if is_instance_valid(result_note):result_note.modulate.a=smoothstep(.86,.98,phase) if stage in ["independent","retained","primordial","primordial_hint","relay_return","archival_alignment","choral_trace"] else smoothstep(.71,.92,phase)
 if is_instance_valid(status_text):
  if phase>.68:status_text.text="Original record preserved. Do not correct the date." if stage=="time" else "Boundary stable. Observe before acting." if stage=="office" else "Both readings retained. Do not discard the disagreement."
  elif phase>.29:status_text.text="Compared with present date…" if stage=="time" else "Second reading persists. Rechecking…"
 if stage=="alder":
  if is_instance_valid(boundary_origin):boundary_origin.modulate.a=1.0-.27*smoothstep(.4,.83,phase)
  if is_instance_valid(boundary_echo):
   var echo=smoothstep(.29,.59,phase)*(1.0-.8*smoothstep(.75,1.0,phase))
   boundary_echo.modulate=Color(.68,.94,.85,clampf(echo,0.0,1.0));boundary_echo.position.y=92.0-3.0*sin(phase*PI)
  if is_instance_valid(status_text):status_text.text="Reference remains stable. The return relation changes." if phase>.69 else "A second trace is resolving at the independent marker…" if phase>.32 else "Comparing the former threshold with the survey marker…"
 if is_instance_valid(record):record.position.y=31.0+lerpf(24.0,0.0,smoothstep(.0,.45,phase))
 if is_instance_valid(date):date.modulate.a=smoothstep(.43,.65,phase)

func finish_now():
 if finished:return
 if movement and movement.is_valid():movement.kill()
 if is_instance_valid(independent_film):independent_film.stop();independent_film.hide()
 if is_instance_valid(retained_film):retained_film.stop();retained_film.hide()
 if is_instance_valid(registry_film):registry_film.stop();registry_film.hide()
 if is_instance_valid(primordial_film):primordial_film.stop();primordial_film.hide()
 set_phase(1.0);finished=true;settled.emit()
