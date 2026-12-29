extends RefCounted
# Visual/audio metadata only; commands and results still belong to native State.
const EffectPlayer=preload("res://coherence/ADVERSARY/runtime/EffectPlayer.gd")
const BossTelegraph=preload("res://coherence/ADVERSARY/runtime/BossTelegraph.gd")
const EFFECT_ROOT="res://coherence/ADVERSARY/"
const AUDIO_ROOT="res://coherence/RESONANCE_AUDIO/"
var effects:Dictionary={}
var sounds:Dictionary={}
var beds:Dictionary={}
func _init():
 var visual=JSON.parse_string(FileAccess.get_file_as_string(EFFECT_ROOT+"runtime/manifest.json"))
 if visual is Array:
  for row in visual:
   if row is Dictionary and row.has("type") and row.has("role"):effects[str(row.type)+":"+str(row.role)]=row
 var audio=JSON.parse_string(FileAccess.get_file_as_string(AUDIO_ROOT+"runtime/manifest.json"))
 if audio is Array:
  for row in audio:
   if not row is Dictionary:continue
   if row.get("kind")=="ambience":beds[str(row.event)]=row
   elif row.get("kind")=="sfx":
    var key=str(row.get("affinity",""))+":"+str(row.event) if row.has("affinity") else str(row.event)
    sounds[key]=row
func effect(affinity:String,role:String,center:Vector2,extent:float,reduced:bool)->TextureRect:
 var row=effects.get(affinity+":"+role,{})
 if row.is_empty():return null
 var path=EFFECT_ROOT+str(row.path)
 if not ResourceLoader.exists(path):return null
 var player=EffectPlayer.new()
 player.name="CoherenceAffinityEffect";player.configure(load(path) as Texture2D,row,reduced)
 player.size=Vector2.ONE*extent;player.position=center-player.size*.5
 player.set_meta("affinity",affinity);player.set_meta("role",role)
 player.finished.connect(player.queue_free)
 return player
func sound(key:String)->AudioStreamWAV:
 var row=sounds.get(key,{})
 if row.is_empty():return null
 var path=AUDIO_ROOT+str(row.path)
 return load(path) as AudioStreamWAV if ResourceLoader.exists(path) else null
func bed(event:String)->AudioStream:
 var row=beds.get(event,{})
 if row.is_empty():return null
 var path=AUDIO_ROOT+str(row.path)
 if not ResourceLoader.exists(path):return null
 var source=load(path) as AudioStream
 if source==null:return null
 var clip=source.duplicate() as AudioStream
 if clip is AudioStreamOggVorbis:clip.loop=true;clip.loop_offset=0.0
 elif clip is AudioStreamWAV:clip.loop_mode=AudioStreamWAV.LOOP_FORWARD;clip.loop_begin=0;clip.loop_end=roundi(clip.get_length()*clip.mix_rate)
 else:return null
 return clip
func telegraph(battle:Dictionary,intent:Dictionary)->Dictionary:
 return BossTelegraph.describe(battle,intent)
# Only choose supplementary ambience where a more specific bed is useful.
# Empty means retain the established native ambient mapping.
static func bed_for_map(map_id:String,battle_active:bool)->String:
 if battle_active:return ""
 if map_id=="interstice":return "interstice_habitat"
 if map_id in ["reception","orientation","lab","operations"]:return "bureau_ventilation"
 if map_id=="relay":return "relay_interference"
 if map_id in ["archive","annex"]:return "archive_roomtone"
 if map_id in ["service","office"]:return "motel_electrical_room"
 if map_id in ["reservoir","listening_gorge"]:return "county_wind"
 if map_id in ["astral_archive","astral_gallery","astral_tribunal","astral_vault"]:return "astral_air"
 if map_id in ["dark_station","dark_platform","dark_underpass","dark_lost_property","dark_signal_house"]:return "dark_station_air"
 return ""
