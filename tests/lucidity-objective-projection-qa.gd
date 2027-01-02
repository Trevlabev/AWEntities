extends SceneTree
const Domain=preload("res://scripts/MemeticDomain.gd")
const Ord=preload("res://scripts/OrdinaryHours.gd")
func _initialize():
 var n=0
 for row in Domain.content().stages:
  var g={"map":row.map,"observations":[]}
  assert(Domain.objective(g)==row.objective)
  g.observations.append(row.receipts[0])
  assert(Domain.objective(g)==row.read_objectives[1]+" (1/2 recorded)")
  g.observations=[row.receipts[1]]
  assert(Domain.objective(g)==row.read_objectives[0]+" (1/2 recorded)")
  g.observations.append(row.receipts[0])
  if row.id not in Domain.EXPERIMENTS:
   assert(Domain.objective(g)==row.intervention_prompt)
  g.observations.append(row.receipts[2])
  assert(Domain.objective(g).begins_with("Passage open.") or row.next=="relay_gorge")
  n+=1
 var ordinary={"ordinaryHours":{"phase":"manifested","badge_removed":false}}
 assert(Ord.target_ids(ordinary)==["ordinary-employee"])
 ordinary.ordinaryHours.badge_removed=true
 assert(Ord.target_ids(ordinary)==["ordinary-manifestation"])
 print("PASS: ",n," Memetic stage progression projections; Ordinary Hours badge target shift")
 quit(0)
