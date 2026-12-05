extends Sprite2D

@export_group("Layers")
@export var waterTileMap: TileMapLayer
@export var foregroundTileMap: TileMapLayer
@export var backgroundTileMap: TileMapLayer
@export var terrainTileMap: TileMapLayer

@export_group("Player & Reveal Settings")
@export var target: Node2D
@export var frontZ: int = 10
@export var clearRadius: float = 300.0
@export var fadeRadius: float = 500.0
@export_range(0.0, 1.0) var minAlpha: float = 0.0
@export var sampleRadius: float = 90.0
@export_range(0.0, 1.0) var darkness: float = 0.35
@export var darkColor: Color = Color(0.0, 0.0, 0.05)
@export var easeSpeed: float = 3.0
@export var overlayLayer: int = 0

@export_group("Texture Settings")
@export var textureFolder: String = "res://image assets/"
@export var textureSuffix: String = " texture"
@export_range(0.01, 5.0) var overlayScale: float = 0.5
@export_range(0.0, 1.0) var overlayStrengthVal: float = 0.8
@export var overlayWorldSize: float = 256.0

@export_group("Movement & Physics")
@export var feetOffset: Vector2 = Vector2(0, 8)
@export var footProbe: float = 6.0
@export var jumpAction: StringName = &"jump"
@export var debugAlwaysJiggle: bool = true # TURNED ON FOR DEBUGGING
@export var groundGrace: float = 0.12
@export var minJumpSpeed: float = 150.0
@export var runRippleSpeed: float = 300.0

@export_group("Water Physics")
@export var swimUpSpeed: float = 150.0
@export var waterGravityScale: float = 0.3
@export var waterMaxFallSpeed: float = 100.0

@export_group("Reach")
@export var reachHops: float = 6.0

@export_group("Held dent")
@export var pressDepth: float = 8.0
@export var dentRadius: float = 600.0
@export var dentSoftness: float = 0.4
@export var dentPull: float = 0.15
@export var pressStiffness: float = 60.0
@export var pressDamping: float = 6.0
@export var maxPress: float = 60.0
@export var followSpeed: float = 8.0

@export_group("Jump")
@export var jumpRadiusScale: float = 0.3
@export var jumpSquashDepth: float = 14.0
@export var jumpRipple: float = 0.15
@export var radiusEase: float = 4.0

@export_group("Landing")
@export var landPress: float = 0.6
@export var landRippleScale: float = 600.0
@export var minLandSpeed: float = 150.0
@export var landCooldown: float = 0.5

@export_group("Ripple wave")
@export var rippleDuration: float = 1.5
@export var maxRipple: float = 1.5
@export var runRipple: float = 0.15
@export var waveRadius: float = 500.0
@export var waveFrequency: float = 90.0
@export var wavePush: float = 25.0

@export_group("Jiggle edges")
@export_range(0.0, 1.0) var edgeLock: float = 1.0

@export_group("Stuck")
@export var stuckJiggleScale: float = 0.2
@export var jiggleScaleEase: float = 6.0

@export_group("Audio Settings")
@export var jumpPitchMin: float = 0.85
@export var jumpPitchMax: float = 1.15
@export var landPitchMin: float = 0.8
@export var landPitchMax: float = 1.1
@export var jumpVolumeDb: float = 0.0
@export var landVolumeDb: float = 0.0
@export var moveMaxVolumeDb: float = 0.0
@export var moveFullSpeed: float = 400.0
@export var moveMinSpeed: float = 20.0
@export var moveVolumeEase: float = 12.0
@export var moveStopDelay: float = 0.25

@export_group("Audio: Water")
@export var moltenJelloSound: AudioStream
@export var waterVolumeDb: float = 0.0
@export var waterFadeSpeed: float = 2.0

@export_group("Audio: Jump Sounds")
@export var jump_default: Array[AudioStream] = []
@export var jump_bouncy: Array[AudioStream] = []
@export var jump_extrabouncy: Array[AudioStream] = []
@export var jump_sticky: Array[AudioStream] = []
@export var jump_ice: Array[AudioStream] = []
@export var jump_hard: Array[AudioStream] = []

@export_group("Audio: Land Sounds")
@export var land_default: Array[AudioStream] = []
@export var land_bouncy: Array[AudioStream] = []
@export var land_extrabouncy: Array[AudioStream] = []
@export var land_sticky: Array[AudioStream] = []
@export var land_ice: Array[AudioStream] = []
@export var land_hard: Array[AudioStream] = []

@export_group("Audio: Move Sounds")
@export var move_default: Array[AudioStream] = []
@export var move_bouncy: Array[AudioStream] = []
@export var move_extrabouncy: Array[AudioStream] = []
@export var move_sticky: Array[AudioStream] = []
@export var move_ice: Array[AudioStream] = []
@export var move_hard: Array[AudioStream] = []

const JIGGLE_TILES := {
	"bouncy": 1.0,
	"extrabouncy": 1.3,
	"sticky": 0.35,
}

const SOUND_TYPES := ["change", "hurt", "ice", "bouncy", "extrabouncy", "moving", "sticky", "hard"]

const UNIFIED_SHADER := """
shader_type canvas_item;

uniform vec2 playerPos = vec2(0.0);
uniform float dentRadius = 300.0;
uniform float dentSoftness = 0.9;
uniform float dentPull = 0.15;
uniform float waveRadius = 500.0;
uniform float press = 0.0;
uniform float strength = 0.0;
uniform float frequency = 25.0;
uniform float push = 25.0;

uniform sampler2D cellData : filter_nearest;
uniform sampler2D reachData : filter_nearest;
uniform vec2 gridOrigin = vec2(0.0);
uniform vec2 cellSize = vec2(100.0);
uniform ivec2 gridMin = ivec2(0);
uniform ivec2 gridSize = ivec2(0);
uniform float edgeLock = 1.0;

uniform sampler2D typeData : filter_nearest;

uniform sampler2D tex1 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D tex2 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D tex3 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D tex4 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D tex5 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D tex6 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D tex7 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D tex8 : source_color, repeat_enable, filter_linear_mipmap;

uniform bool hasTex[8];
uniform float overlayScale = 0.5;
uniform float overlayStrength = 0.8;
uniform float overlayWorldSize = 256.0;

uniform float clearRadius = 300.0;
uniform float fadeRadius = 500.0;
uniform float minAlpha = 0.0;
uniform float reveal = 0.0;
uniform vec2 revealPlayerPos = vec2(0.0);
uniform bool enableReveal = false;

varying vec2 worldPos;

float cornerWeight(vec2 world) {
	vec2 q = (world - gridOrigin) / cellSize;
	ivec2 g = ivec2(round(q));
	float w = 1.0;
	float reach = 0.0;
	bool touchesStatic = false;
	bool hasJiggly = false;
	for (int dy = -1; dy <= 0; dy++) {
		for (int dx = -1; dx <= 0; dx++) {
			ivec2 c = g + ivec2(dx, dy) - gridMin;
			if (c.x < 0 || c.y < 0 || c.x >= gridSize.x || c.y >= gridSize.y) {
				continue;
			}
			vec2 d = texelFetch(cellData, c, 0).rg;
			if (d.g > 0.5) {
				if (d.r < 0.01) {
					touchesStatic = true;
				} else {
					hasJiggly = true;
					w = min(w, d.r);
					reach = max(reach, texelFetch(reachData, c, 0).r);
				}
			}
		}
	}
	if (!hasJiggly) {
		return 0.0;
	}
	if (touchesStatic) {
		return w * reach * (1.0 - edgeLock);
	}
	return w * reach;
}

void vertex() {
	vec2 world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	worldPos = world;
	float w = cornerWeight(world);
	vec2 toVert = world - playerPos;
	float dist = length(toVert);
	vec2 dir = dist > 0.001 ? toVert / dist : vec2(0.0, 1.0);

	float dentFall = 1.0 - smoothstep(0.0, dentRadius, dist);
	dentFall = pow(dentFall, dentSoftness);
	VERTEX.y += press * dentFall * w;
	VERTEX.x -= toVert.x / dentRadius * press * dentFall * dentPull * w;

	float waveFall = 1.0 - smoothstep(0.0, waveRadius, dist);
	float wave = sin(TIME * frequency - dist * 0.15);
	VERTEX += dir * wave * waveFall * strength * push * w;
	VERTEX.y += waveFall * strength * push * 0.5 * w;
}

vec3 blendOverlay(vec3 base, vec3 tex) {
	vec3 low = 2.0 * base * tex;
	vec3 high = vec3(1.0) - 2.0 * (vec3(1.0) - base) * (vec3(1.0) - tex);
	return mix(low, high, step(vec3(0.5), base));
}

vec4 getTexSample(int idx, vec2 uv) {
	if (idx == 0) return texture(tex1, uv);
	if (idx == 1) return texture(tex2, uv);
	if (idx == 2) return texture(tex3, uv);
	if (idx == 3) return texture(tex4, uv);
	if (idx == 4) return texture(tex5, uv);
	if (idx == 5) return texture(tex6, uv);
	if (idx == 6) return texture(tex7, uv);
	if (idx == 7) return texture(tex8, uv);
	return vec4(0.0);
}

void fragment() {
	vec2 g = (worldPos - gridOrigin) / cellSize;
	ivec2 c = ivec2(floor(g)) - gridMin;
	
	if (c.x >= 0 && c.y >= 0 && c.x < gridSize.x && c.y < gridSize.y) {
		int id = int(floor(texelFetch(typeData, c, 0).r * 255.0 + 0.5));
		if (id > 0 && id <= 8) {
			int idx = id - 1;
			if (hasTex[idx]) {
				vec2 uv = worldPos / (overlayWorldSize * max(overlayScale, 0.01));
				vec4 ov = getTexSample(idx, uv);
				vec3 base = COLOR.rgb;
				vec3 result = blendOverlay(base, ov.rgb);
				COLOR.rgb = mix(base, result, ov.a * overlayStrength);
			}
		}
	}

	if (enableReveal) {
		float d = distance(worldPos, revealPlayerPos);
		float fade = smoothstep(clearRadius, clearRadius + fadeRadius, d);
		float seeThrough = mix(minAlpha, 1.0, fade);
		COLOR.a *= mix(1.0, seeThrough, reveal);
	}
}
"""

var body: CharacterBody2D
var jiggleShader: Shader
var baseJiggleMat: ShaderMaterial
var foregroundMat: ShaderMaterial

var allLayers: Array[TileMapLayer] = []
var layerGrids: Dictionary = {}
var reachTex: ImageTexture
var reachKey: String = ""

var lastFloorType: String = ""
var lastFloorJiggly: bool = false
var wasOnFloorRaw: bool = true
var wasGrounded: bool = true
var groundTimer: float = 0.0
var prevVelocity: Vector2 = Vector2.ZERO
var landCd: float = 0.0

var press: float = 0.0
var pressVel: float = 0.0
var ripple: float = 0.0
var radiusScale: float = 1.0
var dentPos: Vector2
var dentPosReady: bool = false
var jiggleScale: float = 1.0

var jumpPlayer: AudioStreamPlayer
var landPlayer: AudioStreamPlayer
var movePlayer: AudioStreamPlayer
var waterPlayer: AudioStreamPlayer
var moveActive: bool = false
var moveType: String = ""
var moveAmount: float = 0.0
var moveIdleTime: float = 0.0

var overlay: ColorRect
var amount: float = 0.0

var is_in_water: bool = false
var water_alpha: float = 0.0

func _ready():
	print("--- JIGGLE SCRIPT STARTING ---")
	var node: Node = get_parent()
	while node != null and not (node is CharacterBody2D):
		node = node.get_parent()
	body = node as CharacterBody2D
	if body == null:
		push_error("JIGGLE ERROR: Could not find CharacterBody2D parent!")
		set_physics_process(false)
		return
	
	print("Found Player CharacterBody2D: ", body.name)
	prevVelocity = body.velocity

	if target == null:
		target = get_tree().current_scene.find_child("player", true, false) as Node2D
		if target: print("Auto-found target: ", target.name)
		else: push_error("JIGGLE ERROR: Could not find 'player' target!")

	jiggleShader = Shader.new()
	jiggleShader.code = UNIFIED_SHADER

	baseJiggleMat = ShaderMaterial.new()
	baseJiggleMat.shader = jiggleShader
	setupMaterialTextures(baseJiggleMat, false)

	foregroundMat = ShaderMaterial.new()
	foregroundMat.shader = jiggleShader
	setupMaterialTextures(foregroundMat, true)

	var root := get_tree().current_scene
	if root == null: root = get_tree().root

	if waterTileMap != null: allLayers.append(waterTileMap)
	if backgroundTileMap != null: allLayers.append(backgroundTileMap)
	if terrainTileMap != null: allLayers.append(terrainTileMap)
	
	for child in root.find_children("*", "TileMapLayer", true, false):
		if child is TileMapLayer and not allLayers.has(child):
			allLayers.append(child)
			
	if foregroundTileMap == null:
		for layer in allLayers:
			if layer.name.to_lower().contains("fore") or layer.z_index > 0:
				foregroundTileMap = layer
				break

	if foregroundTileMap != null:
		foregroundTileMap.z_index = frontZ
		foregroundMat = ShaderMaterial.new()
		foregroundMat.shader = jiggleShader
		setupMaterialTextures(foregroundMat, true)
		if not allLayers.has(foregroundTileMap):
			allLayers.append(foregroundTileMap)

	print("Total Layers found: ", allLayers.size())
	for l in allLayers: print(" - Layer: ", l.name)

	if allLayers.is_empty():
		push_error("JIGGLE ERROR: No TileMapLayers found. Assign them in the Inspector!")
	else:
		applyMaterialsToLayers()
		call_deferred("buildAllJiggleGrids")

	setupAudio()
	buildOverlay()
	print("--- JIGGLE SCRIPT READY ---")

func buildAllJiggleGrids() -> void:
	print("Building Grids...")
	layerGrids.clear()
	var max_w := 100
	var max_h := 100
	for layer in allLayers:
		if layer.tile_set == null: 
			print("Warning: Layer ", layer.name, " has NO TileSet!")
			continue
		var rect := layer.get_used_rect()
		max_w = maxi(max_w, rect.size.x)
		max_h = maxi(max_h, rect.size.y)
		
	var zeros := PackedByteArray()
	zeros.resize(max_w * max_h)
	zeros.fill(0)
	reachTex = ImageTexture.create_from_image(Image.create_from_data(max_w, max_h, false, Image.FORMAT_R8, zeros))

	for layer in allLayers:
		if layer.tile_set == null: continue
		var rect := layer.get_used_rect()
		if rect.size.x <= 0 or rect.size.y <= 0:
			print("Warning: Layer ", layer.name, " has 0 tiles painted.")
			continue
		var hasType := layer.tile_set.has_custom_data_layer_by_name("type")
		if not hasType: print("Warning: Layer ", layer.name, " is MISSING the 'type' custom data layer in its TileSet!")

		var kind_data := PackedByteArray()
		kind_data.resize(rect.size.x * rect.size.y)
		kind_data.fill(0)
		var img := Image.create(rect.size.x, rect.size.y, false, Image.FORMAT_RG8)
		var typeImg := Image.create(rect.size.x, rect.size.y, false, Image.FORMAT_R8)

		for cell in layer.get_used_cells():
			var w: float = 0.0
			var t := ""
			if hasType:
				var data := layer.get_cell_tile_data(cell)
				if data != null:
					var v = data.get_custom_data("type")
					if v is String: t = v
				if JIGGLE_TILES.has(t): w = float(JIGGLE_TILES[t])
			else:
				w = 1.0 
				
			var cx: int = cell.x - rect.position.x
			var cy: int = cell.y - rect.position.y
			img.set_pixel(cx, cy, Color(w, 1.0, 0.0))
			
			var type_id = 0
			for i in range(SOUND_TYPES.size()):
				if SOUND_TYPES[i] == t: type_id = i + 1; break
			typeImg.set_pixel(cx, cy, Color(float(type_id) / 255.0, 0.0, 0.0))
			kind_data[cy * rect.size.x + cx] = 2 if w > 0.01 else 1
			
		var gridTex = ImageTexture.create_from_image(img)
		var typeTex = ImageTexture.create_from_image(typeImg)
		var tilePx := Vector2(layer.tile_set.tile_size)
		var origin := layer.to_global(layer.map_to_local(Vector2i.ZERO) - tilePx * 0.5)

		var mat: ShaderMaterial = layer.material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("cellData", gridTex)
			mat.set_shader_parameter("typeData", typeTex)
			mat.set_shader_parameter("reachData", reachTex)
			mat.set_shader_parameter("gridOrigin", origin)
			mat.set_shader_parameter("cellSize", tilePx * layer.global_scale)
			mat.set_shader_parameter("gridMin", rect.position)
			mat.set_shader_parameter("gridSize", rect.size)
			print("Grid sent to shader for layer: ", layer.name)
		else:
			print("ERROR: Layer ", layer.name, " does NOT have a ShaderMaterial!")

		layerGrids[layer] = { "rect": rect, "kindData": kind_data, "origin": origin, "cellSize": tilePx * layer.global_scale }
	print("Finished building grids.")

# ... ALL OTHER FUNCTIONS (setupMaterialTextures, updateReach, _physics_process, etc.) remain exactly the same as the previous message ...
# (I am keeping them out of this block to save space, but DO NOT delete them from your file!)
