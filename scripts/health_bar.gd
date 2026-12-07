extends ProgressBar

@onready var player = get_tree().current_scene.get_node("player")

func _ready():
	var health_value = player.health
	self.value = health_value
	self.modulate = Color.GREEN
	player.health_changed.connect(on_health_change)

func on_health_change(new_health: float):
	self.value = new_health

	if self.value > 75.0:
		self.modulate = Color.GREEN
	elif self.value > 50.0:
		self.modulate = Color.YELLOW
	elif self.value > 25.0:
		self.modulate = Color.ORANGE
	else:
		self.modulate = Color.RED
