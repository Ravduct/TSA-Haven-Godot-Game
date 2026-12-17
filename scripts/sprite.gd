extends Sprite2D

@export_group("Player & Reveal Settings")
@export var frontZ: int = 10
@export var clearRadius: float = 300.0
@export var fadeRadius: float = 500.0
@export_range(0.0, 1.0) var minAlpha: float = 0.0
@export var sampleRadius: float = 90.0
@export_range(0.0, 1.0) var darkness: float = 0.35
@export var darkColor: Color = Color(0.0, 0.0, 0.05)
@export var easeSpeed: float = 3.0
@export var overlayLayer: int = 0

@export_group("Layer Exclusions")
@export var excludedLayerNames: Array[String] = ["Water", "WaterLayer"]
@export var excludedLayerGroup: StringName = &"no_jiggle"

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
@export var debugAlwaysJiggle: bool = false
@export var groundGrace: float = 0.12
@export var minJumpSpeed: float = 120.0
@export var runRippleSpeed: float = 320.0
@export var walkDipDepth: float = 8.5
@export var walkDipEase: float = 5.0

@export_group("Reach")
@export var reachHops: float = 6.0
@export var reachDecaySpeed: float = 4.2
@export var reachUpdateInterval: float = 0.08

@export_group("Held dent")
@export var pressDepth: float = 4.5
@export var dentRadius: float = 720.0
@export var dentSoftness: float = 0.88
@export var dentPull: float = 0.16
@export var pressStiffness: float = 14.0
@export var pressDamping: float = 4.6
@export var maxPress: float = 180.0
@export var followSpeed: float = 5.5

@export_group("Impact Scaling (Bigger Hit = More Force)")
@export var minImpactSpeed: float = 140.0
@export var maxImpactSpeed: float = 900.0
@export var lightHitScale: float = 0.25
@export var heavyHitScale: float = 2.35
@export var hitKickScale: float = 0.12
@export var hitSettleSpeed: float = 5.5
@export var jelloOvershootMul: float = 0.55
@export var jelloWobbleDecay: float = 4.5
@export var jelloWaveFreq: float = 16.0
@export var jelloRingSpeed: float = 8.5

@export_group("Jump")
@export var jumpRadiusScale: float = 0.78
@export var jumpSquashDepth: float = 10.5
@export var jumpRipple: float = 0.16
@export var radiusEase: float = 2.8

@export_group("Landing")
@export var landPress: float = 0.32
@export var landRippleScale: float = 620.0
@export var minLandSpeed: float = 110.0
@export var landCooldown: float = 0.05

@export_group("Ripple wave")
@export var rippleDuration: float = 0.65
@export var maxRipple: float = 3.0
@export var runRipple: float = 0.11
@export var waveRadius: float = 700.0
@export var waveFrequency: float = 16.0
@export var wavePush: float = 18.0

@export_group("Jiggle edges")
@export_range(0.0, 1.0) var edgeLock: float = 0.88

@export_group("Stuck")
@export var stuckJiggleScale: float = 0.25
@export var jiggleScaleEase: float = 4.0

@export_group("Audio Settings")
@export var sfxPlayer: AudioStreamPlayer
@export var audioBus: StringName = &"SFX"
@export var jumpPitchMin: float = 0.85
@export var jumpPitchMax: float = 1.15
@export var landPitchMin: float = 0.8
@export var landPitchMax: float = 1.1
@export var jumpVolumeDb: float = 0.0
@export var landVolumeDb: float = 0.0
@export var moveMaxVolumeDb: float = 0.0
@export var moveMinDb: float = -24.0
@export var moveFullSpeed: float = 400.0
@export var moveMinSpeed: float = 20.0
@export var moveVolumeEase: float = 12.0
@export var moveStopDelay: float = 0.25
@export var debugAudioLogs: bool = false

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
	"bouncy": 1.1,
	"extrabouncy": 1.35,
	"sticky": 0.4,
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
var target: Node2D
var jiggleShader: Shader
var baseJiggleMat: ShaderMaterial
var foregroundMat: ShaderMaterial

var allLayers: Array[TileMapLayer] = []
<<<<<<< Updated upstream
=======
var waterLayers: Array[TileMapLayer] = []
var activeMats: Array[ShaderMaterial] = []
>>>>>>> Stashed changes
var layerGrids: Dictionary = {}
var reachTex: ImageTexture
var reachKey: String = ""

var foregroundTileMap: TileMapLayer

var lastFloorType: String = ""
var lastFloorJiggly: bool = false
var wasOnFloorRaw: bool = true
var wasGrounded: bool = true
var groundTimer: float = 0.0
var prevVelocity: Vector2 = Vector2.ZERO
var landCd: float = 0.0
var jumpSoundCd: float = 0.0
var reachTimer: float = 0.0
var forceReachStamp: bool = false

var press: float = 0.0
var pressVel: float = 0.0
var hitPressCarry: float = 0.0
var walkDipCurrent: float = 0.0
var ripple: float = 0.0
var jelloWobble: float = 0.0
var jelloPhase: float = 0.0
var radiusScale: float = 1.0
var dentPos: Vector2
var smoothedDentPos: Vector2
var dentPosReady: bool = false
var jiggleScale: float = 1.0

var lastSentPress: float = INF
var lastSentRipple: float = INF
var lastSentPush: float = INF
var lastSentDentPos: Vector2 = Vector2(INF, INF)

var boingRef: AudioStreamPlayer2D
var resolvedBus: StringName = &"Master"
var activeMovePlayer: AudioStreamPlayer2D
var moveActive: bool = false
var moveType: String = ""
var moveAmount: float = 0.0
var moveIdleTime: float = 0.0

var overlay: ColorRect
var amount: float = 0.0
var coverageTimer: float = 0.0

func _ready():
	var node: Node = get_parent()
	while node != null and not (node is CharacterBody2D):
		node = node.get_parent()
	body = node as CharacterBody2D
	if body == null:
		push_error("JIGGLE ERROR: Script must be under the Player CharacterBody2D.")
		set_physics_process(false)
		return
	prevVelocity = body.velocity
	target = body

	var root := get_tree().current_scene
	for child in root.find_children("*", "TileMapLayer", true, false):
		if child is TileMapLayer and not isExcluded(child):
			allLayers.append(child)
			var name_lower = child.name.to_lower()
			if "fore" in name_lower or child.z_index > 0:
				foregroundTileMap = child

	if foregroundTileMap != null:
		foregroundTileMap.z_index = frontZ

	jiggleShader = Shader.new()
	jiggleShader.code = UNIFIED_SHADER

	baseJiggleMat = ShaderMaterial.new()
	baseJiggleMat.shader = jiggleShader
	setupMaterialTextures(baseJiggleMat, false)

	foregroundMat = ShaderMaterial.new()
	foregroundMat.shader = jiggleShader
	setupMaterialTextures(foregroundMat, true)

	if allLayers.is_empty():
		push_error("JIGGLE: no TileMapLayers found in the scene (excluding excluded layers)!")
	else:
		applyMaterialsToLayers()
		call_deferred("buildAllJiggleGrids")

	setupAudio()
	buildOverlay()

func isExcluded(layer: TileMapLayer) -> bool:
	if layer == null:
		return true
	if layer.is_in_group(excludedLayerGroup):
		return true
	for n in excludedLayerNames:
		if layer.name.to_lower() == String(n).to_lower():
			return true
	return false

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

func getTileType(layer: TileMapLayer, worldPos: Vector2) -> String:
	if layer.tile_set == null or not layer.tile_set.has_custom_data_layer_by_name("type"):
		return ""
	var cell := layer.local_to_map(layer.to_local(worldPos))
	var data := layer.get_cell_tile_data(cell)
	if data == null: return ""
	var value = data.get_custom_data("type")
	return value if value is String else ""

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
		if layer.tile_set == null: continue
		var rect := layer.get_used_rect()
		if rect.size.x <= 0 or rect.size.y <= 0: continue
		var cell_count := rect.size.x * rect.size.y
		
		var hasType := layer.tile_set.has_custom_data_layer_by_name("type")
		var kind_data := PackedByteArray()
		kind_data.resize(cell_count)
		kind_data.fill(0)

		var reach_accum := PackedFloat32Array()
		reach_accum.resize(cell_count)
		reach_accum.fill(0.0)

		var reach_bytes := PackedByteArray()
		reach_bytes.resize(cell_count)
		reach_bytes.fill(0)

		var reach_img := Image.create_from_data(rect.size.x, rect.size.y, false, Image.FORMAT_R8, reach_bytes)
		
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
			
<<<<<<< Updated upstream
=======
		var reach_tex := ImageTexture.create_from_image(reach_img)
>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
		layerGrids[layer] = { "rect": rect, "kindData": kind_data, "origin": origin, "cellSize": tilePx * layer.global_scale }
=======
		layerGrids[layer] = {
			"rect": rect,
			"kindData": kind_data,
			"reachAccum": reach_accum,
			"reachBytes": reach_bytes,
			"reachImg": reach_img,
			"reachTex": reach_tex,
			"hasActiveReach": false,
			"lastSources": [],
		}
>>>>>>> Stashed changes

func applyMaterialsToLayers() -> void:
	activeMats.clear()
	for layer in allLayers:
		if isExcluded(layer):
			continue
		layer.use_parent_material = false
<<<<<<< Updated upstream
		if layer == foregroundTileMap:
			layer.material = foregroundMat
		else:
			layer.material = baseJiggleMat.duplicate()
=======
		var template := foregroundMat if layer in foregroundLayers else baseJiggleMat
		var dup := template.duplicate() as ShaderMaterial
		layer.material = dup
		if dup != null:
			activeMats.append(dup)
	for layer in waterLayers:
		if layer != null and layer.material is ShaderMaterial:
			activeMats.append(layer.material as ShaderMaterial)
>>>>>>> Stashed changes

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
	if not layerGrids.has(layer): return 0
	var info: Dictionary = layerGrids[layer]
	var rect: Rect2i = info["rect"]
	var kind_data: PackedByteArray = info["kindData"]
	var x: int = cell.x - rect.position.x
	var y: int = cell.y - rect.position.y
	if x < 0 or y < 0 or x >= rect.size.x or y >= rect.size.y: return 0
	return kind_data[y * rect.size.x + x]

<<<<<<< Updated upstream
func updateReach(onFloorRaw: bool) -> void:
	if allLayers.is_empty() or reachTex == null: return
	var sources: Array[Vector2i] = []
	for layer in allLayers:
		if layer == foregroundTileMap: continue
		sources.append_array(touchedJigglyCells(layer))
	if sources.is_empty(): return
	
	var parts: Array[String] = []
	for s in sources: parts.append(str(s.x, ",", s.y))
	parts.sort()
	var key := ";".join(parts)
	if key == reachKey: return
	reachKey = key
	rebuildReach(allLayers[0], sources)
=======
func updateReach(delta: float) -> void:
	reachTimer += delta
	var step_decay := reachTimer >= reachUpdateInterval
	var decay_dt := reachTimer
	if step_decay:
		reachTimer = 0.0

	var do_force := forceReachStamp
	forceReachStamp = false

	for layer: TileMapLayer in layerGrids:
		var info: Dictionary = layerGrids[layer]
		var sources := touchedJigglyCells(layer)
		var prev_sources: Array = info["lastSources"]
		var sources_changed: bool = do_force or (sources != prev_sources)
		if sources_changed:
			info["lastSources"] = sources.duplicate()

		var needs_decay: bool = step_decay and info["hasActiveReach"]
		if not needs_decay and (sources.is_empty() or not sources_changed):
			continue

		var rect: Rect2i = info["rect"]
		var reach_accum: PackedFloat32Array = info["reachAccum"]
		var count: int = rect.size.x * rect.size.y
		var changed := false

		if needs_decay:
			var decay_mul := exp(-reachDecaySpeed * decay_dt)
			var any_left := false
			for i in count:
				var cur_v := reach_accum[i]
				if cur_v > 0.0:
					var next_v := cur_v * decay_mul
					if next_v < 0.025:
						next_v = 0.0
					if next_v != cur_v:
						reach_accum[i] = next_v
						changed = true
					if next_v > 0.0:
						any_left = true
			info["hasActiveReach"] = any_left

		if not sources.is_empty() and sources_changed:
			stampReachSources(info, sources)
			info["hasActiveReach"] = true
			changed = true

		if changed:
			flushReachTexture(info)
>>>>>>> Stashed changes

func touchedJigglyCells(layer: TileMapLayer) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for i in body.get_slide_collision_count():
		var c := body.get_slide_collision(i)
		if c.get_collider() != layer: continue
		var cell := layer.local_to_map(layer.to_local(c.get_position() - c.get_normal() * 2.0))
		if kindAt(layer, cell) == 2 and not cells.has(cell): cells.append(cell)
	var onFloorRaw := _is_body_on_floor()
	if onFloorRaw:
		var probeCell := layer.local_to_map(layer.to_local(body.global_position + feetOffset + Vector2(0.0, footProbe)))
		if kindAt(layer, probeCell) == 2 and not cells.has(probeCell): cells.append(probeCell)
	return cells

func stampReachSources(info: Dictionary, sources: Array[Vector2i]) -> void:
	var rect: Rect2i = info["rect"]
	var kind_data: PackedByteArray = info["kindData"]
	var reach_accum: PackedFloat32Array = info["reachAccum"]
	var w: int = rect.size.x
	var h: int = rect.size.y

	var dist := PackedFloat32Array()
	dist.resize(w * h)
	dist.fill(-1.0)
	var queue: Array[Vector2i] = []
	for s in sources:
		var sx: int = s.x - rect.position.x
		var sy: int = s.y - rect.position.y
		if sx >= 0 and sy >= 0 and sx < w and sy < h:
			dist[sy * w + sx] = 0.0
			queue.append(Vector2i(sx, sy))

	var head := 0
	while head < queue.size():
		var cur := queue[head]
		head += 1
		var d: float = dist[cur.y * w + cur.x]
		if d >= reachHops: continue
		for oy in range(-1, 2):
			for ox in range(-1, 2):
				if ox == 0 and oy == 0: continue
				var nx: int = cur.x + ox
				var ny: int = cur.y + oy
				if nx < 0 or ny < 0 or nx >= w or ny >= h: continue
				var ni: int = ny * w + nx
				if dist[ni] >= 0.0 or kind_data[ni] != 2: continue
				dist[ni] = d + 1.0
				queue.append(Vector2i(nx, ny))

	var inv_hops := 1.0 / maxf(reachHops, 0.001)
	for i in w * h:
		if dist[i] >= 0.0:
<<<<<<< Updated upstream
			var t := clampf(dist[i] / maxf(reachHops, 0.001), 0.0, 1.0)
			v = 1.0 - t * t * (3.0 - 2.0 * t)
		bytes[i] = int(round(v * 255.0))
		
	var img := Image.create_from_data(w, h, false, Image.FORMAT_R8, bytes)
	reachTex.set_image(img)
=======
			var t := clampf(dist[i] * inv_hops, 0.0, 1.0)
			var v := pow(1.0 - t, 1.8)
			reach_accum[i] = maxf(reach_accum[i], v)

func flushReachTexture(info: Dictionary) -> void:
	var rect: Rect2i = info["rect"]
	var reach_accum: PackedFloat32Array = info["reachAccum"]
	var bytes: PackedByteArray = info["reachBytes"]
	var img: Image = info["reachImg"]
	var count: int = rect.size.x * rect.size.y
	for i in count:
		bytes[i] = int(round(clampf(reach_accum[i], 0.0, 1.0) * 255.0))
	img.set_data(rect.size.x, rect.size.y, false, Image.FORMAT_R8, bytes)
	var reach_tex: ImageTexture = info["reachTex"]
	reach_tex.update(img)
>>>>>>> Stashed changes

func hasTile(worldPos: Vector2) -> bool:
	if foregroundTileMap == null: return false
	return foregroundTileMap.get_cell_source_id(foregroundTileMap.local_to_map(foregroundTileMap.to_local(worldPos))) != -1

func coverage() -> float:
	if target == null: return 0.0
	var center := target.global_position
	var hits := 0
	if hasTile(center): hits += 1
	for i in 8:
		var angle := TAU * float(i) / 8.0
		if hasTile(center + Vector2(cos(angle), sin(angle)) * sampleRadius): hits += 1
	return float(hits) / 9.0

<<<<<<< Updated upstream
func addRipple(amount: float) -> void:
	ripple = minf(ripple + amount, maxRipple)
=======
func _process(delta: float) -> void:
	if foregroundLayers.is_empty() or target == null:
		return

	amount = lerpf(amount, coverage(), 1.0 - exp(-easeSpeed * delta))
	var eased := amount * amount * (3.0 - 2.0 * amount)
	if overlay != null:
		overlay.color = Color(darkColor.r, darkColor.g, darkColor.b, darkness * eased)

	for layer in foregroundLayers:
		var mat := layer.material as ShaderMaterial
		mat.set_shader_parameter("clearRadius", clearRadius)
		mat.set_shader_parameter("fadeRadius", fadeRadius)
		mat.set_shader_parameter("minAlpha", minAlpha)
		mat.set_shader_parameter("reveal", eased)
		mat.set_shader_parameter("revealPlayerPos", target.global_position)

func _impact_force_scale(speed: float) -> float:
	var span := maxf(maxImpactSpeed - minImpactSpeed, 1.0)
	var t := clampf((speed - minImpactSpeed) / span, 0.0, 1.0)
	var shaped := pow(t, 0.85)
	return lerpf(lightHitScale, heavyHitScale, shaped)

func addRipple(amt: float) -> void:
	ripple = minf(ripple + amt, maxRipple)
	jelloWobble = minf(jelloWobble + amt * jelloOvershootMul, maxRipple * 1.2)

func _stack_hit(press_add: float, kick_vel: float, ripple_add: float) -> void:
	forceReachStamp = true
	hitPressCarry = clampf(hitPressCarry + press_add, -maxPress, maxPress)
	if pressVel == 0.0 or signf(kick_vel) == signf(pressVel):
		pressVel = clampf(pressVel + kick_vel, -600.0, 600.0)
	else:
		pressVel = clampf(pressVel + kick_vel * 0.45, -600.0, 600.0)
	addRipple(ripple_add)

func addImpact(impact_speed: float, base_ripple: float = 0.35) -> void:
	if body == null or not lastFloorJiggly:
		return
	var force_mul := _impact_force_scale(impact_speed)
	if force_mul <= 0.0:
		return
	if not dentPosReady:
		dentPos = body.global_position + feetOffset
		smoothedDentPos = dentPos
		dentPosReady = true
	_stack_hit(
		impact_speed * landPress * force_mul,
		impact_speed * hitKickScale * force_mul,
		base_ripple * force_mul
	)

func _find_boing_player() -> AudioStreamPlayer2D:
	if body == null:
		return null
	for p in ["boing", "Boing"]:
		var n := body.get_node_or_null(NodePath(p)) as AudioStreamPlayer2D
		if n != null:
			return n
	var found := body.find_child("boing", true, false) as AudioStreamPlayer2D
	if found != null:
		return found
	return body.find_child("Boing", true, false) as AudioStreamPlayer2D

func _resolve_bus_name() -> StringName:
	if boingRef != null and boingRef.bus != &"" and AudioServer.get_bus_index(boingRef.bus) != -1:
		return boingRef.bus
	if sfxPlayer != null and sfxPlayer.bus != &"" and AudioServer.get_bus_index(sfxPlayer.bus) != -1:
		return sfxPlayer.bus
	if audioBus != &"" and AudioServer.get_bus_index(audioBus) != -1:
		return audioBus
	if AudioServer.get_bus_index(&"SFX") != -1:
		return &"SFX"
	return &"Master"
>>>>>>> Stashed changes

func setupAudio() -> void:
	boingRef = _find_boing_player()
	resolvedBus = _resolve_bus_name()
	if debugAudioLogs:
		print("[AUDIO] Using boingRef=%s on bus=%s" % [
			boingRef.get_path() if boingRef != null else "null",
			resolvedBus,
		])

func _configure_player_like_boing(p: AudioStreamPlayer2D, stream: AudioStream, pitch: float, volume_db: float) -> void:
	p.stream = stream
	p.bus = resolvedBus
	p.pitch_scale = pitch
	p.volume_db = volume_db
	if boingRef != null:
		p.max_distance = boingRef.max_distance
		p.attenuation = boingRef.attenuation
		p.panning_strength = boingRef.panning_strength

func _spawn_oneshot_player(player_name: String, stream: AudioStream, pitch: float, volume_db: float) -> void:
	var parent_node: Node = body if body != null else self
	var p := AudioStreamPlayer2D.new()
	p.name = player_name
	_configure_player_like_boing(p, stream, pitch, volume_db)
	p.finished.connect(p.queue_free)
	parent_node.add_child(p)
	p.play()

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
	return list

func playSound(action: String, tileType: String, pitchMin: float, pitchMax: float) -> void:
	var list := getAudioList(action, tileType)
	if list.is_empty():
		if debugAudioLogs:
			print("[AUDIO] No streams configured for action=%s tile=%s" % [action, tileType])
		return
	var valid_streams: Array[AudioStream] = []
	for stream in list:
		if stream != null:
			valid_streams.append(stream)
	if valid_streams.is_empty():
		if debugAudioLogs:
			print("[AUDIO] Stream list has only null entries for action=%s tile=%s" % [action, tileType])
		return
	var chosen: AudioStream = valid_streams.pick_random()
	var pitch := randf_range(minf(pitchMin, pitchMax), maxf(pitchMin, pitchMax))
	var vol := jumpVolumeDb if action == "jump" else (landVolumeDb if action == "land" else 0.0)
	var label := "JumpSFXPlayer" if action == "jump" else ("LandSFXPlayer" if action == "land" else "SFXPlayer")
	_spawn_oneshot_player(label, chosen, pitch, vol)
	if debugAudioLogs:
		print("[AUDIO] Spawned %s (tile=%s, stream=%s, bus=%s)" % [action, tileType, chosen.resource_path, resolvedBus])

func _destroy_move_player() -> void:
	if activeMovePlayer != null and is_instance_valid(activeMovePlayer):
		activeMovePlayer.stop()
		activeMovePlayer.queue_free()
	activeMovePlayer = null

func startMoveStream() -> void:
	_destroy_move_player()
	moveType = lastFloorType
	var list := getAudioList("move", moveType)
	if list.is_empty():
		if debugAudioLogs:
			print("[AUDIO] No move streams for tile=%s" % moveType)
		return
	var valid_streams: Array[AudioStream] = []
	for s in list:
		if s != null:
			valid_streams.append(s)
	if valid_streams.is_empty():
		return
	var chosen: AudioStream = valid_streams.pick_random()
	var parent_node: Node = body if body != null else self
	var p := AudioStreamPlayer2D.new()
	p.name = "MoveSFXPlayer"
	_configure_player_like_boing(p, chosen, 1.0, moveMaxVolumeDb)
	p.finished.connect(_on_move_player_finished.bind(p))
	parent_node.add_child(p)
	activeMovePlayer = p
	p.play()
	if debugAudioLogs:
		print("[AUDIO] Started move stream (tile=%s, stream=%s, bus=%s)" % [moveType, chosen.resource_path, resolvedBus])

func _on_move_player_finished(player: AudioStreamPlayer2D) -> void:
	if player != null and is_instance_valid(player):
		player.queue_free()
	if player == activeMovePlayer:
		activeMovePlayer = null
	if moveActive:
		startMoveStream()

func stopMoveSound() -> void:
	moveActive = false
	moveAmount = 0.0
	_destroy_move_player()

func updateMoveSound(delta: float, grounded: bool, speedX: float) -> void:
	var spd: float = absf(speedX)
	var wantsSound: bool = grounded and spd > moveMinSpeed and not getAudioList("move", lastFloorType).is_empty()
	if wantsSound:
		moveIdleTime = 0.0
		if not moveActive:
			moveActive = true; moveAmount = 0.65; startMoveStream()
		elif moveType != lastFloorType:
			startMoveStream()
	else:
		moveIdleTime += delta
		if moveActive and moveIdleTime > moveStopDelay:
			stopMoveSound(); return
	if moveActive and activeMovePlayer != null and is_instance_valid(activeMovePlayer):
		var target_amt: float = clampf(spd / maxf(moveFullSpeed, 1.0), 0.35, 1.0) if wantsSound else 0.0
		moveAmount = lerpf(moveAmount, target_amt, 1.0 - exp(-moveVolumeEase * delta))
		activeMovePlayer.volume_db = lerpf(moveMinDb, moveMaxVolumeDb, clampf(moveAmount, 0.0, 1.0))

func _is_body_on_floor() -> bool:
	if body == null:
		return false
	if body.is_on_floor():
		return true
	var custom_on_floor = body.get("on_floor")
	return custom_on_floor is bool and custom_on_floor

func updateFloorType(onFloorRaw: bool) -> void:
	var found := false
	var tile := ""
	if foregroundTileMap != null:
		var probe := body.global_position + feetOffset + Vector2(0.0, footProbe)
		var fg_tile = getTileType(foregroundTileMap, probe)
		if fg_tile != "": tile = fg_tile; found = true
	if not found:
		for i in body.get_slide_collision_count():
			var c := body.get_slide_collision(i)
			if c.get_normal().y < -0.5 and c.get_collider() is TileMapLayer:
				var collider_layer := c.get_collider() as TileMapLayer
				if isExcluded(collider_layer): continue
				var c_tile = getTileType(collider_layer, c.get_position() - c.get_normal() * 2.0)
				if c_tile != "": tile = c_tile; found = true; break
	if not found and onFloorRaw:
		for layer in allLayers:
			if layer == foregroundTileMap: continue
			var probe := body.global_position + feetOffset + Vector2(0.0, footProbe)
			var probe_tile = getTileType(layer, probe)
			if probe_tile != "": tile = probe_tile; found = true; break
	if found:
		lastFloorType = tile
		lastFloorJiggly = JIGGLE_TILES.has(tile)

func _physics_process(delta: float):
	var vel := body.velocity

	var onFloorRaw := _is_body_on_floor()
	landCd = maxf(landCd - delta, 0.0)
	jumpSoundCd = maxf(jumpSoundCd - delta, 0.0)

	updateFloorType(onFloorRaw)
<<<<<<< Updated upstream
	updateReach(onFloorRaw)
=======
	updateReach(delta)
>>>>>>> Stashed changes

	if onFloorRaw: groundTimer = groundGrace
	else: groundTimer = maxf(groundTimer - delta, 0.0)
	var grounded: bool = groundTimer > 0.0

	var jump_input := Input.is_action_just_pressed(jumpAction) or Input.is_action_pressed(jumpAction)
	var jumped: bool = wasOnFloorRaw and not onFloorRaw and vel.y < -minJumpSpeed and jump_input and jumpSoundCd <= 0.0
	if jumped:
		jumpSoundCd = 0.12
		groundTimer = 0.0; grounded = false
		playSound("jump", lastFloorType, jumpPitchMin, jumpPitchMax)
		if lastFloorJiggly:
			var j_force := _impact_force_scale(absf(vel.y))
			if j_force > 0.0:
				_stack_hit(
					jumpSquashDepth * j_force,
					-absf(vel.y) * (hitKickScale * 0.65) * j_force,
					jumpRipple * j_force
				)
				radiusScale = maxf(radiusScale, jumpRadiusScale)

	var landed: bool = onFloorRaw and not wasOnFloorRaw and absf(prevVelocity.y) >= minLandSpeed
	if landed:
		playSound("land", lastFloorType, landPitchMin, landPitchMax)
		if lastFloorJiggly and landCd <= 0.0:
			landCd = landCooldown
			var impact_spd := absf(prevVelocity.y)
			var l_force := _impact_force_scale(impact_spd)
			if l_force > 0.0:
				if not dentPosReady:
					dentPos = body.global_position + feetOffset
					smoothedDentPos = dentPos
					dentPosReady = true
				var target_land_scale := lerpf(1.0, 1.2, clampf(l_force / maxf(heavyHitScale, 0.01), 0.0, 1.0))
				radiusScale = maxf(radiusScale, target_land_scale)
				_stack_hit(
					impact_spd * landPress * l_force,
					impact_spd * hitKickScale * l_force,
					clampf(impact_spd / landRippleScale, 0.0, maxRipple) * l_force
				)
	elif onFloorRaw and absf(vel.x) > 15.0 and lastFloorJiggly:
		var walk_ratio := clampf(absf(vel.x) / maxf(runRippleSpeed, 1.0), 0.0, 1.25)
		addRipple(walk_ratio * runRipple * delta)

	wasGrounded = grounded; wasOnFloorRaw = onFloorRaw; prevVelocity = vel
	updateJelly(delta, grounded, vel.x); updateMoveSound(delta, onFloorRaw, vel.x)

func updateJelly(delta: float, grounded: bool, speedX: float) -> void:
	jelloPhase += delta * jelloRingSpeed
	if debugAlwaysJiggle:
		ripple = absf(sin(Time.get_ticks_msec() / 320.0))
		jelloWobble = 0.35
	else:
		ripple *= exp(-2.4 * delta / maxf(rippleDuration, 0.01))
		if ripple < 0.025: ripple = 0.0
		jelloWobble *= exp(-jelloWobbleDecay * delta)
		if jelloWobble < 0.025: jelloWobble = 0.0

	hitPressCarry *= exp(-hitSettleSpeed * delta)
	if absf(hitPressCarry) < 0.05:
		hitPressCarry = 0.0

	var targetWalkDip := 0.0
	if grounded and lastFloorJiggly and absf(speedX) > 15.0:
		var walk_factor := clampf(absf(speedX) / maxf(runRippleSpeed, 1.0), 0.0, 1.2)
		var step_pulse := 0.72 + 0.28 * sin(jelloPhase * 1.1)
		targetWalkDip = walkDipDepth * walk_factor * step_pulse
	walkDipCurrent = lerpf(walkDipCurrent, targetWalkDip, 1.0 - exp(-walkDipEase * delta))

	var targetScale := 1.08 if grounded else maxf(radiusScale, jumpRadiusScale)
	radiusScale = lerpf(radiusScale, targetScale, 1.0 - exp(-radiusEase * delta))

	var heldBase := (pressDepth if (grounded and lastFloorJiggly) else 0.0) + walkDipCurrent
	var desiredPress := clampf(heldBase + hitPressCarry, -maxPress, maxPress)
	pressVel += ((desiredPress - press) * pressStiffness - pressVel * pressDamping) * delta
	press += pressVel * delta
	press = clampf(press, -maxPress, maxPress)

	if activeMats.is_empty() or target == null:
		return

	var feet := body.global_position + feetOffset
	if not dentPosReady: dentPos = feet; smoothedDentPos = feet; dentPosReady = true
	
	if grounded: 
		dentPos = dentPos.lerp(feet, 1.0 - exp(-followSpeed * delta))
	else:
		var airTarget := feet - (body.velocity * 0.08)
		dentPos = dentPos.lerp(airTarget, 1.0 - exp(-(followSpeed * 0.5) * delta))

	smoothedDentPos = smoothedDentPos.lerp(dentPos, 1.0 - exp(-6.0 * delta))

	var isStuck: bool = body.get("stuck") == true
	var targetJiggle := stuckJiggleScale if isStuck else 1.0
	jiggleScale = lerpf(jiggleScale, targetJiggle, 1.0 - exp(-jiggleScaleEase * delta))
	var radiusMul: float = maxf(jiggleScale, 0.05)

<<<<<<< Updated upstream
	if target != null:
		coverageTimer += delta
		if coverageTimer >= 0.2:
			coverageTimer = 0.0
			amount = lerpf(amount, coverage(), 1.0 - exp(-easeSpeed * delta))
		
		var eased := amount * amount * (3.0 - 2.0 * amount)
		if overlay != null: overlay.color = Color(darkColor.r, darkColor.g, darkColor.b, darkness * eased)

		var active_mats: Array[ShaderMaterial] = []
		for layer in allLayers:
			if isExcluded(layer): continue
			if layer != null and layer.material is ShaderMaterial: active_mats.append(layer.material)
		if foregroundTileMap != null and not isExcluded(foregroundTileMap) and foregroundTileMap.material is ShaderMaterial:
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
=======
	var wobbleOsc := sin(jelloPhase) * jelloWobble
	var effectiveRipple := (ripple + wobbleOsc * 0.22) * jiggleScale
	var effectivePush := (wavePush + wobbleOsc * 7.5) * jiggleScale
	var eff_press := press * jiggleScale

	var state_active := eff_press > 0.08 or effectiveRipple > 0.02 or smoothedDentPos.distance_squared_to(lastSentDentPos) > 0.5
	if not state_active and absf(eff_press - lastSentPress) < 0.02 and absf(effectiveRipple - lastSentRipple) < 0.005:
		return

	lastSentPress = eff_press
	lastSentRipple = effectiveRipple
	lastSentPush = effectivePush
	lastSentDentPos = smoothedDentPos

	var eff_dent_radius := dentRadius * radiusScale * radiusMul
	var eff_dent_pull := dentPull * jiggleScale
	var eff_wave_radius := waveRadius * radiusScale * radiusMul

	for mat in activeMats:
		mat.set_shader_parameter("playerPos", smoothedDentPos)
		mat.set_shader_parameter("dentRadius", eff_dent_radius)
		mat.set_shader_parameter("dentSoftness", dentSoftness)
		mat.set_shader_parameter("dentPull", eff_dent_pull)
		mat.set_shader_parameter("waveRadius", eff_wave_radius)
		mat.set_shader_parameter("press", eff_press)
		mat.set_shader_parameter("strength", effectiveRipple)
		mat.set_shader_parameter("frequency", waveFrequency)
		mat.set_shader_parameter("edgeLock", edgeLock)
		mat.set_shader_parameter("push", effectivePush)
>>>>>>> Stashed changes
