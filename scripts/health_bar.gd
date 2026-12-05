extends ProgressBar

@onready var player = get_node("/root/level/player")

func _ready():
	var health_value = player.health
	self.value = health_value
	player.health_changed.connect(on_health_change)

func on_health_change(new_health: float):
	self.value = new_health
