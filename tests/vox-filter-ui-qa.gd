extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func capture(name:String):
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+name+".png")
func prepare(s:State,path:String,id:String,moves:Array)->bool:
 if not s.load_case(path):return false
 s.set_ecology_enabled(false)
 var index=s.g.party.find_custom(func(u):return u.id==id)
 if index<0 or not s.set_field_lead(index):return false
 for move in moves:
  var current=s.equipped_techniques(s.g.party[0])
  if current.has(move):continue
  var unneeded=current.filter(func(n):return not n in moves)
  var replace=str(unneeded[0]) if not unneeded.is_empty() else ""
  if not s.equip_technique(0,false,move,replace,"user://vox-commands.json").ok:return false
 return true
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 for id in ["AWE-099","AWE-100"]:
  var s=State.new()
  ck(s.load_case("user://vox-field-"+id+".json"),"earned native field record "+id)
  m.state=s;m.start_case();m.reduced_scene_motion=true;await process_frame
  var p=s.habitat_point()
  ck(p.entity==id and s.nearby(p.id),"actual wild entity and physical proximity")
  var actor=m.world.get_node_or_null("Objects/HabitatManifestation")
  ck(actor!=null and actor.texture.resource_path.ends_with(id+"-front.png"),"actual map actor uses new sprite")
  await capture(id+"-field")
  m.show_field_reading(p.id);await process_frame
  ck(m.layer.name=="FieldPhenomenon","field observation panel")
  var buttons=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="APPROACH")
  if buttons.is_empty():ck(false,"approach action");continue
  buttons[0].pressed.emit();await create_timer(.6).timeout
  ck(s.g.battle!=null and s.g.battle.enemy.id==id,"actual approach triggers native battle")
  ck(is_instance_valid(m.enemy_view) and m.enemy_view.get_meta("CreatureArtId","")==id and m.enemy_view.get_meta("KinesisAction","")=="idle","actual battle actor uses front animation")
  var before=s.portable_record()
  await m.actor_gesture(m.enemy_view,"strike",-1.0)
  ck(m.enemy_view.get_meta("KinesisAction","")=="idle" and s.portable_record()==before,"attack animation returns to idle without gameplay mutation")
  await capture(id+"-battle")
  m.clear(m.battle_layer);await process_frame
 var s=State.new()
 ck(prepare(s,"user://vox-observed.json","AWE-099",["Mimetic Pulse","Borrowed Syllable"]),"equipped two techniques on actual captured Antennit")
 ck(s.begin_battle("AWE-100","wild","Broadcast Interference",false,16),"controlled opponent for actual technique QA")
 m.state=s;m.start_case();await process_frame
 ck(m.ally_view.get_meta("CreatureArtId","")=="AWE-099" and m.ally_view.get_meta("KinesisAction","")=="idle","rear motion bank active")
 var d=s.move_details("Mimetic Pulse");var prior=int(d.pp)
 ck(d.allowed and d.effect=="mark","forecast mapped to mark")
 var r=s.action("move","Mimetic Pulse",0)
 ck(r.ok and int(s.g.party[0].pp["Mimetic Pulse"])==prior-1 and State.Rules.timer(s.g.battle,"mark")>0,"native PP spent and mark applied")
 var marked=s.move_details("Borrowed Syllable")
 ck(marked.allowed and marked.effect=="consume_mark" and m.move_effect_text(marked).contains("+50%"),"actual contextual inspector presents bonus")
 r=s.action("move","Borrowed Syllable",0)
 ck(r.ok and str(r.get("tactical_feedback","")).contains("MARK CONSUMED"),"actual native marked attack resolves")
 await capture("antennit-mark-counter")
 m.clear(m.battle_layer);await process_frame
 var q=State.new()
 ck(prepare(q,"user://vox-evolved.json","AWE-100",["Harmonic Shelter","Dissonant Resolution"]),"equip evolved Relaygon through native action")
 ck(q.begin_battle("AWE-099","wild","Broadcast Interference",false,13),"controlled native combat fixture")
 m.state=q;m.start_case();await process_frame
 ck(m.ally_view.get_meta("CreatureArtId","")=="AWE-100" and m.ally_view.get_meta("KinesisAction","")=="idle","Relaygon rear animation")
 var guard=q.move_details("Harmonic Shelter")
 ck(guard.allowed and guard.effect=="guard" and guard.power==0,"shelter is genuine support move")
 r=q.action("move","Harmonic Shelter",0)
 ck(r.ok and int(q.g.party[0].pp["Harmonic Shelter"])==int(guard.pp)-1,"support spends exactly one PP")
 var b=q.g.battle
 # Controlled target stage/guard state to exercise the native clear-boosts simultaneous interaction.
 b.stages[State.Rules.stage_key(b.enemy)]={"def":2,"sp":1}
 b.status.enemy_guard=1
 var reveal=q.move_details("Dissonant Resolution")
 ck(reveal.allowed and reveal.effect=="guard_break" and m.move_effect_text(reveal).contains("Clears target boosts"),"forecast exposes ward and stat effects")
 r=q.action("move","Dissonant Resolution",0)
 ck(r.ok and str(r.get("tactical_feedback","")).contains("WARD BROKEN") and int(q.encounter_stages().enemy.get("def",0))==0,"ward and positive stage cleared through actual action")
 await capture("relaygon-dissonant-resolution")
 m.clear(m.battle_layer);await process_frame
 var dossier=State.new()
 ck(dossier.load_case("user://vox-evolved.json"),"actual field/evolution archive record")
 m.state=dossier;m.start_case();await process_frame
 m.show_research_archive("recovered","","AWE-100");await process_frame
 ck(m.layer.name=="ResearchArchive" and m.layer.find_child("RegisteredSpecimenIllustration",true,false)!=null,"actual archive displays registered Relaygon artwork")
 await capture("relaygon-dossier")
 m.close_panel();m.reduced_scene_motion=false
 var evolved_index=dossier.g.party.find_custom(func(u):return u.id=="AWE-100" and u.ics.discoveries.has("signal-filter-study"))
 ck(evolved_index>=0,"actual manifested specimen retained")
 m.show_manifestation({"from":"AWE-099","to":"AWE-100","learned":["Harmonic Shelter","Dissonant Resolution"]},evolved_index,false)
 await create_timer(1.4).timeout
 var morph=m.layer.get_node_or_null("AnatomicalMorph")
 ck(morph!=null and morph.visible and int(morph.get_meta("morph_frame",-1))>0,"native manifestation animates actual new anatomy atlas")
 await capture("relaygon-evolution")
 m.close_panel();m.queue_free();await process_frame
 print("VOX UI ",checks," checks / ",fails," failures; rendering=",DisplayServer.get_name())
 quit(int(fails>0))
