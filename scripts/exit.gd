extends Button

var timer = Timer.new()

func _ready():
	timer.wait_time = 5
	timer.one_shot = true
	add_child(timer)
	button_down.connect(on_press)
	timer.timeout.connect(on_timeout)

func on_timeout():
	$"../warning".visible = false

func on_press():
	if $"../warning".visible:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/mainmenu.tscn")
	else:
		$"../warning".visible = true
		timer.start()
