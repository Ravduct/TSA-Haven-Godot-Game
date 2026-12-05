extends Area2D

@export_file("*.tscn") var nextScene: String

func _ready() -> void:
	body_entered.connect(onBodyEntered)

func onBodyEntered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Transition.changeScene(nextScene)
