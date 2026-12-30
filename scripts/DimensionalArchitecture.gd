extends RefCounted
# Physical presentation of native topology. No path, gate, or state changes.
const ROOT="res://assets/world/dressing/"
static func texture(key:String)->Texture2D:
 var path=ROOT+key+".png"
 return load(path) as Texture2D if ResourceLoader.exists(path) else null
static func span_key(index:int,count:int,active:bool,paired:bool=false)->String:
 if not active:return ["awe-span-fracture-a","awe-span-fracture-b","awe-span-fracture-c"][index%3]
 if paired:return "awe-span-left" if index%2==0 else "awe-span-right"
 return "awe-span-left" if index==0 else "awe-span-right" if index==count-1 else "awe-span-middle"
static func slab(index:int,count:int,active:bool,paired:bool=false)->Texture2D:
 return texture(span_key(index,count,active,paired))
static func fixture(parent:Node2D,key:String,name:String,position:Vector2,width:float,max_height:float)->Sprite2D:
 var item=parent.get_node_or_null(name) as Sprite2D
 if item==null:
  var tex=texture(key)
  if tex==null:return null
  item=Sprite2D.new();item.name=name;item.texture=tex;item.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  item.scale=Vector2.ONE*minf(width/tex.get_width(),max_height/tex.get_height());item.offset=Vector2(0,-tex.get_height()*.5)
  item.position=position;item.set_meta("decorative_only",true);parent.add_child(item)
 return item
static func mount_existing(item:Sprite2D,key:String,width:float,height:float):
 if not is_instance_valid(item):return
 var tex=texture(key)
 if tex==null:return
 item.texture=tex;item.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 item.scale=Vector2.ONE*minf(width/tex.get_width(),height/tex.get_height());item.offset=Vector2(0,-tex.get_height()*.5)
static func board_line(root:Node2D,id:String,position:Vector2,text:String,color:Color):
 var row=root.get_node_or_null(id) as Label
 if row==null:
  row=Label.new();row.name=id;row.position=position;row.size=Vector2(52,8);row.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  row.add_theme_font_size_override("font_size",6);row.mouse_filter=Control.MOUSE_FILTER_IGNORE;root.add_child(row)
 row.text=text;row.add_theme_color_override("font_color",color)
static func apply(world:Node2D,state):
 if not is_instance_valid(world):return
 var objects=world.get_node("Objects") as Node2D
 var floor=world.get_node("FloorDetails") as Node2D
 var id=str(state.g.map)
 if id=="dark_platform":
  # The overhangs stand outside the legal deck, and the bench is outside its
  # southern edge. They enrich the physical station without changing traversal.
  var group=floor.get_node_or_null("AuthoredPlatformArchitecture") as Node2D
  if group==null:group=Node2D.new();group.name="AuthoredPlatformArchitecture";floor.add_child(group)
  fixture(group,"awe-platform-canopy","WestCanopy",Vector2(10.3*24,8.0*24),92,72)
  fixture(group,"awe-platform-canopy","EastCanopy",Vector2(22.0*24,8.0*24),92,72)
  fixture(group,"awe-platform-bench","ShelteredBench",Vector2(10.4*24,14.05*24),72,48)
 elif id=="dark_station":
  var current=objects.get_node_or_null("Point_dark-board") as Sprite2D
  if is_instance_valid(current):
   mount_existing(current,"awe-departure-board",84,73)
   var root=current.get_node_or_null("DepartureRows") as Node2D
   if root==null:
    root=Node2D.new();root.name="DepartureRows";current.add_child(root)
   root.scale=Vector2.ONE/current.scale;root.position=Vector2(0,-current.texture.get_height())
   # Each label is tied to actual station state; no invented destinations.
   var heard=state.flag("darkFiled")
   var amber=Color("#d8bd8a") if not heard else Color("#b8c7b3")
   board_line(root,"Time",Vector2(-26,19),"11:17",amber)
   board_line(root,"Destination",Vector2(-26,26),"PLATFORM 3",amber)
   board_line(root,"Status",Vector2(-26,33),"DEPARTURE HELD" if heard else "AWAIT SIGNAL",amber)
  var group=floor.get_node_or_null("AuthoredWaitingArchitecture") as Node2D
  if group==null:group=Node2D.new();group.name="AuthoredWaitingArchitecture";floor.add_child(group)
  fixture(group,"awe-platform-bench","WaitingBench",Vector2(22.1*24,7.0*24),82,48)
 elif id=="dark_signal_house":
  var relay=objects.get_node_or_null("Point_signal-speaker-circuit") as Sprite2D
  var exit_relay=objects.get_node_or_null("Point_signal-exit-circuit") as Sprite2D
  var isolated=not state.g.darkTopology.circuit.is_empty()
  for row in [[relay,isolated,false],[exit_relay,false,true]]:
   var item=row[0] as Sprite2D
   if not is_instance_valid(item):continue
   mount_existing(item,"awe-station-relay",42,54)
   if item.material==null or not item.has_meta("ActualRelay"):
    var shader=Shader.new()
    shader.code="shader_type canvas_item; uniform float quiet=0.0; uniform float white_light=0.0; void fragment(){vec4 c=texture(TEXTURE,UV); float region=smoothstep(.12,.23,UV.x)*(1.0-smoothstep(.72,.84,UV.x))*smoothstep(.10,.20,UV.y)*(1.0-smoothstep(.46,.58,UV.y)); float amber=clamp((c.r-c.b)*3.0,0.0,1.0)*smoothstep(.28,.58,c.r)*region; vec3 dark=c.rgb*.42; vec3 white=vec3(max(c.r,c.g*.95)*.94,max(c.r,c.g)*.98,max(c.r,c.g)*.90); c.rgb=mix(c.rgb,dark,amber*quiet); c.rgb=mix(c.rgb,white,amber*white_light); COLOR=c; }"
    var mat=ShaderMaterial.new();mat.shader=shader;item.material=mat;item.set_meta("ActualRelay",true)
   (item.material as ShaderMaterial).set_shader_parameter("quiet",1.0 if bool(row[1]) else 0.0)
   (item.material as ShaderMaterial).set_shader_parameter("white_light",1.0 if bool(row[2]) else 0.0)
   item.set_meta("CircuitQuiet",bool(row[1]));item.set_meta("IndependentExit",bool(row[2]))
