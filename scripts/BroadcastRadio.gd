extends Node2D
## Read-only positioned in-world source. Never requests the global BGM owner.
var main:Node
var voice:AudioStreamPlayer2D
var loop_start=0.0
var loop_end=0.0
func configure(host:Node,at:Vector2):
 main=host;position=at;name="BroadcastRadio"
 var path="res://assets/music/rv_tuned.ogg"
 if not ResourceLoader.exists(path):return
 var original=load(path) as AudioStreamOggVorbis
 if original==null:return
 var track=original.duplicate() as AudioStreamOggVorbis;track.loop=true
 for row in main.manifest:
  if row.get("key","")=="rv_tuned":
   loop_start=float(row.loop.get("startSec",0.0));loop_end=float(row.loop.get("endSec",0.0));track.loop_offset=loop_start;break
 voice=AudioStreamPlayer2D.new();voice.name="IndependentReceiverAudio";voice.stream=track
 voice.max_distance=132.0;voice.attenuation=1.45;voice.panning_strength=.62;voice.volume_db=-30.0
 add_child(voice)
func _process(_delta:float):
 if not is_instance_valid(main) or not is_instance_valid(voice):return
 var visible_context=main.running and main.state.g.map=="broadcast_station" and main.state.g.deadAirChapter.phase in ["verified","manifested"]
 if not visible_context or main.state.g.battle!=null:
  if voice.playing:voice.stop()
  return
 if main.audio_suspended:
  voice.stream_paused=true;return
 voice.stream_paused=false
 if not voice.playing:voice.play()
 voice.volume_db=-80.0 if main.muted else main.music_volume_db-15.0
 if loop_end>0.0 and voice.get_playback_position()>=loop_end:voice.seek(loop_start)
