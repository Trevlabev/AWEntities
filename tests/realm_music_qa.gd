extends SceneTree
const Policy=preload("res://scripts/MusicPolicy.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.state.choose("AWE-004")
 for pair in [["astral_archive","astral_coordinates"],["astral_gallery","astral_angles"],["dark_street","dark_last_street"],["dark_lost_property","dark_lost_property"]]:
  m.state.visit(pair[0]);m.refresh_music();await create_timer(.5).timeout
  var source=load("res://assets/music/"+pair[1]+".ogg")
  ck(m.music_key==pair[1] and m.music.playing and m.music.stream.packet_sequence==source.packet_sequence,"actual director plays "+pair[1])
 m.state.visit("dark_street");m.state.g.liminalChapter.loop=1;m.refresh_music();await create_timer(.5).timeout
 ck(m.music_key=="dark_repeat" and m.music.playing,"actual repeated street selects distinct track")
 var player=m.music;m.refresh_music();ck(player==m.music and player.playing,"repeat refresh preserves current music")
 ck(Policy.available("dark_platform_three",m.available_music)=="revelation","rejected track falls back to existing music")
 m.queue_free();await process_frame
 print("REALM MUSIC ",checks," checks ",fails," failures");quit(1 if fails else 0)
