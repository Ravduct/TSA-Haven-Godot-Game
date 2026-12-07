extends "res://scenes/hacks.gd"

@export var shared_player: CharacterBody2D

var entrance_x: float

func _enter_tree() -> void:
	if shared_player == null:
		return

	# The containing level provides the player, camera, and background.
	$"lower ship".player_node = shared_player
	
	# Check if the node exists before trying to remove/free it
	for path in ["player", "backgound", "respawn", "CanvasLayer"]:
		var node := get_node_or_null(path)
		if node != null:
			remove_child(node)
			node.free()
			
	$AudioStreamPlayer.autoplay = false
	$AudioStreamPlayer.process_mode = Node.PROCESS_MODE_ALWAYS
	set_process_input(false)

func _ready() -> void:
	set_process(shared_player != null)
	if shared_player != null:
		# Keep off-map spawn templates out of the containing level's collisions.
		for template in $tiles/enemies.get_children():
			template.process_mode = Node.PROCESS_MODE_DISABLED
		var terrain: TileMapLayer = $tiles/terrain
		var first_cell := terrain.get_used_rect().position
		var left_edge := terrain.map_to_local(first_cell).x - terrain.tile_set.tile_size.x * 0.5
		entrance_x = terrain.to_global(Vector2(left_edge, 0)).x
		_update_fuel_hud()

func _process(_delta: float) -> void:
	_update_fuel_hud()

func _update_fuel_hud() -> void:
	$CanvasLayer2.visible = shared_player.global_position.x >= entrance_x
