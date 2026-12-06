extends Node2D

@export var player_node: Node2D
@export var pickup_distance: float = 160.0
@export var pickup_sound: AudioStream

var _collected: bool = false

func _ready() -> void:
	if Global.dog_saved:
		queue_free()
		return

	Global.quest_changed.connect(_on_quest_changed)
	_sync_visibility()

	if self is Area2D:
		(self as Area2D).body_entered.connect(_on_body_entered)

	if player_node == null:
		await get_tree().process_frame
		player_node = _find_player()

func _on_quest_changed() -> void:
	if Global.dog_saved and not _collected:
		queue_free()
		return
	_sync_visibility()

func _sync_visibility() -> void:
	if _collected:
		return
	visible = Global.all_parts_collected() and not Global.dog_saved

func _process(_delta: float) -> void:
	if _collected or not Global.all_parts_collected() or player_node == null or not is_instance_valid(player_node):
		return
	if global_position.distance_to(player_node.global_position) <= pickup_distance:
		_collect()

func _on_body_entered(body: Node2D) -> void:
	if _collected or not Global.all_parts_collected():
		return
	if body == player_node or body.is_in_group("player") or body.name.to_lower() == "player":
		_collect()

func _collect() -> void:
	if _collected:
		return
	_collected = true
	set_process(false)

	Global.set_dog_saved(true)

	if pickup_sound:
		var audio := AudioStreamPlayer.new()
		audio.stream = pickup_sound
		get_tree().current_scene.add_child(audio)
		audio.play()
		audio.finished.connect(audio.queue_free)

	if player_node != null and is_instance_valid(player_node):
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(self, "global_position", player_node.global_position, 0.15)
		tween.tween_property(self, "scale", Vector2.ZERO, 0.15)
		tween.chain().tween_callback(queue_free)
	else:
		queue_free()

func _find_player() -> Node2D:
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		return players[0] as Node2D
	var root := get_tree().current_scene
	if root == null:
		return null
	var found := root.get_node_or_null("player")
	if found is Node2D:
		return found as Node2D
	return root.find_child("player", true, false) as Node2D
