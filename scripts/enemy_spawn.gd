extends TileMapLayer

enum direction {
	UP, DOWN, LEFT, RIGHT
}

func spawn_enemy(loc: Vector2, type: String):
	var enemy = get_node("%s_slime" % [type]).duplicate()
	enemy.global_position = loc
	enemy.show()
	if type != "physics":
		enemy.set_script(load("res://scripts/%s_slime.gd" % [type]))
	var level = get_node("/root/level")
	var mobs = level.get_node_or_null("mobs")
	var container = mobs if mobs != null else level
	container.add_child.call_deferred(enemy)

func _ready() -> void:
	hide()
	for tile in get_used_cells():
		var tile_data = get_cell_tile_data(tile)
		if tile_data && tile_data.get_custom_data("type") != "barrier":
			spawn_enemy(map_to_local(tile), tile_data.get_custom_data("type"))
			erase_cell(tile)
