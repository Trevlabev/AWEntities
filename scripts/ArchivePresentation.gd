extends RefCounted
# One read-only editorial presentation service; no archive entitlement,
# registration, redaction or story fact originates in this service.
static var catalog:Dictionary={}
static var art_cache:Dictionary={}
static func load_catalog():
	if not catalog.is_empty():return
	var d=JSON.parse_string(FileAccess.get_file_as_string("res://data/archive-presentation.json"))
	if d is Dictionary:catalog=d
static func template_code(id:String)->String:
	load_catalog()
	if id.begins_with("AWE-"):return "ENT"
	return str(catalog.get("record_templates",{}).get(id,"RES"))
static func profile(id:String)->Dictionary:
	load_catalog()
	return catalog.get("templates",{}).get(template_code(id),{}).duplicate(true)
static func title(id:String)->String:
	return str(profile(id).get("title","RESEARCH RECORD"))
static func accent(id:String)->Color:
	return Color(str(profile(id).get("accent","#873a37")))
static func paper(id:String)->Color:
	return Color(str(profile(id).get("paper","#e9e6db")))
static func texture(id:String)->Texture2D:
	var code=template_code(id)
	if art_cache.has(code):return art_cache[code]
	var p=profile(id)
	if p.is_empty():return null
	var bitmap=Image.new()
	if bitmap.load_svg_from_string(str(p.svg))!=OK:return null
	var tex=ImageTexture.create_from_image(bitmap);art_cache[code]=tex;return tex
static func backing(owner:Control,id:String,at:Vector2,extent:Vector2):
	var tex=texture(id)
	if tex==null:
		var fallback=ColorRect.new();fallback.name="ArchivalPaperFallback";fallback.color=paper(id);fallback.position=at;fallback.size=extent;fallback.mouse_filter=Control.MOUSE_FILTER_IGNORE;owner.add_child(fallback);return
	var t=TextureRect.new();t.name="ArchiveDocumentTemplate_"+template_code(id);t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;t.texture=tex;t.position=at;t.size=extent;t.stretch_mode=TextureRect.STRETCH_SCALE;t.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;t.mouse_filter=Control.MOUSE_FILTER_IGNORE;owner.add_child(t)
