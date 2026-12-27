extends RefCounted
# A single, presentation-only design system. Separate paper documents from live instrumentation.
const INK=Color("#151719")
const CHARCOAL=Color("#25292d")
const ARCHIVE=Color("#e8e5dc")
const WHITE=Color("#f4f3ee")
const STEEL=Color("#a5adb3")
const RED=Color("#b3262d")
const AMBER=Color("#d4a64c")
const STABLE=Color("#6b9b83")
const ASTRAL=Color("#bca36a")
const DIVIDER=Color("#454b50")
const HEAD=preload("res://assets/ui/fonts/BarlowCondensed-Bold.ttf")
const BODY=preload("res://assets/ui/fonts/DMSans-Regular.ttf")
const MONO=preload("res://assets/ui/fonts/DMMono-Regular.ttf")
static func build()->Theme:
	var t=Theme.new();t.default_font=BODY;t.default_font_size=12
	t.set_font("font","Button",HEAD)
	t.set_font("font","Label",BODY)
	t.set_font("font","LineEdit",BODY)
	t.set_color("font_color","Label",WHITE)
	t.set_color("font_color","Button",WHITE)
	t.set_color("font_color","LineEdit",WHITE)
	t.set_color("font_placeholder_color","LineEdit",STEEL)
	return t
static func font_for(size:int,text:String)->Font:
	if size>=14:return HEAD
	if text.length()<=25 and (text.begins_with("AWE-") or text.begins_with("FILE ") or text.is_valid_int()):return MONO
	return BODY
