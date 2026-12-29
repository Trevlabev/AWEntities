extends RefCounted
# All persistence belongs to a validated nested native save field. No automatic flag, XP or affinity changes.
static func valid(records:Dictionary,cases:Array)->bool:
 for id in records:
  var matches=cases.filter(func(c):return c.id==id)
  if matches.size()!=1 or not records[id] is Array:return false
  var c=matches[0];var choices:Array=records[id]
  if choices.size()>c.steps.size():return false
  for i in range(choices.size()):
   if not c.steps[i].options.any(func(o):return o.id==choices[i]):return false
 return true
static func offer(c:Dictionary,records:Dictionary,map_id:String,point:String,flags:Dictionary,known:Array)->Dictionary:
 var i=records.get(c.id,[]).size()
 if i>=c.steps.size():return {}
 var s=c.steps[i]
 if s.map!=map_id or s.point!=point or not s.flags.all(func(f):return flags.get(f,false)) or not s.records.all(func(r):return known.has(r)):return {}
 return s.duplicate(true)
static func choose(c:Dictionary,records:Dictionary,map_id:String,point:String,flags:Dictionary,known:Array,choice:String)->Dictionary:
 var s=offer(c,records,map_id,point,flags,known)
 if s.is_empty():return {}
 var found=s.options.filter(func(o):return o.id==choice)
 if found.size()!=1:return {}
 var next=records.duplicate(true);var history=next.get(c.id,[]);history.append(choice);next[c.id]=history
 return {"record":next,"reply":found[0].reply,"done":history.size()==c.steps.size()}
