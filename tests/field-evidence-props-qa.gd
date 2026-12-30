extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var fixture=OS.get_environment("FOLIO_FIXTURES")
 var paths=[[fixture+"/fabula-optional-lab.json","directorate"],[OS.get_environment("FOLIO_ROAD"),"road"],[fixture+"/return-before-rupture.json","motel"],[fixture+"/return-before-fold.json","astral"],[fixture+"/092-before-dark-loop.json","dark"]]
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.set_process(false)
 for spec in paths:
  var s=State.new();ck(s.load_case(spec[0]),"load earned case "+spec[1]);var snapshot=JSON.stringify(s.g)
  m.state=s;m.start_case();await process_frame
  var packets=s.field_points().filter(func(p):return p.id.begins_with("research-packet-"))
  ck(not packets.is_empty(),"real reachable specimen packets "+spec[1])
  for p in packets:
   var n=m.world.get_node_or_null("Objects/Point_"+p.id);var marker=m.world.get_node_or_null("Objects/Marker_"+p.id)
   ck(p.asset=="archive-folio-"+spec[1],"physical story-appropriate asset "+p.id)
   ck(n!=null and n.texture!=null and n.texture.resource_path.ends_with("archive-folio-"+spec[1]+".png"),"actual world node uses rendered prop "+p.id)
   ck(n!=null and n.position==m.foot(Vector2i(p.x,p.y)),"existing coordinate and foot anchor retained "+p.id)
   ck(marker!=null and marker.texture!=null,"accessible collectible indicator retained "+p.id)
  for p in s.vestigia_points():
   var n=m.world.get_node_or_null("Objects/Point_"+p.id)
   ck(n!=null and n.texture!=null and not str(n.texture.resource_path).is_empty(),"real institutional record art "+p.id)
   if p.id not in ["vestigia-packet-return-record","vestigia-packet-station-survey"]:
    ck(p.asset=="archive-folio-"+spec[1],"generic institutional packet is regional rather than a broken or unrelated asset "+p.id)
  ck(JSON.stringify(s.g)==snapshot,"rendering/projection never changes records "+spec[1])
  await process_frame
  m.clear(m.world);await process_frame
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame
 print("FIELD EVIDENCE PROPS ",checks," checks / ",failures," failures");quit(1 if failures else 0)
