extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(v:bool,msg):
	if v:print("PASS "+msg)
	else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new()
	ck(s.registry_entries("all","").size()==151,"all canonical record IDs projected")
	var unknown=s.registry_details("AWE-004")
	ck(not unknown.known and not unknown.has("name") and not unknown.has("affinities"),"unobserved identity concealed")
	ck(s.registry_entries("all","Motif").is_empty(),"search cannot leak hidden name")
	s.choose("AWE-004")
	var known=s.registry_details("AWE-004")
	ck(known.known and known.name=="Motif" and known.bound and known.affinities.has("Patterned"),"actual discovered partner record")
	ck(s.registry_entries("bound","motif").size()==1,"known name and status filter")
	s.learn("AWE-001",1,false)
	ck(s.registry_entries("observed","").size()==2 and s.registry_entries("bound","").size()==1,"observed and bound distinct")
	ck(s.registry_details("AWE-001").known and not s.registry_details("AWE-001").bound,"encounter research not ownership")
	quit(1 if fails else 0)
