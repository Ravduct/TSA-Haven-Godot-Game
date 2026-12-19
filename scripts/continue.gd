extends Button

func _ready():
	button_down.connect(on_press)

func on_press():
	get_tree().paused = false
	get_tree().current_scene.get_node("HUD/tablet").hide()
	get_tree().current_scene.get_node("HUD/blur").hide()
