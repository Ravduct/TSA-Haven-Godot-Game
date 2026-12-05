extends CanvasLayer
## Screen transitions. Add this script as an Autoload named "Transition"
## (Project Settings > Globals > Autoload), then call it from anywhere:
##
##   Transition.changeScene("res://levels/level2.tscn")
##   Transition.changeScene("res://levels/level2.tscn", Transition.Style.IRIS, 0.7)
##   Transition.reloadScene(Transition.Style.WIPE_RIGHT)
##   Transition.through(func(): player.global_position = spawnPoint.global_position)

signal covered
signal finished

enum Style { FADE, WIPE_RIGHT, WIPE_LEFT, IRIS }

## Seconds the screen stays fully covered before the scene swaps.
@export var holdTime: float = 0.1
## Softness of the wipe / iris edge.
@export var edgeSoftness: float = 0.04

const SHADER := """
shader_type canvas_item;
uniform vec4 color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float progress = 0.0;
uniform int mode = 0;
uniform float flip = 0.0;
uniform float aspect = 1.78;
uniform vec2 center = vec2(0.5);
uniform float soft = 0.04;
void fragment() {
	float cover = 0.0;
	if (mode == 0) {
		cover = progress;
	} else if (mode == 1) {
		float pos = mix(UV.x, 1.0 - UV.x, flip);
		float e = progress * (1.0 + 2.0 * soft) - soft;
		cover = 1.0 - smoothstep(e - soft, e + soft, pos);
	} else {
		vec2 p = (UV - center) * vec2(aspect, 1.0);
		vec2 corner = vec2(max(center.x, 1.0 - center.x) * aspect, max(center.y, 1.0 - center.y));
		float radius = (1.0 - progress) * (length(corner) + 2.0 * soft) - soft;
		cover = smoothstep(radius - soft, radius + soft, length(p));
	}
	COLOR = vec4(color.rgb, color.a * cover);
}
"""

var rect: ColorRect
var mat: ShaderMaterial
var busy: bool = false
var irisCenter: Vector2 = Vector2(0.5, 0.5)


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	var shader := Shader.new()
	shader.code = SHADER
	mat = ShaderMaterial.new()
	mat.shader = shader
	rect = ColorRect.new()
	rect.name = "TransitionRect"
	rect.material = mat
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.visible = false
	add_child(rect)


## Fades/wipes out, swaps to the scene at `path`, then fades/wipes back in.
func changeScene(path: String, style: Style = Style.FADE, duration: float = 0.5, color: Color = Color.BLACK) -> void:
	print("Transition.changeScene called: ", path)
	if busy:
		push_warning("Transition: ignored, a transition is already running")
		return
	if not ResourceLoader.exists(path):
		push_error("Transition: scene not found: '" + path + "' (must look like res://folder/scene.tscn)")
		return
	busy = true
	await cover(style, duration, color)
	await holdCovered()
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("Transition: could not load " + path)
	await get_tree().process_frame
	await get_tree().process_frame
	await reveal(style, duration, color)
	busy = false


func reloadScene(style: Style = Style.FADE, duration: float = 0.5, color: Color = Color.BLACK) -> void:
	var current := get_tree().current_scene
	if current == null or current.scene_file_path == "":
		return
	await changeScene(current.scene_file_path, style, duration, color)


## Covers the screen, runs `action` (teleport the player, swap a room, etc.), then reveals.
func through(action: Callable, style: Style = Style.FADE, duration: float = 0.4, color: Color = Color.BLACK) -> void:
	if busy:
		return
	busy = true
	await cover(style, duration, color)
	await holdCovered()
	await action.call()
	await reveal(style, duration, color)
	busy = false


## Aim the iris at a node (for example the player) instead of the screen centre.
func focusOn(node: Node2D) -> void:
	if node == null or not is_instance_valid(node):
		irisCenter = Vector2(0.5, 0.5)
		return
	var size: Vector2 = get_viewport().get_visible_rect().size
	irisCenter = node.get_global_transform_with_canvas().origin / size


func clearFocus() -> void:
	irisCenter = Vector2(0.5, 0.5)


## Just the "out" half. Await it, do your thing, then call reveal() with the same arguments.
func cover(style: Style = Style.FADE, duration: float = 0.5, color: Color = Color.BLACK) -> void:
	prepare(style, color, false)
	rect.visible = true
	rect.mouse_filter = Control.MOUSE_FILTER_STOP
	await animate(0.0, 1.0, duration)
	covered.emit()


## Just the "in" half.
func reveal(style: Style = Style.FADE, duration: float = 0.5, color: Color = Color.BLACK) -> void:
	prepare(style, color, true)
	rect.visible = true
	await animate(1.0, 0.0, duration)
	rect.visible = false
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	finished.emit()


func holdCovered() -> void:
	if holdTime > 0.0:
		await get_tree().create_timer(holdTime, true, false, true).timeout


func prepare(style: Style, color: Color, revealing: bool) -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	var mode: int = 0
	var flip: bool = false
	match style:
		Style.WIPE_RIGHT:
			mode = 1
		Style.WIPE_LEFT:
			mode = 1
			flip = true
		Style.IRIS:
			mode = 2
	# When revealing a wipe, keep travelling in the same direction instead of retracing.
	if mode == 1 and revealing:
		flip = not flip
	mat.set_shader_parameter("mode", mode)
	mat.set_shader_parameter("flip", 1.0 if flip else 0.0)
	mat.set_shader_parameter("color", color)
	mat.set_shader_parameter("aspect", size.x / maxf(size.y, 1.0))
	mat.set_shader_parameter("center", irisCenter)
	mat.set_shader_parameter("soft", edgeSoftness)


func animate(from: float, to: float, duration: float) -> void:
	mat.set_shader_parameter("progress", from)
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(func(v: float): mat.set_shader_parameter("progress", v), from, to, maxf(duration, 0.01))
	await tween.finished
