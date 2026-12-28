extends RefCounted
# ORC visual metadata only. Rules remains the sole affinity calculation authority.
const Rules=preload("res://scripts/BattleRules.gd")
const DATA_PATH="res://data/affinity-presentation.json"
static var records:Dictionary={}
static var order:Array=[]
static var textures:Dictionary={}
static func ensure():
 if not records.is_empty():return
 var data=JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
 if not data is Dictionary:return
 for entry in data.records:
  records[entry.id]=entry;order.append(entry.id)
static func ids()->Array:
 ensure();return order.duplicate()
static func record(id:String)->Dictionary:
 ensure();return records.get(id,{})
static func icon(id:String,variant:String="dark")->Texture2D:
 var entry=record(id)
 if entry.is_empty() or not entry.icons.has(variant):return null
 var path=entry.icons[variant]
 if not textures.has(path) and ResourceLoader.exists(path):textures[path]=load(path)
 return textures.get(path)
static func tint(id:String,light=false)->Color:
 var entry=record(id)
 return Color(entry.light_foreground if light else entry.dark_foreground) if not entry.is_empty() else Color("#B8C2CC")
static func multiplier_text(mult:float)->String:
 return "¼×" if is_equal_approx(mult,.25) else "½×" if is_equal_approx(mult,.5) else "%d×"%roundi(mult) if is_equal_approx(mult,roundf(mult)) else "%s×"%str(snappedf(mult,.01))
static func forecast(data:Dictionary,attack:String,defenders:Array,known:bool,damaging:bool)->Dictionary:
 if not damaging:return {"status":"support","multiplier":null,"short":"SUPPORT","caption":"Support · no damage multiplier","color":"#B8C2CC"}
 if not known or defenders.is_empty() or (attack!="Neutral" and not data.affinity.types.has(attack)) or not defenders.all(func(id):return data.affinity.types.has(id)):
  return {"status":"unknown","multiplier":null,"short":"?","caption":"Unknown · insufficient research","color":"#B8C2CC"}
 var mult=Rules.effectiveness(data,attack,defenders)
 var status="effective" if mult>1 else "resisted" if mult<1 else "neutral"
 var summary="Extremely effective" if mult>=4 else "Super effective" if mult>1 else "Heavily resisted" if mult<=.25 else "Resisted" if mult<1 else "Neutral"
 return {"status":status,"multiplier":mult,"short":multiplier_text(mult),"caption":multiplier_text(mult)+" "+summary,"color":"#8ED6AE" if mult>1 else "#E6A17F" if mult<1 else "#B8C2CC"}
static func row(affinities:Array,extent:float=13.0,with_names:bool=true)->HBoxContainer:
 var row=HBoxContainer.new()
 row.add_theme_constant_override("separation",5)
 row.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var values=affinities if not affinities.is_empty() else ["Unknown"]
 for id in values:
  var token=HBoxContainer.new();token.add_theme_constant_override("separation",2);token.mouse_filter=Control.MOUSE_FILTER_IGNORE
  var tex=icon(str(id))
  if tex!=null:
   var im=TextureRect.new();im.name="Glyph_"+str(id);im.texture=tex;im.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;im.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;im.custom_minimum_size=Vector2(extent,extent);im.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;im.mouse_filter=Control.MOUSE_FILTER_IGNORE;token.add_child(im)
  if with_names or tex==null:
   var name=Label.new();name.name="Affinity_"+str(id);name.text=str(id);name.add_theme_font_size_override("font_size",maxi(8,roundi(extent*.75)));name.add_theme_color_override("font_color",tint(str(id)));name.mouse_filter=Control.MOUSE_FILTER_IGNORE;token.add_child(name)
  var meta=record(str(id))
  token.tooltip_text=str(id)+" · "+str(meta.get("ontology","Classification unavailable"))
  token.set_meta("affinity_id",str(id));token.set_meta("accessible_label",str(id)+" affinity");token.accessibility_name=str(id)+" affinity";token.accessibility_description=str(meta.get("ontology","Classification unavailable"))
  row.add_child(token)
 return row
# Original bounded motion gestures; only presentation, no mechanical timing.
static func motion_offset(id:String,t:float)->Vector2:
 var e=sin(clampf(t,0.0,1.0)*PI)
 match id:
  "Memetic":return Vector2(0,sin(t*TAU*3)*5*e)
  "Patterned":return Vector2(0,roundf(sin(t*TAU*2)*2)*4*e)
  "Astral":return Vector2(sin(t*TAU)*5,-10*e)
  "Darkness":return Vector2(0,8*e)
  "Light":return Vector2(0,-4*e)
  "Art":return Vector2(sin(t*TAU)*6,cos(t*TAU)*6)*e
  "Telekinetic":return Vector2(-12*e,0)
  "Mold":return Vector2(sin(t*PI)*4,sin(t*TAU)*3*e)
  "Threshold":return Vector2(signf(t-.5)*7*e,0)
  "Temporal":return Vector2(sin(t*TAU*2)*7*e,0)
  "Altered":return Vector2(0,roundf(t*4-2)*3*e)
  "Entropy":return Vector2(0,sin(t*TAU*4)*8*e)
  "Dream":return Vector2(sin(t*PI)*5,sin(t*TAU)*9*e)
  "Paranatural":return Vector2(0,sin(t*TAU*2)*10*e)
  "Paradox":return Vector2(signf(sin(t*TAU*2))*7,sin(t*TAU*3)*6)*e
 return Vector2.ZERO
