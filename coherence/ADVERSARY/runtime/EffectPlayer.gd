extends TextureRect
signal finished
var atlas:AtlasTexture
var def:Dictionary
var elapsed:=0.0
var reduced:=false
func configure(sheet:Texture2D,entry:Dictionary,reduce:bool=false):
 def=entry;reduced=reduce;atlas=AtlasTexture.new();atlas.atlas=sheet;atlas.filter_clip=true;texture=atlas
 expand_mode=TextureRect.EXPAND_IGNORE_SIZE;mouse_filter=Control.MOUSE_FILTER_IGNORE
 seek(0.0)
func seek(t:float):
 var count=int(def.frames);var edge=int(def.frame_size);var cols=int(def.columns)
 var i=int(count/2) if reduced else clampi(floori(t*float(def.fps)),0,count-1)
 atlas.region=Rect2((i%cols)*edge,floori(float(i)/cols)*edge,edge,edge)
func _process(delta:float):
 if atlas==null:return
 elapsed+=delta;seek(elapsed)
 if elapsed>=float(def.frames)/float(def.fps):
  set_process(false);hide();finished.emit()
