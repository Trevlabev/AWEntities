extends AudioStreamPlayer
## Adapted from AFTERVOICE. The transient woods workbench owns preview
## sound and its timer. A real order change, never focus, auditions the draft.
var host:Node
var source:WeakRef
var delay:Timer
var last_key:=""
var events:=0
func attach(control:Control,main:Node):
 host=main;source=weakref(control);name="AftervoiceAudition";bus=host.action_audio.bus
 control.add_child(self);control.draft_changed.connect(audition)
 control.operated.connect(func(_action):
  stop()
  if is_instance_valid(delay):delay.stop())
 delay=Timer.new();delay.one_shot=true;delay.wait_time=.95;add_child(delay)
 delay.timeout.connect(func():
  var tool=source.get_ref()
  if is_instance_valid(tool) and not tool.callback_busy and not host.audio_suspended:sound("echo"+code(tool.order)))
 finished.connect(func():if not is_instance_valid(delay) or delay.is_stopped():set_process(false))
 if control.kind=="woods" and not host.audio_suspended and host.effects_volume_db>-60:
  sound("echo012");delay.start();set_process(true)
 else:set_process(false)
func code(order:Array)->String:return "%d%d%d"%order
func audition(order:Array):
 if is_instance_valid(delay):delay.stop()
 sound("echo"+code(order))
func sound(key:String):
 if not is_instance_valid(host) or host.audio_suspended or host.effects_volume_db<=-60:return
 var path="res://assets/sfx/aftervoice/"+key+".wav"
 if not ResourceLoader.exists(path):return
 stream=load(path);last_key=key;events+=1;volume_db=host.effects_volume_db-9.0;play();set_process(true)
func _process(_delta:float):
 if not is_instance_valid(host) or host.effects_volume_db<=-60:
  stop()
  if is_instance_valid(delay):delay.stop()
  set_process(false);return
 volume_db=host.effects_volume_db-9.0;stream_paused=host.audio_suspended
 if is_instance_valid(delay):delay.paused=host.audio_suspended
 if not playing and not stream_paused and (not is_instance_valid(delay) or delay.is_stopped()):set_process(false)
