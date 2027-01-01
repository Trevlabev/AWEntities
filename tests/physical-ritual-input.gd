extends SceneTree
var count=0
var fail=0
func ck(ok:bool,msg:String):
 count+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func click(n:Control,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=n.get_global_transform_with_canvas()*p;root.push_input(e,true);await process_frame
func move(n:Control,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=n.get_global_transform_with_canvas()*p;e.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(e,true);await process_frame
func drag(n:Control,p:Vector2,z:Vector2):
 await click(n,p,true);await move(n,z);await click(n,z,false);await process_frame
func run():
 ck(OS.get_environment("AWE_RITUAL_OVERLAY").is_empty() or ProjectSettings.load_resource_pack(OS.get_environment("AWE_RITUAL_OVERLAY"),true),"load real candidate")
 var rules=load("res://scripts/DirectExposure.gd")
 for site in rules.SITES:
  var actions:Array=rules.new_actions(site)
  var profile:Dictionary=rules.SITES[site]
  var artifact:bool=profile.get("artifact",false)
  var state:Dictionary=rules.replay({"site":site,"actions":actions})
  var max_turns=10
  while state.status=="active" and max_turns>0:
   max_turns-=1
   state.site=site;state.clue=rules.relation_clue(site,state)
   var n=load("res://scripts/"+("LiveReturnSwitch" if artifact else "LiveEntityRitual")+".gd").new()
   n.position=Vector2(10,10);n.size=Vector2(460 if artifact else 357,164);n.configure(state,true)
   root.add_child(n);await process_frame;await process_frame
   ck(n.ready_model and n.vp.size.x>=1100 and absf(float(n.vp.size.x)/n.vp.size.y-n.size.x/n.size.y)<.01,site+" proportionate high-resolution surface")
   if not n.ready_model:break
   var result:Array=[]
   n.operated.connect(func(a):result.append(a))
   var next:Array=n.next_parts if artifact else n.suggested
   ck(not next.is_empty(),site+" visually guided next component")
   var i:int=next[0]
   if not artifact and next.size()>1:
    var answer:String=rules.WITNESS_ANSWER.get(site,"inscribe:archive")
    for j in range(n.choices.size()):
     if n.choices[j][0]==answer:i=j+7
   var orig:Vector2=n.point_for(i)
   var target:Vector2=n.drag_target(i)
   if artifact and i==2:
    for j in [2,3]:
     var p:Vector2=n.point_for(j)+Vector2(3,0)
     var z:Vector2=n.dial_target_point(j)
     await drag(n,p,z)
    ck(result==["attune"],site+" both actual dial marks")
   else:
    var tap:bool=(i in [5,6,8] if artifact else i in [1,6])
    # Start a few pixels off-centre on the actual object, not a precision dot.
    var from:Vector2=orig+Vector2(3,2)
    if n._nearest(from)!=i:from=orig
    ck(n._nearest(from)==i,site+" projected part "+str(i)+" is pickable")
    if not tap:
     await drag(n,from,from)
     ck(result.is_empty(),site+" unfinished drag has no receipt")
    target=n.drag_target(i)
    if not artifact and i<7 and i!=4:target+=from-orig
    if artifact and i!=0:target+=from-orig
    await drag(n,from,from if tap else target)
    ck(result.size()==1,site+" pointer operation "+str(i)+" commits")
   if result.size()!=1:
    print("POSITION ",site," ",i," ",orig," -> ",target," nearest ",n._nearest(orig))
    n.queue_free();await process_frame;break
   actions.append(result[0])
   state=rules.replay({"site":site,"actions":actions})
   ck(not state.is_empty() and state.status!="blackout",site+" native replay accepts "+str(result[0]))
   n.queue_free();await process_frame
  ck(state.status=="bound",site+" complete native binding outcome")
 print("RESULT ",count," checks ",fail," failures")
 quit(1 if fail else 0)
