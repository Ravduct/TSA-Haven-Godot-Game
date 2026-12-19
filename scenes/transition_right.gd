extends Area2D

@export_file("*.tscn") var nextScene: String
@export var destination: Marker2D

func _ready() -> void:
	body_entered.connect(onBodyEntered)

func onBodyEntered(body: Node2D) -> void:
	if destination != null:
		if body == get_tree().current_scene.get_node("player"):
			Transition.through(_move_player.bind(body, destination), Transition.Style.FADE, 0.25)
		return

	if body.is_in_group("player"):
		Transition.changeScene(nextScene)

func _move_player(player: CharacterBody2D, marker: Marker2D) -> void:
	if is_instance_valid(player) and is_instance_valid(marker):
		player.velocity = Vector2.ZERO
		player.global_position = marker.global_position
