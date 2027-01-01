extends Control
# A material interpretation of the already-observed Astral relations. The
# native puzzle still validates every submitted choice; inspection is free.
var app
var selected=""
var commit:Callable
var confirm:Button
var cue:Label
var cards:Array[Button]=[]
var readings:Array[String]=[]
var choices:Array[String]=[]
func configure(host,root:Control,d:Dictionary,step:int,feedback:String,callback:Callable):
 app=host;commit=callback;name="PhantaxisWitnessWorkbench";mouse_filter=Control.MOUSE_FILTER_IGNORE
 var heading=app.label("PHANTAXIS / PREPARED INTERVENTION",Vector2(20,13),Vector2(440,20),14,app.GOLD)
 root.add_child(heading)
 var prompt=app.label(str(d.prompt),Vector2(20,47),Vector2(440,29),11,app.PAPER);prompt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;root.add_child(prompt)
 for i in range(2):
  choices.append(str(d.choices[i][0]))
  var card=app.button("",Vector2(20+i*222,79),Vector2(218,122),func():select(i))
  card.name="AstralPuzzleChoice"+str(i);card.set_meta("preferred_focus",i==0)
  card.tooltip_text=str(d.choices[i][1]);root.add_child(card);cards.append(card)
  if step==0:
   var art=app.battle_actor_texture("AWE-110-front")
   if i==0:
    # Same canonical specimen projected at a contradictory angle.
    var echo=app.image(card,art,Vector2(47,7),Vector2(106,86))
    echo.flip_h=true;echo.modulate=Color(.51,.79,.93,.33);echo.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    var image=app.image(card,art,Vector2(73,8),Vector2(106,86))
    image.flip_h=true;image.pivot_offset=Vector2(53,43);image.rotation=-.10;image.modulate=Color(.76,.94,1.0,.86);image.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    if not app.reduced_scene_motion:
     # The projection actually changes position; its source body does not.
     # Loop belongs to the ephemeral card so it is released with the panel.
     var drift=image.create_tween().set_loops()
     drift.tween_property(image,"position:x",58.0,.72).set_trans(Tween.TRANS_SINE)
     drift.parallel().tween_property(image,"rotation",.06,.72).set_trans(Tween.TRANS_SINE)
     drift.tween_property(image,"position:x",73.0,.72).set_trans(Tween.TRANS_SINE)
     drift.parallel().tween_property(image,"rotation",-.10,.72).set_trans(Tween.TRANS_SINE)
   else:
    var image=app.image(card,art,Vector2(55,7),Vector2(108,90));image.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
   var title="SHIFTING REFLECTION" if i==0 else "INDEPENDENT BODY"
   var l=app.label(title,Vector2(4,103),Vector2(210,15),11,app.PAPER);l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;card.add_child(l)
   readings.append("The reflected image moves as the observation angle changes." if i==0 else "The independent body holds position while you change the lens.")
  else:
   for n in range(2):
    var plate=app.image(card,app.texture("astral-transcript-painterly"),Vector2(19+n*95,7),Vector2(83,80))
    plate.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    if i==1 and n==1:plate.modulate=Color(.37,.37,.37,.36)
    var pl=app.label("ORIGIN" if n==0 else "DESTINATION",Vector2(10+n*99,86),Vector2(98,12),9,Color("#e3d5ae") if i==0 or n==0 else Color("#888888"))
    pl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;card.add_child(pl)
   var l=app.label("RETAIN BOTH RECORDS" if i==0 else "DISCARD DESTINATION",Vector2(4,103),Vector2(210,15),11,app.PAPER);l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;card.add_child(l)
   readings.append("Both position records are retained, even though their addresses disagree." if i==0 else "Collapsing a recorded position removes one independent address.")
 cue=app.label(feedback if not feedback.is_empty() else "Inspect either visual reading, then commit the relation.",Vector2(20,207),Vector2(440,34),11,Color("#e3d5ae"));cue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;root.add_child(cue)
 confirm=app.button("COMMIT SELECTED RELATION",Vector2(163,249),Vector2(297,23),func():
  if not selected.is_empty():commit.call(selected))
 confirm.name="PhantaxisReadingConfirm";confirm.disabled=true;root.add_child(confirm)
func select(index:int):
 selected=choices[index]
 for i in range(cards.size()):
  cards[i].modulate=Color.WHITE if i==index else Color("#9ba3a5")
 cue.text=readings[index]
 confirm.disabled=false
