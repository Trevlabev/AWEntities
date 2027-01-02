extends SceneTree
var passed=0
var failed=0
func ck(ok:bool,why:String):
 if ok:passed+=1;print("PASS ",why)
 else:failed+=1;printerr("FAIL ",why)
func _initialize():call_deferred("run")
func run():
 var args=OS.get_cmdline_user_args()
 if args.size()>0:ck(ProjectSettings.load_resource_pack(args[0],true),"phase overlay loaded")
 var perf=load("res://scripts/BossPhasePerformance.gd")
 ck(perf.has_method("morrow_sheet") and perf.has_method("perform_morrowcall"),"authored Morrowcall transition API")
 if failed:quit(1);return
 var visual=load("res://scripts/MorrowcallVisual.gd").new()
 var layer=Control.new();layer.size=Vector2(480,288);root.add_child(layer)
 var view=TextureRect.new();view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;view.position=Vector2(242,53);view.size=Vector2(236,125);layer.add_child(view)
 for phase in [2,3]:
  var sheet=perf.morrow_sheet(phase)
  ck(sheet!=null and sheet.get_size()==Vector2(1536,1024),"actual 24-cell RGBA atlas admitted form "+str(phase))
  view.texture=visual.pose(phase-1);var next=visual.pose(phase)
  var original_position=view.position;var original_size=view.size
  perf.perform_morrowcall(layer,view,next,phase,false)
  await create_timer(.20).timeout
  var overlay=layer.get_node_or_null("MorrowAnatomyTransition")
  ck(overlay is TextureRect and overlay.texture is AtlasTexture and view.modulate.a==0.0,"actual actor-aligned transition instead of generic fragments")
  if overlay!=null:
   ck(overlay.position==original_position and overlay.size==original_size,"same battle anchor and dimensions")
  await create_timer(2.7).timeout
  ck(view.texture==next and view.modulate==Color.WHITE and layer.get_node_or_null("MorrowAnatomyTransition")==null,"canonical phase restored and overlay removed")
  view.texture=visual.pose(phase-1);await perf.perform_morrowcall(layer,view,next,phase,true)
  ck(view.texture==next and layer.get_node_or_null("MorrowAnatomyTransition")==null,"reduced motion settles directly")
 print("MORROW PHASE PRESENTATION ",passed,"/",passed+failed);quit(int(failed>0))
