extends CanvasLayer

enum Style {
	IRIS,        # circle closes on player, opens in new scene
	PIXEL_SWEEP, # blocky pixel wipe from one side
	GLITCH,      # scanline + RGB split burst
}

@export var default_style: Style = Style.IRIS
@export var duration: float = 0.45
@export var whoosh_sound: AudioStream

var _shader_rect: ColorRect
var _shader: Shader
var _busy: bool = false
var _sfx: AudioStreamPlayer

const TRANSITION_SHADER := """
shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform int style = 0;              // 0 iris, 1 pixel sweep, 2 glitch
uniform vec2 center = vec2(0.5, 0.5);
uniform vec3 tint = vec3(0.02, 0.01, 0.05);
uniform float pixel_size = 48.0;
uniform float glitch_amount = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	float cover = 0.0;

	if (style == 0) {
		// Iris: cover expands as progress goes 0->1
		float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
		vec2 d = (uv - center) * vec2(1.0, aspect);
		float r = length(d);
		float max_r = 1.0;
		float radius = mix(max_r, 0.0, progress);
		cover = 1.0 - smoothstep(radius - 0.02, radius + 0.02, r);
		// subtle edge glow
		float edge = smoothstep(radius + 0.05, radius, r);
		vec3 edge_tint = vec3(0.3, 0.6, 1.0) * edge * 0.5;
		COLOR = vec4(tint + edge_tint, cover);
		return;
	}

	if (style == 1) {
		// Pixel sweep: diagonal blocks snap on
		vec2 grid = floor(uv * vec2(SCREEN_PIXEL_SIZE.y / pixel_size) * vec2(1.0, 1.0));
		float n = hash(grid);
		float threshold = progress * 1.2 - 0.1;
		cover = step(n, threshold);
		// direction bias so it feels like a wipe
		float dir = uv.x * 0.6 + (1.0 - uv.y) * 0.4;
		cover = max(cover, step(dir, progress * 1.2 - 0.2));
		COLOR = vec4(tint, cover);
		return;
	}

	// Glitch
	vec2 guv = uv;
	float line = floor(uv.y * 60.0);
	float jitter = (hash(vec2(line, floor(TIME * 30.0))) - 0.5) * glitch_amount * 0.1;
	guv.x += jitter;
	float band = step(0.5, hash(vec2(line, floor(TIME * 20.0)))) * glitch_amount;
	vec3 col = tint;
	col.r += band * 0.3;
	col.b += band * 0.3;
	cover = smoothstep(0.0, 1.0, progress);
	COLOR = vec4(col, cover);
}
"""

func _ready() -> void:
	layer = 2000
	process_mode = Node.PROCESS_MODE_ALWAYS

	_shader = Shader.new()
	_shader.code = TRANSITION_SHADER

	_shader_rect = ColorRect.new()
	_shader_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shader_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = _shader
	_shader_rect.material = mat
	_shader_rect.visible = false
	add_child(_shader_rect)

	if whoosh_sound:
		_sfx = AudioStreamPlayer.new()
		_sfx.stream = whoosh_sound
		add_child(_sfx)

# Call this instead of get_tree().change_scene_to_file()
func go_to_scene(path: String, style: Style = Style.IRIS, center_world: Vector2 = Vector2.INF) -> void:
	if _busy:
		return
	_busy = true

	var mat: ShaderMaterial = _shader_rect.material
	mat.set_shader_parameter("style", int(style))
	mat.set_shader_parameter("progress", 0.0)
	mat.set_shader_parameter("glitch_amount", 0.0)

	# Convert world center (e.g. player) to viewport UV for the iris
	if center_world != Vector2.INF:
		var vp := get_viewport()
		var cam := vp.get_camera_2d()
		var screen_pos := center_world
		if cam:
			screen_pos = vp.get_canvas_transform() * center_world
		var uv := screen_pos / vp.get_visible_rect().size
		mat.set_shader_parameter("center", uv)
	else:
		mat.set_shader_parameter("center", Vector2(0.5, 0.5))

	_shader_rect.visible = true

	if _sfx:
		_sfx.play()

	# --- cover ---
	await _animate_progress(mat, 0.0, 1.0, duration, style)

	# --- swap scene ---
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("SceneTransition: failed to load " + path)
		_shader_rect.visible = false
		_busy = false
		return

	# Wait for the new scene to be ready
	await get_tree().process_frame
	await get_tree().process_frame

	# --- uncover ---
	await _animate_progress(mat, 1.0, 0.0, duration, style, true)
	_shader_rect.visible = false
	_busy = false

func _animate_progress(mat: ShaderMaterial, from: float, to: float, dur: float, style: Style, reverse: bool = false) -> void:
	var tween := create_tween()
	if style == Style.GLITCH:
		# ramp glitch in, then out
		tween.tween_method(func(v: float):
			mat.set_shader_parameter("progress", v)
			var g: float = 1.0 - abs(v * 2.0 - 1.0)   # peaks mid-transition
			mat.set_shader_parameter("glitch_amount", g)
		, from, to, dur)
	else:
		tween.tween_method(func(v: float): mat.set_shader_parameter("progress", v), from, to, dur)
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
