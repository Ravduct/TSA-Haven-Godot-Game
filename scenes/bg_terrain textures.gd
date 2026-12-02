@tool
extends TileMapLayer

@export_group("Overlay Settings")
@export var overlayTexture: Texture2D = preload("res://image assets/jelly texture.png")
@export_range(0.01, 5.0) var overlayScale: float = 0.5  # Lower = larger pattern, Higher = smaller/tiled
@export_range(0.0, 1.0) var overlayStrength: float = 0.8  # How visible the texture blend is
@export var worldSize: float = 256.0  # Base world scaling factor

const TILE_OVERLAY_SHADER := """
shader_type canvas_item;

uniform sampler2D overlay_tex : source_color, repeat_enable, filter_linear_mipmap;
uniform float scale = 0.5;
uniform float strength = 0.8;
uniform vec2 world_size = vec2(256.0);

varying vec2 world_pos;

void vertex() {
	// Perfectly locks the texture coordinates to the tilemap's world position
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

vec3 blendOverlay(vec3 base, vec3 tex) {
	vec3 low = 2.0 * base * tex;
	vec3 high = vec3(1.0) - 2.0 * (vec3(1.0) - base) * (vec3(1.0) - tex);
	return mix(low, high, step(vec3(0.5), base));
}

void fragment() {
	// Only apply overlay where the tile actually exists (alpha > 0)
	if (COLOR.a > 0.0) {
		vec2 uv = world_pos / (world_size * max(scale, 0.01));
		vec4 ov = texture(overlay_tex, uv);
		vec3 base = COLOR.rgb;
		vec3 result = blendOverlay(base, ov.rgb);
		COLOR.rgb = mix(base, result, ov.a * strength);
	}
}
"""

func _ready() -> void:
	setup_overlay_material()

func setup_overlay_material() -> void:
	var mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = TILE_OVERLAY_SHADER
	mat.shader = sh
	
	mat.set_shader_parameter("overlay_tex", overlayTexture)
	mat.set_shader_parameter("scale", overlayScale)
	mat.set_shader_parameter("strength", overlayStrength)
	mat.set_shader_parameter("world_size", Vector2(worldSize, worldSize))
	
	material = mat
