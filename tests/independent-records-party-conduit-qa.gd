extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func party(d):
 return d.roster.filter(func(u):return u.placement=="party").map(func(u):return u.instanceId)
func run():
 var s=S.new()
 ck(s.load_case("user://195-echolet-two-habitats.json"),"earned party")
 var feed=S.Conduit.new("user://qa-conduit-order.json","user://qa-conduit-order.cfg")
 s.conduit=feed;s.conduit_save_path="user://qa-conduit-save.json"
 ck(feed.set_enabled(true) and s.save_case(s.conduit_save_path),"disposable consent and committed baseline")
 var first=feed.read_snapshot();var ids=party(first)
 ck(ids.size()==3 and first.events.is_empty(),"baseline is three individuals without fabricated events")
 ck(s.commit_party_order(2,1,s.conduit_save_path).ok,"native real transaction")
 var updated=feed.read_snapshot()
 ck(party(updated)==[ids[0],ids[2],ids[1]] and updated.sequence==first.sequence+1,"KappaLink snapshot presents identical ordered individuals and new sequence")
 ck(updated.events.size()==2 and updated.events.all(func(e):return e.kind=="party_exchange"),"only actual slot-change events, never binding or evolution")
 var before=FileAccess.get_file_as_string(feed.path)
 var prior=s.g.duplicate(true)
 s.conduit_save_path="user://missing-save-dir/case.json"
 ck(not s.commit_field_lead(2,s.conduit_save_path).ok and s.g==prior,"save failure restores state")
 ck(FileAccess.get_file_as_string(feed.path)==before,"failed transaction cannot publish any snapshot or event")
 s.conduit_save_path="user://qa-conduit-save.json"
 ck(s.commit_field_lead(2,s.conduit_save_path).ok,"quick lead actual save")
 var next=feed.read_snapshot()
 ck(party(next)==[ids[1],ids[0],ids[2]] and next.sequence==updated.sequence+1,"quick lead publishes exact new party slots")
 ck(next.events.size()==3 and next.events.all(func(e):return e.kind=="party_exchange"),"only genuine changed party positions")
 ck(feed.set_enabled(false) and not FileAccess.file_exists(feed.path),"disposable local feed removed on revoke")
 print("PARTY CONDUIT ",n," checks ",f," failures")
 quit(0 if f==0 else 1)
