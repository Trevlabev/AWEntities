extends RefCounted
# Three distinct transformations use the actual canonical old and new rendered
# creature artwork. No invented combatant, extra hit, state mutation or RNG.
static func fit_rect(view:TextureRect,tex:Texture2D)->Rect2:
 var source=Vector2(tex.get_size())
 var actual=source*minf(view.size.x/source.x,view.size.y/source.y)
 return Rect2(view.position+(view.size-actual)*.5,actual)
static func fragment_regions(tex:Texture2D,kind:String)->Array:
 var cols=1 if kind=="boss" else 3 if kind in ["morrowcall","occupant"] else 4 if kind=="astral_guardian" else 7
 var rows=8 if kind=="boss" else 4 if kind=="occupant" else 3 if kind in ["astral_guardian","morrowcall"] else 1
 var source=Rect2(Vector2.ZERO,tex.get_size())
 if tex is AtlasTexture:source=tex.region
 var list=[]
 for y in range(rows):
  for x in range(cols):
   var a=Vector2(floorf(float(x)*source.size.x/cols),floorf(float(y)*source.size.y/rows))
   var b=Vector2(floorf(float(x+1)*source.size.x/cols),floorf(float(y+1)*source.size.y/rows))
   list.append({"region":Rect2(source.position+a,b-a),"relative":Rect2(a/source.size,(b-a)/source.size),"x":x,"y":y})
 return list
static func pieces(root:Control,view:TextureRect,tex:Texture2D,kind:String)->Array:
 if tex==null:return []
 var box=fit_rect(view,tex);var source=tex.atlas if tex is AtlasTexture else tex
 var list=[]
 for row in fragment_regions(tex,kind):
  var piece=TextureRect.new();piece.name="Fragment_%d_%d"%[row.x,row.y];piece.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  var part=AtlasTexture.new();part.atlas=source;part.region=row.region;part.filter_clip=true
  piece.texture=part;piece.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;piece.stretch_mode=TextureRect.STRETCH_SCALE
  piece.position=box.position+row.relative.position*box.size;piece.size=row.relative.size*box.size
  piece.pivot_offset=piece.size*.5;piece.mouse_filter=Control.MOUSE_FILTER_IGNORE;root.add_child(piece)
  var i=list.size();var offset=Vector2.ZERO;var angle=0.0
  match kind:
   "boss":offset=Vector2((1 if i%2==0 else -1)*(18.0+float(i%3)*9.0),float((i%3)-1)*7.0)
   "astral_guardian":
    var ray=(piece.position+piece.size*.5-box.get_center()).normalized()
    if ray.length()<.01:ray=Vector2.UP
    offset=ray*(19.0+float((i*7)%11));angle=(-1 if i%2==0 else 1)*.21
   "morrowcall":
    var ray=(piece.position+piece.size*.5-box.get_center()).normalized()
    offset=ray*(15.0+float((i*7)%17));angle=(-1 if i%2==0 else 1)*.14
   "occupant":
    offset=Vector2(float(row.x-1)*(12.0+float(row.y)*4.0),float(row.y-2)*13.0);angle=float(row.x-1)*.14
   "dark_guardian":
    offset=Vector2(float(i-3)*3.0,(-1 if i%2==0 else 1)*(15.0+float(i%3)*10.0));angle=0.03*(i-3)
  list.append({"node":piece,"at":piece.position,"offset":offset,"angle":angle,"delay":float(i%5)*.055})
 return list
static func perform(layer:Control,view:TextureRect,new_art:Texture2D,kind:String,reduced:bool):
 if not is_instance_valid(layer) or not is_instance_valid(view) or new_art==null:return
 if reduced or view.texture==null:
  view.texture=new_art;view.modulate=Color.WHITE;view.scale=Vector2.ONE;return
 var last_art=view.texture
 var root=Control.new();root.name="BossReconstitution";root.position=Vector2.ZERO;root.size=Vector2(480,183);root.clip_contents=true;root.mouse_filter=Control.MOUSE_FILTER_IGNORE
 layer.add_child(root);root.set_meta("PhaseVisual",kind)
 view.modulate.a=0.0;view.scale=Vector2.ONE
 var exits=pieces(root,view,last_art,kind)
 var collapse=root.create_tween().set_parallel(true)
 for info in exits:
  var part=info.node
  collapse.tween_property(part,"position",info.at+info.offset,.5).set_delay(info.delay).set_trans(Tween.TRANS_CUBIC)
  collapse.tween_property(part,"rotation",info.angle,.5).set_delay(info.delay)
  collapse.tween_property(part,"modulate:a",0.0,.47).set_delay(info.delay+.07)
 await collapse.finished
 if not is_instance_valid(root) or not is_instance_valid(view):return
 for info in exits:info.node.queue_free()
 var entrances=pieces(root,view,new_art,kind)
 var reform=root.create_tween().set_parallel(true)
 for info in entrances:
  var part=info.node;part.position=info.at+info.offset;part.rotation=info.angle;part.modulate.a=0.0
  reform.tween_property(part,"modulate:a",1.0,.49).set_delay(info.delay)
  reform.tween_property(part,"position",info.at,.67).set_delay(info.delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
  reform.tween_property(part,"rotation",0.0,.67).set_delay(info.delay)
 await reform.finished
 if not is_instance_valid(view):return
 view.texture=new_art;view.modulate=Color.WHITE;view.scale=Vector2.ONE
 if is_instance_valid(root):root.queue_free()
