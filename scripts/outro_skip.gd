extends Button

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	pressed.connect(skip_outro)

func skip_outro():
	var error := get_tree().change_scene_to_file("res://scenes/mainmenu.tscn")

	if error != OK:
		print("Failed to switch scenes: ", error)