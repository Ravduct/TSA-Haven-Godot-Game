extends CharacterBody2D

var speed = 200
var jump_power = 1000
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var last_state = is_on_floor()
var falling = 0
var ground = 0
var jump = false
@export var flipped = false

func get_tile_type(layer: TileMapLayer, world_pos: Vector2) -> String:
	if layer.tile_set == null or not layer.tile_set.has_custom_data_layer_by_name("type"):
		return ""
	var cell := layer.local_to_map(layer.to_local(world_pos))
	var data := layer.get_cell_tile_data(cell)
	if data == null:
		return ""
	var value = data.get_custom_data("type")
	return value if value is String else ""

func _physics_process(delta: float) -> void:
	if !is_on_floor(): # gravity and movement
		falling += 1
		ground = 0
		velocity += -up_direction * gravity * delta
	else:
		falling = 0
		ground += 1
		velocity = up_direction.rotated(deg_to_rad(-90 if flipped else 90)) * speed
		if jump && ground > 40: 
			velocity += up_direction * jump_power
	
	if falling > 5: up_direction = Vector2.UP
	# stretch and rotation
	$hitbox/sprite.rotation_degrees = rad_to_deg(velocity.angle())
	$hitbox/sprite.flip_v = flipped
	
	if speed != 0:
		var stretch_amount = clamp(velocity.length() / speed, 0.8, 1.5)
		$hitbox/sprite.scale = $hitbox/sprite.scale.lerp(Vector2(stretch_amount, 1.0 / stretch_amount) * 0.2, 0.3)
	else:
		$hitbox/sprite.scale = $hitbox/sprite.scale.lerp(Vector2(1, 1) * 0.2, 0.3)
	
	last_state = is_on_floor()
	move_and_slide()
	
	if !(jump && ground > 40) && !is_on_floor() && last_state: velocity = up_direction.rotated(deg_to_rad(90 if flipped else -90)) * 30
	# collision detection for turning
	var temp = up_direction
	for i in get_slide_collision_count():
		if i >= get_slide_collision_count(): break
		var collision = get_slide_collision(i)
		if collision:
			var normal = collision.get_normal()
			up_direction = normal
			# turn around when "barrier" tile hit in enemies tilemaplayer
			var collider = collision.get_collider()
			if collider is TileMapLayer && collider.name == "enemies":
				var tile = get_tile_type(collider, collision.get_position() - normal * 2)
				if tile == "barrier":
					flipped = !flipped
					up_direction = temp
					velocity = up_direction.rotated(deg_to_rad(-90 if flipped else 90)) * speed
					move_and_slide()
	
	#chase the player
	speed = 200
	jump = false
	$ray.target_position = get_tree().current_scene.get_node("player").global_position - global_position
	if $ray.is_colliding():
		var collider = $ray.get_collider()
		var distance = $ray.get_collision_point() - global_position
		if collider.name == "player":
			if distance.length() < 35:
				speed = 0
			elif distance.length() < 700:
				speed = 400
				if distance.normalized().dot(velocity) <= -0.85:
					flipped = !flipped
				if distance.normalized().dot(up_direction) > 0.85:
					jump = true
