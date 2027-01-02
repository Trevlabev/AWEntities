extends RefCounted
## Alder Basin's daily life: routes and optional independent delivery evidence.
## State.gd remains solely responsible for durable observations and rewards.
## These routes are non-durable, native interaction positions, not decorations.
const MAPS=["alder_square","alder_town"]
const POST="alder-delivery-postmark"
const LEDGER="alder-delivery-ledger"
const COMPARED="alder-delivery-compared"
const PEOPLE=["alder-postmaster","alder-shopkeeper"]
const NEW_POINTS=[
 {"id":"alder-postmaster","x":5,"y":9,"label":"NELL AVERY / POST OFFICE","asset":"map-nell","kind":"npc","width":24,"height":34},
 {"id":"alder-shopkeeper","x":19,"y":9,"label":"JONAH PRICE / GENERAL STORE","asset":"map-jonah","kind":"npc","width":24,"height":34},
 {"id":POST,"x":6,"y":8,"label":"POST OFFICE / RETURNED PARCEL","asset":"alder-receipt-crate","kind":"story","width":22,"height":17},
 {"id":LEDGER,"x":18,"y":8,"label":"GENERAL STORE / DELIVERY LEDGER","asset":"routework-ledger","kind":"story","width":21,"height":14}
]
const RECORDS={
 POST:{"id":POST,"title":"A parcel with two destinations","department":"Alder Basin post office / redacted original","asset":"alder-receipt-crate","map":"alder_square","text":"One parcel label; two simultaneously legible locations. The counter stamp matches the postal route, not the displaced address.","public_body":"Counter copy. Delivery: Orchard Lane. Address recorded at intake: occupied residence. An impression of the same typewritten address is present underneath, but the delivery code identifies the vacant foundation instead. Postmaster Nell Avery reports that the first carrier returned with the parcel unopened. She has retained the physical label. Identifying recipient details are withheld with her permission."},
 LEDGER:{"id":LEDGER,"title":"General store: delivery retained","department":"Alder Basin general store / redacted original","asset":"routework-ledger","map":"alder_square","text":"An independent local ledger records the ordered goods, their return, and a replacement delivery to the occupied house.","public_body":"Independent copy from the general store. Dry goods were dispatched to the occupied Orchard Lane residence. The carrier returned with the same parcel after reaching an empty foundation. The shop prepared a replacement on the following route, using the resident's spoken directions rather than the printed destination. No stock loss was booked. The original order and replacement are retained separately. The customer's name is withheld."},
 COMPARED:{"id":COMPARED,"title":"Alder Basin: independent delivery comparison","department":"County dispatch / optional witness comparison","asset":"routework-ledger","map":"alder_square","text":"Postal and store records agree on the goods, but not on what stood at the destination. Deliveries use resident-confirmed destinations pending the survey.","public_body":"Nell Avery and Jonah Price independently retained their respective delivery records. The parcel was returned unopened; the store's replacement reached the occupied residence using the customer's spoken directions. The property discrepancy therefore affected a physical route rather than only the printed dispatch order. The records do not establish which mechanism changed it. Residents have requested that deliveries use independently confirmed directions until the survey resolves the discrepancy. A local field requisition reimburses the independent comparison, without transferring either original."}
}
# Walk routes remain entirely on known public paving/grass, not doors,
# buildings, props or independent records. Critical contacts stay fixed
# until their required interaction is complete.
const ROUTES={
 "alder_square":{
  "alder-square-theo":[[13,8],[13,9],[12,9],[11,9],[10,9],[9,9],[9,8]],
  "alder-square-lena":[[26,8],[26,9],[27,9],[28,9],[28,8],[28,7]],
  "alder-postmaster":[[5,9],[5,8],[5,7]],
  "alder-shopkeeper":[[19,9],[20,9],[20,8],[20,7]]
 },
 "alder_town":{
  "alder-resident":[[9,7],[9,8],[10,8],[11,8]],
  "alder-theo":[[26,12],[27,12],[27,11],[27,10],[26,10],[25,10],[24,10],[23,10],[23,9],[23,8]]
 }
}
static var art_cache:Dictionary={}
static func install(maps:Dictionary):
 var points=maps.alder_square.points
 for p in NEW_POINTS:
  if not points.any(func(q):return q.id==p.id):points.append(p.duplicate(true))
static func is_new(id:String)->bool:return id in PEOPLE or id in [POST,LEDGER]
static func available(g:Dictionary,id:String)->bool:
 return is_new(id) and g.get("map","")=="alder_square" and g.get("alderBasin",{}).get("phase","idle") not in ["idle","accepted"]
static func valid(g:Dictionary)->bool:
 var o=g.get("observations",[])
 if o.has(COMPARED) and (not o.has(POST) or not o.has(LEDGER)):return false
 for id in RECORDS:
  if o.has(id) and (o.count(id)!=1 or not g.get("visited",[]).has("alder_square") or g.get("alderBasin",{}).get("phase","idle") in ["idle","accepted"]):return false
 return true
static func record(g:Dictionary,id:String)->Dictionary:
 return RECORDS[id].duplicate(true) if RECORDS.has(id) and g.get("observations",[]).has(id) and valid(g) else {}
static func cell(v:Array)->Vector2i:return Vector2i(int(v[0]),int(v[1]))
static func initial(state)->Dictionary:
 var actors={}
 for id in ROUTES.get(str(state.g.map),{}):
  actors[id]={"index":0,"direction":1,"pause":0}
 return {"map":str(state.g.map),"actors":actors}
static func current(state)->Dictionary:
 var a=state.staff_runtime
 if a.get("map","")==state.g.map and a.get("actors",{}).keys().all(func(id):return ROUTES.get(str(state.g.map),{}).has(id)) and not a.get("actors",{}).is_empty():return a
 return initial(state)
static func position(state,id:String)->Vector2i:
 var route=ROUTES.get(str(state.g.map),{}).get(id,[])
 if route.is_empty():return Vector2i(-1,-1)
 var current_actor=current(state).get("actors",{}).get(id,{})
 return cell(route[clampi(int(current_actor.get("index",0)),0,route.size()-1)])
static func projected(state,p:Dictionary)->Dictionary:
 if not ROUTES.get(str(state.g.map),{}).has(str(p.id)):return p
 var q=p.duplicate(true);var at=position(state,str(p.id))
 q.x=at.x;q.y=at.y;q.local_actor=true
 q.at_work=at==cell(ROUTES[str(state.g.map)][str(p.id)][-1])
 return q
static func may_move(state,id:String)->bool:
 var c=state.g.alderBasin
 match id:
  "alder-square-theo":return state.g.observations.has("alder_square_commit")
  "alder-square-lena":return state.g.deadAirChapter.phase in ["idle","closed"]
  "alder-resident":return c.phase=="closed"
  "alder-theo":return c.phase in ["surveying","resolved","closed"]
  _:return true
static func legal_cell(state,at:Vector2i,id:String)->bool:
 if not state.valid_cell(at,state.map_data()) or not state.door_at(at).is_empty():return false
 if state.map_data().points.any(func(p):return str(p.id)!=id and Vector2i(p.x,p.y)==at):return false
 for p in state.VESTIGIA_PACKETS:
  if p.map==state.g.map and Vector2i(p.x,p.y)==at:return false
 for p in state.dossier_definition.get("packets",[]):
  if p.map==state.g.map and Vector2i(p.x,p.y)==at:return false
 return true
static func patrol(state)->Dictionary:
 var runtime=current(state).duplicate(true)
 var result={"runtime":runtime,"moved":false}
 var occupied={}
 for p in state.field_points():occupied[Vector2i(p.x,p.y)]=str(p.id)
 var recruit=state.position()
 for id in runtime.actors:
  if not may_move(state,id):continue
  var actor=runtime.actors[id];var route=ROUTES[str(state.g.map)][id];var from=cell(route[int(actor.index)])
  if abs(recruit.x-from.x)+abs(recruit.y-from.y)<=2:continue
  if int(actor.pause)>0:actor.pause-=1;continue
  var next=int(actor.index)+int(actor.direction)
  if next<0 or next>=route.size():actor.direction=-int(actor.direction);next=int(actor.index)+int(actor.direction)
  if next<0 or next>=route.size():continue
  var to=cell(route[next])
  if occupied.has(to) or abs(to.x-recruit.x)+abs(to.y-recruit.y)<=1 or abs(to.x-from.x)+abs(to.y-from.y)!=1 or not legal_cell(state,to,id):continue
  occupied.erase(from);occupied[to]=id;actor.index=next
  if next==0 or next==route.size()-1:
   actor.direction=-int(actor.direction);actor.pause=10 if next==route.size()-1 else 6
  result.moved=true
 return result
static func offer(g:Dictionary,id:String)->Dictionary:
 var o=g.observations;var c=g.alderBasin;var role="";var speaker="FIELD RECORD";var message="";var options=[]
 var both=o.has(POST) and o.has(LEDGER)
 match id:
  "alder-postmaster":
   speaker="NELL AVERY";role="nell"
   if o.has(COMPARED):
    message="I've put the old label in a separate sleeve. The deliveries are back on the occupied route. If another address slips, we have the name of the person who actually received the mail."
    if g.deadAirChapter.relay.phase=="closed":message="Lena brought us the new flood notice personally. We wrote down the time she arrived, not the time on the recording. Seems like the post office has become a weather station."
   elif both:
    message="Jonah's ledger independently matches the parcel I sent. Look: the carrier had the same goods when he got back, but he'd reached a house that no longer stands. It's not just the printer. You may keep a redacted comparison if you leave our originals here."
    options=[["COMPARE THE ORIGINAL COPIES","delivery_compare"]]
   elif o.has(POST):message="There's a second record at the shop across the square. Jonah's the one who packed the parcel. Talk to him before assuming my stamp is the whole story."
   else:
    message="I've been walking this route since before the new pavement. The carrier swore he got to the right number yesterday. Returned with the groceries because there was no house. The old label is in the crate beside my steps, if you want to look. Don't take it away."
    if c.phase=="closed":message="The carrier got through this morning. I'm keeping the label from the day he came back with the groceries, though. It's in the crate by the steps. We won't understand what happened if we throw it out."
  "alder-shopkeeper":
   speaker="JONAH PRICE";role="jonah"
   if o.has(COMPARED):
    message="I keep two columns now: what I sent and who actually received it. Nell confirms the delivery. My customers don't need to prove which version of their address is real just to buy bread."
    if c.phase=="closed":message="The shelves are stocked again. I still give the delivery driver the spoken directions, not just a dispatch slip. If the road changes, at least someone will know which way he went."
   elif o.has(LEDGER):message="That's the copy we kept, yes. Nell has the returned label. Go on, compare the times; the newspaper arrived just fine, it was the groceries that turned up back here."
   else:message="The delivery driver brought the parcel back. I sent a replacement after the customer told him how to get there herself. Our ledger's on the bench by the shop door. The original and the replacement are on separate lines for a reason."
  POST,LEDGER:
   message=str(RECORDS[id].text)
   if not o.has(id):options=[["RETAIN THE REDACTED COPY","delivery_read"]]
   else:message+="\n\nFiled with the Directorate; the original remains here."
  _:return {}
 return {"kind":"alderCase","id":id,"role":role,"speaker":speaker,"message":message,"options":options}
static func role_texture(role:String,portrait:bool=false)->Texture2D:
 if role not in ["nell","jonah"]:return null
 var path="res://assets/cinematic/portraits/"+role+".webp" if portrait else "res://assets/sprites/map-"+role+".png"
 if art_cache.has(path):return art_cache[path]
 var t:Texture2D=null
 if ResourceLoader.exists(path):t=load(path)
 elif FileAccess.file_exists(path):
  var im=Image.new();var bytes=FileAccess.get_file_as_bytes(path)
  var err=im.load_webp_from_buffer(bytes) if portrait else im.load_png_from_buffer(bytes)
  if err==OK:t=ImageTexture.create_from_image(im)
 if t!=null:art_cache[path]=t
 return t
