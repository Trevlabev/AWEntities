extends SceneTree
const S=preload("res://scripts/State.gd")
const P=preload("res://scripts/EntityProgression.gd")
const R=preload("res://scripts/BattleRules.gd")
var total=0
var failed=0
func ck(ok:bool,msg:String):
 total+=1
 if ok:print("PASS ",msg)
 else:failed+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func run():
 var s=S.new();s.choose("AWE-001")
 for d in [["AWE-012","Palimpsest",13],["AWE-015","Colony Bloom",13],["AWE-017","Prism Ray",8],["AWE-018","Second Before",14],["AWE-024","Doorway Slip",13],["AWE-029","Night Shelter",8],["AWE-030","Lucid Drift",13],["AWE-038","Shared Signal",8],["AWE-062","Wrong Number",10],["AWE-086","Doorway Slip",10],["AWE-094","Abyssal Collapse",11]]:
  var id:String=d[0];var sig:String=d[1];var lv:int=d[2]
  ck(P.signature(s.data,id)==sig,"canonical family milestone "+id)
  var young=s.owned_unit(id,lv-1);var mature=s.owned_unit(id,lv)
  ck(P.encounter_signature(s.data,mature,{"kind":"wild"})=="" and P.encounter_signature(s.data,mature,{"kind":"wild","family_signature_revision":1})==sig and (id=="AWE-017" or P.encounter_signature(s.data,young,{"kind":"wild","family_signature_revision":1})==""),"enemy milestone respects earned repertoire and old saves "+id)
  ck((id=="AWE-017" and young.moves.has(sig) or id!="AWE-017" and not young.moves.has(sig)) and mature.moves.has(sig) and mature.equipped_moves.has(sig),"gated identity or preserved original move "+id)
 # All mechanics apply only to new ordinary encounters with native conditions.
 for row in [["AWE-062","Wrong Number","disorient","disoriented"],["AWE-015","Colony Bloom","colonize","colonized"],["AWE-012","Palimpsest","fracture","fractured"]]:
  var state=S.new();state.choose("AWE-001")
  var unit=state.owned_unit(row[0],17);state.g.party=[unit]
  state.begin_battle("AWE-007","wild","Standard Environment",false,18)
  var b=state.g.battle
  ck(b.get("family_signature_revision",0)==1,"new encounter selects current signature rules "+row[1])
  var detail=state.move_details(row[1])
  ck(detail.effect==row[2],"inspector uses actual committed effect "+row[1])
  var old=b.duplicate(true);old.erase("family_signature_revision")
  ck(R.technique_effect(old,row[1],state.data.moves[row[1]])==str(state.data.moves[row[1]].effect),"previous suspended battle remains unchanged "+row[1])
  var path="user://family-signature-"+str(row[0])+".json"
  ck(state.save_case(path),"active new encounter saves")
  var loaded=S.new();ck(loaded.load_case(path) and loaded.g.battle.get("family_signature_revision",0)==1,"active rules survive reload")
  if loaded.g.battle!=null:
   var fresh=loaded.g.battle
   # Native attack admission/accuracy uses deterministic seed; fixture picks
   # a seed whose predicted hit is legal, not an invented outcome.
   for seed in range(100):
    fresh.accuracy_seed=seed
    if R.attack_hits(fresh,loaded.data.moves[row[1]],{},false):break
   var before=int(loaded.g.party[0].pp.get(row[1],loaded.data.moves[row[1]].pp))
   var res=loaded.action("move",row[1],0.0)
   ck(res.get("ok",false) and str(res.get("tactical_feedback","")).contains(str(row[3]).to_upper()),"actual first attack commits intended condition "+row[1])
   ck(int(loaded.g.party[0].pp.get(row[1],0))==before-1,"PP spent once "+row[1])
  var legacy=S.new();legacy.choose("AWE-001");legacy.begin_battle("AWE-007","wild","Standard Environment",false);legacy.g.battle.erase("family_signature_revision")
  ck(legacy.save_case(path) and loaded.load_case(path) and not loaded.g.battle.has("family_signature_revision"),"old active save never silently switches rules")
  ck(R.technique_effect({"kind":"boss","family_signature_revision":1},row[1],state.data.moves[row[1]])==str(state.data.moves[row[1]].effect),"scripted boss retains authored mechanic")
  # A focused encounter with only the real learned signature available tests
  # the enemy selector and ordinary native response, not a fabricated hit.
  var opposite=S.new();opposite.choose("AWE-001");opposite.g.party=[opposite.owned_unit("AWE-006",20)]
  opposite.begin_battle(row[0],"wild","Standard Environment",false,17)
  var foe=opposite.g.battle.enemy
  ck(foe.moves.has(row[1]),"opponent legitimately learned milestone "+row[1])
  foe.moves=[row[1]];foe.pp={}
  for turn in range(5):
   if opposite.g.battle==null or str(opposite.enemy_intent().get("move",""))==row[1]:break
   opposite.action("move","Guard")
  if opposite.g.battle!=null:
   ck(str(opposite.enemy_intent().get("move",""))==row[1],"announced enemy action is same signature "+row[1])
   for seed in range(100):
    opposite.g.battle.accuracy_seed=seed
    if R.attack_hits(opposite.g.battle,opposite.data.moves[row[1]],{},true):break
   var incoming=opposite.action("move","Guard")
   ck(incoming.get("ok",false) and str(incoming.get("enemy_tactical_feedback","")).contains(str(row[3]).to_upper()),"enemy actually commits symmetrical condition "+row[1])
   ck(int(foe.pp.get(row[1],0))==int(opposite.data.moves[row[1]].pp)-1,"opponent spends exactly one PP "+row[1])
  else:ck(false,"enemy test encounter remains active")
 print("FAMILY SIGNATURES ",total-failed,"/",total);quit(int(failed>0))
