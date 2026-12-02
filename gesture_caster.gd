extends CanvasLayer

signal spell_cast(spell_name: String, confidence: float, combo_mult: float)

@export var line: Line2D
@export var min_stroke_length: float = 60.0
@export var match_threshold: float = 0.6
@export var combo_window: float = 2.0
@export var line_color: Color = Color(0.2, 0.8, 1.0, 0.9)
@export var line_width: float = 6.0

var drawing: bool = false
var points: Array = []
var combo_count: int = 0
var combo_timer: float = 0.0

# Removed "heal", Added "swirl" (S-shape)
var templates: Dictionary = {
	"fire":     [Vector2(0,0), Vector2(0,-100), Vector2(60,-50), Vector2(0,0)],
	"shield":   [Vector2(-50,0), Vector2(50,0), Vector2(50,60), Vector2(-50,60), Vector2(-50,0)],
	"swirl":    [Vector2(50,-50), Vector2(-50,-50), Vector2(-50,50), Vector2(50,50), Vector2(50,0)],
	"lightning":[Vector2(0,-80), Vector2(-30,10), Vector2(20,10), Vector2(-20,80)]
}

func _ready() -> void:
	if line == null: line = $Line2D
	if line != null:
		line.clear_points()
		line.default_color = line_color
		line.width = line_width
		line.z_index = 100
		line.top_level = true

func _process(delta: float) -> void:
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0: combo_count = 0

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			drawing = true
			points.clear()
			line.clear_points()
			var p: Vector2 = event.position
			points.append(p)
			line.add_point(p)
		else:
			_finish_draw()
	elif event is InputEventMouseMotion and drawing:
		var p: Vector2 = event.position
		if points.size() > 0 and points[-1].distance_to(p) < 5.0: return
		points.append(p)
		line.add_point(p)

func _finish_draw() -> void:
	drawing = false
	if points.size() < 3:
		_clear_line()
		return
	if _path_length(points) < min_stroke_length:
		_clear_line()
		return
	var result := _recognize(points)
	if result.score >= match_threshold:
		combo_count += 1
		combo_timer = combo_window
		var mult: float = 1.0 + (combo_count - 1) * 0.2
		spell_cast.emit(result.name, result.score, mult)
	_clear_line()

func _clear_line() -> void:
	points.clear()
	if line != null: line.clear_points()

func _recognize(input_pts: Array) -> Dictionary:
	var best_name := ""
	var best_score := 0.0
	var norm_in := _normalize(input_pts, 64)
	for name in templates:
		var t := _normalize(templates[name], 64)
		var s := _score(norm_in, t)
		if s > best_score:
			best_score = s
			best_name = name
	return {"name": best_name, "score": best_score}

func _path_length(pts: Array) -> float:
	var total := 0.0
	for i in range(1, pts.size()): total += pts[i].distance_to(pts[i - 1])
	return total

func _normalize(pts: Array, n: int) -> Array:
	var r := _resample(pts, n)
	var centroid := Vector2.ZERO
	for p in r: centroid += p
	centroid /= r.size()
	for i in range(r.size()): r[i] -= centroid
	var maxd := 0.0
	for p in r: maxd = max(maxd, p.length())
	if maxd > 0:
		for i in range(r.size()): r[i] /= maxd
	return r

func _resample(pts: Array, n: int) -> Array:
	var interval := _path_length(pts) / float(n - 1)
	var D := 0.0
	var new_pts := [pts[0]]
	var i := 1
	var prev: Vector2 = pts[0]
	while i < pts.size():
		var cur: Vector2 = pts[i]
		var d := prev.distance_to(cur)
		if D + d >= interval:
			var t := (interval - D) / d
			var q := prev.lerp(cur, t)
			new_pts.append(q)
			prev = q
			D = 0.0
		else:
			D += d
			prev = cur
			i += 1
		if i == pts.size() and new_pts.size() < n: new_pts.append(pts[-1])
	while new_pts.size() < n: new_pts.append(pts[-1])
	return new_pts.slice(0, n)

func _score(a: Array, b: Array) -> float:
	var total := 0.0
	for i in range(a.size()): total += a[i].distance_to(b[i])
	return 1.0 / (1.0 + total)
