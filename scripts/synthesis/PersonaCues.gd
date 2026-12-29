extends RefCounted
# Native authored explicit expression wins; only exact role and text hash can select new cue.
static func expression(page:Dictionary, role:String, cues:Dictionary) -> String:
 var authored=str(page.get("expression","neutral"))
 if authored != "neutral":return authored
 if str(page.get("pose",""))=="concern":return "concern"
 var key=role+":"+str(page.get("text","")).sha256_text()
 return str(cues.get(key,"neutral"))

static func read(path:String) -> Dictionary:
 var file=FileAccess.open(path,FileAccess.READ)
 if file==null:return {}
 var value=JSON.parse_string(file.get_as_text())
 return value if value is Dictionary else {}
