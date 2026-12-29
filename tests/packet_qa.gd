extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
 var s=State.new();assert(s.load_case(OS.get_environment("COMPLETE_CASE")))
 var ok=0;var failed=[]
 # Diagnostic projection against an ACTUALLY EARNED complete campaign.
 # Reposition only the disposable test state, never the player's case.
 for packet in s.dossier_definition.packets:
  s.g.map=packet.map
  var map=s.map_data();var points=s.field_points().filter(func(p):return p.id==packet.id)
  if points.size()!=1:failed.append([packet.id,"missing projection"]);continue
  var target=Vector2i(packet.x,packet.y)
  var reachable=false
  for door in map.doors:
   var start=Vector2i(door.x,door.y)
   if not s.valid_cell(start,map):continue
   s.g.x=start.x;s.g.y=start.y
   var route=s.route(target)
   if not route.is_empty():reachable=true;break
  if not reachable:failed.append([packet.id,"no path from canonical entry"]);continue
  ok+=1
 print("PACKET ROUTE PROJECTION ",ok," / ",s.dossier_definition.packets.size()," failures ",failed)
 quit(1 if not failed.is_empty() else 0)
