extends RefCounted
## A shelf stores immutable-in-use snapshots of the existing authoritative native
## record. Only State.commit_portable_record may replace the active autosave.
const DIRECTORY="user://case-shelf"
const CAPACITY=16
const MAX_BYTES=2*1024*1024
static func path(slot:int)->String:
 return "%s/slot-%02d.json"%[DIRECTORY,slot] if slot>=1 and slot<=CAPACITY else ""
static func read_bytes(file:String)->PackedByteArray:
 if file.is_empty() or not FileAccess.file_exists(file):return PackedByteArray()
 var f=FileAccess.open(file,FileAccess.READ)
 if f==null or f.get_length()<=0 or f.get_length()>MAX_BYTES:return PackedByteArray()
 var b=f.get_buffer(f.get_length());f.close();return b
static func first_empty()->int:
 for i in range(1,CAPACITY+1):
  if not FileAccess.file_exists(path(i)) and not FileAccess.file_exists(path(i)+".previous"):return i
 return 0
static func summary(slot:int)->Dictionary:
 var file=path(slot)
 if file.is_empty():return {"status":"invalid"}
 if not FileAccess.file_exists(file):
  return {"status":"recoverable" if FileAccess.file_exists(file+".previous") else "empty","slot":slot}
 var r=JSON.parse_string(read_bytes(file).get_string_from_utf8())
 if not r is Dictionary or r.get("native_version")!=1 or not r.get("case") is Dictionary:
  return {"status":"damaged","slot":slot,"previous":FileAccess.file_exists(file+".previous")}
 var c=r.case;var party=c.get("party",[])
 return {"status":"stored","slot":slot,"label":str(r.get("slot_label",c.get("name","Recruit"))).left(48),"recruit":str(c.get("name","Recruit")).left(48),"map":str(c.get("map","unknown")),"partner_count":party.size() if party is Array else 0,"saved_at":str(r.get("slot_saved_at","")),"build":str(r.get("slot_build","Legacy")),"previous":FileAccess.file_exists(file+".previous")}
static func validated(state,slot:int,previous:bool=false)->Dictionary:
 return state.stage_portable_record(read_bytes(path(slot)+(".previous" if previous else ""))) if slot>=1 and slot<=CAPACITY else {"ok":false,"reason":"Unknown save slot."}
static func store(state,slot:int,bytes:PackedByteArray,caption:String,overwrite:bool=false)->Dictionary:
 var file=path(slot)
 if file.is_empty():return {"ok":false,"reason":"Unknown save slot."}
 var exists=FileAccess.file_exists(file) or FileAccess.file_exists(file+".previous")
 if exists and not overwrite:return {"ok":false,"reason":"This slot already has a protected record."}
 var staged=state.stage_portable_record(bytes)
 if not staged.get("ok",false):return staged
 if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIRECTORY))!=OK:return {"ok":false,"reason":"Local storage could not be opened."}
 var label=caption.strip_edges().replace("\n"," ").replace("\r"," ").left(48)
 if label.is_empty():label=str(staged.case.get("name","Recruit"))+" / "+str(staged.case.get("map","field"))
 var payload={"native_version":1,"case":staged.case,"slot_label":label,"slot_saved_at":Time.get_datetime_string_from_system(),"slot_build":str(ProjectSettings.get_setting("application/config/version","unknown"))}
 var abs=ProjectSettings.globalize_path(file);var tmp=abs+".pending"
 var f=FileAccess.open(tmp,FileAccess.WRITE)
 if f==null:return {"ok":false,"reason":"Local storage is unavailable."}
 f.store_string(JSON.stringify(payload));f.flush();f.close()
 # Verify the serialized candidate through the actual native record validator.
 var check=state.stage_portable_record(read_bytes(tmp))
 if not check.get("ok",false):DirAccess.remove_absolute(tmp);return {"ok":false,"reason":"Checkpoint did not validate. Previous record is unchanged."}
 if FileAccess.file_exists(abs):
  var prev=abs+".previous.tmp"
  if DirAccess.copy_absolute(abs,prev)!=OK:DirAccess.remove_absolute(tmp);return {"ok":false,"reason":"Unable to preserve prior slot."}
  if DirAccess.rename_absolute(prev,abs+".previous")!=OK:DirAccess.remove_absolute(tmp);DirAccess.remove_absolute(prev);return {"ok":false,"reason":"Unable to preserve prior slot."}
 if DirAccess.rename_absolute(tmp,abs)!=OK:DirAccess.remove_absolute(tmp);return {"ok":false,"reason":"Checkpoint could not be committed. Prior data remains available."}
 return {"ok":true,"label":label,"slot":slot}
