extends Control
const Rules=preload("res://coherence/PARADOX/runtime/AnomalyRules.gd")
const Bureau=preload("res://scripts/BureauTheme.gd")
signal completed(id:String,finding:String)
signal dismissed
var definition:Dictionary
var state:Dictionary
var display:Label
var hint:Label
func block(text:String,pos:Vector2,dimensions:Vector2,font_size:int,color:Color)->Label:
 var l=Label.new();l.position=pos
 l.add_theme_font_override("font",Bureau.font_for(font_size,text));l.add_theme_font_size_override("font_size",font_size);l.add_theme_color_override("font_color",color)
 # The initial unwrapped minimum must never determine the permanent rectangle.
 l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;l.text=text;add_child(l)
 l.size=dimensions;l.set_deferred("size",dimensions);return l
func control(text:String,pos:Vector2,dimensions:Vector2,action:Callable)->Button:
 var b=Button.new();b.position=pos;b.add_theme_font_override("font",Bureau.HEAD);b.add_theme_font_size_override("font_size",12)
 for style_name in ["normal","hover","pressed","disabled","focus"]:
  var style=StyleBoxFlat.new();style.bg_color=Bureau.CHARCOAL if style_name=="normal" else Color("#34443f") if style_name=="hover" else Bureau.RED if style_name=="pressed" else Bureau.INK
  style.set_border_width_all(1);style.border_color=Bureau.AMBER if style_name in ["focus","pressed"] else Bureau.DIVIDER
  style.content_margin_left=6;style.content_margin_right=6;style.content_margin_top=1;style.content_margin_bottom=1
  if style_name=="focus":style.draw_center=false
  b.add_theme_stylebox_override(style_name,style)
 b.add_theme_color_override("font_color",Bureau.WHITE);b.add_theme_color_override("font_disabled_color",Bureau.STEEL);b.text=text;b.pressed.connect(action);add_child(b);b.size=dimensions;b.set_deferred("size",dimensions);return b
func configure(p:Dictionary):
 definition=p.duplicate(true);state=Rules.start(definition)
 var bg=Panel.new();bg.size=Vector2(436,264);var style=StyleBoxFlat.new();style.bg_color=Bureau.INK;style.set_border_width_all(1);style.border_color=Bureau.STABLE;bg.add_theme_stylebox_override("panel",style);add_child(bg)
 block("OPTIONAL FIELD STUDY",Vector2(12,8),Vector2(412,14),10,Bureau.STEEL)
 block(p.title,Vector2(12,22),Vector2(412,24),16,Bureau.AMBER)
 block(p.brief,Vector2(12,47),Vector2(412,48),11,Bureau.WHITE)
 var readout=ColorRect.new();readout.color=Bureau.CHARCOAL;readout.position=Vector2(10,100);readout.size=Vector2(416,45);add_child(readout)
 display=block("",Vector2(17,104),Vector2(402,38),12,Bureau.WHITE)
 for i in range(p.actions.size()):
  var b=control(p.actions[i],Vector2(12+(i%2)*206,150+floori(i/2.0)*25),Vector2(200,23),_choose.bind(i));b.name="StudyAction"+str(i)
 hint=block("",Vector2(12,200),Vector2(412,32),10,Bureau.STEEL)
 control("RESET",Vector2(12,235),Vector2(90,24),func():state=Rules.start(definition);hint.text="";_refresh())
 control("CLOSE",Vector2(108,235),Vector2(90,24),func():dismissed.emit())
 control("HINT",Vector2(204,235),Vector2(90,24),func():hint.text=definition.hint)
 var file=control("FILE FINDING",Vector2(300,235),Vector2(124,24),func():if state.solved:completed.emit(definition.id,definition.result));file.name="FileFinding"
 _refresh()
func _choose(i:int):
 if state.log.size()>=256:
  hint.text="Study limit reached. Reset to begin a fresh observation.";return
 state=Rules.act(definition,state,i);_refresh()
func _refresh():
 display.text=Rules.readout(definition,state);display.add_theme_color_override("font_color",Bureau.WHITE if not state.solved else Color("#a6d8c2"))
 get_node("FileFinding").disabled=not state.solved
 for i in range(definition.actions.size()):get_node("StudyAction"+str(i)).disabled=state.solved
