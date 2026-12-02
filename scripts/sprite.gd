extends Sprite2D

<<<<<<< Updated upstream
@export var waterTileMap: TileMapLayer
@export var layerNodeName: String = "terrain"
@export var matchLayerNames: Array[String] = ["bg terrain"]
=======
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
>>>>>>> Stashed changes
@export var feetOffset: Vector2 = Vector2(0, 8)
@export var footProbe: float = 6.0
@export var jumpAction: StringName = &"jump"
@export var debugAlwaysJiggle: bool = false
@export var groundGrace: float = 0.12
@export var minJumpSpeed: float = 150.0
@export var runRippleSpeed: float = 300.0

<<<<<<< Updated upstream
=======
@export_group("Water Physics")
@export var swimUpSpeed: float = 150.0
@export var waterGravityScale: float = 0.3
@export var waterMaxFallSpeed: float = 100.0

>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
@export_group("Audio")
@export var audioFolder: String = "res://audio"
@export var jumpKeyword: String = "jump"
@export var landKeyword: String = "land"
@export var moveKeyword: String = "mov"
=======
@export_group("Audio Settings")
>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
const JIGGLE_TILES := {
	"bouncy": 1.0,
	"extrabouncy": 1.0,
	"sticky": 0.35,
}

const SOUND_TYPES := ["ice", "bouncy", "extrabouncy", "sticky", "hard"]

const JIGGLE_SHADER := """
=======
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
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
uniform sampler2D overlay1 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D overlay2 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D overlay3 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D overlay4 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D overlay5 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D overlay6 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D overlay7 : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D overlay8 : source_color, repeat_enable, filter_linear_mipmap;
uniform float overlayScale[8];
uniform float overlayStrength = 0.6;
uniform int overlayBlend = 0;
uniform float overlayWorldSize = 256.0;

=======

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

>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
vec4 sampleOverlay(int id, vec2 uv, vec2 dx, vec2 dy) {
	if (id == 1) {
		return textureGrad(overlay1, uv, dx, dy);
	} else if (id == 2) {
		return textureGrad(overlay2, uv, dx, dy);
	} else if (id == 3) {
		return textureGrad(overlay3, uv, dx, dy);
	} else if (id == 4) {
		return textureGrad(overlay4, uv, dx, dy);
	} else if (id == 5) {
		return textureGrad(overlay5, uv, dx, dy);
	} else if (id == 6) {
		return textureGrad(overlay6, uv, dx, dy);
	} else if (id == 7) {
		return textureGrad(overlay7, uv, dx, dy);
	} else if (id == 8) {
		return textureGrad(overlay8, uv, dx, dy);
	}
	return vec4(0.0);
}

=======
>>>>>>> Stashed changes
vec3 blendOverlay(vec3 base, vec3 tex) {
	vec3 low = 2.0 * base * tex;
	vec3 high = vec3(1.0) - 2.0 * (vec3(1.0) - base) * (vec3(1.0) - tex);
	return mix(low, high, step(vec3(0.5), base));
}

<<<<<<< Updated upstream
void fragment() {
	vec2 g = (worldPos - gridOrigin) / cellSize;
	ivec2 c = ivec2(floor(g)) - gridMin;
	if (c.x < 0 || c.y < 0 || c.x >= gridSize.x || c.y >= gridSize.y) {
		return;
	}
	int id = int(floor(texelFetch(typeData, c, 0).r * 255.0 + 0.5));
	if (id <= 0) {
		return;
	}
	float sc = max(overlayScale[id - 1], 0.01);
	vec2 uv = worldPos / (overlayWorldSize * sc);
	vec4 ov = sampleOverlay(id, uv, dFdx(uv), dFdy(uv));
	vec3 base = COLOR.rgb;
	vec3 result = ov.rgb;
	if (overlayBlend == 1) {
		result = base * ov.rgb;
	} else if (overlayBlend == 2) {
		result = blendOverlay(base, ov.rgb);
	}
	COLOR.rgb = mix(base, result, ov.a * overlayStrength);
=======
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
>>>>>>> Stashed changes
}
"""

var body: CharacterBody2D
var jiggleShader: Shader
<<<<<<< Updated upstream
var jiggleMat: ShaderMaterial
var gridTex: ImageTexture
var reachTex: ImageTexture
var matchLayers: Array[TileMapLayer] = []

var gridRect: Rect2i = Rect2i()
var kindData: PackedByteArray = PackedByteArray()
=======
var baseJiggleMat: ShaderMaterial
var foregroundMat: ShaderMaterial

var allLayers: Array[TileMapLayer] = []
var layerGrids: Dictionary = {}
var reachTex: ImageTexture
>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
var soundBank: Dictionary = {}
var jumpPlayer: AudioStreamPlayer
var landPlayer: AudioStreamPlayer
var movePlayer: AudioStreamPlayer
=======
var jumpPlayer: AudioStreamPlayer
var landPlayer: AudioStreamPlayer
var movePlayer: AudioStreamPlayer
var waterPlayer: AudioStreamPlayer
>>>>>>> Stashed changes
var moveActive: bool = false
var moveType: String = ""
var moveAmount: float = 0.0
var moveIdleTime: float = 0.0

<<<<<<< Updated upstream
=======
var overlay: ColorRect
var amount: float = 0.0

var is_in_water: bool = false
var water_alpha: float = 0.0

>>>>>>> Stashed changes
func _ready():
	var node: Node = get_parent()
	while node != null and not (node is CharacterBody2D):
		node = node.get_parent()
	body = node as CharacterBody2D
	if body == null:
		push_error("JIGGLE: this script must be on a node under the player CharacterBody2D.")
		set_physics_process(false)
		return
	prevVelocity = body.velocity

<<<<<<< Updated upstream
	jiggleShader = Shader.new()
	jiggleShader.code = JIGGLE_SHADER
	jiggleMat = ShaderMaterial.new()
	jiggleMat.shader = jiggleShader
=======
	if target == null:
		target = get_tree().current_scene.find_child("player", true, false) as Node2D

	jiggleShader = Shader.new()
	jiggleShader.code = UNIFIED_SHADER

	baseJiggleMat = ShaderMaterial.new()
	baseJiggleMat.shader = jiggleShader
	setupMaterialTextures(baseJiggleMat, false)

	foregroundMat = ShaderMaterial.new()
	foregroundMat.shader = jiggleShader
	setupMaterialTextures(foregroundMat, true)
>>>>>>> Stashed changes

	var root := get_tree().current_scene
	if root == null:
		root = get_tree().root
<<<<<<< Updated upstream
	if waterTileMap == null:
		waterTileMap = root.find_child(layerNodeName, true, false) as TileMapLayer
	for layerName in matchLayerNames:
		var found := root.find_child(layerName, true, false) as TileMapLayer
		if found != null and found != waterTileMap:
			matchLayers.append(found)

	if waterTileMap == null:
		push_error("JIGGLE: no TileMapLayer found. Assign one or fix layerNodeName.")
	else:
		applyMaterial()
		call_deferred("buildJiggleGrid")

	setupAudio()
=======

	# 1. Try explicit @export assignments first
	if waterTileMap != null: allLayers.append(waterTileMap)
	if backgroundTileMap != null: allLayers.append(backgroundTileMap)
	if terrainTileMap != null: allLayers.append(terrainTileMap)
	
	# 2. Automatically scan all TileMapLayers in the scene to ensure we miss nothing
	for child in root.find_children("*", "TileMapLayer", true, false):
		if child is TileMapLayer and not allLayers.has(child):
			allLayers.append(child)
			
	# 3. Figure out which one is foreground based on explicit or Z-Index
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

	if allLayers.is_empty():
		push_error("JIGGLE: no TileMapLayers found to apply jiggle physics to.")
	else:
		applyMaterialsToLayers()
		call_deferred("buildAllJiggleGrids")

	setupAudio()
	buildOverlay()

func setupMaterialTextures(mat: ShaderMaterial, revealEnabled: bool) -> void:
	var has_tex_flags: Array[bool] = []
	
	for i in range(SOUND_TYPES.size()):
		var t_name = SOUND_TYPES[i]
		var search_name = "bouncy" if t_name == "extrabouncy" else t_name
		var path = textureFolder.path_join(search_name + textureSuffix + ".png")
		
		var tex: Texture2D = null
		if ResourceLoader.exists(path):
			tex = load(path) as Texture2D
			
		if tex != null:
			mat.set_shader_parameter("tex" + str(i + 1), tex)
			has_tex_flags.append(true)
		else:
			has_tex_flags.append(false)

	mat.set_shader_parameter("hasTex", has_tex_flags)
	mat.set_shader_parameter("overlayScale", overlayScale)
	mat.set_shader_parameter("overlayStrength", overlayStrengthVal)
	mat.set_shader_parameter("overlayWorldSize", overlayWorldSize)
	mat.set_shader_parameter("enableReveal", revealEnabled)
	mat.set_shader_parameter("clearRadius", clearRadius)
	mat.set_shader_parameter("fadeRadius", fadeRadius)
	mat.set_shader_parameter("minAlpha", minAlpha)
>>>>>>> Stashed changes

func getTileType(layer: TileMapLayer, worldPos: Vector2) -> String:
	if layer.tile_set == null or not layer.tile_set.has_custom_data_layer_by_name("type"):
		return ""
	var cell := layer.local_to_map(layer.to_local(worldPos))
	var data := layer.get_cell_tile_data(cell)
	if data == null:
		return ""
	var value = data.get_custom_data("type")
	return value if value is String else ""

<<<<<<< Updated upstream
func buildJiggleGrid() -> void:
	var layer := waterTileMap
	if layer == null or layer.tile_set == null:
		return
	var rect := layer.get_used_rect()
	if rect.size.x <= 0 or rect.size.y <= 0:
		return
	var hasType := layer.tile_set.has_custom_data_layer_by_name("type")
	if not hasType:
		push_warning("JIGGLE: TileSet has no 'type' custom data layer, so every tile will jiggle.")

	gridRect = rect
	kindData = PackedByteArray()
	kindData.resize(rect.size.x * rect.size.y)
	kindData.fill(0)

	var img := Image.create(rect.size.x, rect.size.y, false, Image.FORMAT_RG8)
	for cell in layer.get_used_cells():
		var w: float = 1.0
		if hasType:
			var t := ""
			var data := layer.get_cell_tile_data(cell)
			if data != null:
				var v = data.get_custom_data("type")
				if v is String:
					t = v
			w = float(JIGGLE_TILES.get(t, 0.0))
		var cx: int = cell.x - rect.position.x
		var cy: int = cell.y - rect.position.y
		img.set_pixel(cx, cy, Color(w, 1.0, 0.0))
		kindData[cy * rect.size.x + cx] = 2 if w > 0.01 else 1
	gridTex = ImageTexture.create_from_image(img)

	var zeros := PackedByteArray()
	zeros.resize(rect.size.x * rect.size.y)
	zeros.fill(0)
	reachTex = ImageTexture.create_from_image(Image.create_from_data(rect.size.x, rect.size.y, false, Image.FORMAT_R8, zeros))
	reachKey = ""

	var tilePx := Vector2(layer.tile_set.tile_size)
	var origin := layer.to_global(layer.map_to_local(Vector2i.ZERO) - tilePx * 0.5)
	jiggleMat.set_shader_parameter("cellData", gridTex)
	jiggleMat.set_shader_parameter("reachData", reachTex)
	jiggleMat.set_shader_parameter("gridOrigin", origin)
	jiggleMat.set_shader_parameter("cellSize", tilePx * layer.global_scale)
	jiggleMat.set_shader_parameter("gridMin", rect.position)
	jiggleMat.set_shader_parameter("gridSize", rect.size)

func kindAt(cell: Vector2i) -> int:
	var x: int = cell.x - gridRect.position.x
	var y: int = cell.y - gridRect.position.y
	if x < 0 or y < 0 or x >= gridRect.size.x or y >= gridRect.size.y:
		return 0
	return kindData[y * gridRect.size.x + x]

func touchedJigglyCells(onFloorRaw: bool) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for i in body.get_slide_collision_count():
		var c := body.get_slide_collision(i)
		if c.get_collider() != waterTileMap:
			continue
		var cell := waterTileMap.local_to_map(waterTileMap.to_local(c.get_position() - c.get_normal() * 2.0))
		if kindAt(cell) == 2 and not cells.has(cell):
			cells.append(cell)
	if onFloorRaw:
		var probeCell := waterTileMap.local_to_map(waterTileMap.to_local(body.global_position + feetOffset + Vector2(0.0, footProbe)))
		if kindAt(probeCell) == 2 and not cells.has(probeCell):
			cells.append(probeCell)
	return cells

func updateReach(onFloorRaw: bool) -> void:
	if waterTileMap == null or kindData.is_empty() or reachTex == null:
		return
	var sources := touchedJigglyCells(onFloorRaw)
	if sources.is_empty():
		return
=======
func buildAllJiggleGrids() -> void:
	layerGrids.clear()
	
	var max_w := 100
	var max_h := 100
	for layer in allLayers:
		if layer.tile_set == null: continue
		var rect := layer.get_used_rect()
		max_w = maxi(max_w, rect.size.x)
		max_h = maxi(max_h, rect.size.y)
		
	var zeros := PackedByteArray()
	zeros.resize(max_w * max_h)
	zeros.fill(0)
	reachTex = ImageTexture.create_from_image(Image.create_from_data(max_w, max_h, false, Image.FORMAT_R8, zeros))

	for layer in allLayers:
		if layer.tile_set == null:
			continue
		var rect := layer.get_used_rect()
		if rect.size.x <= 0 or rect.size.y <= 0:
			continue
		var hasType := layer.tile_set.has_custom_data_layer_by_name("type")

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
					if v is String:
						t = v
				if JIGGLE_TILES.has(t):
					w = float(JIGGLE_TILES[t])
			else:
				w = 1.0 # Fallback for layers without the custom data
				
			var cx: int = cell.x - rect.position.x
			var cy: int = cell.y - rect.position.y
			img.set_pixel(cx, cy, Color(w, 1.0, 0.0))
			
			var type_id = 0
			for i in range(SOUND_TYPES.size()):
				if SOUND_TYPES[i] == t:
					type_id = i + 1
					break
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

		layerGrids[layer] = {
			"rect": rect,
			"kindData": kind_data,
			"origin": origin,
			"cellSize": tilePx * layer.global_scale
		}

func applyMaterialsToLayers() -> void:
	for layer in allLayers:
		if layer != null:
			layer.use_parent_material = false
			if layer == foregroundTileMap:
				layer.material = foregroundMat
			else:
				var mat = baseJiggleMat.duplicate()
				layer.material = mat

func buildOverlay() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = overlayLayer
	overlay = ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.color = Color(darkColor.r, darkColor.g, darkColor.b, 0.0)
	canvas.add_child(overlay)
	get_tree().current_scene.add_child.call_deferred(canvas)

func kindAt(layer: TileMapLayer, cell: Vector2i) -> int:
	if not layerGrids.has(layer):
		return 0
	var info: Dictionary = layerGrids[layer]
	var rect: Rect2i = info["rect"]
	var kind_data: PackedByteArray = info["kindData"]
	var x: int = cell.x - rect.position.x
	var y: int = cell.y - rect.position.y
	if x < 0 or y < 0 or x >= rect.size.x or y >= rect.size.y:
		return 0
	return kind_data[y * rect.size.x + x]

func updateReach(onFloorRaw: bool) -> void:
	if allLayers.is_empty() or reachTex == null:
		return
	var sources: Array[Vector2i] = []
	
	for layer in allLayers:
		if layer == foregroundTileMap: continue
		sources.append_array(touchedJigglyCells(layer))
		
	if sources.is_empty():
		return
		
>>>>>>> Stashed changes
	var parts: Array[String] = []
	for s in sources:
		parts.append(str(s.x, ",", s.y))
	parts.sort()
	var key := ";".join(parts)
	if key == reachKey:
		return
	reachKey = key
<<<<<<< Updated upstream
	rebuildReach(sources)

func rebuildReach(sources: Array[Vector2i]) -> void:
	var w: int = gridRect.size.x
	var h: int = gridRect.size.y
=======
	
	rebuildReach(allLayers[0], sources)

func touchedJigglyCells(layer: TileMapLayer) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for i in body.get_slide_collision_count():
		var c := body.get_slide_collision(i)
		if c.get_collider() != layer:
			continue
		var cell := layer.local_to_map(layer.to_local(c.get_position() - c.get_normal() * 2.0))
		if kindAt(layer, cell) == 2 and not cells.has(cell):
			cells.append(cell)
	var onFloorRaw := body.is_on_floor()
	if onFloorRaw:
		var probeCell := layer.local_to_map(layer.to_local(body.global_position + feetOffset + Vector2(0.0, footProbe)))
		if kindAt(layer, probeCell) == 2 and not cells.has(probeCell):
			cells.append(probeCell)
	return cells

func rebuildReach(layer: TileMapLayer, sources: Array[Vector2i]) -> void:
	if not layerGrids.has(layer): return
	var info: Dictionary = layerGrids[layer]
	var rect: Rect2i = info["rect"]
	var kind_data: PackedByteArray = info["kindData"]
	var w: int = rect.size.x
	var h: int = rect.size.y
	
>>>>>>> Stashed changes
	var dist := PackedFloat32Array()
	dist.resize(w * h)
	dist.fill(-1.0)
	var queue: Array[Vector2i] = []
	for s in sources:
<<<<<<< Updated upstream
		var sx: int = s.x - gridRect.position.x
		var sy: int = s.y - gridRect.position.y
		dist[sy * w + sx] = 0.0
		queue.append(Vector2i(sx, sy))
=======
		var sx: int = s.x - rect.position.x
		var sy: int = s.y - rect.position.y
		if sx >= 0 and sy >= 0 and sx < w and sy < h:
			dist[sy * w + sx] = 0.0
			queue.append(Vector2i(sx, sy))
>>>>>>> Stashed changes

	var head := 0
	while head < queue.size():
		var cur := queue[head]
		head += 1
		var d: float = dist[cur.y * w + cur.x]
		if d >= reachHops:
			continue
		for oy in range(-1, 2):
			for ox in range(-1, 2):
				if ox == 0 and oy == 0:
					continue
				var nx: int = cur.x + ox
				var ny: int = cur.y + oy
				if nx < 0 or ny < 0 or nx >= w or ny >= h:
					continue
				var ni: int = ny * w + nx
<<<<<<< Updated upstream
				if dist[ni] >= 0.0 or kindData[ni] != 2:
=======
				if dist[ni] >= 0.0 or kind_data[ni] != 2:
>>>>>>> Stashed changes
					continue
				dist[ni] = d + 1.0
				queue.append(Vector2i(nx, ny))

	var bytes := PackedByteArray()
	bytes.resize(w * h)
	for i in w * h:
		var v := 0.0
		if dist[i] >= 0.0:
			var t := clampf(dist[i] / maxf(reachHops, 0.001), 0.0, 1.0)
			v = 1.0 - t * t * (3.0 - 2.0 * t)
		bytes[i] = int(round(v * 255.0))
<<<<<<< Updated upstream
	reachTex.update(Image.create_from_data(w, h, false, Image.FORMAT_R8, bytes))

func applyMaterial() -> void:
	if waterTileMap == null:
		return
	waterTileMap.use_parent_material = false
	if waterTileMap.material != jiggleMat:
		waterTileMap.material = jiggleMat
	for layer in matchLayers:
		layer.use_parent_material = false
		if layer.material != jiggleMat:
			layer.material = jiggleMat
=======
		
	var img := Image.create_from_data(w, h, false, Image.FORMAT_R8, bytes)
	reachTex.set_image(img)

func hasTile(worldPos: Vector2) -> bool:
	if foregroundTileMap == null:
		return false
	return foregroundTileMap.get_cell_source_id(foregroundTileMap.local_to_map(foregroundTileMap.to_local(worldPos))) != -1

func coverage() -> float:
	if target == null:
		return 0.0
	var center := target.global_position
	var hits := 0
	if hasTile(center):
		hits += 1
	for i in 8:
		var angle := TAU * float(i) / 8.0
		if hasTile(center + Vector2(cos(angle), sin(angle)) * sampleRadius):
			hits += 1
	return float(hits) / 9.0
>>>>>>> Stashed changes

func addRipple(amount: float) -> void:
	ripple = minf(ripple + amount, maxRipple)

func setupAudio() -> void:
<<<<<<< Updated upstream
	soundBank = {
		"jump": loadSoundBank(jumpKeyword),
		"land": loadSoundBank(landKeyword),
		"move": loadSoundBank(moveKeyword),
	}

	jumpPlayer = AudioStreamPlayer.new()
	landPlayer = AudioStreamPlayer.new()
	movePlayer = AudioStreamPlayer.new()
	add_child(jumpPlayer)
	add_child(landPlayer)
	add_child(movePlayer)
=======
	jumpPlayer = AudioStreamPlayer.new()
	landPlayer = AudioStreamPlayer.new()
	movePlayer = AudioStreamPlayer.new()
	waterPlayer = AudioStreamPlayer.new()
	
	add_child(jumpPlayer)
	add_child(landPlayer)
	add_child(movePlayer)
	add_child(waterPlayer)
>>>>>>> Stashed changes

	jumpPlayer.volume_db = jumpVolumeDb
	landPlayer.volume_db = landVolumeDb
	movePlayer.volume_db = -80.0
	movePlayer.finished.connect(onMoveFinished)
<<<<<<< Updated upstream

func soundTypeOf(fileLower: String) -> String:
	var best := "default"
	var bestLen := 0
	for t in SOUND_TYPES:
		if fileLower.contains(t) and t.length() > bestLen:
			best = t
			bestLen = t.length()
	return best

func loadSoundBank(keyword: String) -> Dictionary:
	var bank := {}
	var dir := DirAccess.open(audioFolder)
	if dir == null:
		push_warning("AUDIO: folder not found: " + audioFolder)
		return bank

	var seen := {}
	for file in dir.get_files():
		var f := file.trim_suffix(".import").trim_suffix(".remap")
		var ext := f.get_extension().to_lower()
		if ext != "wav" and ext != "ogg" and ext != "mp3":
			continue
		var lower := f.to_lower()
		if not lower.contains(keyword.to_lower()):
			continue
		if seen.has(f):
			continue
		seen[f] = true
		var res: Resource = load(audioFolder.path_join(f))
		if res is AudioStream:
			var s: AudioStream = res as AudioStream
			if keyword == moveKeyword:
				s = makeLoop(s)
			var key := soundTypeOf(lower)
			if not bank.has(key):
				bank[key] = []
			bank[key].append(s)

	if bank.is_empty():
		push_warning("AUDIO: no files containing '" + keyword + "' in " + audioFolder)
	return bank
=======
	
	if moltenJelloSound != null:
		waterPlayer.stream = makeLoop(moltenJelloSound)
		waterPlayer.volume_db = -80.0
		waterPlayer.play()
		waterPlayer.stream_paused = true
>>>>>>> Stashed changes

func makeLoop(s: AudioStream) -> AudioStream:
	var c: AudioStream = s.duplicate() as AudioStream
	if c is AudioStreamOggVorbis:
		(c as AudioStreamOggVorbis).loop = true
	elif c is AudioStreamMP3:
		(c as AudioStreamMP3).loop = true
	elif c is AudioStreamWAV:
		var w: AudioStreamWAV = c as AudioStreamWAV
		if w.format == AudioStreamWAV.FORMAT_8_BITS or w.format == AudioStreamWAV.FORMAT_16_BITS:
			var bytes: int = 2 if w.format == AudioStreamWAV.FORMAT_16_BITS else 1
			var channels: int = 2 if w.stereo else 1
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_begin = 0
<<<<<<< Updated upstream
			w.loop_end = w.data.size() / (bytes * channels)
	return c

func soundList(action: String, tileType: String) -> Array:
	var bank: Dictionary = soundBank.get(action, {})
	var list: Array = bank.get(tileType, [])
	if list.is_empty():
		list = bank.get("default", [])
=======
			w.loop_end = int(w.data.size() / (bytes * channels))
	return c

func getAudioList(action: String, tileType: String) -> Array[AudioStream]:
	var list: Array[AudioStream] = []
	
	if action == "jump":
		if tileType == "bouncy": list = jump_bouncy
		elif tileType == "extrabouncy": list = jump_extrabouncy
		elif tileType == "sticky": list = jump_sticky
		elif tileType == "ice": list = jump_ice
		elif tileType == "hard": list = jump_hard
	elif action == "land":
		if tileType == "bouncy": list = land_bouncy
		elif tileType == "extrabouncy": list = land_extrabouncy
		elif tileType == "sticky": list = land_sticky
		elif tileType == "ice": list = land_ice
		elif tileType == "hard": list = land_hard
	elif action == "move":
		if tileType == "bouncy": list = move_bouncy
		elif tileType == "extrabouncy": list = move_extrabouncy
		elif tileType == "sticky": list = move_sticky
		elif tileType == "ice": list = move_ice
		elif tileType == "hard": list = move_hard

	if list.is_empty():
		if action == "jump": list = jump_default
		elif action == "land": list = land_default
		elif action == "move": list = move_default
		
>>>>>>> Stashed changes
	return list

func playSound(player: AudioStreamPlayer, action: String, tileType: String, pitchMin: float, pitchMax: float) -> void:
	if player == null:
		return
<<<<<<< Updated upstream
	var list := soundList(action, tileType)
=======
	var list := getAudioList(action, tileType)
>>>>>>> Stashed changes
	if list.is_empty():
		return
	player.stream = list.pick_random()
	player.pitch_scale = randf_range(pitchMin, pitchMax)
	player.play()

func startMoveStream() -> void:
	moveType = lastFloorType
<<<<<<< Updated upstream
	var list := soundList("move", moveType)
	if list.is_empty():
		return
	movePlayer.stream = list.pick_random()
=======
	var list := getAudioList("move", moveType)
	if list.is_empty():
		return
	var stream = list.pick_random()
	movePlayer.stream = makeLoop(stream)
>>>>>>> Stashed changes
	movePlayer.play()

func stopMoveSound() -> void:
	moveActive = false
	moveAmount = 0.0
	if movePlayer != null:
		movePlayer.stop()

func onMoveFinished() -> void:
	if moveActive:
		startMoveStream()

func updateMoveSound(delta: float, grounded: bool, speedX: float) -> void:
	if movePlayer == null:
		return

	var spd: float = absf(speedX)
<<<<<<< Updated upstream
	var wantsSound: bool = grounded and spd > moveMinSpeed and not soundList("move", lastFloorType).is_empty()
=======
	var wantsSound: bool = grounded and spd > moveMinSpeed and not getAudioList("move", lastFloorType).is_empty()
>>>>>>> Stashed changes

	if wantsSound:
		moveIdleTime = 0.0
		if not moveActive:
			moveActive = true
			moveAmount = 0.0
			startMoveStream()
		elif moveType != lastFloorType:
			startMoveStream()
	else:
		moveIdleTime += delta
		if moveActive and moveIdleTime > moveStopDelay:
			stopMoveSound()
			return

	if moveActive:
		var target: float = clampf(spd / moveFullSpeed, 0.0, 1.0) if wantsSound else 0.0
		moveAmount = lerpf(moveAmount, target, 1.0 - exp(-moveVolumeEase * delta))
		movePlayer.volume_db = linear_to_db(maxf(moveAmount, 0.0001)) + moveMaxVolumeDb

func updateFloorType(onFloorRaw: bool) -> void:
	var found := false
	var tile := ""
<<<<<<< Updated upstream
	for i in body.get_slide_collision_count():
		var c := body.get_slide_collision(i)
		if c.get_normal().y < -0.5 and c.get_collider() is TileMapLayer:
			tile = getTileType(c.get_collider() as TileMapLayer, c.get_position() - c.get_normal() * 2.0)
			found = true
	if not found and onFloorRaw and waterTileMap != null:
		tile = getTileType(waterTileMap, body.global_position + feetOffset + Vector2(0.0, footProbe))
		found = true
=======
	
	if foregroundTileMap != null:
		var probe := body.global_position + feetOffset + Vector2(0.0, footProbe)
		var fg_tile = getTileType(foregroundTileMap, probe)
		if fg_tile != "":
			tile = fg_tile
			found = true
			
	if not found:
		for i in body.get_slide_collision_count():
			var c := body.get_slide_collision(i)
			if c.get_normal().y < -0.5 and c.get_collider() is TileMapLayer:
				var c_tile = getTileType(c.get_collider() as TileMapLayer, c.get_position() - c.get_normal() * 2.0)
				if c_tile != "":
					tile = c_tile
					found = true
					break
					
	if not found and onFloorRaw:
		for layer in allLayers:
			if layer == foregroundTileMap: continue
			var probe := body.global_position + feetOffset + Vector2(0.0, footProbe)
			var probe_tile = getTileType(layer, probe)
			if probe_tile != "":
				tile = probe_tile
				found = true
				break
		
>>>>>>> Stashed changes
	if found:
		lastFloorType = tile
		lastFloorJiggly = JIGGLE_TILES.has(tile)

<<<<<<< Updated upstream
func _physics_process(delta: float):
	var vel := body.velocity
=======
func checkWater() -> void:
	if waterTileMap == null:
		waterTileMap = get_tree().current_scene.find_child("water", true, false) as TileMapLayer
		if waterTileMap == null:
			is_in_water = false
			return
			
	var check_pos = body.global_position + feetOffset
	var cell = waterTileMap.local_to_map(waterTileMap.to_local(check_pos))
	is_in_water = waterTileMap.get_cell_source_id(cell) != -1

func updateWaterAudio(delta: float) -> void:
	if waterPlayer == null or waterPlayer.stream == null:
		return
		
	var target_alpha = 1.0 if is_in_water else 0.0
	water_alpha = move_toward(water_alpha, target_alpha, waterFadeSpeed * delta)
	
	if water_alpha > 0.01:
		if waterPlayer.stream_paused:
			waterPlayer.stream_paused = false
		waterPlayer.volume_db = linear_to_db(water_alpha) + waterVolumeDb
	else:
		if not waterPlayer.stream_paused:
			waterPlayer.stream_paused = true
			waterPlayer.volume_db = -80.0

func _physics_process(delta: float):
	var vel := body.velocity
	checkWater()

	if is_in_water:
		if vel.y > waterMaxFallSpeed:
			body.velocity.y = move_toward(vel.y, waterMaxFallSpeed, 500 * delta)
		if Input.is_action_pressed(jumpAction):
			body.velocity.y = move_toward(body.velocity.y, -swimUpSpeed, 600 * delta)

>>>>>>> Stashed changes
	var onFloorRaw := body.is_on_floor()
	landCd = maxf(landCd - delta, 0.0)

	updateFloorType(onFloorRaw)
	updateReach(onFloorRaw)

	if onFloorRaw:
		groundTimer = groundGrace
	else:
		groundTimer = maxf(groundTimer - delta, 0.0)
	var grounded: bool = groundTimer > 0.0

	var jumped: bool = wasOnFloorRaw and not onFloorRaw and vel.y < -minJumpSpeed and Input.is_action_pressed(jumpAction)
<<<<<<< Updated upstream
	if jumped:
=======
	if jumped and not is_in_water:
>>>>>>> Stashed changes
		groundTimer = 0.0
		grounded = false
		playSound(jumpPlayer, "jump", lastFloorType, jumpPitchMin, jumpPitchMax)
		if lastFloorJiggly:
			press = jumpSquashDepth
			pressVel = 0.0
			radiusScale = jumpRadiusScale
			addRipple(jumpRipple)

	var landed: bool = grounded and not wasGrounded and absf(prevVelocity.y) > minLandSpeed
<<<<<<< Updated upstream
	if landed:
=======
	if landed and not is_in_water:
>>>>>>> Stashed changes
		playSound(landPlayer, "land", lastFloorType, landPitchMin, landPitchMax)
		if lastFloorJiggly and landCd <= 0.0:
			landCd = landCooldown
			dentPos = body.global_position + feetOffset
			radiusScale = 1.0
			pressVel += absf(prevVelocity.y) * landPress
			addRipple(clampf(absf(prevVelocity.y) / landRippleScale, 0.3, maxRipple))
	elif onFloorRaw and absf(vel.x) > 20.0 and lastFloorJiggly:
		addRipple(minf(absf(vel.x) / runRippleSpeed, 1.0) * runRipple * delta)

	wasGrounded = grounded
	wasOnFloorRaw = onFloorRaw
	prevVelocity = vel

	updateJelly(delta, grounded)
	updateMoveSound(delta, grounded, vel.x)
<<<<<<< Updated upstream
=======
	updateWaterAudio(delta)
>>>>>>> Stashed changes

func updateJelly(delta: float, grounded: bool) -> void:
	if debugAlwaysJiggle:
		ripple = absf(sin(Time.get_ticks_msec() / 200.0))
	else:
		ripple *= exp(-3.0 * delta / maxf(rippleDuration, 0.01))
		if ripple < 0.005:
			ripple = 0.0

	var targetScale := 1.0 if grounded else jumpRadiusScale
	radiusScale = lerpf(radiusScale, targetScale, 1.0 - exp(-radiusEase * delta))

<<<<<<< Updated upstream
	var target := pressDepth if (grounded and lastFloorJiggly) else 0.0
	pressVel += ((target - press) * pressStiffness - pressVel * pressDamping) * delta
	press += pressVel * delta
	press = clampf(press, -maxPress, maxPress)
	if absf(target - press) < 0.05 and absf(pressVel) < 0.5:
		press = target
		pressVel = 0.0

	if waterTileMap == null:
=======
	var targetPress := pressDepth if (grounded and lastFloorJiggly) else 0.0
	pressVel += ((targetPress - press) * pressStiffness - pressVel * pressDamping) * delta
	press += pressVel * delta
	press = clampf(press, -maxPress, maxPress)
	if absf(targetPress - press) < 0.05 and absf(pressVel) < 0.5:
		press = targetPress
		pressVel = 0.0

	if allLayers.is_empty():
>>>>>>> Stashed changes
		return

	var feet := body.global_position + feetOffset
	if not dentPosReady:
		dentPos = feet
		dentPosReady = true
	if grounded:
		dentPos = dentPos.lerp(feet, 1.0 - exp(-followSpeed * delta))

	var isStuck: bool = body.get("stuck") == true
	var targetJiggle := stuckJiggleScale if isStuck else 1.0
	jiggleScale = lerpf(jiggleScale, targetJiggle, 1.0 - exp(-jiggleScaleEase * delta))
	var radiusMul: float = maxf(jiggleScale, 0.05)

<<<<<<< Updated upstream
	applyMaterial()
	jiggleMat.set_shader_parameter("playerPos", dentPos)
	jiggleMat.set_shader_parameter("dentRadius", dentRadius * radiusScale * radiusMul)
	jiggleMat.set_shader_parameter("dentSoftness", dentSoftness)
	jiggleMat.set_shader_parameter("dentPull", dentPull * jiggleScale)
	jiggleMat.set_shader_parameter("waveRadius", waveRadius * radiusScale * radiusMul)
	jiggleMat.set_shader_parameter("press", press * jiggleScale)
	jiggleMat.set_shader_parameter("strength", ripple * jiggleScale)
	jiggleMat.set_shader_parameter("frequency", waveFrequency)
	jiggleMat.set_shader_parameter("edgeLock", edgeLock)
	jiggleMat.set_shader_parameter("push", wavePush * jiggleScale)
=======
	if target != null:
		amount = lerpf(amount, coverage(), 1.0 - exp(-easeSpeed * delta))
		var eased := amount * amount * (3.0 - 2.0 * amount)

		if overlay != null:
			overlay.color = Color(darkColor.r, darkColor.g, darkColor.b, darkness * eased)

		var active_mats: Array[ShaderMaterial] = []
		for layer in allLayers:
			if layer != null and layer.material is ShaderMaterial:
				active_mats.append(layer.material)
		if foregroundTileMap != null and foregroundTileMap.material is ShaderMaterial:
			active_mats.append(foregroundTileMap.material)

		for mat in active_mats:
			mat.set_shader_parameter("playerPos", dentPos)
			mat.set_shader_parameter("dentRadius", dentRadius * radiusScale * radiusMul)
			mat.set_shader_parameter("dentSoftness", dentSoftness)
			mat.set_shader_parameter("dentPull", dentPull * jiggleScale)
			mat.set_shader_parameter("waveRadius", waveRadius * radiusScale * radiusMul)
			mat.set_shader_parameter("press", press * jiggleScale)
			mat.set_shader_parameter("strength", ripple * jiggleScale)
			mat.set_shader_parameter("frequency", waveFrequency)
			mat.set_shader_parameter("edgeLock", edgeLock)
			mat.set_shader_parameter("push", wavePush * jiggleScale)
			mat.set_shader_parameter("clearRadius", clearRadius)
			mat.set_shader_parameter("fadeRadius", fadeRadius)
			mat.set_shader_parameter("minAlpha", minAlpha)
			mat.set_shader_parameter("reveal", eased)
			mat.set_shader_parameter("revealPlayerPos", target.global_position)
>>>>>>> Stashed changes
