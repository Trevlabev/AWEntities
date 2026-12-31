extends SceneTree
const Ethology=preload("res://scripts/synthesis/ReserveEthology.gd")
const Interstice=preload("res://scripts/IntersticeRules.gd")
var checks=0
var failures=0
func ck(ok:bool,m:String):
 checks+=1
 if ok:print("PASS ",m)
 else:failures+=1;push_error(m)
func _initialize():call_deferred("run")
func reference(e,occupants:Array,t:float,visitor:Vector2,reduced:bool):
 var rows=[]
 for row in occupants:rows.append({"sid":str(row.node.get_meta("specimen_id")),"species":str(row.node.get_meta("species")),"home":row.home,"zone":row.zone})
 var poses=e.snapshot(rows,t,visitor,reduced)
 for row in occupants:
  var p=poses[str(row.node.get_meta("specimen_id"))]
  row.node.position=row.home+p.offset;row.node.rotation=p.rotation;row.node.modulate=Color(1,1,1,p.alpha)
  row.node.set_meta("ethology_mode",p.mode);row.node.set_meta("ethology_partner",p.partner)
func run():
 var e=Ethology.new()
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/synthesis/ethology-profiles.json"))
 e.configure(data)
 var species=["AWE-001","AWE-004","AWE-007","AWE-061","AWE-063","AWE-022","AWE-099","AWE-100"]
 var occupants=[]
 var rows=[]
 var i=0
 for zone in Interstice.ZONES:
  for a in Interstice.ZONES[zone].anchors:
   var n=Sprite2D.new();root.add_child(n);n.set_meta("specimen_id","ICS-"+str(i));n.set_meta("species",species[i%species.size()])
   var home=Vector2(a[0],a[1])*24.0
   occupants.append({"node":n,"home":home,"zone":zone})
   rows.append({"sid":"ICS-"+str(i),"species":species[i%species.size()],"home":home,"zone":zone})
   i+=1
 var visitor=Vector2(260,210)
 e.apply_occupants(occupants,1.5,visitor,false)
 var expected=e.snapshot(rows,1.5,visitor,false)
 ck(e.layout_rebuilds==1,"first full actual habitat layout builds social topology once")
 for row in occupants:
  var p=expected[str(row.node.get_meta("specimen_id"))]
  ck(row.node.position.is_equal_approx(row.home+p.offset) and is_equal_approx(row.node.rotation,p.rotation) and is_equal_approx(row.node.modulate.a,p.alpha),"cached actual pose equals uncached reference")
 for k in range(10):e.apply_occupants(occupants,k*.1,visitor,false)
 ck(e.layout_rebuilds==1,"time and player movement never rebuild static social links")
 var off=occupants[-1].node;var old=off.position
 var bounds=Rect2(0,0,220,220)
 e.apply_occupants(occupants,22.0,visitor,false,bounds)
 ck(not bounds.has_point(occupants[-1].home) and off.position==old,"offscreen occupant avoids pose writes")
 e.apply_occupants(occupants,22.0,visitor,false)
 var full=e.snapshot(rows,22.0,visitor,false)[str(off.get_meta("specimen_id"))]
 ck(off.position.is_equal_approx(occupants[-1].home+full.offset),"returning occupant resumes exact time-linked pose")
 occupants[0].node.set_meta("species","AWE-100")
 e.apply_occupants(occupants,25.0,visitor,false)
 ck(e.layout_rebuilds==2,"evolution or roster identity change invalidates cache")
 e.apply_occupants(occupants,26.0,visitor,true)
 ck(occupants[1].node.position.is_equal_approx(occupants[1].home),"reduced motion resets visible geometry")
 var baseline=Time.get_ticks_usec()
 for k in range(800):reference(e,occupants,k*.08,visitor,false)
 baseline=Time.get_ticks_usec()-baseline
 var cached=Time.get_ticks_usec()
 for k in range(800):e.apply_occupants(occupants,k*.08,visitor,false)
 cached=Time.get_ticks_usec()-cached
 var culled=Time.get_ticks_usec()
 for k in range(800):e.apply_occupants(occupants,k*.08,visitor,false,bounds)
 culled=Time.get_ticks_usec()-culled
 print("BENCH ",occupants.size()," native habitat anchors, 800 updates; prior=",baseline,"us cached=",cached,"us culled=",culled,"us")
 for row in occupants:row.node.queue_free()
 await process_frame
 print("RESERVE ETHOLOGY ",checks," / ",failures," failures");quit(int(failures>0))
