extends Area2D

var player
var respawnPoint
var jello: AnimatedSprite2D
var active = true

func _ready():
	player = get_tree().current_scene.get_node("player")
	respawnPoint = get_tree().current_scene.get_node("respawn")
	jello = get_node("hitbox/jello")
	body_entered.connect(on_hit)
	$"hitbox/jello".frame_changed.connect(on_frame)
	
func on_hit(node: Node):
	if node != player || !active: return
	active = false
	respawnPoint.global_position = global_position
	
	jello.play()
	
func on_frame():
	get_node("Bite" + str(randi_range(1, 3))).play()
