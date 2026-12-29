extends RefCounted
## Replace audited old physical artwork only. Exact source canvas aspect retained.
const ROOT="res://assets/world/dressing/"
const REPLACEMENTS={
 "guest-postcard":"inez-postcard",
 "guest-bus-schedule":"inez-bus-schedule",
 "guest-power-lead":"cal-disconnected-lead",
 "guest-bird":"noor-folded-bird",
 "guest-breakfast-receipt":"noor-breakfast-receipt",
 "aftercare-empty-sleeve":"inez-empty-sleeve",
 "aftercare-folded-note":"noor-folded-note",
 "aftercare-cassette-case":"cal-cassette-case",
 "key-enamel-tray":"mara-enamel-dish",
 "key-thirteen":"motel-key-xiii",
 "field-board-report":"operations-field-report",
 "field-board-return-slip":"operations-june-return-slip"
}
static func art(key:String)->Texture2D:
 if not REPLACEMENTS.has(key):return null
 var path=ROOT+"keepsake-"+str(REPLACEMENTS[key])+".png"
 return load(path) as Texture2D if ResourceLoader.exists(path) else null
static func project(objects:Node,state):
 for n in objects.find_children("*","Sprite2D",true,false):
  if n.texture==null or n.region_enabled:continue
  var old_path=str(n.texture.resource_path)
  if not old_path.begins_with(ROOT) or not old_path.ends_with(".svg"):continue
  var key=old_path.trim_prefix(ROOT).trim_suffix(".svg")
  if key=="field-board-return-slip" and not state.flag("darkReunited") and not state.g.returnSpine.dark_exit:continue
  var tex=art(key)
  if tex==null or tex.get_width()<=0 or tex.get_height()<=0:continue
  var before=n.texture.get_size();var after=tex.get_size()
  # Both axes preserve the exact authored world frame. All existing anchor,
  # placement, rotation, visibility, texture offsets and point metadata remain.
  n.texture=tex;n.scale*=before/after;n.offset*=after/before
  n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  n.set_meta("evidence_physical_prop",key)
