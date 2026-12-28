extends Control
# Actual three-phase cadence and completed cycles projected directly from battle
# state. No timing input, no independent battle truth.
var b:Dictionary
var reduced=false
var elapsed=0.0
func configure(record:Dictionary,reduce:bool):
 b=record;reduced=reduce;name="LastCallCadence";size=Vector2(480,288);mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(dt):
 if not reduced:elapsed+=dt
 queue_redraw()
func _draw():
 if b.is_empty():return
 var step=int(b.turn)%3;var phase=.5 if reduced else fposmod(elapsed*.7,1.0)
 var colors=[Color("#a5d5c7"),Color("#e4a46c"),Color("#a3b8df")]
 for i in range(3):
  var a=Vector2(190+i*42,83);draw_rect(Rect2(a-Vector2(14,6),Vector2(34,12)),Color("#162229e8"))
  draw_rect(Rect2(a-Vector2(14,6),Vector2(34,12)),colors[i] if i==step else Color("#677778"),false,1.1)
  draw_string(ThemeDB.fallback_font,a+Vector2(-10,3),["READ","BRACE","ALIGN"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,7,colors[i] if i==step else Color("#a7b0ac"))
 for i in range(2):
  var at=Vector2(229+i*21,100)
  draw_circle(at,4,Color("#badeca") if i<int(b.last_call.cycles) else Color("#45545b"),true,-1,true)
  draw_arc(at,5,0,TAU,32,Color("#bdc9a9"),.8,true)
 var center=Vector2(367,150)
 for i in range(3):
  var r=20+i*9+phase*6
  draw_arc(center,r,-PI*.82,PI*.82,38,Color(colors[step].r,colors[step].g,colors[step].b,(.30 if reduced else .52*(1-phase))),1.15,true)
