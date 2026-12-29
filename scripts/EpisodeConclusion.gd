extends RefCounted
## A read-only projection of the existing completed Episode Zero state.
## There is no new story ledger, date source, ending flag, unlock, or reward.
const ROOT="res://assets/world/dressing/"
static func ready(state)->bool:
 return state.causal_return() and state.flag("resolved") and state.flag("darkReunited") and bool(state.g.returnSpine.dark_exit) and bool(state.g.liminalChapter.debrief) and bool(state.g.returnSpine.future)
static func record(state)->Dictionary:
 if not ready(state):return {}
 return {"subject":str(state.g.name),"date":"TOMORROW","location":"FIELD OPERATIONS","title":"EPISODE ZERO / THE RIGHT OF RETURN","body":"The origin of the signal remains unknown."}
static func pages(state)->Array:
 if not ready(state):return []
 var rows=[
  {"speaker":"RHEA","role":"rhea","expression":"concern","pose":"concern","sceneAction":"rhea_closing","text":"Wait. This return slip was printed after the debrief. That's your name. The date is tomorrow."},
  {"speaker":"VALE / COMMS","role":"vale","expression":"focused","pose":"talk","text":"We know when it printed. Tomorrow's date is the part I can't explain. Leave it with me. I'll log it."},
  {"speaker":"JUNE","role":"june","expression":"relieved","pose":"talk","sceneAction":"episode_june","text":"I'm here. For now, that's enough."},
  {"speaker":"FIELD RECORD","role":"","text":"EPISODE ZERO / THE RIGHT OF RETURN. You may continue exploring. The origin of the signal remains open."}]
 for p in rows:
  p.humanityScene="EPISODE_ZERO_CONCLUSION"
  if state.g.map!="operations":p.erase("sceneAction")
 return rows
static func project(objects:Node,state):
 # A newly printed physical slip belongs to the existing case board only after
 # the actual debrief. Its subject/date become readable only when investigated.
 if state.g.map!="operations":return
 var board=objects.get_node_or_null("Point_story-caseboard") as Sprite2D
 if board==null:return
 var slip=objects.get_node_or_null("EpisodeReturnSlip") as Sprite2D
 var show_record=state.causal_return() and state.flag("darkReunited") and state.g.liminalChapter.debrief
 if not show_record:
  if slip!=null:slip.hide()
  return
 if slip==null:
  var tex=load(ROOT+"future-return-slip-world.png") as Texture2D
  if tex==null:return
  slip=Sprite2D.new();slip.name="EpisodeReturnSlip";slip.texture=tex
  slip.position=board.position+Vector2(7,-22)
  slip.scale=Vector2.ONE*15.0/tex.get_width()
  slip.rotation=-.10;slip.z_index=2
  slip.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  slip.set_meta("source_point","story-caseboard")
  objects.add_child(slip)
 slip.show()
