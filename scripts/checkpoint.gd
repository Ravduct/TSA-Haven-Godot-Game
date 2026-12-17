extends Area2D

@export var bite_frames: Array[int] = []
@export var respawn_offset: Vector2 = Vector2.ZERO

var player: Node
var respawnPoint: Node2D
var jello: AnimatedSprite2D
var active: bool = true

func _ready() -> void:
	var root := get_tree().current_scene
	if root != null:
		player = root.get_node_or_null("player")
		if player == null:
			player = root.find_child("player", true, false)
		respawnPoint = root.get_node_or_null("respawn") as Node2D
		if respawnPoint == null:
			respawnPoint = root.find_child("respawn", true, false) as Node2D

	jello = get_node_or_null("hitbox/jello") as AnimatedSprite2D
	if not body_entered.is_connected(on_hit):
		body_entered.connect(on_hit)
	if jello != null and not jello.frame_changed.is_connected(on_frame):
		jello.frame_changed.connect(on_frame)

func on_hit(node: Node) -> void:
	if not active or node == null:
		return
	var is_player := (player != null and node == player) or node.is_in_group("player") or node.name.to_lower() == "player"
	if not is_player:
		return

<<<<<<< Updated upstream
func _ready():
	player = get_node("/root/level/player")
	respawnPoint = get_node("/root/level/respawn")
	jello = get_node("hitbox/jello")
	body_entered.connect(on_hit)
	$"hitbox/jello".frame_changed.connect(on_frame)
	
func on_hit(node: Node):
	if node != player || !active: return
	active = false
	respawnPoint.position = self.position
	
	var checkpoint = owner.get_node("CanvasLayer").get_node("checkpointSaved")
	checkpoint.checkout()
	
	jello.play()
	
func on_frame():
	get_node("Bite" + str(randi_range(1, 3))).play()
=======
	active = false
	set_deferred("monitoring", false)

	if respawnPoint != null:
		respawnPoint.global_position = global_position + respawn_offset

	if jello != null:
		jello.play()

func on_frame() -> void:
	if jello != null and not bite_frames.is_empty() and not bite_frames.has(jello.frame):
		return

	var bite_name := "Bite" + str(randi_range(1, 3))
	var bite_player := get_node_or_null(bite_name)
	if bite_player != null and bite_player.has_method("play"):
		bite_player.call("play")
>>>>>>> Stashed changes
