class_name backgrounds
extends RefCounted

static var presets := [
	{
	"name" : "forest",
	"top" : Color(.08, .18, .15),
	"bottom" : Color(.17, .38, .31),
	"lane" : Color(1, 1, 1, .12)
},
{
	"name": "midnight",
	"top": Color(.04, .05, .12),
	"bottom" : Color(.12, .14, .32),
	"lane" : Color(.5, .6, 1, .12)
},
{
	"name" : "ember",
	"top" : Color(.22, .07, .05),
	"bottom" : Color(.45, .2, .1),
	"lane" : Color(1, .07, .04, .12)
}
]

static func count() -> int:
	return presets.size()
	
static func name_for(index : int) -> String:
	return str(presets[clampi(index, 0, presets.size() -1)]["name"])
	
static func draw(canvas : CanvasItem, area : Vector2, index : int) -> void:
	var preset : Dictionary = presets[clampi(index, 0, presets.size() - 1)]
	var top: Color = preset["top"]
	var bottom: Color = preset["bottom"]
	var lane: Color = preset["lane"]
	var steps := 72
	var strip_height := area.y / steps
	for s in steps:
		var t := float(s) / (steps - 1)
		canvas.draw_rect(Rect2(0, s * strip_height, area.x, strip_height + 1), top.lerp(bottom, t))
	for x in range(0, int(area.x) + 1, 100):
		canvas.draw_rect(Rect2(x, 0, 2, area.y), lane)
