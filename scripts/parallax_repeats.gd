extends Parallax2D

func _process(_delta: float) -> void:
	var view := get_viewport().get_canvas_transform().affine_inverse() * get_viewport_rect()
	var repeat_width := absf(global_scale.x) * repeat_size.x
	if repeat_width <= 0.0:
		return

	# Leave an extra repeat on each side for the scroll offset.
	repeat_times = 2 * ceili(view.size.x / repeat_width) + 3
