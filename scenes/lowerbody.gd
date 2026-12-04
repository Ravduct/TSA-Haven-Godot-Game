extends Sprite2D

@export var part_id: String = "part_2" # "part_1", "part_2", or "part_3"
@export var part_display_name: String = "Lower body" # Text shown in the popup message
@export var float_amplitude: float = 5.0
@export var float_speed: float = 3.0
@export var pickup_distance: float = 40.0 # How close the player needs to get to pick it up

var time_passed: float = 0.0
var base_y: float = 0.0
var player_node: Node2D = null

func _ready() -> void:
	# If already collected globally across scenes, delete this part immediately
	if Global.ship_parts_collected.has(part_id) and Global.ship_parts_collected[part_id]:
		queue_free()
		return
		
	base_y = position.y
	
	# Try to find the player in the scene automatically
	await get_tree().process_frame
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player_node = players[0]
	else:
		# Fallback search by name if not in group
		player_node = get_tree().current_scene.find_child("Player", true, false)

func _process(delta: float) -> void:
	# Make the part float up and down gently
	time_passed += delta * float_speed
	position.y = base_y + sin(time_passed) * float_amplitude
	
	# Check distance to player for pickup
	if player_node and is_instance_valid(player_node):
		var distance = global_position.distance_to(player_node.global_position)
		if distance <= pickup_distance:
			_collect_part()

func _collect_part() -> void:
	# Mark as collected in your global tracker
	Global.ship_parts_collected[part_id] = true
	
	# Display the "You got ___!" notification using your UI text box
	_show_pickup_notification("You got " + part_display_name + "!")
	
	# Remove the sprite from the world
	queue_free()

func _show_pickup_notification(message: String) -> void:
	# Finds your root UI chat bubble/label and displays the pickup text briefly
	var main_scene = get_tree().current_scene
	var chat_bubble = main_scene.find_child("ChatBubble", true, false)
	var label = main_scene.find_child("Label", true, false)
	
	if chat_bubble and label:
		chat_bubble.visible = true
		label.text = message
		
		# Hide the notification automatically after 2.5 seconds
		var tween = create_tween()
		tween.tween_interval(2.5)
		tween.tween_callback(func(): chat_bubble.visible = false)
