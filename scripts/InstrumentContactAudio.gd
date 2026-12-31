extends AudioStreamPlayer
## Adapted from CONTACT supplied asset/code pack. Ephemeral child of the
## native RitualInstrument. Only a real changed draft emits a sound.
var host:Node
var bank:Dictionary={}
var last:int=-1000
var events:int=0
var last_key:String=""
func attach(control:Control,main:Node):
 host=main;name="InstrumentContactAudio";bus=main.action_audio.bus
 for key in ["gap1","gap2","gap3","strip0","strip1","strip2","tooth0","tooth1","tooth2","lobby","staff","corridor"]:
  bank[key]=load("res://assets/sfx/contact/"+key+".wav")
 control.add_child(self);control.adjusted.connect(cue)
 finished.connect(func():set_process(false))
 set_process(false)
func _process(_delta:float):
 if not is_instance_valid(host) or host.effects_volume_db<=-60:
  stop();set_process(false);return
 volume_db=host.effects_volume_db-9.0
 stream_paused=host.audio_suspended
 if not playing and not stream_paused:set_process(false)
func cue(kind:String,row:int,value):
 if not is_instance_valid(host) or host.audio_suspended or host.effects_volume_db<=-60:return
 var key=str(value)
 if kind=="phone":key="gap"+str(value)
 elif kind=="clock":
  if Time.get_ticks_msec()-last<32:return
  key=("tooth" if row==2 else "strip")+str(posmod(int(value),3))
 if not bank.has(key) or bank[key]==null:return
 last=Time.get_ticks_msec();last_key=key;events+=1
 stream=bank[key];volume_db=host.effects_volume_db-9.0;play();set_process(true)
