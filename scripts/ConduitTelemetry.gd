extends RefCounted
## CONDUIT is an opt-in, read-only native game feed. State owns durable case
## mutation. This adapter stages a minimal projection and accepts it only after
## native-case atomic rename succeeds. No save, narrative, coordinates, names
## entered by the player, credentials, input injection or network listener.
const SCHEMA=1
const PROTOCOL="conduit/1"
# Version of the exact canonical entity/affinity registry bundled into KappaDex.
const CATALOG_VERSION="0.116.0-alpha"
const SNAPSHOT_PATH="user://kappalink-conduit-v1.json"
const PREFS_PATH="user://kappalink-conduit.cfg"
const MAX_BYTES=2097152
const MAX_ROSTER=1500
const MAX_EVENTS=128
const MAX_COUNTER=2147483647
const INTERVAL=1.0
const KINDS=["starter","binding","evolution","party_exchange","containment","battle_victory","boss_reveal","artifact_ritual","realm_transition"]
const BOSS_IDS={"boss":"AWE-064","astral_guardian":"AWE-110","dark_guardian":"AWE-039"}

var path:String
var prefs_path:String
var enabled=false
var status="Local sharing is off."
var session_id=""
var committed:Dictionary={}
var envelope:Dictionary={}
var age=0.0

func _init(snapshot_path:String=SNAPSHOT_PATH,preference_path:String=PREFS_PATH):
	path=snapshot_path;prefs_path=preference_path
	if OS.has_feature("web"):return
	var prefs=ConfigFile.new()
	if prefs.load(prefs_path)==OK:
		var value=prefs.get_value("conduit","enabled",false)
		enabled=value is bool and value
	status="Enabled. Waiting for a committed case." if enabled else "Local sharing is off."

static func random_id()->String:
	return Crypto.new().generate_random_bytes(16).hex_encode()

static func valid_id(value:Variant)->bool:
	if not value is String or value.length()!=32:return false
	for character in value:
		if not "0123456789abcdef".contains(character):return false
	return true

static func whole(value:Variant,minimum:int=0)->bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floor(float(value)) and value>=minimum and value<=MAX_COUNTER

static func fresh_case()->Dictionary:
	return {"schema":SCHEMA,"saveId":random_id(),"revision":0,"victorySerial":0,"lastVictoryEntity":null,"lastEvents":[]}

static func valid_entity(value:Variant,data:Dictionary)->bool:
	return value is String and data.get("entities",{}).has(value)

static func valid_receipt(row:Variant,metadata:Dictionary,data:Dictionary)->bool:
	if not row is Dictionary or row.keys().size()<4 or row.keys().size()>5:return false
	if not row.get("eventId") is String or not str(row.eventId).begins_with(str(metadata.saveId)+":") or str(row.eventId).length()>128:return false
	if not KINDS.has(row.get("kind")) or not row.has("instanceId") or not row.has("entityId"):return false
	var sid=row.instanceId
	if sid!=null:
		if not sid is String or not sid.begins_with("ICS-") or not sid.trim_prefix("ICS-").is_valid_int() or int(sid.trim_prefix("ICS-"))<1 or sid!="ICS-%08d"%int(sid.trim_prefix("ICS-")):return false
	if row.entityId!=null and not valid_entity(row.entityId,data):return false
	if row.has("previousEntityId") and (row.kind!="evolution" or not valid_entity(row.previousEntityId,data)):return false
	return true

static func migrate_case(g:Dictionary,data:Dictionary)->bool:
	if not g.has("conduit"):g.conduit=fresh_case()
	var metadata=g.conduit
	if not metadata is Dictionary or metadata.size()!=6 or metadata.get("schema")!=SCHEMA or not valid_id(metadata.get("saveId")):return false
	if not whole(metadata.get("revision")) or not whole(metadata.get("victorySerial")) or not metadata.has("lastVictoryEntity"):return false
	if metadata.lastVictoryEntity!=null and not valid_entity(metadata.lastVictoryEntity,data):return false
	if int(metadata.victorySerial)==0 and metadata.lastVictoryEntity!=null:return false
	if int(metadata.victorySerial)>0 and metadata.lastVictoryEntity==null:return false
	if not metadata.get("lastEvents") is Array or metadata.lastEvents.size()>MAX_EVENTS:return false
	var seen={}
	for row in metadata.lastEvents:
		if not valid_receipt(row,metadata,data) or seen.has(row.eventId):return false
		seen[row.eventId]=true
	metadata.schema=SCHEMA;metadata.revision=int(metadata.revision);metadata.victorySerial=int(metadata.victorySerial)
	return true

static func mark_victory(g:Dictionary,entity:String):
	# Store an explicit game-resolved outcome; battle disappearance alone
	# cannot establish victory (it also occurs on withdrawal/defeat).
	if not g.get("conduit") is Dictionary:return
	if int(g.conduit.victorySerial)>=MAX_COUNTER:return
	g.conduit.victorySerial=int(g.conduit.victorySerial)+1
	g.conduit.lastVictoryEntity=entity

static func restrict_local_file(path_name:String)->Error:
	# On POSIX targets the feed is a user-private file, not a shared
	# directory exchange. Windows inherits the user's AppData ACL.
	if OS.has_feature("linux") or OS.has_feature("macos"):
		return FileAccess.set_unix_permissions(path_name,FileAccess.UNIX_READ_OWNER|FileAccess.UNIX_WRITE_OWNER)
	return OK

func set_enabled(value:bool)->bool:
	if OS.has_feature("web"):return false
	if enabled==value:return true
	# Revocation immediately closes the current feed, even if a local
	# storage error prevents recording the durable off preference.
	if not value:enabled=false;pause()
	var cfg=ConfigFile.new();cfg.set_value("conduit","enabled",value)
	var tmp=prefs_path+".tmp"
	if cfg.save(tmp)!=OK:
		return not value and DirAccess.remove_absolute(ProjectSettings.globalize_path(prefs_path))==OK
	if restrict_local_file(tmp)!=OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp));return not value and DirAccess.remove_absolute(ProjectSettings.globalize_path(prefs_path))==OK
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(prefs_path))!=OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
		return not value and DirAccess.remove_absolute(ProjectSettings.globalize_path(prefs_path))==OK
	enabled=value
	pause()
	return true

func pause():
	# Remove only our own snapshot, never another game process's record.
	if not session_id.is_empty() and FileAccess.file_exists(path):
		var existing=read_snapshot()
		if existing.get("sessionId","")==session_id:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	session_id="";committed={};envelope={};age=0.0
	status="Enabled. Waiting for a committed case." if enabled else "Local sharing is off."

func read_snapshot()->Dictionary:
	var f=FileAccess.open(path,FileAccess.READ)
	if f==null:return {}
	if f.get_length()>MAX_BYTES:f.close();return {}
	var content:Variant=JSON.parse_string(f.get_as_text());f.close()
	return content if content is Dictionary else {}

static func timestamp()->int:
	return int(Time.get_unix_time_from_system()*1000.0)

static func domain(map_id:String)->String:
	if map_id=="astral" or map_id.begins_with("astral_"):return "astral"
	if map_id.begins_with("dark_"):return "dark"
	if map_id=="interstice":return "interstice"
	return "baseline"

static func projection(g:Dictionary,data:Dictionary)->Dictionary:
	if not g.get("party") is Array or not g.get("reserve") is Array or g.party.size()>6 or g.party.size()+g.reserve.size()>MAX_ROSTER:return {}
	var roster=[]
	var identities={}
	for placement in ["party","containment"]:
		var units:Array=g.party if placement=="party" else g.reserve
		for i in range(units.size()):
			var unit=units[i]
			if not unit is Dictionary or not unit.get("specimen_id") is String or identities.has(unit.specimen_id) or not valid_entity(unit.get("id"),data) or not whole(unit.get("level"),1):return {}
			if not whole(unit.get("hp")) or not whole(unit.get("maxHp"),1) or int(unit.hp)>int(unit.maxHp):return {}
			identities[unit.specimen_id]=true
			# KappaDex uses normalized vitality, calculated from actual native
			# current/max HP; an invalid save is never shown as healthy.
			var vitality=roundi(100.0*float(unit.hp)/float(unit.maxHp))
			roster.append({"instanceId":unit.specimen_id,"entityId":unit.id,"placement":placement,"slot":i if placement=="party" else null,"level":int(unit.level),"hp":vitality})
	var battle=g.get("battle")
	var boss=null
	if battle is Dictionary and BOSS_IDS.has(battle.get("kind")) and battle.get("enemy",{}).get("id")==BOSS_IDS[battle.kind]:boss=battle.enemy.id
	var rituals=[]
	for ritual in g.get("rituals",{}):
		if g.rituals[ritual] is Dictionary and g.rituals[ritual].get("bound",false):rituals.append(str(ritual))
	if g.get("returnSpine",{}).get("artifact") in ["bound","ready"]:rituals.append("return-switch")
	rituals.sort()
	return {"saveId":g.conduit.saveId,"roster":roster,"location":str(data.maps.get(g.get("map"),{}).get("name","")),"domain":domain(str(g.get("map",""))),"boss":boss,"rituals":rituals,"victorySerial":int(g.conduit.victorySerial),"lastVictoryEntity":g.conduit.lastVictoryEntity}

static func event(kind:String,instance_id:Variant=null,entity_id:Variant=null)->Dictionary:
	return {"kind":kind,"instanceId":instance_id,"entityId":entity_id}

static func changes(old:Dictionary,next:Dictionary)->Array:
	var result=[]
	var prior={}
	for previous in old.roster:prior[previous.instanceId]=previous
	# Missing units never authorize a removal/capture effect. Silent baseline
	# is selected by stage() on disappearance; emitted rows only describe facts.
	var starter=old.roster.is_empty() and next.roster.size()==1 and next.roster[0].placement=="party" and next.roster[0].entityId in ["AWE-001","AWE-004","AWE-007"]
	for unit in next.roster:
		var sid=unit.instanceId
		if not prior.has(sid):
			result.append(event("starter" if starter else "binding",sid,unit.entityId))
			continue
		var before=prior[sid]
		if before.entityId!=unit.entityId:
			var evolution=event("evolution",sid,unit.entityId);evolution.previousEntityId=before.entityId;result.append(evolution)
		if before.placement!=unit.placement:
			result.append(event("containment" if unit.placement=="containment" else "party_exchange",sid,unit.entityId))
		elif unit.placement=="party" and before.slot!=unit.slot:
			result.append(event("party_exchange",sid,unit.entityId))
	if next.victorySerial==old.victorySerial+1:result.append(event("battle_victory",null,next.lastVictoryEntity))
	if next.boss!=null and next.boss!=old.boss:result.append(event("boss_reveal",null,next.boss))
	for ritual in next.rituals:
		if not old.rituals.has(ritual):result.append(event("artifact_ritual"))
	if next.domain!=old.domain:result.append(event("realm_transition"))
	return result

func stage(g:Dictionary,data:Dictionary,silent:bool=false)->Dictionary:
	if not enabled or OS.has_feature("web"):return {}
	var next=projection(g,data)
	if next.is_empty():return {"invalid":true}
	var baseline=silent or committed.is_empty() or committed.saveId!=next.saveId
	if not baseline:
		var current_ids=next.roster.map(func(u):return u.instanceId)
		for previous in committed.roster:
			if not current_ids.has(previous.instanceId):baseline=true;break
		if next.victorySerial<committed.victorySerial or next.victorySerial>committed.victorySerial+1:baseline=true
	# Unchanged saves/heartbeat keep the previous event sequence. A lost event
	# isn't inferred from an age-only heartbeat. Gaps are receiver resyncs.
	if not baseline and next==committed:return {}
	var next_session=random_id() if baseline else session_id
	var sequence=0 if baseline else int(envelope.sequence)+1
	var events=[] if baseline else changes(committed,next)
	if events.size()>MAX_EVENTS or sequence>=MAX_COUNTER:
		next_session=random_id();sequence=0;events=[];baseline=true
	for i in range(events.size()):
		events[i].eventId="%s:%s:%d:%d" % [next.saveId,next_session,sequence,i]
	var version=str(ProjectSettings.get_setting("application/config/version","unknown"))
	var projected={"protocol":PROTOCOL,"game":"awentities","gameVersion":version,"catalogVersion":CATALOG_VERSION,"saveId":next.saveId,"sessionId":next_session,"sequence":sequence,"observedAt":timestamp(),"location":next.location,"roster":next.roster,"events":events}
	if JSON.stringify(projected).to_utf8_buffer().size()>MAX_BYTES:return {"invalid":true}
	return {"projection":next,"envelope":projected,"baseline":baseline}

func accept(staged:Dictionary):
	if not enabled or staged.is_empty():return
	if staged.get("invalid",false):
		pause();status="Local sharing paused: the committed roster exceeds feed limits.";return
	# Case package replacement must retire the old session's owned snapshot.
	if staged.baseline and not session_id.is_empty():pause()
	committed=staged.projection;envelope=staged.envelope;session_id=str(envelope.sessionId);age=0.0
	publish()

func publish()->bool:
	if not enabled or envelope.is_empty():return false
	# An active process owns its current feed. Fail closed instead of
	# overwriting another fresh session in normal concurrent-launch cases.
	if FileAccess.file_exists(path):
		var previous=read_snapshot()
		var observed=previous.get("observedAt")
		if previous.get("protocol","")==PROTOCOL and previous.get("sessionId","")!=session_id and (observed is int or observed is float) and timestamp()-observed<6000 and timestamp()-observed>=-1000:
			status="Waiting for another active game session to disconnect.";return false
	envelope.observedAt=timestamp()
	var body=JSON.stringify(envelope)
	if body.to_utf8_buffer().size()>MAX_BYTES:return false
	var tmp=path+".tmp-"+session_id
	var file=FileAccess.open(tmp,FileAccess.WRITE)
	if file==null:status="Feed unavailable; committed game is safe.";return false
	if restrict_local_file(tmp)!=OK:
		file.close();DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp));status="Feed unavailable; private file permissions failed.";return false
	file.store_string(body);file.flush();var stored=file.get_error();file.close()
	var result=stored if stored!=OK else DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path))
	if result!=OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp));status="Feed unavailable; committed game is safe.";return false
	status="Local feed active. KappaDex can discover this session."
	return true

func tick(delta:float):
	if not enabled or envelope.is_empty():return
	age+=delta
	if age<INTERVAL:return
	age=0.0;publish()
