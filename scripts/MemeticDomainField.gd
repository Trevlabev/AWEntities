extends Node2D
# Presentation of committed native observations only. Original modular VOX art
# has separately moving paired stones; spatial relationships settle after a
# real case action and are projected directly on reload. No state mutation.
const Domain=preload("res://scripts/MemeticDomain.gd")
const ROOT="res://assets/world/dressing/"
const PLACES={
 "approach":[["decor-survey-sign",[16,8],[17,7],31]],
 "woods":[["fold",[14,2],[14,2],69],["fold",[19,3],[19,3],64],["fold",[26,13],[26,13],72]],
 "studio":[["vox-reel-recorder",[17,3],[18,3],40],["awe-platform-bench",[16,7],[16,5],38]],
 "archive":[["archive-reel",[9,7],[9,7],25],["archive-reel",[18,19],[18,19],25]],
 "chamber":[["fold",[14,4],[14,4],104],["fold",[17,18],[17,18],108]],
 "assembly":[["audience-seat",[13,9],[14,8],54],["audience-seat",[22,9],[21,8],54],["audience-seat",[13,17],[14,16],54],["audience-seat",[22,17],[21,16],54]],
 "threshold":[["vox-copper-terminal",[12,3],[11,3],54],["fold",[16,3],[16,3],94],["vox-copper-terminal",[16,17],[17,17],42]],
 "interior":[["fold",[16,9],[16,9],113],["fold",[19,17],[19,17],108]]
}
var owner_world:Node2D
var state
var row:Dictionary={}
var reduced=false
var settled=false
var moving:Array=[]
var folds:Array=[]
var resonant_cedars:Array=[]
var material_pairs:Array=[]
var bridge:Sprite2D
var closed_span:Sprite2D
var motion:Tween
var trial_marks:Array=[]
var reel_material:ShaderMaterial
var ground_material:ShaderMaterial
var audience_marks:Array=[]
var audience_motion:Tween
# Borrow the established black-mineral material of the interior, not a
# generic overlay. The original woodland floor preserves the exact route.
# Memetic resonance alters that material; the independent comparison settles
# it from red/copper tension into slate. No gameplay collision changes.
func install_resonant_ground(world:Node2D):
 var ground=world.get_node_or_null("ContinuousFloor") as Sprite2D
 if ground==null or ground.texture==null:return
 var mineral=load(ROOT+"floor-memetic-archive.webp") as Texture2D
 if mineral==null:return
 var native=state.data.maps[str(state.g.map)]
 var mask=Image.create(int(native.width),int(native.height),false,Image.FORMAT_R8)
 for y in range(int(native.height)):
  for x in range(int(native.width)):
   var walk="gravel" in str(native.tiles[y*int(native.width)+x])
   mask.set_pixel(x,y,Color(1,0,0) if walk else Color(0,0,0))
 var sh=Shader.new();sh.code="""shader_type canvas_item;
 uniform sampler2D mineral : filter_linear;
 uniform sampler2D route_mask : filter_linear;
 uniform float depth = 1.0;
 uniform float settled = 0.0;
 void fragment(){
  vec4 earth=texture(TEXTURE,UV);
  float route=smoothstep(0.12,0.88,texture(route_mask,UV).r);
  // Mirror the painterly cut of the actual archive floor; no obvious tiling seams.
  vec2 warped=UV+vec2(sin(UV.y*23.0)*0.012,sin(UV.x*17.0)*0.009);
  vec2 p=abs(fract(warped*vec2(1.5,4.5))*2.0-1.0);
  vec3 stratum=texture(mineral,vec2(0.27+p.x*0.34,0.71+p.y*0.115)).rgb;
  float g=dot(earth.rgb,vec3(0.299,0.587,0.114));
  vec3 shadow=earth.rgb*mix(vec3(0.74,0.50,0.63),vec3(0.69,0.71,0.80),settled);
  vec3 stone=stratum*mix(vec3(1.26,0.77,0.85),vec3(0.92,1.06,1.12),settled);
  stone*=0.78+clamp(g*0.82,0.1,0.40);
  vec3 forest=mix(earth.rgb,shadow,depth*0.86);
  vec3 path=mix(earth.rgb*vec3(0.66,0.64,0.69),stone,depth*0.76);
  COLOR=vec4(mix(forest,path,route),earth.a);
 }"""
 ground_material=ShaderMaterial.new();ground_material.shader=sh
 ground_material.set_shader_parameter("mineral",mineral)
 ground_material.set_shader_parameter("route_mask",ImageTexture.create_from_image(mask))
 ground_material.set_shader_parameter("depth",0.54 if row.id=="approach" else 1.0)
 ground_material.set_shader_parameter("settled",1.0 if settled else 0.0)
 ground.material=ground_material

func base_pos(cell:Array)->Vector2:return Vector2(int(cell[0])*24+12,int(cell[1])*24+22)
func texture_of(k:String)->Texture2D:return load(ROOT+k+".png")
func make_sprite(parent:Node,tex:Texture2D,pos:Vector2,w:float,label:String)->Sprite2D:
 var n=Sprite2D.new();n.name=label;n.texture=tex;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;n.position=pos
 n.scale=Vector2.ONE*w/tex.get_width();n.offset=Vector2(0,-tex.get_height()*.5);parent.add_child(n);return n
# Paired original illustrations share one stable floor anchor. The seat and
# cabinet base remain in the nonwalkable space while their resonant structure
# physically opens. No collision, durable authority, or new quest flags.
func add_material_pair(kind:String,start:Vector2,end:Vector2,w:float,index:int):
 var closed=texture_of("memetic-"+kind+"-dormant")
 var opened=texture_of("memetic-"+kind+"-open")
 if closed==null or opened==null:return
 var anchor=Node2D.new();anchor.name="MaterialPair_"+str(index);anchor.position=start;add_child(anchor)
 if kind=="audience-seat":
  # Ground each isolated chair on the established black-mineral plate,
  # rather than floating furniture over a void or blocking the walkable aisle.
  var slab=make_sprite(anchor,texture_of("memetic-floor-slab"),Vector2(0,9),w*1.55,"AuditorySeatPlinth_"+str(index))
 elif index<row.points.size():
  # Replace the exact interactive reel location, not a decorative duplicate.
  # The existing marker, collision and point identity remain native.
  var original=owner_world.get_node_or_null("Objects/Point_"+str(row.points[index])) as Sprite2D
  if original!=null:original.modulate.a=0.0;anchor.position=original.position;start=original.position;end=original.position
 var a=make_sprite(anchor,closed,Vector2.ZERO,w,"Dormant")
 var b=make_sprite(anchor,opened,Vector2.ZERO,w,"Manifested")
 # A single outward-facing witness deliberately differs from the collective.
 a.flip_h=index%2==1 if kind=="archive-reel" else index==1;b.flip_h=index%2==1 if kind=="archive-reel" else index==1
 b.visible=false
 var pieces=[]
 var base_piece:Sprite2D
 if kind=="audience-seat":
  # Exact original open illustration, split into the solid seat and the
  # independently articulated left/right resonant membranes. Final image
  # rejoins the original master so no visible seam survives the motion.
  var cut=int(opened.get_height()*.57);var width=opened.get_width();var factor=w/width
  var base_atlas=AtlasTexture.new();base_atlas.atlas=opened;base_atlas.region=Rect2(0,cut,width,opened.get_height()-cut)
  base_piece=make_sprite(anchor,base_atlas,Vector2.ZERO,w,"ManifestedSeatBase")
  base_piece.flip_h=b.flip_h;base_piece.visible=false
  for j in range(2):
   var x=int(width/2)*j
   var tex=AtlasTexture.new();tex.atlas=opened;tex.region=Rect2(x,0,int(width/2) if j==0 else width-x,cut)
   var side=float(j*2-1)*(-1.0 if b.flip_h else 1.0)
   var pivot=Node2D.new();pivot.name="ResonantLobe_"+str(j);pivot.position=Vector2(side*w*.25,-float(opened.get_height()-cut)*factor);anchor.add_child(pivot)
   var part=make_sprite(pivot,tex,Vector2.ZERO,tex.get_width()*factor,"Membrane")
   part.flip_h=b.flip_h;pivot.visible=false
   pieces.append({"pivot":pivot,"side":side})
 material_pairs.append({"anchor":anchor,"closed":a,"open":b,"start":start,"end":end,"showing":false,"scale":b.scale,"index":index,"pieces":pieces,"base_piece":base_piece})
func pair_should_open(i:int,on:bool)->bool:
 if on:return true
 if row.id!="archive":return false
 var keys=Domain.trial_keys(row)
 return i<keys.size() and state.g.observations.has(keys[i])
func material_snap(pair:Dictionary,on:bool):
 pair.showing=on
 pair.anchor.position=pair.end if on else pair.start
 pair.closed.visible=not on;pair.closed.modulate.a=1.0
 pair.open.visible=on;pair.open.modulate.a=1.0;pair.open.scale=pair.scale;pair.open.rotation=0.0
 if is_instance_valid(pair.base_piece):pair.base_piece.visible=false
 for part in pair.pieces:part.pivot.visible=false
func material_transition(pair:Dictionary,on:bool,animate:bool):
 if not animate or not on:material_snap(pair,on);return
 if pair.showing:material_snap(pair,true);return
 pair.showing=true
 var a=pair.closed;var b=pair.open
 var delay=float(pair.index)*.09
 # Each independently committed record grows out of the original cabinet;
 # the bench lobes unfurl in staggered rotations around their foot anchor.
 a.visible=true;a.modulate.a=1.0
 motion.tween_property(pair.anchor,"position",pair.end,.98).set_delay(delay)
 motion.tween_property(a,"modulate:a",0.0,.86).set_delay(delay)
 if is_instance_valid(pair.base_piece):
  b.visible=false
  pair.base_piece.visible=true;pair.base_piece.modulate.a=.55
  motion.tween_property(pair.base_piece,"modulate:a",1.0,.62).set_delay(delay+.06)
  for j in range(pair.pieces.size()):
   var piece=pair.pieces[j];var limb=piece.pivot;var side=float(piece.side)
   limb.visible=true;limb.modulate.a=.28;limb.scale=Vector2(.58,.3);limb.rotation=side*.52
   motion.tween_property(limb,"rotation",0.0,.84).set_delay(delay+.13+j*.05)
   motion.tween_property(limb,"scale",Vector2.ONE,.90).set_delay(delay+.13+j*.05)
   motion.tween_property(limb,"modulate:a",1.0,.55).set_delay(delay+.12+j*.05)
 else:
  # The archive frame is rigid; only the original internal membrane/reel
  # composition changes, without stretching its casing or losing alignment.
  b.visible=true;b.modulate.a=0.0;b.scale=pair.scale;b.rotation=0.0
  motion.tween_property(b,"modulate:a",1.0,.76).set_delay(delay+.08)
func add_fold(pos:Vector2,w:float,index:int):
 var anchor=Node2D.new();anchor.name="VocalStone_"+str(index);anchor.position=pos;add_child(anchor)
 var dormant=make_sprite(anchor,texture_of("vox-fold-dormant"),Vector2.ZERO,w,"Dormant")
 var open=texture_of("vox-fold-open")
 var split=int(open.get_width()/2.0);var scale=w/open.get_width()
 var pieces:Array=[]
 for i in range(2):
  var atlas=AtlasTexture.new();atlas.atlas=open;atlas.region=Rect2(i*split,0,split if i==0 else open.get_width()-split,open.get_height())
  var part=make_sprite(anchor,atlas,Vector2((i*2-1)*w*.25,0),atlas.get_width()*scale,"Lobe_"+str(i));part.visible=false
  pieces.append(part)
 folds.append({"dormant":dormant,"pieces":pieces,"width":w})
# These are existing authored, nonwalkable tree anchors, not new collisions.
# Four of the original ordinary trees become living acoustic structures. The
# matched illustrations share their root anchor and respond only to a solved
# Woods comparison. Unsolved/legacy/restored saves derive appearance natively.
func install_resonant_cedars(world:Node2D):
 var closed=texture_of("resonant-cedar-closed");var opened=texture_of("resonant-cedar-open")
 if closed==null or opened==null:return
 var ids=["Tree_0_1","Tree_0_3","Tree_0_5","Tree_1_2","Tree_1_5","Tree_2_0","Tree_2_2","Tree_3_2","Tree_4_1","Tree_4_3"]
 for i in range(ids.size()):
  var tree=world.get_node_or_null("Objects/"+ids[i]) as Sprite2D
  if not is_instance_valid(tree):continue
  var width=tree.texture.get_width()*tree.scale.x*(1.0+float(i%3)*.09)
  tree.texture=closed;tree.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  tree.scale=Vector2.ONE*width/closed.get_width()
  tree.offset=Vector2(0,-closed.get_height()*.5)
  tree.flip_h=i%2==1
  # Keep both images foot-planted in the existing scene's y-sort scope.
  var bloom=Sprite2D.new();bloom.name="ResonantCedarOpen_"+str(i)
  bloom.texture=opened;bloom.position=tree.position;bloom.scale=tree.scale
  bloom.offset=tree.offset;bloom.flip_h=tree.flip_h;bloom.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  tree.get_parent().add_child(bloom)
  resonant_cedars.append({"closed":tree,"open":bloom})
# Reuse actually illustrated striated Memetic rock at the existing blocked
# boulder anchors. These are environmental foreshadowing, not fake buttons.
func install_membrane_outcrops(world:Node2D):
 var group=world.get_node_or_null("Objects/ForestUnderstory")
 if group==null:return
 var ids=["Understory_11_6","Understory_21_11"] if row.id=="approach" else ["Understory_15_8","Understory_27_14","Understory_13_16","Understory_28_19"]
 var art=texture_of("memetic-escarpment")
 if art==null:return
 var m=state.data.maps[str(state.g.map)]
 for i in range(ids.size()):
  var n=group.get_node_or_null(ids[i]) as Sprite2D
  if n==null:continue
  var at=Vector2i(int(n.position.x/24),int((n.position.y-1)/24))
  if at.x<0 or at.y<0 or at.x>=int(m.width) or at.y>=int(m.height) or m.walk[at.y*int(m.width)+at.x]:continue
  if m.points.any(func(p):return absi(at.x-int(p.x))+absi(at.y-int(p.y))<=1) or m.doors.any(func(p):return absi(at.x-int(p.x))+absi(at.y-int(p.y))<=1):continue
  n.texture=art;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  n.scale=Vector2.ONE*(42.0+float(i%3)*5.0)/art.get_width()
  n.offset=Vector2(0,-art.get_height()*.5);n.flip_h=i%2==1
  n.set_meta("membrane_outcrop",true)
func configure(world:Node2D,s,low_motion:bool):
 name="MemeticDomainField";owner_world=world;state=s;reduced=low_motion;row=Domain.spec_for_map(str(s.g.map))
 if row.is_empty():return
 y_sort_enabled=true
 settled=Domain.completed(state.g,row)
 if row.id in ["approach","woods"]:
  install_resonant_ground(world)
  install_membrane_outcrops(world)
 if row.id=="woods":install_resonant_cedars(world)
 for i in range(PLACES[row.id].size()):
  var entry=PLACES[row.id][i];var pos=base_pos(entry[1]);var target=base_pos(entry[2])
  if entry[0]=="fold":add_fold(pos,float(entry[3]),i)
  elif entry[0] in ["audience-seat","archive-reel"]:add_material_pair(entry[0],pos,target,float(entry[3]),i)
  else:
   var n=make_sprite(self,texture_of(entry[0]),pos,float(entry[3]),"FieldObject_"+str(i))
   moving.append({"node":n,"start":pos,"end":target})
 if row.id=="studio":
  var lamp=make_sprite(self,texture_of("decor-lamp"),base_pos([14,10])+Vector2(15,-7),27,"UnlitTestLamp")
  lamp.modulate=Color(.42,.42,.45)
 if row.id=="interior":
  var floor=world.get_node("FloorDetails")
  closed_span=Sprite2D.new();closed_span.name="UnmanifestedResonantSpan";closed_span.texture=load(ROOT+"floor-memetic-span-closed.webp");closed_span.centered=false;closed_span.position=Vector2(15*24,11*24);closed_span.scale=Vector2(120,96)/closed_span.texture.get_size();closed_span.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;floor.add_child(closed_span)
  bridge=Sprite2D.new();bridge.name="ManifestedResonantBridge";bridge.texture=texture_of("memetic-span-aligned");bridge.position=Vector2(17.5*24,14.0*24);bridge.scale=Vector2(120,82)/bridge.texture.get_size();bridge.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;floor.add_child(bridge)
 set_settled(settled)
 trial_marks=current_trial_marks()
 if not settled:apply_trial(false)
 audience_marks=current_audience_marks()
 if row.id=="assembly" and not settled:audience_settle()
 update_reels()
func set_settled(on:bool):
 if ground_material!=null:ground_material.set_shader_parameter("settled",1.0 if on else 0.0)
 for i in range(material_pairs.size()):material_snap(material_pairs[i],pair_should_open(i,on))
 for cedar in resonant_cedars:
  cedar.closed.visible=not on;cedar.open.visible=on;cedar.closed.self_modulate.a=1.0;cedar.open.self_modulate.a=1.0
 for item in moving:item.node.position=item.end if on else item.start
 for item in folds:
  item.dormant.visible=not on;item.dormant.modulate.a=1.0
  for i in range(2):
   var n=item.pieces[i];n.visible=on;n.position=Vector2((i*2-1)*float(item.width)*.25,0);n.rotation=0.0;n.modulate.a=1.0
 if is_instance_valid(bridge):
  bridge.visible=on;bridge.modulate.a=1.0;closed_span.visible=not on;closed_span.modulate.a=1.0
func current_trial_marks()->Array:
 return Domain.trial_keys(row).map(func(key):return state.g.observations.has(key))
func update_reels():
 if row.id!="studio":return
 var active=not reduced and not settled and trial_marks.size()==2 and trial_marks[0]
 if active and reel_material==null:
  reel_material=ShaderMaterial.new();reel_material.shader=preload("res://scripts/MemeticReel.gdshader")
 if not moving.is_empty():moving[0].node.material=reel_material if active else null
 var local=owner_world.get_node_or_null("Objects/Point_chapter2-voice-studio-a") as Sprite2D
 if local!=null:local.material=reel_material if active else null
func apply_trial(animate:bool):
 # The physical response follows each independent committed operation.
 # On re-entry the native receipt restores it.
 if trial_marks.size()!=2:return
 if is_instance_valid(motion):motion.kill()
 if animate:motion=create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
 if row.id=="archive":
  for i in range(material_pairs.size()):material_transition(material_pairs[i],pair_should_open(i,false),animate)
  # A rapid second trial cancels the previous tween; pin the already-open
  # first cabinet to its exact committed form rather than leave it half faded.
  if animate:
   motion.chain().tween_callback(func():
    for i in range(material_pairs.size()):material_snap(material_pairs[i],pair_should_open(i,false)))
 elif row.id=="studio":
  for i in range(mini(2,moving.size())):
   var item=moving[i];var target:Vector2=item.start.lerp(item.end,.62 if trial_marks[i] else 0.0)
   if animate:motion.tween_property(item.node,"position",target,.7)
   else:item.node.position=target
 elif row.id=="chamber":
  for i in range(mini(2,folds.size())):
   var f=folds[i];var opened=bool(trial_marks[i]);f.dormant.visible=not opened
   for j in range(2):
    var limb=f.pieces[j];limb.visible=opened
    var target=Vector2((j*2-1)*float(f.width)*.16,0)
    if animate and opened:
     if limb.position.distance_to(target)>1.0:motion.tween_property(limb,"position",target,.72)
    else:limb.position=target
func current_audience_marks()->Array:
 if row.get("id","")!="assembly":return []
 return [state.g.observations.has("memetic_assembly_a"),state.g.observations.has("memetic_assembly_b")]
func audience_settle():
 for pair in material_pairs:
  var chair=pair.closed as Sprite2D
  var lone=int(pair.index)==1
  chair.position=Vector2(3 if lone and audience_marks.size()==2 and audience_marks[0] else 0,0)
  chair.rotation=.055 if lone and audience_marks.size()==2 and audience_marks[0] else 0.0
func audience_observe(old:Array):
 if is_instance_valid(audience_motion):audience_motion.kill()
 audience_settle()
 if reduced or settled or old.size()!=2:return
 var one=not old[0] and audience_marks[0]
 var chorus=not old[1] and audience_marks[1]
 if not one and not chorus:return
 audience_motion=create_tween().set_parallel(true)
 for pair in material_pairs:
  var chair=pair.closed as Sprite2D
  var lone=int(pair.index)==1
  if one and not chorus and not lone:continue
  var final_position=chair.position;var final_rotation=chair.rotation
  var delay=.22 if chorus and lone else 0.0
  var offset=Vector2(5 if lone else 0,-2 if chorus else 0)
  audience_motion.tween_property(chair,"position",final_position+offset,.17).set_delay(delay)
  audience_motion.tween_property(chair,"rotation",final_rotation+(.10 if lone else -.08),.17).set_delay(delay)
  audience_motion.tween_property(chair,"position",final_position,.36).set_delay(delay+.17)
  audience_motion.tween_property(chair,"rotation",final_rotation,.36).set_delay(delay+.17)
 audience_motion.chain().tween_callback(audience_settle)
func refresh():
 if row.is_empty():return
 var now=Domain.completed(state.g,row)
 if row.id=="assembly":
  var newer=current_audience_marks()
  if newer!=audience_marks:
   var previous=audience_marks.duplicate();audience_marks=newer
   if not now:audience_observe(previous)
  if now and not settled and is_instance_valid(audience_motion):audience_motion.kill();audience_settle()
 var marks=current_trial_marks()
 if now==settled:
  if not now and marks!=trial_marks:
   trial_marks=marks;apply_trial(not reduced);update_reels()
  return
 trial_marks=marks
 settled=now
 update_reels()
 if not now or reduced:
  if is_instance_valid(motion):motion.kill()
  set_settled(now)
  if not now:apply_trial(false)
  return
 if is_instance_valid(motion):motion.kill()
 motion=create_tween().set_parallel(true);motion.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
 if ground_material!=null:motion.tween_method(func(v):ground_material.set_shader_parameter("settled",v),0.0,1.0,1.4)
 for i in range(material_pairs.size()):material_transition(material_pairs[i],true,true)
 for i in range(resonant_cedars.size()):
  var cedar=resonant_cedars[i];cedar.open.visible=true;cedar.open.self_modulate.a=0.0
  motion.tween_property(cedar.closed,"self_modulate:a",0.0,.75).set_delay(.1*i)
  motion.tween_property(cedar.open,"self_modulate:a",1.0,.75).set_delay(.1*i)
 for item in moving:
  motion.tween_property(item.node,"position",item.end,1.25)
 for item in folds:
  var dormant=item.dormant
  motion.tween_property(dormant,"modulate:a",0.0,.68)
  for i in range(2):
   var n=item.pieces[i];var sign_dir=float(i*2-1)
   if not n.visible:
    n.visible=true;n.position=Vector2(sign_dir*float(item.width)*.06,-2);n.rotation=-sign_dir*.26;n.modulate.a=.0
   motion.tween_property(n,"modulate:a",1.0,.48).set_delay(.14)
   motion.tween_property(n,"position",Vector2(sign_dir*float(item.width)*.25,0),1.25)
   motion.tween_property(n,"rotation",0.0,1.25)
 if is_instance_valid(bridge):
  bridge.visible=true;bridge.modulate.a=0.0
  motion.tween_property(bridge,"modulate:a",1.0,1.2).set_delay(.15)
  motion.tween_property(closed_span,"modulate:a",0.0,1.3)
 motion.chain().tween_callback(func():set_settled(true))

