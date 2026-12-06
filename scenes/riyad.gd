extends Node2D

@export var return_destination: Marker2D
@export var start_zone_music: AudioStreamPlayer
@export var caves: Node2D

@onready var rocket: Area2D = $Area2D
@onready var dog_happy: Sprite2D = $dog_happy
@onready var riyad_music: AudioStreamPlayer = $AudioStreamPlayer
@onready var cave_music: AudioStreamPlayer = caves.get_node("AudioStreamPlayer") if caves != null else null
const DOG_PICKUP_DISTANCE: float = 160.0
var player: CharacterBody2D
var dog_sad: Node2D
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
	var search_root: Node = get_tree().current_scene
	if search_root == null:
		search_root = get_parent()
	if search_root != null:
		player = search_root.get_node_or_null("player") as CharacterBody2D
		dog_sad = search_root.find_child("dog_sad", true, false) as Node2D
	if dog_sad == null:
		dog_sad = get_node_or_null("dog_sad") as Node2D

	var handle_plain_dog_sad := dog_sad != null and dog_sad.get_script() == null
	if handle_plain_dog_sad and dog_sad is Area2D:
		(dog_sad as Area2D).body_entered.connect(_on_dog_sad_body_entered)

	Global.quest_changed.connect(_update_rocket)
	_update_rocket()

	set_process(start_zone_music != null)
	if start_zone_music == null:
		return

	var terrain: TileMapLayer = $tiles/terrain
	var last_column := terrain.get_used_rect().end.x - 1
	var edge := terrain.map_to_local(Vector2i(last_column, 0)).x + terrain.tile_set.tile_size.x * 0.5
	right_edge = terrain.to_global(Vector2(edge, 0)).x

func _physics_process(_delta: float) -> void:
	if Global.dog_saved or dog_sad == null or not is_instance_valid(dog_sad):
		set_physics_process(false)
		return
	if not Global.all_parts_collected():
		return
	if player != null and dog_sad.global_position.distance_to(player.global_position) <= DOG_PICKUP_DISTANCE:
		_collect_dog_sad()

func _on_dog_sad_body_entered(body: Node2D) -> void:
	if not Global.all_parts_collected():
		return
	if body == player or body.is_in_group("player") or body.name.to_lower() == "player":
		_collect_dog_sad()

func _collect_dog_sad() -> void:
	set_physics_process(false)
	if dog_sad != null and is_instance_valid(dog_sad):
		dog_sad.visible = false
	Global.set_dog_saved(true)

func _update_rocket() -> void:
	var ready := Global.is_rocket_ready()
	dog_happy.visible = ready
	rocket.visible = ready
	rocket.set_deferred("monitoring", ready)
	var handle_plain_dog_sad := dog_sad != null and is_instance_valid(dog_sad) and dog_sad.get_script() == null
	var can_find_dog := handle_plain_dog_sad and Global.all_parts_collected() and not Global.dog_saved
	if handle_plain_dog_sad:
		dog_sad.visible = can_find_dog
	set_physics_process(can_find_dog)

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
