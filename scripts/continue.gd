extends Button

func _ready():
	button_down.connect(on_press)

func on_press():
	get_tree().paused = false
	$"/root/level/HUD/tablet".hide()
	$"/root/level/HUD/blur".hide()
