extends SceneTree
var checks=0
var failures=0
func ck(ok:bool,description:String):
 checks+=1
 if ok:print("PASS ",description)
 else:failures+=1;push_error(description)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.set_process(false);await process_frame
 var before=JSON.stringify(m.state.g)
 m.show_field_manual();await process_frame
 ck(m.layer.name=="FieldHandbook","Field Manual opens the dedicated handbook rather than a wall of text")
 if m.layer.name=="FieldHandbook":
  var page=m.layer.get_node_or_null("HandbookTitle") as Label
  ck(page!=null and page.text=="IN THE FIELD","handbook opens at the practical first steps")
  var field_content=m.layer.get_node_or_null("HandbookContent") as ScrollContainer
  var first_body=field_content.get_child(0).get_child(1) as Label
  ck(first_body.text==m.hint.text,"handbook next step exactly matches the live HUD")
  for topic in ["field","combat","conditions","binding","growth","controls"]:
   var tab=m.layer.get_node_or_null("Handbook_"+topic) as Button
   ck(tab!=null and not tab.disabled,"reachable topic "+topic)
   if tab:
    tab.pressed.emit();await process_frame
    var sc=m.layer.get_node_or_null("HandbookContent") as ScrollContainer
    ck(sc!=null and sc.size.x>=280 and sc.size.y>=175,"dedicated readable content region "+topic)
    ck(m.layer.get_node("Handbook_"+topic).get_meta("selected_topic",false),"selected topic explicit "+topic)
    ck(sc!=null and sc.get_child_count()>0 and sc.get_child(0).get_child_count()>=4,"short practical sections "+topic)
  var down=m.layer.get_node_or_null("HandbookPageDown") as Button
  var up=m.layer.get_node_or_null("HandbookPageUp") as Button
  var article=m.layer.get_node_or_null("HandbookContent") as ScrollContainer
  ck(down!=null and up!=null and down.focus_mode==Control.FOCUS_ALL and up.focus_mode==Control.FOCUS_ALL,"article has explicit keyboard/controller-friendly paging controls")
  if down and up and article:
   await process_frame;await process_frame
   down.pressed.emit();await process_frame
   ck(article.scroll_vertical>0,"page down scrolls actual article")
   up.pressed.emit();await process_frame
   ck(article.scroll_vertical==0,"page up restores beginning")
  ck(JSON.stringify(m.state.g)==before,"reading every topic preserves canonical state")
  var back=m.layer.get_node_or_null("HandbookReturn") as Button
  ck(back!=null,"terminal return available")
  if back:back.pressed.emit();await process_frame;ck(m.layer.name!="FieldHandbook","returns to terminal")
 for p in m.find_children("*","AudioStreamPlayer",true,false):p.stop()
 m.queue_free();await process_frame
 print("FIELD HANDBOOK UI ",checks," checks / ",failures," failures")
 quit(0 if failures==0 else 1)
