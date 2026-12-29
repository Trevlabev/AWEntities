extends Control
# Read-only filed-evidence view; no state object is passed into this component.
var manifest:Dictionary={}
var record_id:String=""
var known:Array=[]
var detail:Label
var heading:Label
var choices:OptionButton
static func available_comparisons(data:Dictionary,id:String,discovered:Array)->Array:
 var out:Array=[]
 if not discovered.has(id):return out
 for p in data.get("comparisons",[]):
  if p.a==id and discovered.has(p.b):out.append({"other":p.b,"note":p.note})
  elif p.b==id and discovered.has(p.a):out.append({"other":p.a,"note":p.note})
 return out
func setup(data:Dictionary,id:String,discovered:Array,art:Texture2D)->bool:
 if not discovered.has(id) or not data.get("records",{}).has(id) or art==null:return false
 manifest=data
 record_id=id
 known=discovered.duplicate()
 size=Vector2(436,184)
 var panel=ColorRect.new()
 panel.color=Color("#20282d")
 add_child(panel)
 panel.size=size
 panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var pic=TextureRect.new()
 pic.name="WorkbenchIllustration"
 pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 pic.stretch_mode=TextureRect.STRETCH_SCALE
 pic.texture=art
 pic.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(pic)
 pic.position=Vector2.ZERO
 pic.size=Vector2(176,176)
 pic.clip_contents=true
 var q=manifest.records[id]
 heading=Label.new()
 heading.position=Vector2(190,0)
 heading.size=Vector2(246,21)
 heading.add_theme_font_size_override("font_size",13)
 heading.add_theme_color_override("font_color",Color("#dec18a"))
 add_child(heading)
 var scroll=ScrollContainer.new()
 scroll.position=Vector2(190,24)
 scroll.size=Vector2(246,125)
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 add_child(scroll)
 detail=Label.new()
 detail.custom_minimum_size.x=230
 detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 detail.add_theme_font_size_override("font_size",11)
 detail.add_theme_color_override("font_color",Color("#f1e8d8"))
 scroll.add_child(detail)
 for i in range(q.hotspots.size()):
  var h=q.hotspots[i]
  var b=Button.new()
  b.name="Hotspot_"+str(i+1)
  b.position=Vector2(float(h.x),float(h.y))*176.0-Vector2(11,11)
  b.size=Vector2(22,22)
  b.text=str(i+1)
  b.tooltip_text=str(h.label)
  b.add_theme_font_size_override("font_size",11)
  b.pressed.connect(select_hotspot.bind(i))
  add_child(b)
 choices=OptionButton.new()
 choices.name="CompareFiledRecords"
 choices.position=Vector2(190,153)
 choices.size=Vector2(246,29)
 choices.add_theme_font_size_override("font_size",10)
 choices.add_theme_color_override("font_color",Color("#f1e8d8"))
 choices.add_item("COMPARE FILED RECORD…")
 var pairs=available_comparisons(data,id,known)
 for p in pairs:choices.add_item(str(data.records[p.other].title))
 choices.disabled=pairs.is_empty()
 choices.item_selected.connect(func(i):
  if i>0 and i<=pairs.size():
   heading.text="CORROBORATION"
   detail.text=str(pairs[i-1].note)
 )
 add_child(choices)
 select_hotspot(0)
 return true
func select_hotspot(index:int):
 var hotspots=manifest.records[record_id].hotspots
 if index<0 or index>=hotspots.size():return
 var h=hotspots[index]
 heading.text=str(h.label).to_upper()
 detail.text="OBSERVED\n"+str(h.observed)+"\n\nPOSSIBLE INTERPRETATION\n"+str(h.inference)
 if is_instance_valid(choices):choices.select(0)
