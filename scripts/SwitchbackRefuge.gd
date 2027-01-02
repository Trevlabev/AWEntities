extends RefCounted
const MAP="switchback_village"
const SUPPLIES="switchback-refuge-supplies"
const OPENED="switchback-refuge-opened"
const TRIAL="meridian-switchback-trial"
const KIT_POINT="switchback-waiting-blankets"
const PORCH_POINT="switchback-neighbor-porch"
const KIT_ART="res://assets/world/dressing/switchback-refuge-kit.png"
const PORCH_ART="res://assets/world/dressing/switchback-porch-refuge.png"
const RECORD={"id":OPENED,"title":"Switchback / temporary waiting porch","map":MAP,"asset":"archive-folio-directorate","department":"Stillwater County / local welfare","text":"The occupants of the neighboring house volunteered their porch. Dry blankets were delivered independently. The ruined survey cabin remains closed.","public_body":"SWITCHBACK LOCAL NOTICE\n\nTemporary waiting point: the porch with the orange pennant. Residents may wait there for the independent gauge advisory. The household volunteered its porch; no access to the interior is implied. Meridian delivered replacement blankets without a linked receiver. The former survey cabin remains unsafe. Private testimony and household images were not collected."}
static func eligible(c:Dictionary)->bool:
	return c.get("observations",[]).has(TRIAL) and c.get("deadAirChapter",{}).get("relay",{}).get("consent",false) and c.get("visited",[]).has(MAP)
static func valid(c:Dictionary)->bool:
	var obs=c.get("observations",[])
	if not obs.has(SUPPLIES) and not obs.has(OPENED):return true
	return eligible(c) and obs.count(SUPPLIES)==1 and obs.count(OPENED)<=1
static func carrying(c:Dictionary)->bool:
	return valid(c) and c.get("observations",[]).has(SUPPLIES) and not c.get("observations",[]).has(OPENED)
static func opened(c:Dictionary)->bool:
	return valid(c) and c.get("observations",[]).has(OPENED)
static func available(c:Dictionary,id:String)->bool:
	if c.get("map","")!=MAP or not eligible(c):return false
	if id==KIT_POINT:return not c.observations.has(SUPPLIES)
	return id==PORCH_POINT
static func points(state,occupied:Array)->Array:
	if not eligible(state.g) or state.g.map!=MAP:return []
	var result=[]
	for id in [KIT_POINT,PORCH_POINT]:
		if not available(state.g,id):continue
		var cells=[Vector2i(8,11),Vector2i(8,12),Vector2i(9,11)] if id==KIT_POINT else [Vector2i(6,5),Vector2i(6,6),Vector2i(7,5)]
		for pos in cells:
			if not state.valid_cell(pos,state.map_data()) or not state.door_at(pos).is_empty():continue
			if occupied.any(func(p):return Vector2i(int(p.x),int(p.y))==pos):continue
			result.append({"id":id,"kind":"story","x":pos.x,"y":pos.y,"asset":"switchback-refuge-kit" if id==KIT_POINT else "alder-house","label":"DRY BLANKETS / PICK UP" if id==KIT_POINT else ("TEMPORARY WAITING PORCH" if opened(state.g) else "NEIGHBOR'S PORCH")})
			break
	return result
# Exported split packs may carry the original lossless PNG rather than an
# imported texture. Cache both paths and keep the source available to editors.
static var art_cache:Dictionary={}
static func art(path:String)->Texture2D:
	if art_cache.has(path):return art_cache[path]
	var texture:Texture2D=null
	if ResourceLoader.exists(path):texture=load(path) as Texture2D
	elif FileAccess.file_exists(path):
		var image=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK:texture=ImageTexture.create_from_image(image)
	if texture!=null:art_cache[path]=texture
	return texture
