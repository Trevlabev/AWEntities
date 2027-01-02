extends SceneTree
func _initialize():
 print("RELEASE CONFIG ",ProjectSettings.get_setting("application/config/version"))
 quit(0 if ProjectSettings.get_setting("application/config/version")=="0.197.0-alpha" else 1)
