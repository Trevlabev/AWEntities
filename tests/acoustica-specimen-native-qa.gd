extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var a=load("res://scenes/Main.tscn").instantiate()
 root.add_child(a);await process_frame
 a.set_effects_volume(-8)
 var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/acoustica-specimen-manifest.json"))
 ck(manifest.records.size()==20,"20 exact authored derivatives")
 for row in manifest.records:
  var p="res://assets/sfx/acoustica-specimens/"+row.file
  var clip=load(p) as AudioStreamOggVorbis
  ck(clip!=null and clip.get_length()>.1 and clip.get_length()<1.25,"imported one shot "+row.file)
  a.entity_voice.stop()
  ck(a.play_entity_voice(row.entity,"encounter" if row.event=="recognition" else "signature"),"native exact routing "+row.file)
  ck(a.entity_voice.stream.resource_path==p and is_equal_approx(a.entity_voice.volume_db,-17),"correct specimen clip and restrained volume")
 a.set_effects_volume(-10)
 ck(is_equal_approx(a.entity_voice.volume_db,-19),"preserve family mixing when user adjusts volume")
 ck(not a.play_entity_voice("AWE-147","encounter"),"not an invented generic vocalization")
 ck(a.play_entity_voice("AWE-082","encounter") and a.entity_voice.stream.resource_path.contains("/vox/"),"existing VOX takes priority")
 var s=State.new()
 ck(s.load_case("user://right-of-return-full.json"),"earned existing save")
 a.state=s;a.start_case();a.reduced_scene_motion=true;await process_frame
 ck(s.begin_battle("AWE-004","wild","Qualification witness",false,5),"canonical actual battle admission")
 a.show_committed_battle();await process_frame
 ck(a.entity_voice.stream.resource_path.ends_with("AWE-004-recognition.ogg"),"actual legal battle entrance triggers signature")
 var active=int(s.g.active)
 var lead=s.g.party[active]
 var moves=s.equipped_techniques(lead)
 var m=""
 for move in moves:
  if int(s.data.moves.get(move,{}).get("power",0))>0 and int(lead.pp.get(move,s.data.moves[move].pp))>0:
   m=move;break
 ck(not m.is_empty(),"actual equipped damaging move")
 if not m.is_empty():
  var before=int(lead.pp.get(m,s.data.moves[m].pp))
  await a.battle_use("move",m,0)
  ck(int(s.g.party[active].pp.get(m,before))==before-1,"authoritative PP commitment remains")
  ck(a.entity_voice.get_meta("specimen","") in [lead.id,"AWE-004"],"actual attack route stays specific to committed participant")
 a.set_effects_volume(-60)
 ck(not a.entity_voice.playing and not a.play_entity_voice("AWE-001","encounter"),"mute stops and prevents both source banks")
 for player in a.find_children("*","AudioStreamPlayer",true,false):player.stop()
 a.queue_free();await process_frame;await process_frame
 print("ACOUSTICA SPECIMEN NATIVE ",checks," / ",fails," failures");quit(int(fails>0))
