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

# (These are the ONLY things you can optionally put in the inspector)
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
var target: Node2D
var jiggleShader: Shader
var baseJiggleMat: ShaderMaterial
var foregroundMat: ShaderMaterial

var allLayers: Array[TileMapLayer] = []
var layerGrids: Dictionary = {}
var reachTex: ImageTexture
var reachKey: String = ""

var waterTileMap: TileMapLayer
var foregroundTileMap: TileMapLayer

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
	# --- 1. FIND PLAYER ---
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

	# --- 2. AUTOMATICALLY FIND ALL TILEMAPS ---
	var root := get_tree().current_scene
	for child in root.find_children("*", "TileMapLayer", true, false):
		if child is TileMapLayer:
			var name_lower = child.name.to_lower()
			# WATER LAYER: Find it, but skip adding it to allLayers so it doesn't get the shader
			if "water" in name_lower: 
				waterTileMap = child
				continue
				
			allLayers.append(child)
			if "fore" in name_lower or child.z_index > 0: 
				foregroundTileMap = child

	if foregroundTileMap != null:
		foregroundTileMap.z_index = frontZ

	# --- 3. SETUP SHADERS ---
	jiggleShader = Shader.new()
	jiggleShader.code = UNIFIED_SHADER

	baseJiggleMat = ShaderMaterial.new()
	baseJiggleMat.shader = jiggleShader
	setupMaterialTextures(baseJiggleMat, false)

	foregroundMat = ShaderMaterial.new()
	foregroundMat.shader = jiggleShader
	setupMaterialTextures(foregroundMat, true)

	if allLayers.is_empty():
		push_error("JIGGLE: no TileMapLayers found in the scene (or only water was found)!")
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

func getTileType(layer: TileMapLayer, worldPos: Vector2) -> String:
	if layer.tile_set == null or not layer.tile_set.has_custom_data_layer_by_name("type"):
		return ""
	var cell := layer.local_to_map(layer.to_local(worldPos))
	var data := layer.get_cell_tile_data(cell)
	if data == null:
		return ""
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
				w = 1.0
				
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
		
	var parts: Array[String] = []
	for s in sources:
		parts.append(str(s.x, ",", s.y))
	parts.sort()
	var key := ";".join(parts)
	if key == reachKey:
		return
	reachKey = key
	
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
				if dist[ni] >= 0.0 or kind_data[ni] != 2:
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

func addRipple(amount: float) -> void:
	ripple = minf(ripple + amount, maxRipple)

func setupAudio() -> void:
	jumpPlayer = AudioStreamPlayer.new()
	landPlayer = AudioStreamPlayer.new()
	movePlayer = AudioStreamPlayer.new()
	waterPlayer = AudioStreamPlayer.new()
	
	add_child(jumpPlayer); add_child(landPlayer); add_child(movePlayer); add_child(waterPlayer)

	jumpPlayer.volume_db = jumpVolumeDb
	landPlayer.volume_db = landVolumeDb
	movePlayer.volume_db = -80.0
	movePlayer.finished.connect(onMoveFinished)
	
	if moltenJelloSound != null:
		waterPlayer.stream = makeLoop(moltenJelloSound)
		waterPlayer.volume_db = -80.0
		waterPlayer.play()
		waterPlayer.stream_paused = true

func makeLoop(s: AudioStream) -> AudioStream:
	var c: AudioStream = s.duplicate() as AudioStream
	if c is AudioStreamOggVorbis: (c as AudioStreamOggVorbis).loop = true
	elif c is AudioStreamMP3: (c as AudioStreamMP3).loop = true
	elif c is AudioStreamWAV:
		var w: AudioStreamWAV = c as AudioStreamWAV
		if w.format == AudioStreamWAV.FORMAT_8_BITS or w.format == AudioStreamWAV.FORMAT_16_BITS:
			var bytes: int = 2 if w.format == AudioStreamWAV.FORMAT_16_BITS else 1
			var channels: int = 2 if w.stereo else 1
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_begin = 0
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
	return list

func playSound(player: AudioStreamPlayer, action: String, tileType: String, pitchMin: float, pitchMax: float) -> void:
	if player == null: return
	var list := getAudioList(action, tileType)
	if list.is_empty(): return
	player.stream = list.pick_random()
	player.pitch_scale = randf_range(pitchMin, pitchMax)
	player.play()

func startMoveStream() -> void:
	moveType = lastFloorType
	var list := getAudioList("move", moveType)
	if list.is_empty(): return
	var stream = list.pick_random()
	movePlayer.stream = makeLoop(stream)
	movePlayer.play()

func stopMoveSound() -> void:
	moveActive = false
	moveAmount = 0.0
	if movePlayer != null: movePlayer.stop()

func onMoveFinished() -> void:
	if moveActive: startMoveStream()

func updateMoveSound(delta: float, grounded: bool, speedX: float) -> void:
	if movePlayer == null: return
	var spd: float = absf(speedX)
	var wantsSound: bool = grounded and spd > moveMinSpeed and not getAudioList("move", lastFloorType).is_empty()
	if wantsSound:
		moveIdleTime = 0.0
		if not moveActive:
			moveActive = true; moveAmount = 0.0; startMoveStream()
		elif moveType != lastFloorType: startMoveStream()
	else:
		moveIdleTime += delta
		if moveActive and moveIdleTime > moveStopDelay:
			stopMoveSound(); return
	if moveActive:
		var target: float = clampf(spd / moveFullSpeed, 0.0, 1.0) if wantsSound else 0.0
		moveAmount = lerpf(moveAmount, target, 1.0 - exp(-moveVolumeEase * delta))
		movePlayer.volume_db = linear_to_db(maxf(moveAmount, 0.0001)) + moveMaxVolumeDb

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
				var c_tile = getTileType(c.get_collider() as TileMapLayer, c.get_position() - c.get_normal() * 2.0)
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

func checkWater() -> void:
	if waterTileMap == null:
		waterTileMap = get_tree().current_scene.find_child("water", true, false) as TileMapLayer
		if waterTileMap == null: is_in_water = false; return
	var check_pos = body.global_position + feetOffset
	var cell = waterTileMap.local_to_map(waterTileMap.to_local(check_pos))
	is_in_water = waterTileMap.get_cell_source_id(cell) != -1

func updateWaterAudio(delta: float) -> void:
	if waterPlayer == null or waterPlayer.stream == null: return
	var target_alpha = 1.0 if is_in_water else 0.0
	water_alpha = move_toward(water_alpha, target_alpha, waterFadeSpeed * delta)
	if water_alpha > 0.01:
		if waterPlayer.stream_paused: waterPlayer.stream_paused = false
		waterPlayer.volume_db = linear_to_db(water_alpha) + waterVolumeDb
	else:
		if not waterPlayer.stream_paused:
			waterPlayer.stream_paused = true
			waterPlayer.volume_db = -80.0

func _physics_process(delta: float):
	var vel := body.velocity
	checkWater()
	if is_in_water:
		if vel.y > waterMaxFallSpeed: body.velocity.y = move_toward(vel.y, waterMaxFallSpeed, 500 * delta)
		if Input.is_action_pressed(jumpAction): body.velocity.y = move_toward(body.velocity.y, -swimUpSpeed, 600 * delta)

	var onFloorRaw := body.is_on_floor()
	landCd = maxf(landCd - delta, 0.0)

	updateFloorType(onFloorRaw)
	updateReach(onFloorRaw)

	if onFloorRaw: groundTimer = groundGrace
	else: groundTimer = maxf(groundTimer - delta, 0.0)
	var grounded: bool = groundTimer > 0.0

	var jumped: bool = wasOnFloorRaw and not onFloorRaw and vel.y < -minJumpSpeed and Input.is_action_pressed(jumpAction)
	if jumped and not is_in_water:
		groundTimer = 0.0; grounded = false
		playSound(jumpPlayer, "jump", lastFloorType, jumpPitchMin, jumpPitchMax)
		if lastFloorJiggly:
			press = jumpSquashDepth; pressVel = 0.0; radiusScale = jumpRadiusScale
			addRipple(jumpRipple)

	var landed: bool = grounded and not wasGrounded and absf(prevVelocity.y) > minLandSpeed
	if landed and not is_in_water:
		playSound(landPlayer, "land", lastFloorType, landPitchMin, landPitchMax)
		if lastFloorJiggly and landCd <= 0.0:
			landCd = landCooldown; dentPos = body.global_position + feetOffset; radiusScale = 1.0
			pressVel += absf(prevVelocity.y) * landPress
			addRipple(clampf(absf(prevVelocity.y) / landRippleScale, 0.3, maxRipple))
	elif onFloorRaw and absf(vel.x) > 20.0 and lastFloorJiggly:
		addRipple(minf(absf(vel.x) / runRippleSpeed, 1.0) * runRipple * delta)

	wasGrounded = grounded; wasOnFloorRaw = onFloorRaw; prevVelocity = vel
	updateJelly(delta, grounded); updateMoveSound(delta, grounded, vel.x); updateWaterAudio(delta)

func updateJelly(delta: float, grounded: bool) -> void:
	if debugAlwaysJiggle: ripple = absf(sin(Time.get_ticks_msec() / 200.0))
	else:
		ripple *= exp(-3.0 * delta / maxf(rippleDuration, 0.01))
		if ripple < 0.005: ripple = 0.0

	var targetScale := 1.0 if grounded else jumpRadiusScale
	radiusScale = lerpf(radiusScale, targetScale, 1.0 - exp(-radiusEase * delta))

	var targetPress := pressDepth if (grounded and lastFloorJiggly) else 0.0
	pressVel += ((targetPress - press) * pressStiffness - pressVel * pressDamping) * delta
	press += pressVel * delta
	press = clampf(press, -maxPress, maxPress)
	if absf(targetPress - press) < 0.05 and absf(pressVel) < 0.5:
		press = targetPress; pressVel = 0.0

	if allLayers.is_empty(): return

	var feet := body.global_position + feetOffset
	if not dentPosReady: dentPos = feet; dentPosReady = true
	if grounded: dentPos = dentPos.lerp(feet, 1.0 - exp(-followSpeed * delta))

	var isStuck: bool = body.get("stuck") == true
	var targetJiggle := stuckJiggleScale if isStuck else 1.0
	jiggleScale = lerpf(jiggleScale, targetJiggle, 1.0 - exp(-jiggleScaleEase * delta))
	var radiusMul: float = maxf(jiggleScale, 0.05)

	if target != null:
		amount = lerpf(amount, coverage(), 1.0 - exp(-easeSpeed * delta))
		var eased := amount * amount * (3.0 - 2.0 * amount)
		if overlay != null: overlay.color = Color(darkColor.r, darkColor.g, darkColor.b, darkness * eased)

		var active_mats: Array[ShaderMaterial] = []
		for layer in allLayers:
			if layer != null and layer.material is ShaderMaterial: active_mats.append(layer.material)
		if foregroundTileMap != null and foregroundTileMap.material is ShaderMaterial: active_mats.append(foregroundTileMap.material)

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
