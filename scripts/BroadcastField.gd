extends Node2D
## Local receiver trace, no story or gameplay mutation.
var main:Node
var elapsed=0.0
func configure(host:Node,point:Vector2):
 main=host;name="BroadcastField";position=point
func _process(delta:float):
 if main.audio_suspended:return
 elapsed+=delta;queue_redraw()
func _draw():
 if not is_instance_valid(main):return
 var c=main.state.g.deadAirChapter
 if c.phase not in ["verified","manifested","resolved","closed"]:return
 var t=0.0 if main.reduced_scene_motion else elapsed
 var palette=Color("#8ae0bb")
 if c.phase in ["resolved","closed"]:palette=Color("#65827b")
 var first=PackedVector2Array();var second=PackedVector2Array()
 for i in range(46):
  var x=float(i)-22.5;var v=sin(x*.25-t*3.0)*sin(float(i)*.08)*2.2
  first.append(Vector2(x,-18+v))
  second.append(Vector2(x,-10+v if c.phase in ["resolved","closed"] else -10+sin(x*.25+t*4.0+x*.045)*3.0))
 draw_rect(Rect2(-25,-23,50,19),Color("#102729da"))
 draw_polyline(first,palette,.85,true)
 draw_polyline(second,Color(palette.r,palette.g,palette.b,.60),.65,true)
