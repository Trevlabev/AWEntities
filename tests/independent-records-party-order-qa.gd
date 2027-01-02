extends SceneTree
const State=preload("res://scripts/State.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func ids(g):return g.party.map(func(u):return u.specimen_id)
func run():
 var s=State.new()
 ck(s.load_case("user://195-echolet-two-habitats.json"),"genuine earned three-individual party")
 ck(s.has_method("commit_party_order") and s.has_method("commit_field_lead"),"native transactional ordering and quick lead exist")
 if not s.has_method("commit_party_order"):quit(1);return
 var initial=s.g.duplicate(true);var order=ids(initial);var path="user://party-order-demo.json"
 ck(not s.commit_party_order(8,0,path).get("ok",false) and s.g==initial,"out of range source rejected without mutation")
 ck(not s.commit_party_order(1,5,path).get("ok",false) and s.g==initial,"out of range destination rejected")
 ck(not s.commit_party_order(2,1,"user://no-such-directory/reorder.json").get("ok",false) and s.g==initial,"failed write restores exact existing party and state")
 ck(s.commit_party_order(2,1,path).get("ok",false),"native moved bench slot")
 ck(ids(s.g)==[order[0],order[2],order[1]],"expected insert ordering and same field lead")
 ck(s.g.party[0]==initial.party[0] and s.g.party[1]==initial.party[2] and s.g.party[2]==initial.party[1],"all individual's history, PP, HP and bonds remain identical")
 ck(s.g.reserve==initial.reserve and s.g.credits==initial.credits,"no altered reserve or invented reward")
 var seen=s.g.duplicate(true)
 ck(not s.commit_field_lead(2,"user://no-such-directory/reorder.json").get("ok",false) and s.g==seen,"quick set lead save failure rolls back")
 ck(s.commit_field_lead(2,path).get("ok",false) and ids(s.g)==[order[1],order[0],order[2]] and s.g.active==0,"quick lead uses same transactional move")
 var reopened=State.new();ck(reopened.load_case(path) and ids(reopened.g)==ids(s.g),"exact order persists on reload")
 ck(reopened.g.party==s.g.party and reopened.g.reserve==s.g.reserve,"full individual data persists")
 # A controlled HP condition is not a fabricated campaign gate; preserve
 # one conscious actual lead and reject fainted specimens in slot zero.
 reopened.g.party[1].hp=0
 var fainted_before=reopened.g.duplicate(true)
 ck(not reopened.commit_party_order(1,0,path).get("ok",false) and reopened.g==fainted_before,"fainted partner cannot become new field lead")
 ck(not reopened.commit_party_order(0,2,path).get("ok",false) and reopened.g==fainted_before,"moving lead cannot leave fainted first slot")
 print("PARTY ORDER ",n," checks ",f," failures")
 quit(0 if f==0 else 1)
