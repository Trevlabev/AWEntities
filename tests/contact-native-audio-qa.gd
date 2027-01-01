extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,p:Vector2i)->bool:
 var r=s.route(p)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func visit(s,dest:String)->bool:
 for d in s.map_data().doors:
  if d.to==dest:return go(s,Vector2i(d.x,d.y)) and s.g.map==dest
 return false
func look(s,id:String)->bool:
 var p=s.field_points().filter(func(q):return q.id==id)
 if p.is_empty():return false
 if not go(s,Vector2i(p[0].x,p[0].y)):return false
 s.interact(id);return s.nearby(id)
func drag(n:Control,from:Vector2,to:Vector2):
 var tx=n.get_global_transform_with_canvas()
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=tx*from;root.push_input(e,true)
 await process_frame
 var m=InputEventMouseMotion.new();m.button_mask=MOUSE_BUTTON_MASK_LEFT;m.position=tx*to;root.push_input(m,true)
 await process_frame
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=tx*to;root.push_input(e,true)
 await process_frame
func press(m,text:String):
 var b=m.layer.find_children("*","Button",true,false).filter(func(q):return q.text==text)
 ck(b.size()==1,"actual accessible control "+text)
 if b.size()==1:b[0].pressed.emit()
 await process_frame
func run():
 var s=State.new();ck(s.load_case("user://right-of-return-full.json"),"earned native case")
 s.set_ecology_enabled(false)
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.state=s;m.start_case();m.reduced_scene_motion=true
 ck(visit(s,"lab") and visit(s,"orientation") and look(s,"call"),"native return to telephone")
 s.save_case("user://151-phone-instrument.json");m.load_map();m.show_artifact_ritual("phone");await process_frame
 var n=m.layer.get_node_or_null("RelationInstrument")
 ck(n!=null,"phone uses visual instrument")
 if n==null:quit(1);return
 var snap=s.g.duplicate(true)
 var fx=n.get_node_or_null("InstrumentContactAudio")
 ck(fx!=null and fx.bank.size()==12,"actual Contact runtime child and complete twelve-sample bank")
 if fx==null:quit(1);return
 var count=fx.events
 await drag(n,Vector2(160,17),Vector2(160,17))
 ck(fx.events==count,"same-value phone input silent")
 await drag(n,Vector2(160,17),Vector2(265,17))
 ck(fx.last_key=="gap2","actual phone gap 2 plays")
 await drag(n,Vector2(265,17),Vector2(160,17))
 ck(fx.last_key=="gap1","actual reverse adjustment plays gap 1")
 m.audio_suspended=true;count=fx.events
 await drag(n,Vector2(160,17),Vector2(265,17));ck(fx.events==count,"suspended audio does not trigger")
 m.audio_suspended=false
 await drag(n,Vector2(265,17),Vector2(160,17))
 ck(fx.events>count,"resumed native adjustment plays again")
 m.effects_volume_db=-60;count=fx.events
 await drag(n,Vector2(160,17),Vector2(265,17));ck(fx.events==count,"muted adjustment has no cue")
 m.effects_volume_db=-11
 await drag(n,Vector2(265,17),Vector2(160,17))
 await drag(n,Vector2(160,43),Vector2(370,43))
 await drag(n,Vector2(160,69),Vector2(265,69))
 ck(n.draft==[1,3,2],"dragging signal endpoints builds cadence")
 ck(fx.last_key=="gap2" and fx.events>count,"native pointer triggers neutral contact cues")
 ck(s.g==snap,"preview does not mutate durable state")
 await press(m,"TEST AND ATTEST")
 ck(s.g.rituals.get("phone",{}).get("bound",false),"native phone relation established")
 ck(m.layer.get_node_or_null("CoherenceCue_phone")!=null,"phone successful native receipt has its authored animation")
 await process_frame;ck(not is_instance_valid(fx),"closing instrument frees transient CONTACT player")
 m.close_panel();ck(visit(s,"reception") and look(s,"story-punchclock"),"native route to punch clock")
 m.load_map();m.show_artifact_ritual("clock");await process_frame
 n=m.layer.get_node_or_null("RelationInstrument")
 if n==null:ck(false,"clock instrument present");quit(1);return
 fx=n.get_node("InstrumentContactAudio")
 await drag(n,Vector2(182,17),Vector2(208,17))
 await create_timer(.1).timeout
 ck(fx.last_key.begins_with("strip"),"clock strip has neutral separate sound")
 await drag(n,Vector2(247,42),Vector2(208,42))
 await create_timer(.1).timeout
 await drag(n,Vector2(96,67),Vector2(216,67))
 ck(fx.last_key.begins_with("tooth"),"escapement distinct from chronal strip")
 ck(n.draft==[2,-3,3],"drag timing cards to visually align shared events")
 await press(m,"TEST AND ATTEST")
 ck(s.g.rituals.get("clock",{}).get("bound",false),"native clock relation established")
 ck(m.layer.get_node_or_null("CoherenceCue_clock")!=null,"clock successful native receipt has its authored animation")
 m.close_panel()
 ck(visit(s,"orientation") and visit(s,"lab") and visit(s,"operations") and visit(s,"road") and visit(s,"motel") and look(s,"story-keyrack"),"ordinary route to Key XIII")
 m.load_map();m.show_key_ritual();await process_frame
 var drop=m.layer.get_node_or_null("PhysicalKeyPlacement")
 if drop==null:ck(false,"physical key placement available");quit(1);return
 await drag(drop,Vector2(76,52),Vector2(81,110))
 ck(s.g.rituals.get("key",{}).get("step",0)==1,"physical drag places key in enamel dish")
 m.close_panel()
 ck(visit(s,"hall") and look(s,"key-staff-hatch") and visit(s,"motel") and look(s,"story-keyrack"),"actual contradictory latch observation")
 m.load_map();m.show_relation_puzzle("key",["lobby","corridor"]);await process_frame
 n=m.layer.get_node_or_null("RelationInstrument")
 if n==null:ck(false,"key instrument present");quit(1);return
 fx=n.get_node("InstrumentContactAudio")
 await drag(n,Vector2(79,59),Vector2(209,59))
 ck(fx.last_key=="staff","key boundary emits actual staff tone")
 await drag(n,Vector2(339,75),Vector2(209,75))
 ck(n.draft==["staff","staff"],"drag independent endpoint pins to physical staff hatch")
 await press(m,"TEST AND ATTEST")
 ck(s.g.rituals.get("key",{}).get("bound",false),"native key relation established")
 ck(m.layer.get_node_or_null("CoherenceCue_key")!=null,"key successful native receipt has its authored animation")
 m.close_panel()
 var other=State.new();ck(other.load_case("user://return-archive-before.json"),"earned Astral Archive fixture")
 other.set_ecology_enabled(false);m.state=other;m.start_case();m.reduced_scene_motion=true
 var points=other.field_points().filter(func(p):return p.id=="wild101")
 if points.is_empty():ck(false,"Hingelet at actual encounter point");quit(1);return
 ck(go(other,Vector2i(points[0].x,points[0].y)),"actual path to Hingelet")
 m.load_map();m.handle(other.interact("wild101"));await process_frame
 await press(m,"BEGIN RITUAL")
 # Explicitly exercise the retained direct-input accessibility path; the default physical mechanism has its own native tests.
 if not m.ritual_direct_controls:
  m.layer.get_node("RitualInputMode").pressed.emit();await process_frame
 other.save_case("user://151-hingelet-instrument.json")
 n=m.layer.get_node_or_null("PhysicalRelationField")
 if n==null:ck(false,"field relation diagram exists");quit(1);return
 await drag(n,n.NODES.witness,n.NODES.witness)
 ck(other.direct_exposure_details().get("evidence",false),"tap witness reads actual relation")
 n=m.layer.get_node_or_null("PhysicalRelationField")
 await drag(n,n.NODES.source,n.NODES.witness)
 ck(m.layer.get_node_or_null("RitualAction_inscribe_archive")!=null,"drag source to witness opens interpretation")
 await press(m,"ARCHIVE")
 for pair in [["self","earth"],["self","source"],["source","origin"],["origin","witness"]]:
  n=m.layer.get_node_or_null("PhysicalRelationField")
  if n==null:ck(false,"field remains available until seal");break
  await drag(n,n.NODES[pair[0]],n.NODES[pair[1]])
 ck(not other.direct_exposure_active() and other.g.directExposure.resolved.has("astral_archive:wild101"),"physical graph completes canonical binding")
 for audio in m.find_children("*","AudioStreamPlayer",true,false):audio.stop()
 m.queue_free();await process_frame;await process_frame
 print("CONTACT NATIVE AUDIO ",checks," checks / ",fails," failures")
 quit(int(fails>0))
