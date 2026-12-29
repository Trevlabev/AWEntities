extends RefCounted
# Separate flavor record; never modifies native ICS bond or species research.
static func roster(units:Array)->Dictionary:
 var r={}
 for u in units:
  var sid=str(u.get("specimen_id",""))
  if not sid.is_empty():r[sid]=str(u.get("id",""))
 return r
static func score(actions:Array)->int:return mini(100,actions.size()*5)
static func valid(book:Dictionary,units:Array,db:Dictionary)->bool:
 var r=roster(units)
 for sid in book:
  if not r.has(sid) or not book[sid] is Dictionary:return false
  var entry=book[sid]
  if not entry.get("actions") is Array or not entry.get("peers") is Array:return false
  var keys=[]
  for action in entry.actions:
   if not action is String or keys.has(action) or not db.archetypes.has(action):return false
   keys.append(action)
  var peers=[]
  for peer in entry.peers:
   if not peer is String or peer==sid or peers.has(peer) or not r.has(peer) or not book.has(peer):return false
   if not book[peer] is Dictionary or not book[peer].get("peers") is Array or not book[peer].peers.has(sid):return false
   peers.append(peer)
 return true
static func interact(book:Dictionary,units:Array,db:Dictionary,sid:String,action:String,eligible:bool)->Dictionary:
 if not eligible:return {}
 var r=roster(units)
 if not r.has(sid) or not db.species.has(r[sid]) or not valid(book,units,db):return {}
 var p=db.species[r[sid]]
 if not p.likes.has(action):return {"accepted":false,"line":"It does not seek that interaction now. Give it room."}
 var next=book.duplicate(true);var entry=next.get(sid,{"actions":[],"peers":[]})
 var novel=not entry.actions.has(action)
 if novel:entry.actions.append(action)
 next[sid]=entry
 return {"accepted":true,"novel":novel,"book":next,"line":p.line,"familiarity":score(entry.actions)}
static func pair(book:Dictionary,units:Array,db:Dictionary,a:String,b:String,eligible:bool)->Dictionary:
 if not eligible or a==b or not valid(book,units,db):return {}
 var r=roster(units)
 if not r.has(a) or not r.has(b):return {}
 if not db.pairs.any(func(p):return (p[0]==r[a] and p[1]==r[b]) or (p[1]==r[a] and p[0]==r[b])):return {}
 var next=book.duplicate(true)
 for sid in [a,b]:
  var peer=b if sid==a else a
  var e=next.get(sid,{"actions":[],"peers":[]})
  if not e.peers.has(peer):e.peers.append(peer)
  next[sid]=e
 return next
static func prune(book:Dictionary,units:Array)->Dictionary:
 var r=roster(units);var next={}
 for sid in book:
  if not r.has(sid):continue
  var e=book[sid].duplicate(true)
  e.peers=e.peers.filter(func(p):return r.has(p));next[sid]=e
 return next
