extends Sprite2D

@export var part_id: String = "part_1"
@export var player_node: Node2D
@export var pickup_distance: float = 80.0
@export var float_amplitude: float = 5.0
@export var float_speed: float = 3.0
@export var pickup_sound: AudioStream # 👈 DRAG YOUR SOUND HERE
@export var debug_force_visible: bool = false

var time_passed: float = 0.0
var base_y: float = 0.0
var _wanted: bool = false
var _is_collecting: bool = false

func _ready() -> void:
	if Global.ship_parts_collected.get(part_id, false):
		queue_free()
		return

	base_y = position.y
	visible = false
	set_process(false)
	_wanted = false

	Global.quest_changed.connect(_on_global_changed)

	if player_node == null:
		await get_tree().process_frame
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			player_node = players[0]
		else:
			player_node = get_tree().current_scene.find_child("Player", true, false)

	_on_global_changed()

func _on_global_changed() -> void:
	var should_be_on: bool = Global.is_part_visible(part_id) or debug_force_visible
	set_wanted(should_be_on)

func set_wanted(active: bool) -> void:
	if _is_collecting: return
	_wanted = active
	visible = active
	set_process(active)
	if active:
		base_y = position.y

func _process(delta: float) -> void:
	if not _wanted or _is_collecting:
		return

	time_passed += delta * float_speed
	position.y = base_y + sin(time_passed) * float_amplitude

	if player_node and is_instance_valid(player_node):
		var distance = global_position.distance_to(player_node.global_position)
		if distance <= pickup_distance:
			_start_collect_animation()

func _start_collect_animation() -> void:
	if _is_collecting: return
	_is_collecting = true
	set_process(false)
	
	# Update Global state
	Global.mark_part_collected(part_id)
	
	# Play Sound
	if pickup_sound:
		var audio = AudioStreamPlayer.new()
		audio.stream = pickup_sound
		get_tree().current_scene.add_child(audio)
		audio.play()
		audio.finished.connect(audio.queue_free)

	# Quick fly and shrink
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "global_position", player_node.global_position, 0.15)
	tween.tween_property(self, "scale", Vector2.ZERO, 0.15)
	tween.chain().tween_callback(queue_free)
