extends Node2D

@export var return_destination: Marker2D
@export var start_zone_music: AudioStreamPlayer
@export var caves: Node2D

@onready var rocket: Area2D = $Area2D
@onready var riyad_music: AudioStreamPlayer = $AudioStreamPlayer
@onready var cave_music: AudioStreamPlayer = caves.get_node("AudioStreamPlayer") if caves != null else null
var player: CharacterBody2D
var right_edge: float

func _enter_tree() -> void:
	if return_destination == null and start_zone_music == null:
		return

	if return_destination != null and has_node("transition right"):
		$"transition right".destination = return_destination
		$"transition right".collision_layer = 0
		$"transition right".collision_mask = 8

	if start_zone_music != null:
		var ship_top := get_node_or_null("Ship Top")
		if ship_top != null:
			ship_top.player_node = get_parent().get_node("player")
		$AudioStreamPlayer.autoplay = false
		$AudioStreamPlayer.process_mode = Node.PROCESS_MODE_ALWAYS

	# The containing level supplies the player, camera, and interface.
	for path in ["player", "backgound", "respawn", "CanvasLayer", "win"]:
		var node := get_node_or_null(path)
		if node != null:
			remove_child(node)
			node.free()

func _ready() -> void:
	Global.quest_changed.connect(_update_rocket)
	_update_rocket()

	set_process(start_zone_music != null)
	if start_zone_music == null:
		return

	player = get_tree().current_scene.get_node("player")
	var terrain: TileMapLayer = $tiles/terrain
	var last_column := terrain.get_used_rect().end.x - 1
	var edge := terrain.map_to_local(Vector2i(last_column, 0)).x + terrain.tile_set.tile_size.x * 0.5
	right_edge = terrain.to_global(Vector2(edge, 0)).x

func _update_rocket() -> void:
	var parts := Global.ship_parts_collected
	var assembled: bool = parts.get("part_1", false) and parts.get("part_2", false) and parts.get("part_3", false)
	rocket.visible = assembled
	rocket.set_deferred("monitoring", assembled)

func _process(_delta: float) -> void:
	var active_track := start_zone_music
	if player.global_position.x < right_edge:
		active_track = riyad_music
	elif cave_music != null and player.global_position.x >= caves.entrance_x:
		active_track = cave_music

	for track in [riyad_music, start_zone_music, cave_music]:
		if track != null and track != active_track and track.playing:
			track.stop()
	if not active_track.playing:
		active_track.play()
