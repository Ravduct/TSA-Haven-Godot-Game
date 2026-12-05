extends Label

@export var pulse_scale: float = 1.2
var last_fuel_value: int = -1

func _process(delta: float) -> void:
	var current_fuel = Global.fuel
	text = "⛽ Fuel: %d" % current_fuel
	
	# Trigger a cool juice pop animation whenever fuel changes
	if current_fuel != last_fuel_value:
		if last_fuel_value != -1:
			_play_pop_animation()
		last_fuel_value = current_fuel

func _play_pop_animation() -> void:
	pivot_offset = size / 2.0
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(pulse_scale, pulse_scale), 0.08).set_trans(Tween.TRANS_BACK)
	tween.tween_property(self, "scale", Vector2.ONE, 0.1).set_trans(Tween.TRANS_SPRING)
