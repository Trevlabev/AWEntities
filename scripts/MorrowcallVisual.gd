extends RefCounted
const FORMS=["soloist","ensemble","consensus"]
var sheets:Dictionary={}
var frames:Dictionary={}
var active_form:int=0
# The scene displays only one current form. Previous AtlasTexture views
# already held by a transitioning sprite remain valid via resource ownership.
func reset():
 frames.clear();sheets.clear();active_form=0
func form_name(phase:int)->String:return FORMS[clampi(phase-1,0,2)]
func pose(phase:int)->Texture2D:
 return load("res://assets/sprites/morrowcall-"+form_name(phase)+".png")
func frame(phase:int,action:String,t:float,reduced=false)->Texture2D:
 phase=clampi(phase,1,3)
 if active_form!=phase:
  reset();active_form=phase
 var mode=str({"idle":"idle","attack":"plosive","charge":"inhalation","hit":"damage","collapse":"defeat","anticipation":"inhalation","recovery":"sustain","manifestation":"sustain","guard":"inhalation"}.get(action,"idle"))
 var name=form_name(phase)+"_"+mode
 var index=0 if reduced else clampi(floori(fposmod(t,1.0)*12.0),0,11) if mode=="idle" else clampi(floori(t*12.0),0,11)
 var key=name+":"+str(index)
 if frames.has(key):return frames[key]
 if not sheets.has(name):
  var path="res://assets/sprites/morrowcall-motion/"+name+".png"
  if not ResourceLoader.exists(path):return pose(phase)
  sheets[name]=load(path)
 var out=AtlasTexture.new();out.atlas=sheets[name];out.region=Rect2((index%4)*384,(index/4)*384,384,384);out.filter_clip=true
 frames[key]=out
 return out
