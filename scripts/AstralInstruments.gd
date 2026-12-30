extends RefCounted
# Native point identity and story state remain authoritative. This service
# supplies the physical meaning, material appearance and truthful activation
# of already authored points only. No new door, record, trigger, collision or flag.
const ROOT="res://assets/world/dressing/"
const SURFACE=preload("res://scripts/AstralInstrumentSurface.gdshader")
const PROPS={
 "astral-approach-west":["astral-beacon-painterly",40.0,63.0],
 "astral-approach-east":["astral-beacon-painterly",40.0,63.0],
 "traversal-astral-approach":["astral-resonance-plinth-painterly",36.0,34.0],
 "astral-arrival":["astral-transcript-painterly",38.0,38.0],
 "astral-west":["astral-observation-plinth-painterly",44.0,42.0],
 "astral-east":["astral-resonance-plinth-painterly",46.0,44.0],
 "astral-terminus":["astral-threshold-painterly",76.0,68.0],
 "astral-fold-console":["astral-relation-console-painterly",40.0,45.0],
 "traversal-astral-fold":["astral-resonance-plinth-painterly",42.0,40.0],
 "astral-witness-lens":["astral-observation-lens-painterly",62.0,75.0],
 "archive-origin":["astral-transcript-painterly",51.0,48.0],
 "archive-substituted":["astral-transcript-painterly",51.0,48.0],
 "archive-repeat":["astral-transcript-painterly",43.0,44.0],
 "archive-correlator":["astral-relation-console-painterly",51.0,55.0],
 "gallery-near":["astral-observation-lens-painterly",66.0,77.0],
 "gallery-far":["astral-observation-lens-painterly",66.0,77.0],
 "gallery-alignment":["astral-relation-console-painterly",51.0,55.0],
 "gallery-extra":["astral-transcript-painterly",44.0,42.0],
 "tribunal-voice":["realm-astral-tribunal-megalith",74.0,70.0],
 "tribunal-left":["astral-transcript-painterly",48.0,46.0],
 "tribunal-right":["astral-transcript-painterly",48.0,46.0],
 "tribunal-choice":["astral-resonance-plinth-painterly",54.0,52.0],
 "astral-heart":["astral-heart-painterly",128.0,105.0]
}
const ALIASES={
 "realm-astral-beacon":"astral-beacon-painterly",
 "astral-plinth":"astral-observation-plinth-painterly",
 "astral-monolith":"astral-threshold-painterly",
 "realm-astral-heart":"astral-heart-painterly",
 "astral-transcript":"astral-transcript-painterly",
 "astral-position-archive":"astral-transcript-painterly",
 "astral-lens-near":"astral-observation-lens-painterly",
 "astral-lens-far":"astral-observation-lens-painterly",
 "astral-witness-pillar":"realm-astral-tribunal-megalith"
}
static func artwork(key:String)->Texture2D:
 var path=ROOT+key+".png"
 return load(path) as Texture2D if ResourceLoader.exists(path) else null
static func alias(key:String)->Texture2D:
 return artwork(str(ALIASES[key])) if ALIASES.has(key) else null
static func phase_for(id:String,state)->int:
 var topology:Dictionary=state.g.astralTopology
 match id:
  "astral-approach-west":return int(state.flag("astralLampWest"))
  "astral-approach-east":return int(state.flag("astralLampEast"))
  "traversal-astral-approach":return int(state.flag("astralApproach"))
  "astral-west":return int(state.flag("astralWest"))
  "astral-east":return int(state.flag("astralEast"))
  "astral-terminus":return int(state.flag("astralCrown"))
  "astral-fold-console","traversal-astral-fold":return int(state.g.traversal.has("astral-fold"))
  "astral-witness-lens":return int(state.g.liminalChapter.lens)
  "archive-correlator":return int(topology.archive=="substituted")
  "gallery-alignment":return int(topology.gallery=="convergent")
  "tribunal-choice":return int(topology.tribunal=="both")
  "astral-heart":return 2 if state.flag("astralFiled") else 1 if state.flag("astralCrown") else 0
  _:return int(state.g.observations.has(id))
static func project_waymarks(world:Node2D):
 var group=world.get_node_or_null("FloorDetails/ArtDirection")
 if group==null:return
 var rendered=artwork("astral-facet-cluster")
 if rendered==null:return
 for item in group.get_children():
  if not item is Sprite2D or item.texture==null or not item.texture.resource_path.ends_with("astral-marker.svg"):continue
  # Replace the last flat void markers at their existing anchors without
  # implying a new route, collision or interactable.
  var old=item.texture.get_size();var new_size=rendered.get_size()
  var height=old.y*item.scale.y
  item.texture=rendered;item.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  item.scale=Vector2.ONE*height/new_size.y
  item.offset*=new_size/old
  item.set_meta("AstralRenderedWaymark",true)
static func project(world:Node2D,state,reduced:bool):
 if not is_instance_valid(world) or not str(state.g.map).begins_with("astral"):return
 var objects=world.get_node_or_null("Objects") as Node2D
 if objects==null:return
 project_waymarks(world)
 for id in PROPS:
  var sprite=objects.get_node_or_null("Point_"+id) as Sprite2D
  if sprite==null or not sprite.has_meta("point"):continue
  var spec=PROPS[id]
  var phase=phase_for(id,state)
  var key="astral-heart-open-painterly" if id=="astral-heart" and phase==2 else str(spec[0])
  var tex=artwork(key)
  if tex==null:continue
  if sprite.texture!=tex or not sprite.has_meta("AstralInstrument"):
   var previous_texture=sprite.texture
   var previous_phase=int(sprite.get_meta("AstralInstrumentPhase",-1))
   var previous_material=sprite.material as ShaderMaterial
   var previous_offset=sprite.offset
   sprite.texture=tex;sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
   var factor=minf(float(spec[1])/tex.get_width(),float(spec[2])/tex.get_height())
   sprite.scale=Vector2.ONE*factor;sprite.offset=Vector2(0,-tex.get_height()*.5)
   sprite.set_meta("AstralInstrument",id)
   var material=previous_material if previous_material!=null and previous_material.shader==SURFACE else ShaderMaterial.new()
   material.shader=SURFACE
   material.set_shader_parameter("offset_phase",float(sprite.position.x)*.013)
   material.set_shader_parameter("gold_variant",1.0 if id in ["gallery-far","archive-substituted","tribunal-right"] else 0.0)
   sprite.material=material
   var marker=objects.get_node_or_null("Marker_"+id) as Node2D
   if marker!=null:marker.position=sprite.position-Vector2(0,tex.get_height()*factor+5.0)
   # The two authored frames share the exact same camera/canvas. A physical
   # cross-dissolve reveals the parted mineral core once the durable choice
   # is committed, never on reload and never while merely inspecting.
   if id=="astral-heart" and phase==2 and previous_phase==1 and not reduced and previous_texture!=null:
    var echo=Sprite2D.new();echo.name="HeartResolving";echo.texture=previous_texture;echo.offset=previous_offset;echo.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    echo.z_index=1;echo.material=material.duplicate();sprite.add_child(echo)
    var reveal=echo.create_tween();reveal.tween_property(echo,"modulate:a",0.0,.82).set_trans(Tween.TRANS_SINE)
    reveal.tween_callback(func():if is_instance_valid(echo):echo.queue_free())
  var surface=sprite.material as ShaderMaterial
  if surface==null:continue
  surface.set_shader_parameter("motion",0.0 if reduced else 1.0)
  var previous=int(sprite.get_meta("AstralInstrumentPhase",-1))
  if previous!=phase or reduced:
   var existing=sprite.get_meta("InstrumentTween") if sprite.has_meta("InstrumentTween") else null
   if existing is Tween and existing.is_valid():existing.kill()
   if previous<0 or reduced:
    surface.set_shader_parameter("phase",float(phase))
   else:
    var tween=sprite.create_tween();sprite.set_meta("InstrumentTween",tween)
    tween.tween_method(func(value:float):surface.set_shader_parameter("phase",value),float(surface.get_shader_parameter("phase")),float(phase),.65).set_trans(Tween.TRANS_SINE)
   sprite.set_meta("AstralInstrumentPhase",phase)
