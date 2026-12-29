extends RefCounted
# Unified 2.5D art direction: exact original map geometry with new first-party
# high-detail surface plates and dimensional scenery. No gameplay authority.
const ROOT="res://assets/world/dressing/"
const CELL=24.0
const MOTEL=["motel","hall","office","guest04","guest08","guest12","thirteen"]
const BUREAU=["reception","orientation","lab","operations","service","relay","reservoir","archive","annex","expedition"]
static func floor_resource(id:String,settled:bool=false)->String:
 var key=("thirteen-settled" if settled else "thirteen-tension") if id=="thirteen" else id.replace("_","-")
 return ROOT+"finish-"+key+".webp"
static func apply_plate(world:Node2D,m:Dictionary,id:String,settled:bool=false):
 var file=floor_resource(id,settled)
 if not ResourceLoader.exists(file):return
 var plate=world.get_node_or_null("ContinuousFloor") as Sprite2D
 if plate==null:return
 if plate.texture!=null and plate.texture.resource_path==file:return
 var tex=load(file) as Texture2D
 if tex==null:return
 plate.texture=tex;plate.scale=Vector2(float(m.width)*CELL/tex.get_width(),float(m.height)*CELL/tex.get_height())
 plate.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 plate.set_meta("environment_finish",id)
static func scene_sprite(parent:Node2D,key:String,foot:Vector2,width:float,max_height:float,node_name:String)->Sprite2D:
 var path=ROOT+"finish-"+key+".png"
 if not ResourceLoader.exists(path):return null
 var tex=load(path) as Texture2D
 if tex==null:return null
 var node=Sprite2D.new();node.name=node_name;node.texture=tex;node.position=foot
 node.scale=Vector2.ONE*minf(width/tex.get_width(),max_height/tex.get_height())
 node.offset=Vector2(0,-tex.get_height()*.5);node.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 node.set_meta("decorative_only",true);parent.add_child(node);return node
static func indoor_wall(floor:Node2D,m:Dictionary,id:String):
 if floor.has_node("FinishedArchitecture"):return
 var family="motel-wall" if id in MOTEL else "bureau-wall"
 if not ResourceLoader.exists(ROOT+"finish-"+family+".png"):return
 var group=Node2D.new();group.name="FinishedArchitecture";floor.add_child(group)
 # Each module replaces two legacy short wall slices. If a real northern
 # door intersects that span we keep its original open cutaway architecture.
 for i in range(0,8,2):
  var a=floor.get_node_or_null("Wall_"+str(i)) as Sprite2D
  var b=floor.get_node_or_null("Wall_"+str(i+1)) as Sprite2D
  if a==null or b==null:continue
  var x=(a.position.x+b.position.x)*.5
  var width=absf(a.position.x-b.position.x)*2.0
  var skip=false
  for door in m.doors:
   if int(door.y)<=2 and absf((float(door.x)+.5)*CELL-x)<width*.55:skip=true
  if skip:continue
  var sprite=scene_sprite(group,family,Vector2(x,47.0),width,65.0,"WallBay_"+str(i/2))
  if sprite==null:continue
  # Fit the preexistent physical north-wall strip, not an invented room.
  sprite.scale=Vector2(width/sprite.texture.get_width(),53.0/sprite.texture.get_height())
  a.hide();b.hide()
static func blocked_foot(m:Dictionary,pos:Vector2)->bool:
 var x=int(floorf(pos.x/CELL));var y=int(floorf((pos.y-1)/CELL))
 if x<0 or x>=int(m.width) or y<0 or y>=int(m.height):return false
 if m.walk[y*int(m.width)+x]:return false
 for p in m.points+m.doors:
  if absf(float(p.x)-x)+absf(float(p.y)-y)<=1:return false
 return true
static func dark_architecture(floor:Node2D,m:Dictionary,id:String):
 if floor.has_node("FinishedRailwayArchitecture"):return
 var deco=floor.get_node_or_null("ArtDirection")
 var group=Node2D.new();group.name="FinishedRailwayArchitecture";floor.add_child(group)
 if id=="dark_street" and deco:
  for i in [4,5]:
   var old=deco.get_node_or_null("Dressing_%02d"%i) as Sprite2D
   if old:
    var lamp=scene_sprite(group,"dark-lantern",old.position,24.0,66.0,"StreetLantern_"+str(i))
    if lamp:old.hide()
  for i in [0,1,2,3]:
   var old=deco.get_node_or_null("Dressing_%02d"%i) as Sprite2D
   if old==null or not blocked_foot(m,old.position):continue
   var sprite=scene_sprite(group,"dark-storefront" if i%2==0 else "dark-arcade",old.position,140.0 if i!=3 else 108.0,100.0,"Arcade_"+str(i))
   if sprite!=null:old.hide()
 if id=="dark_street":
  # Street edges have substantial contiguous architecture built only in
  # blocked cells. This fills the existing dark negative space rather than
  # obscuring the existing route or inventing points.
  for row in [[1.55,14.8,63.0,100.0],[10.6,21.0,64.0,60.0],[25.0,19.85,94.0,76.0],[32.5,14.0,63.0,100.0]]:
   var foot=Vector2(float(row[0])*CELL,float(row[1])*CELL)
   if blocked_foot(m,foot):
    var building=scene_sprite(group,"dark-storefront" if int(row[0])%2 else "dark-arcade",foot,float(row[2]),float(row[3]),"StreetEdge_"+str(row[0]).replace(".","_"))
    if building:building.modulate=Color(.74,.78,.81,1)
 var positions=[]
 if id=="dark_station":positions=[Vector2(5.0*CELL,2.85*CELL),Vector2(10.1*CELL,2.85*CELL),Vector2(20.1*CELL,2.85*CELL),Vector2(25.1*CELL,2.85*CELL)]
 elif id=="dark_platform":positions=[Vector2(6.0*CELL,4.7*CELL),Vector2(16.0*CELL,4.7*CELL),Vector2(26.0*CELL,4.7*CELL)]
 elif id=="dark_signal_house":positions=[Vector2(5.0*CELL,3.3*CELL),Vector2(27.0*CELL,3.3*CELL)]
 for i in range(positions.size()):
  if blocked_foot(m,positions[i]):
   var sprite=scene_sprite(group,"dark-arcade",positions[i],148.0,91.0,"StationBay_"+str(i))
   if sprite:sprite.modulate=Color(.80,.83,.86,1)
static func detail_texture(key:String)->Texture2D:
 var path=ROOT+"detail-"+key+".png";return load(path) as Texture2D if ResourceLoader.exists(path) else null
static func styled_texture(key:String)->Texture2D:
 var direct=detail_texture(key)
 if direct:return direct
 var partition=key.split("-")
 if partition.size()>=3 and partition[0]=="partition":
  var body="end" if key.ends_with("-end") else "horizontal" if key.ends_with("-horizontal-body") else "vertical"
  var detailed=detail_texture(partition[1]+"-partition-"+body)
  if detailed:return detailed
 var path=ROOT+"finish-"+key+".png"
 return load(path) as Texture2D if ResourceLoader.exists(path) else load(ROOT+key+".png") as Texture2D
static func realm_scenery(floor:Node2D,m:Dictionary,id:String):
 if floor.has_node("RealmScenery"):return
 var path=ROOT+"scenery-"+id.replace("_","-")+".webp"
 if not ResourceLoader.exists(path):return
 var tex=load(path) as Texture2D
 if tex==null:return
 # Baked alpha excludes every actual and potential dynamic walk cell and
 # point/portal. This scenic layer cannot be collided with or interacted with.
 var node=Sprite2D.new();node.name="RealmScenery";node.texture=tex;node.centered=false
 node.scale=Vector2(float(m.width)*CELL/tex.get_width(),float(m.height)*CELL/tex.get_height())
 node.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;node.set_meta("decorative_only",true)
 floor.add_child(node);floor.move_child(node,0)
 var finished=floor.get_node_or_null("FinishedRailwayArchitecture")
 if finished:
  for n in finished.get_children():
   if str(n.name).begins_with("StreetEdge_") or str(n.name).begins_with("StationBay_"):n.hide()
 if id.begins_with("dark_"):
  var deco=floor.get_node_or_null("ArtDirection")
  if deco:
   for n in deco.get_children():
    if not n is Sprite2D or not n.visible or n.texture==null:continue
    if not n.texture.resource_path.ends_with("street-lantern.svg"):continue
    var lamp=styled_texture("dark-lantern")
    if lamp:
     var height=n.texture.get_height()*n.scale.y
     n.texture=lamp;n.scale=Vector2.ONE*height/lamp.get_height();n.offset=Vector2(0,-lamp.get_height()*.5)
     n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
static func ground_props(world:Node2D,m:Dictionary,id:String):
 # Higher-resolution material art samples smoothly while character pixel
 # silhouettes retain their own established filtering.
 var objects=world.get_node_or_null("Objects")
 if objects:
  for n in objects.get_children():
   if not n is Sprite2D:continue
   if str(n.name).begins_with("Obstacle_"):n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
   if str(n.name).begins_with("Obstacle_"):
    var index=int(str(n.name).get_slice("_",1))
    if index>=0 and index<m.obstacles.size():
     var o=m.obstacles[index]
     var detail_key:String={"motel-desk":"motel-writing-desk","motel-bed":"motel-bed","lab-bench":"lab-bench","server-bank":"bureau-server-bank","archive-shelf":"bureau-filing-cabinet"}.get(str(o.asset),"")
     if str(o.asset)=="bookshelf":
      detail_key="motel-bookcase" if id in MOTEL else "bureau-filing-cabinet"
     var richer=detail_texture(detail_key) if not detail_key.is_empty() else null
     if richer:
      n.texture=richer
      var extent=Vector2(float(o.w)*CELL+5,maxf(34,float(o.h)*CELL+24))
      if str(o.asset) in ["bookshelf","archive-shelf","server-bank","motel-desk"]:extent.y=maxf(extent.y,60.0)
      n.scale=Vector2.ONE*minf(extent.x/richer.get_width(),extent.y/richer.get_height());n.offset=Vector2(0,-richer.get_height()*.5)
      n.set_meta("detail_prop",detail_key)
     var replacement:String={"reception-desk":"bureau-desk","terminal-bank":"terminal-bank","waiting-bench":"waiting-bench","sofa":"motel-sofa"}.get(str(o.asset),"")
     if not replacement.is_empty() and not richer:
      var tex=styled_texture(replacement)
      if tex:
       n.texture=tex;n.scale=Vector2.ONE*minf((float(o.w)*CELL+5)/tex.get_width(),maxf(34,float(o.h)*CELL+24)/tex.get_height())
       n.offset=Vector2(0,-tex.get_height()/2.0)
   if n.has_meta("point"):
    var p=n.get_meta("point")
    var key:String={"story-keyrack":"motel-key-rack","story-punchclock":"directorate-punch-clock"}.get(str(p.get("id","")),"")
    if not key.is_empty():
     var tex=detail_texture(key)
     if tex:
      var height=48.0 if key=="directorate-punch-clock" else 41.0
      n.texture=tex;n.scale=Vector2.ONE*height/tex.get_height();n.offset=Vector2(0,-tex.get_height()*.5)
      n.set_meta("detail_prop",key)
      if key=="directorate-punch-clock":n.set_meta("clock_projection_offset",Vector2(-3.8,-41.0))
    if str(p.get("kind","")) not in ["npc","wild","trainer","pod"] and not str(p.get("asset","")).begins_with("AWE-"):
     if not str(p.get("asset","")).begins_with("map-") or str(p.get("asset","")) in ["map-console","map-files","map-threshold","map-phone"]:
      n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var deco=world.get_node_or_null("FloorDetails/ArtDirection")
 if deco:
  for n in deco.get_children():
   if n is Sprite2D and str(n.name).begins_with("Dressing_"):n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
static func configure(world:Node2D,m:Dictionary,id:String):
 if id not in MOTEL+BUREAU and not id.begins_with("astral") and not id.begins_with("dark_"):return
 apply_plate(world,m,id)
 var floor=world.get_node("FloorDetails")
 if id in MOTEL+BUREAU:indoor_wall(floor,m,id)
 if id.begins_with("dark_"):dark_architecture(floor,m,id)
 if id.begins_with("dark_") or id.begins_with("astral"):realm_scenery(floor,m,id)
 ground_props(world,m,id)
