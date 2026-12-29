extends RefCounted
# One validated cosmetic profile drives both representations. No gameplay stats,
# actor identity or story progress are stored here.
const OPTIONS={
 "base":["Tousled","Auburn bob","Asymmetric","Close curls","Long waves","Undercut","Tied back","High puff"],
 "skin":["Original","Porcelain","Ivory","Honey","Olive","Copper","Umber","Ebony"],
 "hair":["Original","Black","Charcoal","Chestnut","Auburn","Copper","Gold","Silver","Deep violet","Teal"],
 "eyes":["Original","Brown","Hazel","Green","Blue","Slate","Amber"],
 "jacket":["Original","Graphite","Forest","Navy","Oxblood","Slate","Sand","Black"],
 "shirt":["Original","Parchment","Olive","Charcoal","Rust","Petrol","White"],
 "accessory":["None","Square frames","Round frames","Earpiece","Under-eye mark"]
}
const IDS=["base","skin","hair","eyes","jacket","shirt","accessory"]
static func default()->Dictionary:
 return {"base":0,"skin":0,"hair":0,"eyes":0,"jacket":0,"shirt":0,"accessory":0}
static func valid(profile:Variant)->bool:
 if not profile is Dictionary or profile.size()!=IDS.size():return false
 for k in IDS:
  var v=profile.get(k)
  if not (v is int or v is float) or v!=int(v) or v<0 or v>=OPTIONS[k].size():return false
 return true
static func normalize(profile:Dictionary)->Dictionary:
 var result={}
 for k in IDS:result[k]=int(profile[k])
 return result
const PALETTE={
 "skin":["","#e8bdad","#d7a28a","#bf8b68","#ad8f69","#a86e4b","#795037","#51352d"],
 "hair":["","#26242b","#53505d","#78504a","#985044","#bc6c42","#caa976","#a4a1ae","#665276","#385c5f"],
 "eyes":["","#76533e","#a28c51","#5f9476","#6e94be","#78828c","#c18d43"],
 "jacket":["","#53525a","#40554c","#3b4b6a","#744249","#69717c","#8a775f","#34353d"],
 "shirt":["","#c4b99e","#6d795d","#44454d","#9f5945","#46686c","#d4d2cb"]
}
const SHADER=preload("res://scripts/RecruitPalette.gdshader")
const DIRECTIONS=["down","left","right","up"]
static var assets:Dictionary={}
static var art_cache:Dictionary={}
static func asset_data()->Dictionary:
 if assets.is_empty():
  var loaded=JSON.parse_string(FileAccess.get_file_as_string("res://data/recruit-appearance.json"))
  if loaded is Dictionary:assets=loaded
 return assets
static func art_path(profile:Dictionary,portrait:bool)->String:
 return "res://assets/recruit/"+("portraits/" if portrait else "sprites/")+str(profile.base)
static func art_texture(path:String)->Texture2D:
 if not art_cache.has(path):
  art_cache[path]=load(path) if ResourceLoader.exists(path) else null
 return art_cache[path]
static func portrait_texture(profile:Dictionary)->Texture2D:
 return art_texture(art_path(profile,true)+".webp")
static func sprite_texture(profile:Dictionary,dir:String="down",frame:int=0)->Texture2D:
 var key=art_path(profile,false)+"/"+dir+"/"+str(frame)
 if art_cache.has(key):return art_cache[key]
 var atlas=art_texture(art_path(profile,false)+".png")
 if atlas==null:return null
 var frame_size=Vector2(128,192)
 var t=AtlasTexture.new();t.atlas=atlas;t.region=Rect2(Vector2(clampi(frame,0,3)*frame_size.x,maxi(0,DIRECTIONS.find(dir))*frame_size.y),frame_size);t.filter_clip=true;art_cache[key]=t
 return t
static func material(profile:Dictionary,portrait:bool)->ShaderMaterial:
 var d=asset_data();var p=art_path(profile,portrait)
 if not d.has("bases") or d.bases.size()!=8:return null
 var settings=d.bases[int(profile.base)]["portrait" if portrait else "sprite"]
 var shader=ShaderMaterial.new();shader.shader=SHADER
 shader.set_shader_parameter("region_mask",art_texture(p+"-mask.png"))
 shader.set_shader_parameter("detail_mask",art_texture(p+"-details.png"))
 for k in PALETTE:
  var ref=Color(str(settings[k]))
  var option=int(profile[k]);var target=ref
  if option>0:
   target=Color(PALETTE[k][option])
   # Preserve hand-painted highlights on the full-resolution sprite.
   if not portrait and k in ["skin","hair","jacket","shirt"]:
    var lift=.058 if k=="skin" else .065 if k=="hair" or k=="jacket" else .047
    target=target.lightened(lift)
  shader.set_shader_parameter("from_"+k,ref);shader.set_shader_parameter("to_"+k,target)
 var accessory=int(profile.accessory)
 shader.set_shader_parameter("has_accessory",accessory>0)
 if accessory>0:shader.set_shader_parameter("accessory_layer",art_texture(p+"-accessory-"+str(accessory)+".png"))
 return shader

# Preserve the canonical palette and customization choices; only swap the
# synchronized textures for one actual motion state.
const KinesisActors=preload("res://scripts/KinesisActorBank.gd")
static func motion_material(profile:Dictionary,action:String)->ShaderMaterial:
 if not valid(profile):return null
 var b=int(profile.base)
 var body=KinesisActors.layer_sheet(b,"base",action)
 var mask=KinesisActors.layer_sheet(b,"mask",action)
 var detail=KinesisActors.layer_sheet(b,"details",action)
 if body==null or mask==null or detail==null or body.get_size()!=mask.get_size() or body.get_size()!=detail.get_size():return null
 var result=material(profile,false)
 if result==null:return null
 result.set_shader_parameter("region_mask",mask)
 result.set_shader_parameter("detail_mask",detail)
 var accessory=int(profile.accessory)
 if accessory>0:
  var t=KinesisActors.layer_sheet(b,"accessory-"+str(accessory),action)
  if t==null or t.get_size()!=body.get_size():return null
  result.set_shader_parameter("accessory_layer",t)
 return result
