extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
 var f=FileAccess.open(OS.get_environment("AWE_TRACE"),FileAccess.READ)
 if f==null:push_error("AWE_TRACE missing");quit(1);return
 var total=0;var failed=0;var radio=0;var episode=0;var recovered=0
 var s=State.new()
 while not f.eof_reached():
  var line=f.get_line()
  if line.is_empty():continue
  var row=JSON.parse_string(line)
  if not row is Dictionary or not row.has("record"):continue
  total+=1
  var stage=s.stage_portable_record(JSON.stringify({"native_version":1,"case":row.record}).to_utf8_buffer())
  if not stage.ok:failed+=1;print("RESTORE FAILURE ",row.event," ",row.map);continue
  s.g=stage.case
  if s.causal_return() and s.flag("certification") and not s.g.returnSpine.ruptured:
   radio+=1
   var assignment=s.main_assignment()
   if assignment.title!="THE SURVIVING SIGNAL" or assignment.description.contains("Orientation complete") or assignment.location!="Twelve Pines Motel":
    failed+=1;print("CERTIFICATION FALSE END ",assignment," ",row.event)
   if s.g.map=="motel" and s.g.liminalChapter.mara:
    var goal=s.room_objective()
    if (s.g.closingChoice==null and not goal.contains("discuss")) or (s.g.closingChoice!=null and not goal.contains("once more")):
     failed+=1;print("RADIO STAGE MISMATCH ",goal)
  if s.g.map=="thirteen" and s.flag("boss") and not s.flag("resolved"):
   if not s.room_objective().contains("Room Anchor") or not s.main_assignment().description.contains("Room Anchor"):
    failed+=1;print("RESOLUTION HINT MISMATCH")
  if s.causal_return() and s.g.returnSpine.future:
   episode+=1
   if s.main_assignment().title!="EPISODE ZERO / COMPLETE":failed+=1;print("END TITLE MISMATCH")
  if s.g.map=="lab" and s.g.returnSpine.returned and not s.g.returnSpine.dark_exit:
   recovered+=1
   if not s.room_objective().contains("Switch") and s.g.returnSpine.artifact=="ready":failed+=1;print("RETURN SWITCH GUIDANCE MISMATCH")
  for goal in s.field_objectives():
   if not goal.optional and s.route(goal.target).is_empty():
    failed+=1;print("UNREACHABLE OBJECTIVE ",row.map," ",goal.id," ",row.event)
 print("PROGRESSION GUIDE ",total," actual prior states restored; ",radio," radio stages, ",episode," final stages, ",recovered," interlude states; ",failed," failures")
 quit(1 if failed else 0)
