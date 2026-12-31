extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func face(app,row:Dictionary,kind:String)->void:
 app.show_pages([row],app.close_panel);await process_frame
 var portrait=app.layer.find_child("ConversationPortrait",true,false) as TextureRect
 ck(portrait!=null and portrait.texture!=null,kind+" rendered native portrait")
 if portrait!=null and portrait.texture!=null:
  ck(portrait.texture.resource_path=="res://assets/vitality/expressions/vale-"+kind+".webp",kind+" selects full expressive source, "+portrait.texture.resource_path)
 app.close_panel();await process_frame
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.reduced_scene_motion=true
 var s=app.state
 var before=s.g.duplicate(true)
 # These existing authored cues are the native presentation contract, not a
 # claim that a scripted preview has exercised actual campaign progression.
 for kind in ["delight","speculation","realization","command","concern"]:
  await face(app,{"role":"vale","speaker":"VALE","text":"Portrait qualification","vitalityBeat":kind},kind)
 ck(s.g==before,"presentation never mutates the case")
 for kind in ["delight","realization","command"]:
  var explicit={"role":"vale","speaker":"VALE","text":"Authored candidate","vitalityBeat":kind,"manifestationBeat":{"delight":"curious","realization":"realization","command":"authority"}[kind]}
  await face(app,explicit,kind)
 app.queue_free();await process_frame
 print("VALE EXPRESSIVE PORTRAITS ",checks-fails,"/",checks)
 quit(1 if fails else 0)
