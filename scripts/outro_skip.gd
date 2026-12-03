extends Button


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(skip_outro)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func skip_outro() -> void:
	var error := get_tree().change_scene_to_file("res://scenes/mainmenu.tscn")

	if error != OK:
		print("uh oh failed to switch scenes")
