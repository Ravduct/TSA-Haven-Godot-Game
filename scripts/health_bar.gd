extends ProgressBar

@onready var player = get_tree().current_scene.get_node("player")
var health_tween: Tween

func _ready():
	self.modulate = Color.GREEN

	var health_value = player.health
	self.value = health_value
	player.health_changed.connect(on_health_change)

func on_health_change(new_health: float):

	var target_color = Color.GREEN
	if new_health <= 25.0:
		target_color = Color.RED
	elif new_health <= 50.0:
		target_color = Color.ORANGE
	elif new_health <= 75.0:
		target_color = Color.YELLOW

	if health_tween:
		health_tween.kill()

	health_tween = create_tween().set_parallel(true)
	health_tween.tween_property(self, "value", new_health, 0.3)
	health_tween.tween_property(self, "modulate", target_color, 0.3)
