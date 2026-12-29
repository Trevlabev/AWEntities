extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func semantic(a:Variant,b:Variant)->bool:
 if (a is int or a is float) and (b is int or b is float):return float(a)==float(b)
 if a is Dictionary and b is Dictionary:
  if a.size()!=b.size():return false
  for k in a:
   if not b.has(k) or not semantic(a[k],b[k]):return false
  return true
 if a is Array and b is Array:
  if a.size()!=b.size():return false
  for i in range(a.size()):
   if not semantic(a[i],b[i]):return false
  return true
 return a==b
func run():
 var path=OS.get_environment("OLD_FIXTURES")
 for file in DirAccess.get_files_at(path):
  if not file.ends_with(".json"):continue
  var raw=JSON.parse_string(FileAccess.get_file_as_string(path+"/"+file))
  if not raw is Dictionary or not raw.has("case"):continue
  var s=State.new()
  ck(s.load_case(path+"/"+file),"old exact 0.69 native save "+file)
  if s.g.get("name","")!=raw.case.name:continue
  for k in ["map","flags","returnSpine","liminalChapter","realmChoices","research","observations","dossierRecovered","party"]:
   if k=="party":
    var migrated=s.g.party.duplicate(true)
    for unit in migrated:unit.erase("equipped_moves")
    ck(semantic(migrated,raw.case.party),"preserved original party values "+file)
    ck(s.g.party.all(func(u):return State.Progression.valid_equipped(s.data,u)),"safe prepared technique migration "+file)
   else:ck(semantic(s.g[k],raw.case[k]),"preserved "+k+" "+file)
  if s.g.map=="lab" and s.g.returnSpine.returned and s.g.liminalChapter.astral_return:
   ck(s.interact("return-switch").get("kind","")!="liminalAstralReturn","legacy already-acknowledged return does not replay mandatory Meridian")
 print("OLD SAVE CONTINUITY ",checks," checks / ",fails," failures");quit(1 if fails else 0)
