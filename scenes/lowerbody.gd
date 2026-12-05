extends Sprite2D

@export var part_id: String = "part_2"
@export var part_display_name: String = "Ship Bottom"
@export var float_amplitude: float = 5.0
@export var float_speed: float = 3.0
@export var pickup_distance: float = 40.0
@export var dig_layer: Node = null   # optional; must be in same scene as the part

var time_passed: float = 0.0
var base_y: float = 0.0
var player_node: Node2D = null
var _wanted: bool = false
var _dug: bool = false

func _ready() -> void:
	if Global.ship_parts_collected.get(part_id, false):
		queue_free()
		return

	base_y = position.y
	visible = false
	set_process(false)
	_wanted = false

	# Subscribe to global state
	Global.quest_changed.connect(_on_global_changed)

	# Wire dig layer signal if present
	if dig_layer != null and dig_layer.has_signal("dug_out"):
		dig_layer.dug_out.connect(_on_dug_out)
	# If there's no dig layer, treat as already dug
	if dig_layer == null:
		_dug = true

	# Find player (may not exist yet if in a different scene that loads later)
	_find_player()

	# Apply current global state
	_on_global_changed()

func _find_player() -> void:
	await get_tree().process_frame
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player_node = players[0]
	else:
		player_node = get_tree().current_scene.find_child("Player", true, false)

func _on_global_changed() -> void:
	var should_be_on: bool = Global.is_part_visible(part_id)
	set_wanted(should_be_on)

func set_wanted(active: bool) -> void:
	_wanted = active
	_set_dig_layer_active(active)
	# Part only becomes visible once the dig layer is cleared (or if no dig layer)
	visible = active and _dug
	set_process(active)
	if active:
		base_y = position.y

func _set_dig_layer_active(active: bool) -> void:
	if dig_layer == null:
		return
	if dig_layer.has_method("set_enabled"):
		dig_layer.set_enabled(active)
	else:
		if dig_layer is CanvasItem:
			dig_layer.visible = active
		dig_layer.set_process(active)
		if dig_layer.has_method("set_process_input"):
			dig_layer.set_process_input(active)

func _on_dug_out() -> void:
	_dug = true
	if _wanted:
		visible = true

func _process(delta: float) -> void:
	if not _wanted or not _dug:
		return

	time_passed += delta * float_speed
	position.y = base_y + sin(time_passed) * float_amplitude

	# Re-acquire player if needed (cross-scene)
	if player_node == null or not is_instance_valid(player_node):
		_find_player()
		return

	var distance = global_position.distance_to(player_node.global_position)
	if distance <= pickup_distance:
		_collect_part()

func _collect_part() -> void:
	if not _wanted:
		return
	_wanted = false
	set_process(false)

	Global.mark_part_collected(part_id)
	_show_pickup_notification("You got " + part_display_name + "!")
	queue_free()

func _show_pickup_notification(message: String) -> void:
	var main_scene = get_tree().current_scene
	var chat_bubble = main_scene.find_child("ChatBubble", true, false)
	var label = main_scene.find_child("Label", true, false)
	if chat_bubble and label:
		chat_bubble.visible = true
		label.text = message
		var tween = create_tween()
		tween.tween_interval(2.5)
		tween.tween_callback(func(): chat_bubble.visible = false)
		
