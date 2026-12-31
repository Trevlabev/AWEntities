extends "res://tests/ordinary-hours-qa.gd"

# Exercise the actual organic UI route, not only the assignment-board route.
# All prerequisites earned through native ordinary actions.
func run():
 var s=State.new()
 var path="user://cosmological-continuity.json"
 ck(s.load_case("user://fabula-optional-complete.json"),"earned Episode Zero source")
 if not prepare(s,path,["transfer","plan","access"]):quit(1);return
 for row in [["ordinary-employee","separate_badge"],["ordinary-manifestation","observe"],["ordinary-manifestation","separate"],["ordinary-personnel","close"]]:
  if not act(s,row[0],row[1],path):quit(1);return
 ck(s.next_chapter_available("alder"),"organic continue after personnel case")
 var start=s.start_next_chapter("alder",path)
 ck(start.ok and s.g.map=="alder_square","organic chapter starts in actual new village center")
 if s.g.map=="alder_square":
  ck(not door(s,"alder_town"),"unverified direct route blocked")
  ck(door(s,"operations"),"safe interim retreat to Directorate")
  ck(go(s,"alder-assignment") and s.alder_action("alder-assignment","depart",path).ok and s.g.map=="alder_square","return before village proof cannot bypass new route")
  ck(go(s,"alder-square-report") and s.alder_action("alder-square-report","region_record",path).ok,"real county evidence")
  ck(go(s,"alder-square-theo") and s.alder_action("alder-square-theo","region_commit",path).ok,"real Theo confirmation")
  ck(door(s,"alder_town"),"native route opens after both receipts")
  ck(s.g.visited.has("alder_square") and s.g.observations.has("alder_square_commit"),"actual village exploration retained")
 var e=State.new()
 ck(e.load_case("user://morrowcall-qa-ended.json"),"genuinely earned delivered Relay 06 warning")
 var saved=e.g.deadAirChapter.relay.duplicate(true)
 ck(go(e,"chapter2-relay-return"),"reach real return microphone")
 var result=e.chapter2_action("chapter2-relay-return","relay_return",path)
 ck(result.ok and e.g.map=="operations" and result.get("manifestation","")=="INT-13","return commits actual containment warning witness")
 ck(e.g.deadAirChapter.relay==saved,"original warning disposition retained")
 ck(e.g.interference.committed.has("INT-13") and e.g.interference.pending.has("INT-13"),"witness committed by same durable transaction")
 var restored=State.new()
 ck(restored.load_case(path) and restored.g.interference.pending.has("INT-13"),"actual pending warning survives reload")
 if restored.g.interference.pending.has("INT-13"):
  ck(restored.interference_acknowledge("INT-13",path),"witness acknowledgment")
  ck(restored.g.interference.committed.has("INT-13") and restored.g.interference.pending.is_empty(),"settled state persists")
 print("COSMOLOGICAL CONTINUITY ",checks," checks / ",failures," failed")
 quit(int(failures>0))
