extends Area2D

@export var launch_sprite: Sprite2D
@export var dog: Sprite2D

var player: CharacterBody2D
var finishing := false

func _ready() -> void:
	player = get_tree().current_scene.get_node_or_null("player") as CharacterBody2D
	body_entered.connect(enter)

func enter(body: Node2D) -> void:
	if body != player or finishing:
		return
	finishing = true
	finish.call_deferred()

func finish() -> void:
	var launch_origin := Vector2.ZERO
	var idle_texture: Texture2D
	var dog_was_visible := dog != null and dog.visible
	if launch_sprite != null:
		launch_origin = launch_sprite.global_position
		idle_texture = launch_sprite.texture
		await play_launch()

	var error := get_tree().change_scene_to_file("res://scenes/end.tscn")
	if error != OK:
		finishing = false
		if launch_sprite != null:
			launch_sprite.global_position = launch_origin
			launch_sprite.texture = idle_texture
			player.show()
			player.set_physics_process(true)
			if dog != null:
				dog.visible = dog_was_visible
		push_error("Could not open the end scene: %s" % error_string(error))

func play_launch() -> void:
	launch_sprite.texture = preload("res://image assets/ship whole with fire.png")
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	player.hide()
	if dog != null:
		dog.hide()

	while true:
		var view := get_viewport().get_canvas_transform().affine_inverse() * get_viewport_rect()
		var rocket := launch_sprite.global_transform * launch_sprite.get_rect()
		if rocket.end.y < view.position.y:
			return

		var distance := rocket.end.y - view.position.y + 150.0
		var destination := launch_sprite.global_position + Vector2.UP * distance
		var duration := clampf(distance / 750.0, 0.5, 3.0)
		var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(launch_sprite, "global_position", destination, duration)
		await tween.finished
