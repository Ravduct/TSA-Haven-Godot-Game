extends TileMapLayer

signal fuel_mined(amount: int)

@export_group("Tile Settings")
@export var normal_dirt_atlas: Vector2i = Vector2i(0, 0)
@export var fuel_dirt_atlas: Vector2i = Vector2i(1, 0)
@export var source_id: int = 0

@export_group("Rules")
@export var clicks_to_break: int = 4
@export var fuel_per_block: int = 10
@export_range(0.0, 1.0) var fuel_chance: float = 0.45 

@export_group("Crack Overlays")
@export var crack_folder: String = "res://image assets/"
@export var crack_opacity: float = 0.5

@export_group("Particles")
@export var brown_particles: Texture2D
@export var blue_particles: Texture2D

@export_group("Audio")
@export var audio_folder: String = "res://audio/"
@export var pitch_min: float = 0.8
@export var pitch_max: float = 1.2
@export var volume_db: float = 0.0

# Keep track of damage per tile cell
var tile_damage: Dictionary = {}
# Keep track of which tiles hold fuel
var fuel_tiles: Dictionary = {}
# Keep track of the crack sprite overlays for each tile
var crack_sprites: Dictionary = {}
# Array to hold the loaded textures
var crack_textures: Array[Texture2D] = []

# Audio banks
var hit_sounds: Array[AudioStream] = []
var break_sounds: Array[AudioStream] = []
var audio_player: AudioStreamPlayer

func _ready() -> void:
	# Load the 3 crack textures
	for i in range(1, 4):
		var path = crack_folder.path_join("crack" + str(i) + ".png")
		if ResourceLoader.exists(path):
			crack_textures.append(load(path))
		else:
			push_warning("Could not find crack texture: " + path)

	# Setup Audio
	_setup_audio()
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)

	if get_used_cells().is_empty():
		generate_rect(Rect2i(0, 0, 40, 20))
	else:
		_randomize_existing_map()

func _setup_audio() -> void:
	var dir = DirAccess.open(audio_folder)
	if dir == null:
		push_warning("Could not open audio folder: " + audio_folder)
		return
		
	for file in dir.get_files():
		var clean_name = file.trim_suffix(".import")
		var lower_name = clean_name.to_lower()
		
		var stream = load(audio_folder.path_join(clean_name))
		if not (stream is AudioStream):
			continue
			
		if "hit" in lower_name:
			hit_sounds.append(stream)
		elif "break" in lower_name:
			break_sounds.append(stream)

func generate_rect(rect: Rect2i) -> void:
	for x in range(rect.position.x, rect.end.x):
		for y in range(rect.position.y, rect.end.y):
			var cell := Vector2i(x, y)
			var is_fuel := randf() < fuel_chance
			fuel_tiles[cell] = is_fuel
			
			if is_fuel:
				set_cell(cell, source_id, fuel_dirt_atlas)
			else:
				set_cell(cell, source_id, normal_dirt_atlas)

func _randomize_existing_map() -> void:
	for cell in get_used_cells():
		var is_fuel := randf() < fuel_chance
		fuel_tiles[cell] = is_fuel
		if is_fuel:
			set_cell(cell, source_id, fuel_dirt_atlas)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
		return

	var mouse_pos := get_local_mouse_position()
	var cell := local_to_map(mouse_pos)

	if get_cell_source_id(cell) == -1:
		return

	if not is_exposed(cell):
		return

	_dig_tile(cell)
	get_viewport().set_input_as_handled()

func is_exposed(cell: Vector2i) -> bool:
	for neighbor in get_surrounding_cells(cell):
		if get_cell_source_id(neighbor) == -1:
			return true
	return false

func _dig_tile(cell: Vector2i) -> void:
	if not tile_damage.has(cell):
		tile_damage[cell] = 0
	tile_damage[cell] += 1
	
	var current_damage = tile_damage[cell]
	
	_update_crack_overlay(cell, current_damage)
	_shake_tile(cell)

	if current_damage < clicks_to_break:
		_play_hit_sound()

	if current_damage >= clicks_to_break:
		_break_tile(cell)

func _shake_tile(cell: Vector2i) -> void:
	if not crack_sprites.has(cell):
		return
		
	var sprite: Sprite2D = crack_sprites[cell]
	var original_pos = map_to_local(cell)
	
	var tween = create_tween()
	tween.tween_property(sprite, "position", original_pos + Vector2(3, 0), 0.05)
	tween.tween_property(sprite, "position", original_pos + Vector2(-3, 0), 0.05)
	tween.tween_property(sprite, "position", original_pos + Vector2(2, 0), 0.05)
	tween.tween_property(sprite, "position", original_pos + Vector2(-2, 0), 0.05)
	tween.tween_property(sprite, "position", original_pos, 0.05)

func _update_crack_overlay(cell: Vector2i, damage_level: int) -> void:
	if crack_textures.is_empty():
		return
		
	var tex_index = clamp(damage_level - 1, 0, crack_textures.size() - 1)
	var tex = crack_textures[tex_index]
	
	if not crack_sprites.has(cell):
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.modulate.a = crack_opacity
		sprite.z_index = 1
		
		var tile_center = map_to_local(cell)
		sprite.position = tile_center
		
		if tile_set and tile_set.tile_size.x > 0:
			var tex_size = tex.get_size()
			if tex_size.x > 0 and tex_size.y > 0:
				var scale_x = float(tile_set.tile_size.x) / tex_size.x
				var scale_y = float(tile_set.tile_size.y) / tex_size.y
				sprite.scale = Vector2(scale_x, scale_y)
		
		add_child(sprite)
		crack_sprites[cell] = sprite
	else:
		crack_sprites[cell].texture = tex

func _break_tile(cell: Vector2i) -> void:
	var had_fuel = fuel_tiles.get(cell, false)
	var world_pos = to_global(map_to_local(cell))
	
	erase_cell(cell)
	
	if crack_sprites.has(cell):
		crack_sprites[cell].queue_free()
		crack_sprites.erase(cell)
		
	tile_damage.erase(cell)
	fuel_tiles.erase(cell)

	_play_break_sound()

	# Spawn dust particles
	_spawn_particles(world_pos, Color(0.5, 0.35, 0.2, 1.0), brown_particles, 15)
	
	# Spawn fuel particles and floating text counter
	if had_fuel:
		_spawn_particles(world_pos, Color(0.2, 0.6, 1.0, 1.0), blue_particles, 10)
		_spawn_floating_text(world_pos, "+%d Fuel" % fuel_per_block, Color(0.2, 0.8, 1.0))
		
		# SAVE GLOBAL FUEL HERE
		Global.fuel += fuel_per_block
		
		fuel_mined.emit(fuel_per_block)
		print("Mined Fuel: +", fuel_per_block, " | Total Fuel: ", Global.fuel)

func _spawn_floating_text(pos: Vector2, text_string: String, color: Color) -> void:
	var label = Label.new()
	label.text = text_string
	label.modulate = color
	label.z_index = 10
	label.top_level = true
	
	get_tree().current_scene.add_child(label)
	label.global_position = pos + Vector2(-20, -10)
	
	var tween = create_tween().set_parallel(true)
	tween.tween_property(label, "global_position", label.global_position + Vector2(0, -40), 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	await tween.finished
	label.queue_free()

func _spawn_particles(pos: Vector2, color: Color, tex: Texture2D, amount: int) -> void:
	var p = CPUParticles2D.new()
	p.top_level = true
	p.z_index = 2
	p.one_shot = true
	p.explosiveness = 0.9
	p.emitting = false
	p.amount = amount
	p.lifetime = 0.6
	p.texture = tex if tex != null else _make_dot_texture()
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.gravity = Vector2(0, 400)
	p.initial_velocity_min = 50.0
	p.initial_velocity_max = 150.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.5
	p.color = color
	
	var ramp = Gradient.new()
	ramp.set_color(0, Color(1,1,1,1))
	ramp.set_color(1, Color(1,1,1,0))
	p.color_ramp = ramp
	
	get_tree().current_scene.add_child(p)
	p.global_position = pos
	p.emitting = true
	get_tree().create_timer(p.lifetime + 0.5).timeout.connect(p.queue_free)

func _make_dot_texture() -> Texture2D:
	var image = Image.create(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)

func _play_hit_sound() -> void:
	if hit_sounds.is_empty():
		return
	audio_player.stream = hit_sounds.pick_random()
	audio_player.pitch_scale = randf_range(pitch_min, pitch_max)
	audio_player.volume_db = volume_db
	audio_player.play()

func _play_break_sound() -> void:
	if break_sounds.is_empty():
		return
	audio_player.stream = break_sounds.pick_random()
	audio_player.pitch_scale = randf_range(0.9, 1.1) 
	audio_player.volume_db = volume_db
	audio_player.play()
