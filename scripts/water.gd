@tool
extends TileMapLayer

var pending: bool = false

func _ready():
	if not changed.is_connected(queueBuild):
		changed.connect(queueBuild)
	buildData()

func queueBuild() -> void:
	if pending:
		return
	pending = true
	call_deferred("buildDeferred")

func buildDeferred() -> void:
	pending = false
	buildData()

func buildData() -> void:
	var mat := material as ShaderMaterial
	if mat == null or tile_set == null:
		return
	var rect := get_used_rect()
	if rect.size.x <= 0 or rect.size.y <= 0:
		return

	var w: int = rect.size.x
	var h: int = rect.size.y
	var occupied := PackedByteArray()
	occupied.resize(w * h)
	occupied.fill(0)
	for cell in get_used_cells():
		occupied[(cell.y - rect.position.y) * w + (cell.x - rect.position.x)] = 1

	# 1. Build cell_data image (used in fragment shader)
	var img := Image.create(w, h, false, Image.FORMAT_RG8)
	for x in w:
		var count := 0
		for y in h:
			if occupied[y * w + x] == 1:
				img.set_pixel(x, y, Color(minf(float(count), 254.0) / 255.0, 1.0, 0.0))
				count += 1
			else:
				img.set_pixel(x, y, Color(0.0, 0.0, 0.0))
				count = 0

	# 2. Build cornerData image (used for vertex jiggle calculation)
	var corner_img := Image.create(w, h, false, Image.FORMAT_RG8)
	for y in h:
		for x in w:
			var is_occupied = occupied[y * w + x] == 1
			var val = 1.0 if is_occupied else 0.0
			corner_img.set_pixel(x, y, Color(val, val, 0.0))

	var tilePx := Vector2(tile_set.tile_size)
	var origin := to_global(map_to_local(rect.position) - tilePx * 0.5)

	# Pass parameters for cell data (fragment)
	mat.set_shader_parameter("cell_data", ImageTexture.create_from_image(img))
	mat.set_shader_parameter("grid_origin", origin)
	mat.set_shader_parameter("cell_size", tilePx * global_scale)
	mat.set_shader_parameter("grid_size", rect.size)

	# Pass parameters for corner data (vertex jiggle)
	mat.set_shader_parameter("cornerData", ImageTexture.create_from_image(corner_img))
	mat.set_shader_parameter("gridOrigin", origin)
	mat.set_shader_parameter("cellSize", tilePx * global_scale)
	mat.set_shader_parameter("gridMin", rect.position)
	mat.set_shader_parameter("gridSize", rect.size)
