extends Node

@export var layer: TileMapLayer
@export var layerNodeName: String = "terrain"
@export var overlayTypes: Array[String] = []
@export var overlayTextures: Array[Texture2D] = []
@export var overlayScales: Array[float] = []
@export var overlayWorldSize: float = 256.0
@export_range(0.0, 1.0) var overlayStrength: float = 0.6
@export_enum("Mix", "Multiply", "Overlay") var overlayBlend: int = 0

const MAX_OVERLAYS := 8

var applied: bool = false
var waited: float = 0.0
var warned: bool = false

func _ready():
	var me: Node = self
	if layer == null and me is TileMapLayer:
		layer = me as TileMapLayer
	if layer == null:
		var root := get_tree().current_scene
		if root == null:
			root = get_tree().root
		layer = root.find_child(layerNodeName, true, false) as TileMapLayer
	if layer == null:
		push_error("OVERLAY: no TileMapLayer found. Assign one or fix layerNodeName.")
		set_process(false)

func _process(delta):
	if applied or layer == null:
		return
	waited += delta
	var mat := layer.material as ShaderMaterial
	if mat != null and mat.shader != null:
		var gridSize = mat.get_shader_parameter("gridSize")
		if gridSize != null and gridSize != Vector2i.ZERO:
			refresh()
			applied = true
			return
	if waited > 3.0 and not warned:
		warned = true
		diagnose()

func diagnose() -> void:
	var layerLabel := str(layer.name)
	if layer.material == null:
		push_warning("OVERLAY: '" + layerLabel + "' has no material, so the jiggle script is not running on it. Check that the player sprite has the latest jiggleEffects.gd and that its Layer Node Name matches '" + layerLabel + "'.")
	elif not (layer.material is ShaderMaterial):
		push_warning("OVERLAY: '" + layerLabel + "' has a material that is not a ShaderMaterial.")
	else:
		push_warning("OVERLAY: the jiggle grid was never built for '" + layerLabel + "'. Check its TileSet has a 'type' custom data layer.")

func refresh() -> void:
	var mat := layer.material as ShaderMaterial
	if mat == null or layer.tile_set == null:
		return
	var rect := layer.get_used_rect()
	if rect.size.x <= 0 or rect.size.y <= 0:
		return

	var hasType := layer.tile_set.has_custom_data_layer_by_name("type")
	var hasOverlayUniform := false
	for u in mat.shader.get_shader_uniform_list():
		if u["name"] == "typeData":
			hasOverlayUniform = true
	if not hasOverlayUniform:
		push_warning("OVERLAY: the shader on '" + str(layer.name) + "' has no overlay support. Replace the player sprite's script with the latest jiggleEffects.gd.")

	var matched := 0
	var typeBytes := PackedByteArray()
	typeBytes.resize(rect.size.x * rect.size.y)
	typeBytes.fill(0)

	for cell in layer.get_used_cells():
		var t := ""
		if hasType:
			var data := layer.get_cell_tile_data(cell)
			if data != null:
				var v = data.get_custom_data("type")
				if v is String:
					t = v
		var index := overlayTypes.find(t)
		if index >= 0 and index < MAX_OVERLAYS and index < overlayTextures.size() and overlayTextures[index] != null:
			var cx: int = cell.x - rect.position.x
			var cy: int = cell.y - rect.position.y
			typeBytes[cy * rect.size.x + cx] = index + 1
			matched += 1

	var typeImage := Image.create_from_data(rect.size.x, rect.size.y, false, Image.FORMAT_R8, typeBytes)
	mat.set_shader_parameter("typeData", ImageTexture.create_from_image(typeImage))

	var scales := PackedFloat32Array()
	scales.resize(MAX_OVERLAYS)
	for i in MAX_OVERLAYS:
		var tex: Texture2D = overlayTextures[i] if i < overlayTextures.size() else null
		mat.set_shader_parameter("overlay" + str(i + 1), tex)
		scales[i] = overlayScales[i] if i < overlayScales.size() else 1.0
	mat.set_shader_parameter("overlayScale", scales)
	mat.set_shader_parameter("overlayStrength", overlayStrength)
	mat.set_shader_parameter("overlayBlend", overlayBlend)
	mat.set_shader_parameter("overlayWorldSize", overlayWorldSize)

	print("OVERLAY: ", matched, " tiles matched the types ", overlayTypes)
	if matched == 0:
		push_warning("OVERLAY: no tiles matched. Check Overlay Types against the 'type' value painted on your tiles in the TileSet, and that Overlay Textures has a texture in the same slot.")
