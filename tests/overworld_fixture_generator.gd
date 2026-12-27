extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():
	var output=OS.get_environment("OVERWORLD_FIXTURES");DirAccess.make_dir_recursive_absolute(output)
	for row in [["reception",5,8],["orientation",3,6],["lab",10,6],["operations",2,6],["road",9,4],["road",18,5],["road",25,8],["clearing",18,7],["motel",5,6],["hall",10,6],["guest04",10,8],["guest08",10,8],["guest12",10,8],["thirteen",10,7]]:
		var s=State.new();s.choose("AWE-004");s.g.flags.register=true;s.g.flags.orientation=true;s.g.flags.training=true;s.g.flags.rival=true;s.g.flags.deployed=true;s.g.labIntro="seen";s.visit(row[0]);s.g.x=row[1];s.g.y=row[2]
		var file=output+"/"+row[0]+"-"+str(row[1])+"-"+str(row[2])+".json";s.save_case(file);var loaded=State.new();assert(loaded.load_case(file),str(file));print(file)
	quit()
