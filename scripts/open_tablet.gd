extends Button

@onready var tablet = get_node("../tablet")
@onready var blur = get_node("../blur")

func _ready():
	tablet.hide()
	blur.hide()
	button_down.connect(on_press)

func on_press():
	get_tree().paused = !tablet.visible
	if tablet.visible:
		tablet.hide()
		blur.hide()
	else:
		tablet.show()
		blur.show()

func _process(_float):
	if Input.is_action_just_pressed("menu"):
		on_press()
