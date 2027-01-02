extends SceneTree
var S
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func near(s,id):
 var rows=s.field_points().filter(func(p):return p.id==id)
 if rows.is_empty():return false
 var q=rows[0];var path=s.route(Vector2i(q.x,q.y))
 if path.is_empty():return false
 for d in path.steps:
  if not s.step(d.x,d.y):return false
 return s.nearby(id)
func door(s,to):
 for d in s.map_data().doors:
  if d.to!=to:continue
  var p=s.route(Vector2i(d.x,d.y))
  if p.is_empty():return false
  for v in p.steps:
   if not s.step(v.x,v.y):return false
  return s.g.map==to
 return false
func topic(s,point,id):
 ck(near(s,point),"actual native approach "+point)
 var prior=s.g.duplicate(true);var rows=s.personhood_topics(point).filter(func(p):return p.id==id)
 ck(rows.size()==1 and s.g==prior,"eligible projected topic is read-only "+id)
 if rows.is_empty():return
 var row=rows[0];ck(row.pages.size()>=2 and row.pages.all(func(p):return p.get("consequentia_scene","")=="CQ-T"+id.trim_prefix("cq_t")),"actual authored branch pages "+id)
 ck(not s.personhood_complete(point,id,"invalid","user://cq-topics.json") and s.g==prior,"invalid completion token rejected "+id)
 ck(s.personhood_complete(point,id,row.token,"user://cq-topics.json"),"native completion receipt "+id)
 ck(s.personhood_topics(point).all(func(p):return p.id!=id),"completed topic doesn't repeat "+id)
 var reload=S.new();ck(reload.load_case("user://cq-topics.json") and reload.g.personhood.seen.has(id),"topic token persists "+id)
func run():
 if not ProjectSettings.load_resource_pack(OS.get_environment("AWE_CONSEQUENTIA_OVERLAY"),true):quit(1);return
 S=load("res://scripts/State.gd")
 var s=S.new();ck(s.load_case("user://alder-qa.json") and s.g.alderBasin.phase=="closed","actual closed Alder save")
 if s.g.map=="alder_town":topic(s,"alder-resident","cq_t05")
 for family in ["AWE-001","AWE-004"]:
  s=S.new();ck(s.load_case("user://145-relay-return-before-"+family+".json"),"actual earned route "+family)
  ck(near(s,"chapter2-relay-return"),"reach true relay exit")
  var res=s.chapter2_action("chapter2-relay-return","relay_return","user://cq-route.json")
  ck(res.ok and res.manifestation=="INT-13","native pending return warning")
  ck(s.relay_warning_comparison_offer().is_empty(),"pending warning cannot be filed without witness acknowledgment")
  var prior=s.g.duplicate(true);var pages=S.Interference.pages(s,S.Interference.by_id("INT-13"))
  ck(pages.any(func(p):return p.get("consequentia_scene","")=="CQ-12") and pages.any(func(p):return p.get("consequentia_scene","")=="CQ-13") and s.g==prior,"actual pending replay preserves state and added authored reactions")
  ck(s.interference_acknowledge("INT-13","user://cq-route.json"),"single actual warning acknowledged")
  var initial=s.g.duplicate(true);ck(not s.file_relay_warning_comparison(["source"],"user://cq-warning.json").ok and s.g==initial,"incomplete physical comparison does not file")
  var warning=s.file_relay_warning_comparison(["source","local"],"user://cq-warning.json")
  ck(warning.ok and warning.pages.filter(func(p):return p.get("consequentia_scene","")=="CQ-16").size()==7,"CQ-16 exact native independent comparison after acknowledgment")
  var expect=initial.duplicate(true);expect.observations.append(s.RELAY_WARNING_ID);ck(s.g==expect,"native warning receipt alone mutates case")
  topic(s,"deploy","cq_t02");topic(s,"rhea-closing","cq_t04")
  if door(s,"lab"):topic(s,"training","cq_t03")
  if s.g.map=="lab":door(s,"operations")
  if near(s,"chapter2-assignment"):
   var depart=s.chapter2_action("chapter2-assignment","depart","user://cq-route.json")
   if depart.ok:topic(s,"chapter2-compare","cq_t06")
 var a=S.new();ck(a.load_case("user://anchor-case.json") and a.return_from_interstice().ok,"real anchor and return before oversight")
 ck(near(a,a.MERIDIAN_OVERSIGHT_POINT),"actual reach Rao's visitor position")
 var before=a.g.duplicate(true)
 ck(not a.file_meridian_oversight("user://missing-folder/cq-hearing.json").ok and a.g==before,"failed save blocks additions")
 var hearing=a.file_meridian_oversight("user://cq-hearing.json")
 ck(hearing.ok and hearing.pages.filter(func(p):return p.get("consequentia_scene","")=="CQ-14").size()==6,"CQ-14 actual signed oversight after prior native receipts")
 var desired=before.duplicate(true);desired.observations.append(a.MERIDIAN_OVERSIGHT_ID)
 ck(a.g==desired,"only existing hearing receipt changed")
 print("CONSEQUENTIA CONTEXT ",n," checks ",fail," failures");quit(int(fail>0))
