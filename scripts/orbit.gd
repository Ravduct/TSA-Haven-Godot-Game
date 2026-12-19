extends Sprite2D

@export var center_target: Sprite2D
@export var orbit_radius: float = 200.0
@export var orbit_speed: float = 0.5 

var current_angle: float = 0.0

func _process(delta: float) -> void:
	if center_target == null:
		return


	current_angle += orbit_speed * delta

	
	current_angle = wrapf(current_angle, 0.0, TAU)


	var offset = Vector2(cos(current_angle), sin(current_angle)) * orbit_radius

	
	global_position = center_target.global_position + offset


func is_aligned(target_angle: float, tolerance: float = 0.05) -> bool:
	return abs(current_angle - target_angle) <= tolerance
