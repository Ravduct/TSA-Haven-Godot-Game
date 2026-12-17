<<<<<<< Updated upstream
extends CharacterBody2D 
	
=======
extends CharacterBody2D

const WATER_DAMAGE := 2.0
const WATER_DAMAGE_INTERVAL := 1.0
const WATER_SINK_SPEED := 45.0
const WATER_SWIM_SPEED := 380.0
const WATER_HORIZONTAL_SPEED := 190.0
const WATER_EXIT_SPEED := 680.0
const WATER_DIVE_SPEED := 180.0
const WATER_ACCELERATION := 1200.0

@export_group("Boing Audio")
@export var min_boing_speed: float = 900.0
@export var min_ceiling_boing_speed: float = 750.0
@export var max_boing_speed: float = 1800.0
@export var boing_min_volume_db: float = -6.0
@export var boing_max_volume_db: float = 3.0
@export var boing_pitch_scale_range: float = 0.25

>>>>>>> Stashed changes
@export var speed = 100
@export var sprint = 150
@export var air_speed = 11
@export var air_accel = 4.0
@export var current_speed = speed
@export var speed_modifier = 0

@export var jump_power = 700
@export var current_jump_power = jump_power
@export var jump_power_modifier = 0

@export var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
@export var current_gravity = gravity
@export var gravity_modifier = 0

@export var friction = 0.8
@export var air_friction = 0.98
@export var side_friction = 1
@export var current_friction = friction
@export var friction_modifier = 0
signal health_changed(new_health: float)
@export var health : float = 100.0:
	set(value):
		health = value
		health_changed.emit(health)

@export var state = PlayerState.IDLE
@export var on_floor = false
## The type of tile the player is currently on so health bar can check if the player is on a hurt tile
@export var tile_type = TileType.NONE
@export var on_ceiling = false
@export var stuck_to_ceiling = false
@export var spawn_position = null
<<<<<<< Updated upstream
=======
@onready var respawnNode = get_node_or_null(NodePath("../respawn"))
>>>>>>> Stashed changes

signal TileChanged(tile_type: TileType)
enum TileType {
	NONE,
	BOUNCY,
	EXTRABOUNCY,
	ICE,
	STICKY,
	HURT
}

signal StateChanged
<<<<<<< Updated upstream
enum PlayerState {
	IDLE,
	WALL,
	WALKING,
	RUNNING,
	JUMPING,
	FALLING,
	CLIMBING,
	LOWERING,
	LAND,
	CEILING,
	DEATH
}

func on_state_change(s):
	s = PlayerState.find_key(s)
=======
enum PlayerState { IDLE, WALL, WALKING, RUNNING, JUMPING, FALLING, CLIMBING, LOWERING, LAND, CEILING, DEATH }

@onready var hitbox: Node2D = _find_node(["hitbox", "Hitbox"]) as Node2D
@onready var body_sprite: Sprite2D = _find_node(["hitbox/body", "Hitbox/Body", "hitbox/Body"]) as Sprite2D
@onready var head_sprite: Sprite2D = _find_node(["hitbox/head", "Hitbox/Head", "hitbox/Head"]) as Sprite2D
@onready var left_arm: Sprite2D = _find_node(["hitbox/left arm", "Hitbox/Left Arm", "hitbox/Left Arm"]) as Sprite2D
@onready var right_arm: Sprite2D = _find_node(["hitbox/right arm", "Hitbox/Right Arm", "hitbox/Right Arm"]) as Sprite2D
@onready var left_leg: Sprite2D = _find_node(["hitbox/left leg", "Hitbox/Left Leg", "hitbox/Left Leg"]) as Sprite2D
@onready var right_leg: Sprite2D = _find_node(["hitbox/right leg", "Hitbox/Right Leg", "hitbox/Right Leg"]) as Sprite2D
@onready var hurtbox: Area2D = _find_node(["hurtbox", "Hurtbox", "hitbox/hurtbox"]) as Area2D
@onready var boing_sound: AudioStreamPlayer2D = _find_node(["boing", "Boing"]) as AudioStreamPlayer2D

var walk_cycle: float = 0.0
var swim_cycle: float = 0.0
var climb_cycle: float = 0.0
var base_body_pos: Vector2 = Vector2.ZERO
var base_head_pos: Vector2 = Vector2.ZERO
var base_left_arm_pos: Vector2 = Vector2.ZERO
var base_right_arm_pos: Vector2 = Vector2.ZERO

@onready var water_layers := get_tree().current_scene.find_children("water", "TileMapLayer", true, false)
var water_damage_elapsed := 0.0
var water_surface_y := -INF
var is_in_water: bool = false
var facing_right: bool = true

var impact_wobble: float = 0.0
var arm_inertia: float = 0.0
var air_time: float = 0.0
var same_dir_time: float = 0.0
var _last_move_dir: int = 0
var _was_on_floor: bool = false
var prev_frame_velocity: Vector2 = Vector2.ZERO
var current_look_vertical_factor: float = 0.0

var time_since_move: float = 0.0
var base_head_rotation: float = 0.0
var _last_mouse_pos: Vector2 = Vector2.ZERO
var _logged_missing_nodes: bool = false

func _find_node(paths: Array[String]) -> Node:
	for p in paths:
		var n := get_node_or_null(NodePath(p))
		if n != null:
			return n
	return null

func respawn():
	water_damage_elapsed = 0.0
	water_surface_y = -INF
	if respawnNode:
		global_position = respawnNode.global_position
	elif spawn_position != null:
		global_position = spawn_position
	health = 100

func on_state_change(s):
	if s == PlayerState.DEATH:
		respawn()
>>>>>>> Stashed changes

func evaulateState():
	var last = state
	var delta = get_position_delta()
	if delta.length() <= 0.1:
		state = PlayerState.WALL if side_friction == 0.5 else PlayerState.IDLE
	elif delta.x != 0:
		if abs(delta.x) <= 10:
			state = PlayerState.WALKING
		else:
			state = PlayerState.RUNNING
	
	if !on_floor:
		if delta.y < 0:
			state = PlayerState.CLIMBING if side_friction == 0.5 else PlayerState.JUMPING
		elif delta.y > 0.1:
			state = PlayerState.LOWERING if side_friction == 0.5 else PlayerState.FALLING
		if on_ceiling:
			state = PlayerState.CEILING
	elif last == PlayerState.FALLING:
		state = PlayerState.LAND
	
	if health <= 0:
		state = PlayerState.DEATH
	
	if state != last:
		StateChanged.emit(state)

func evaluateTileType():
	var last = tile_type
	if tile_type != last:
		TileChanged.emit(tile_type)

func get_tile_type(layer: TileMapLayer, world_pos: Vector2) -> String:
	if layer.tile_set == null or not layer.tile_set.has_custom_data_layer_by_name("type"):
		return ""
	var cell := layer.local_to_map(layer.to_local(world_pos))
	var data := layer.get_cell_tile_data(cell)
	if data == null:
		return ""
	var value = data.get_custom_data("type")
	return value if value is String else ""

func _get_impact_speed(normal: Vector2, pre_slide_vel: Vector2, is_hori: bool, is_ceiling: bool) -> float:
	if is_ceiling:
		return maxf(absf(pre_slide_vel.y), -pre_slide_vel.dot(-normal))
	if is_hori:
		return maxf(absf(pre_slide_vel.x), absf(pre_slide_vel.dot(-normal)))
	return maxf(absf(pre_slide_vel.y), absf(pre_slide_vel.dot(-normal)))

func _play_boing(base_pitch: float = 1.0, impact_speed: float = 0.0, is_ceiling: bool = false) -> void:
	var threshold := min_ceiling_boing_speed if is_ceiling else min_boing_speed
	if impact_speed < threshold:
		return
	if boing_sound == null or boing_sound.stream == null:
		return
	var span := maxf(max_boing_speed - threshold, 1.0)
	var intensity := clampf((impact_speed - threshold) / span, 0.0, 1.0)
	var dynamic_vol := lerpf(boing_min_volume_db, boing_max_volume_db, intensity)
	var dynamic_pitch := base_pitch * lerpf(1.0 - boing_pitch_scale_range * 0.5, 1.0 + boing_pitch_scale_range * 0.5, intensity)

	var p := AudioStreamPlayer2D.new()
	p.name = "BoingSFXPlayer"
	p.stream = boing_sound.stream
	p.bus = boing_sound.bus
	p.volume_db = dynamic_vol
	p.pitch_scale = dynamic_pitch
	p.max_distance = boing_sound.max_distance
	p.attenuation = boing_sound.attenuation
	p.panning_strength = boing_sound.panning_strength
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()

func _ready():
	spawn_position = self.global_position
	StateChanged.connect(on_state_change)
<<<<<<< Updated upstream

func _physics_process(delta: float):
=======
	_last_mouse_pos = get_global_mouse_position()
	
	if body_sprite:
		base_body_pos = body_sprite.position
	if head_sprite:
		base_head_pos = head_sprite.position
		base_head_rotation = head_sprite.rotation_degrees
	if left_arm:
		base_left_arm_pos = left_arm.position
	if right_arm:
		base_right_arm_pos = right_arm.position

func update_water(delta: float) -> void:
	is_in_water = false
	water_surface_y = -INF
	for node in water_layers:
		var layer := node as TileMapLayer
		var cell := layer.local_to_map(layer.to_local(global_position))
		if layer.get_cell_source_id(cell) != -1:
			is_in_water = true
			if layer.get_cell_source_id(cell + Vector2i.UP) == -1:
				var surface := layer.map_to_local(cell) - Vector2(0, layer.tile_set.tile_size.y * 0.5)
				water_surface_y = layer.to_global(surface).y
			break

	if not is_in_water:
		water_damage_elapsed = 0.0
		return

	water_damage_elapsed += delta
	if water_damage_elapsed >= WATER_DAMAGE_INTERVAL:
		water_damage_elapsed -= WATER_DAMAGE_INTERVAL
		health = maxf(health - WATER_DAMAGE, 0.0)

func _physics_process(delta: float):
	if Input.is_action_just_pressed("respawn"):
		respawn()
		return

	var jump_held := Input.is_action_pressed("jump")
	var jump_just_pressed := Input.is_action_just_pressed("jump")
	var previous_surface_y := water_surface_y
	update_water(delta)

>>>>>>> Stashed changes
	if !on_floor:
		current_friction = air_friction
		current_speed = air_speed
		air_time += delta
	else:
		current_friction = friction
		current_speed = sprint if Input.is_action_pressed("run") else speed
		air_time = 0.0
	
	current_friction += friction_modifier
	current_friction = clamp(current_friction, 0.1, 0.99)
	
	current_speed += speed_modifier
	current_speed = clamp(current_speed, 10, INF)
	
	current_jump_power = jump_power
	current_jump_power += jump_power_modifier
	current_jump_power = clamp(current_jump_power, 0, INF)
	
	current_gravity = gravity
	current_gravity += gravity_modifier
	current_gravity = clamp(current_gravity, 0, INF)
	
<<<<<<< Updated upstream
	velocity.x += current_speed * (int(Input.is_action_pressed("right")) - int(Input.is_action_pressed("left")))
	velocity.x *= current_friction
	
	if (on_floor || (on_ceiling && stuck_to_ceiling) || side_friction == 0.5) && Input.is_action_pressed("jump"):
		velocity.y -= current_jump_power
	else:
		velocity.y += current_gravity * delta
=======
	var dir = int(Input.is_action_pressed("right")) - int(Input.is_action_pressed("left"))
	if dir != 0 and dir == _last_move_dir:
		same_dir_time += delta
	else:
		same_dir_time = 0.0
		if dir != 0:
			_last_move_dir = dir

	var jumped_this_step := false
	if is_in_water:
		velocity.x = move_toward(velocity.x, WATER_HORIZONTAL_SPEED * dir, WATER_ACCELERATION * delta)
		var target_velocity_y := WATER_SINK_SPEED
		if jump_held:
			target_velocity_y = -WATER_SWIM_SPEED
		elif Input.is_action_pressed("down"):
			target_velocity_y = WATER_DIVE_SPEED
		velocity.y = move_toward(velocity.y, target_velocity_y, WATER_ACCELERATION * delta)
	else:
		if on_floor:
			velocity.x += current_speed * dir
		else:
			velocity.x += (float(current_speed) + air_accel * delta * 10.0) * dir
		velocity.x *= current_friction
		
		if jump_held and global_position.y <= previous_surface_y and velocity.y < 0.0:
			velocity.y = minf(velocity.y, -WATER_EXIT_SPEED)
			jumped_this_step = true
		elif (on_floor || (on_ceiling && stuck_to_ceiling) || side_friction == 0.5) && jump_held:
			velocity.y -= current_jump_power
			if jump_just_pressed or _was_on_floor:
				jumped_this_step = true
		else:
			velocity.y += current_gravity * delta
			
>>>>>>> Stashed changes
	velocity.y *= side_friction
	
	if stuck_to_ceiling:
		velocity.y -= 20

	if jumped_this_step:
		arm_inertia *= 0.35
		air_time = 0.0
	
	var last_v = velocity
	move_and_slide()
	
<<<<<<< Updated upstream
	if velocity.x != 0: $hitbox/sprite.flip_h = velocity.x > 0
=======
	if dir != 0:
		var target_facing = dir > 0
		if facing_right != target_facing:
			facing_right = target_facing
			
	var target_scale_x: float = 1.0 if facing_right else -1.0
	var facing_sign: float = 1.0 if facing_right else -1.0
	if hitbox:
		hitbox.scale.x = lerpf(hitbox.scale.x, target_scale_x, 15.0 * delta)
		
		var target_model_rot: float = 0.0
		if is_in_water:
			var swim_pitch: float = clamp(velocity.y * 0.0007, -0.45, 0.45)
			var swim_side_lean: float = clamp(velocity.x * 0.0016, -0.55, 0.55)
			target_model_rot = swim_pitch + swim_side_lean
		elif not (stuck_to_ceiling or side_friction == 0.5):
			var base_lean: float = velocity.x * 0.0003
			var look_lean_multiplier: float = remap(current_look_vertical_factor, -1.0, 1.0, 0.5, 1.2)
			target_model_rot = base_lean * look_lean_multiplier
		hitbox.rotation = lerpf(hitbox.rotation, target_model_rot, 10.0 * delta)
		
	_was_on_floor = on_floor
>>>>>>> Stashed changes
	on_floor = false
	on_ceiling = false
	stuck_to_ceiling = false
	friction_modifier = 0
	speed_modifier = 0
	jump_power_modifier = 0
	gravity_modifier = 0
	side_friction = 1
	
	var hori = false
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		var normal = collision.get_normal()
		var col_ceiling := false
		var col_hori := false
		
		if collision:
			if normal.dot(Vector2.UP) > 0:
				if not on_floor and abs(prev_frame_velocity.y) > 150:
					impact_wobble += abs(prev_frame_velocity.y) * 0.02
				on_floor = true
			elif normal.dot(Vector2.DOWN) > 0:
				on_ceiling = true
				col_ceiling = true
			else:
				hori = true
				col_hori = true
		
		var impact_spd := _get_impact_speed(normal, last_v, col_hori, col_ceiling)
		
		if collider.is_in_group("physics_slime"):
			collider.apply_central_force(-normal * 500)
		
		if collider.is_in_group("boing_slime"):
			impact_wobble += clampf(impact_spd * 0.015, 2.0, 14.0)
			_play_boing(1.05, impact_spd, col_ceiling)
			var bounce = 0.1 if Input.is_action_pressed("down") else 0.65
			if col_hori:
				if abs(last_v.x) > 100:
					velocity.x = -last_v.x * bounce
			else:
				if abs(last_v.y) > 100:
					velocity.y = -last_v.y * bounce
		
		if collider is TileMapLayer && collider.name == "terrain":
			var tile = get_tile_type(collider, collision.get_position() - normal * 2)
			match tile:
				"bouncy":
<<<<<<< Updated upstream
					tile_type = TileType.BOUNCY # update tile type to enum
=======
					tile_type = TileType.BOUNCY
					impact_wobble += clampf(impact_spd * 0.018, 2.0, 16.0)
					_play_boing(1.0, impact_spd, col_ceiling)
>>>>>>> Stashed changes
					var bounce = 0.1 if Input.is_action_pressed("down") else 0.5
					if col_hori:
						if abs(last_v.x) > 100:
							velocity.x = -last_v.x * bounce
					else:
						if abs(last_v.y) > 100:
							velocity.y = -last_v.y * bounce
				"extrabouncy":
					tile_type = TileType.EXTRABOUNCY
					impact_wobble += clampf(impact_spd * 0.024, 3.0, 22.0)
					_play_boing(1.2, impact_spd, col_ceiling)
					var bounce = 0.1 if Input.is_action_pressed("down") else 0.65
					if col_hori:
						if abs(last_v.x) > 100:
							velocity.x = -last_v.x * bounce
					else:
						if abs(last_v.y) > 100:
							velocity.y = -last_v.y * bounce
				"ice":
					tile_type = TileType.ICE
					friction_modifier = 0.99
					speed_modifier = -1000
				"sticky":
					tile_type = TileType.STICKY
					speed_modifier = 10
					jump_power_modifier = -700
					if !on_floor: 
						if on_ceiling:
							stuck_to_ceiling = true
							friction_modifier = -0.1
						if col_hori:
							side_friction = 0.5
				"hurt":
					tile_type = TileType.HURT
					friction_modifier = -0.5
				_:
					tile_type = TileType.NONE
	
<<<<<<< Updated upstream
	for body in $hurtbox.get_overlapping_bodies():
		if body.is_in_group("hurt_slime"):
			side_friction = 0.55
			friction_modifier = -0.2
=======
	if hurtbox:
		for body in hurtbox.get_overlapping_bodies():
			if body.is_in_group("hurt_slime"):
				side_friction = 0.55
				friction_modifier = -0.2
				health -= 1
			if body.is_in_group("hatred_slime"):
				side_friction = 0.8
				friction_modifier = -0.07
				health -= 1
			
	_animate_limbs(delta, dir, facing_sign)
	_handle_mouse_look(delta, dir, facing_sign)
>>>>>>> Stashed changes
	
	prev_frame_velocity = velocity
	evaluateTileType()
	evaulateState()

<<<<<<< Updated upstream

func _on_area_2d_body_entered(body: Node2D) -> void:
	pass # Replace with function body.


func _on_interaction_area_body_entered(body: Node2D) -> void:
	pass # Replace with function body.


func _on_area_2d_body_exited(body: Node2D) -> void:
	pass # Replace with function body.


func _on_interaction_area_body_exited(body: Node2D) -> void:
	pass # Replace with function body.
=======
func _handle_mouse_look(delta: float, dir: int, facing_sign: float) -> void:
	var mouse_pos: Vector2 = get_global_mouse_position()
	if dir != 0 or mouse_pos.distance_to(_last_mouse_pos) > 1.0:
		time_since_move = 0.0
		_last_mouse_pos = mouse_pos
	else:
		time_since_move += delta

	var target_rotation: float = base_head_rotation
	
	if time_since_move < 5.0:
		var world_diff: Vector2 = mouse_pos - global_position
		if world_diff.length() > 1.0:
			current_look_vertical_factor = clamp(-world_diff.normalized().y, -1.0, 1.0)
			var forward_x: float = world_diff.x * facing_sign
			var pitch_deg: float = rad_to_deg(atan2(world_diff.y, maxf(absf(world_diff.x), 1.0)))
			if forward_x < -12.0:
				target_rotation = base_head_rotation - 20.0 * facing_sign
			else:
				target_rotation = base_head_rotation + clamp(pitch_deg, -25.0, 25.0)
	else:
		current_look_vertical_factor = 0.0

	if head_sprite:
		head_sprite.rotation_degrees = lerpf(head_sprite.rotation_degrees, target_rotation, 8.0 * delta)

func _animate_limbs(delta: float, dir: int, facing_sign: float) -> void:
	if not _logged_missing_nodes:
		_logged_missing_nodes = true
		if not left_arm or not right_arm or not left_leg or not right_leg or not head_sprite:
			push_warning("Missing nodes -> head=%s la=%s ra=%s ll=%s rl=%s" % [head_sprite, left_arm, right_arm, left_leg, right_leg])

	var is_moving: bool = abs(velocity.x) > 5.0 or dir != 0
	var is_climbing_wall: bool = (not on_floor) and (not is_in_water) and (side_friction == 0.5)
	var is_climbing_ceiling: bool = (not on_floor) and (not is_in_water) and stuck_to_ceiling
	var back_dir: float = -facing_sign
	# Subtle extra swing in the direction you're sustaining movement.
	var stride_boost: float = clamp(same_dir_time * 10.0, 0.0, 12.0) * float(_last_move_dir) * facing_sign
	
	impact_wobble = lerp(impact_wobble, 0.0, 8.0 * delta)
	
	if is_in_water:
		arm_inertia = lerpf(arm_inertia, 0.0, 10.0 * delta)
		var swim_speed: float = 6.0 + clamp(velocity.length() * 0.025, 0.0, 8.0)
		swim_cycle += delta * swim_speed
		var stroke: float = sin(swim_cycle) * back_dir
		var recovery: float = cos(swim_cycle) * back_dir
		var kick: float = sin(swim_cycle * 2.0) * 28.0 * back_dir
		
		if left_arm:
			left_arm.rotation_degrees = lerpf(left_arm.rotation_degrees, -75.0 + stroke * 55.0, 12 * delta)
			left_arm.position = left_arm.position.lerp(base_left_arm_pos + Vector2(recovery * 4.0, -abs(stroke) * 4.0), 12 * delta)
		if right_arm:
			right_arm.rotation_degrees = lerpf(right_arm.rotation_degrees, -75.0 - stroke * 55.0, 12 * delta)
			right_arm.position = right_arm.position.lerp(base_right_arm_pos + Vector2(-recovery * 4.0, -abs(stroke) * 4.0), 12 * delta)
		if left_leg:
			left_leg.rotation_degrees = lerpf(left_leg.rotation_degrees, 15.0 + kick, 12 * delta)
		if right_leg:
			right_leg.rotation_degrees = lerpf(right_leg.rotation_degrees, 15.0 - kick, 12 * delta)
		
		var bob: float = sin(swim_cycle * 2.0) * 3.0
		var side_roll_x: float = cos(swim_cycle) * 4.5 * back_dir
		if body_sprite:
			body_sprite.position.y = lerpf(body_sprite.position.y, base_body_pos.y + bob, 12 * delta)
			body_sprite.position.x = lerpf(body_sprite.position.x, base_body_pos.x + side_roll_x, 12 * delta)
		if head_sprite:
			head_sprite.position.y = lerpf(head_sprite.position.y, base_head_pos.y + bob * 0.8, 12 * delta)
			head_sprite.position.x = lerpf(head_sprite.position.x, base_head_pos.x + side_roll_x * 0.6, 12 * delta)

	elif is_climbing_ceiling:
		arm_inertia = lerpf(arm_inertia, 0.0, 10.0 * delta)
		var climb_motion: float = abs(velocity.x) + abs(velocity.y)
		if climb_motion > 8.0:
			climb_cycle += delta * (4.0 + clamp(climb_motion * 0.04, 0.0, 10.0))
		var reach: float = sin(climb_cycle) * back_dir
		var pull: float = cos(climb_cycle)
		
		if left_arm:
			left_arm.position = left_arm.position.lerp(base_left_arm_pos + Vector2(reach * 6.0, -9.0), 16 * delta)
			left_arm.rotation_degrees = lerpf(left_arm.rotation_degrees, -135.0 + reach * 25.0, 16 * delta)
		if right_arm:
			right_arm.position = right_arm.position.lerp(base_right_arm_pos + Vector2(-reach * 6.0, -9.0), 16 * delta)
			right_arm.rotation_degrees = lerpf(right_arm.rotation_degrees, -135.0 - reach * 25.0, 16 * delta)
		if left_leg:
			left_leg.rotation_degrees = lerpf(left_leg.rotation_degrees, 25.0 - reach * 20.0, 12 * delta)
		if right_leg:
			right_leg.rotation_degrees = lerpf(right_leg.rotation_degrees, 25.0 + reach * 20.0, 12 * delta)
		
		if body_sprite:
			body_sprite.position.y = lerpf(body_sprite.position.y, base_body_pos.y - 2.0 + abs(pull) * 1.5, 14 * delta)
			body_sprite.position.x = lerpf(body_sprite.position.x, base_body_pos.x + reach * 2.0, 14 * delta)
		if head_sprite:
			head_sprite.position.y = lerpf(head_sprite.position.y, base_head_pos.y - 2.0, 14 * delta)

	elif is_climbing_wall:
		arm_inertia = lerpf(arm_inertia, 0.0, 10.0 * delta)
		var climb_motion: float = abs(velocity.y) + abs(velocity.x)
		if climb_motion > 8.0:
			climb_cycle += delta * (4.0 + clamp(climb_motion * 0.04, 0.0, 10.0))
		var reach: float = sin(climb_cycle) * back_dir
		
		if left_arm:
			left_arm.position = left_arm.position.lerp(base_left_arm_pos + Vector2(8.0, reach * 6.0), 16 * delta)
			left_arm.rotation_degrees = lerpf(left_arm.rotation_degrees, -65.0 + reach * 25.0, 16 * delta)
		if right_arm:
			right_arm.position = right_arm.position.lerp(base_right_arm_pos + Vector2(8.0, -reach * 6.0), 16 * delta)
			right_arm.rotation_degrees = lerpf(right_arm.rotation_degrees, -65.0 - reach * 25.0, 16 * delta)
		if left_leg:
			left_leg.rotation_degrees = lerpf(left_leg.rotation_degrees, -25.0 - reach * 25.0, 12 * delta)
		if right_leg:
			right_leg.rotation_degrees = lerpf(right_leg.rotation_degrees, -25.0 + reach * 25.0, 12 * delta)
		
		if body_sprite:
			body_sprite.position.x = lerpf(body_sprite.position.x, base_body_pos.x + 2.5, 14 * delta)
			body_sprite.position.y = lerpf(body_sprite.position.y, base_body_pos.y - reach * 1.5, 14 * delta)
		if head_sprite:
			head_sprite.position.y = lerpf(head_sprite.position.y, base_head_pos.y - reach * 1.5, 14 * delta)
		
	elif is_moving and on_floor:
		arm_inertia = lerpf(arm_inertia, 0.0, 10.0 * delta)
		walk_cycle += delta * (12.0 if abs(velocity.x) > 120 else 8.0)
		var swing: float = sin(walk_cycle) * 45.0 * back_dir
		
		if left_arm:
			left_arm.rotation_degrees = lerpf(left_arm.rotation_degrees, swing, 14 * delta)
			left_arm.position = left_arm.position.lerp(base_left_arm_pos, 14 * delta)
		if right_arm:
			right_arm.rotation_degrees = lerpf(right_arm.rotation_degrees, -swing, 14 * delta)
			right_arm.position = right_arm.position.lerp(base_right_arm_pos, 14 * delta)
		if left_leg:
			left_leg.rotation_degrees = lerpf(left_leg.rotation_degrees, -swing + stride_boost, 14 * delta)
		if right_leg:
			right_leg.rotation_degrees = lerpf(right_leg.rotation_degrees, swing + stride_boost, 14 * delta)
		
		var bob: float = abs(sin(walk_cycle)) * 6.0
		var side_sway: float = cos(walk_cycle * 2.0) * 2.0 * back_dir
		if body_sprite:
			body_sprite.position.y = lerpf(body_sprite.position.y, base_body_pos.y - bob, 15 * delta)
			body_sprite.position.x = lerpf(body_sprite.position.x, base_body_pos.x + side_sway, 15 * delta)
		if head_sprite:
			head_sprite.position.y = lerpf(head_sprite.position.y, base_head_pos.y - bob - 1.0, 15 * delta)
		
	elif !on_floor and !is_in_water:
		# Ramp inertia in gently so single-tile drops don't feel heavy.
		var air_build: float = clamp(air_time * 2.5, 0.0, 1.0)
		var target_inertia: float = -velocity.x * 0.025 * back_dir * air_build
		arm_inertia = lerpf(arm_inertia, target_inertia, 7.0 * delta)
		var air_drag_y: float = clamp(velocity.y * 0.015, -22.0, 22.0)
		
		var bounce_wobble_left: float = sin(Time.get_ticks_msec() * 0.025) * impact_wobble * back_dir
		var bounce_wobble_right: float = cos(Time.get_ticks_msec() * 0.025) * impact_wobble * back_dir
		
		var target_left_arm_rot: float = arm_inertia + air_drag_y + bounce_wobble_left
		var target_right_arm_rot: float = arm_inertia + air_drag_y + bounce_wobble_right
		var target_left_leg_rot: float = arm_inertia - air_drag_y - bounce_wobble_left
		var target_right_leg_rot: float = arm_inertia - air_drag_y - bounce_wobble_right
		
		if left_arm:
			left_arm.rotation_degrees = lerpf(left_arm.rotation_degrees, target_left_arm_rot, 12 * delta)
			left_arm.position = left_arm.position.lerp(base_left_arm_pos, 12 * delta)
		if right_arm:
			right_arm.rotation_degrees = lerpf(right_arm.rotation_degrees, target_right_arm_rot, 12 * delta)
			right_arm.position = right_arm.position.lerp(base_right_arm_pos, 12 * delta)
		if left_leg:
			left_leg.rotation_degrees = lerpf(left_leg.rotation_degrees, target_left_leg_rot, 12 * delta)
		if right_leg:
			right_leg.rotation_degrees = lerpf(right_leg.rotation_degrees, target_right_leg_rot, 12 * delta)
		
		if body_sprite:
			body_sprite.position.y = lerpf(body_sprite.position.y, base_body_pos.y, 12 * delta)
			body_sprite.position.x = lerpf(body_sprite.position.x, base_body_pos.x, 12 * delta)
		if head_sprite:
			head_sprite.position.y = lerpf(head_sprite.position.y, base_head_pos.y, 12 * delta)
		
	else:
		arm_inertia = lerpf(arm_inertia, 0.0, 10.0 * delta)
		if left_arm:
			left_arm.rotation_degrees = lerpf(left_arm.rotation_degrees, 0.0, 12 * delta)
			left_arm.position = left_arm.position.lerp(base_left_arm_pos, 12 * delta)
		if right_arm:
			right_arm.rotation_degrees = lerpf(right_arm.rotation_degrees, 0.0, 12 * delta)
			right_arm.position = right_arm.position.lerp(base_right_arm_pos, 12 * delta)
		if left_leg:
			left_leg.rotation_degrees = lerpf(left_leg.rotation_degrees, 0.0, 12 * delta)
		if right_leg:
			right_leg.rotation_degrees = lerpf(right_leg.rotation_degrees, 0.0, 12 * delta)
		if body_sprite:
			body_sprite.position.y = lerpf(body_sprite.position.y, base_body_pos.y, 12 * delta)
			body_sprite.position.x = lerpf(body_sprite.position.x, base_body_pos.x, 12 * delta)
		if head_sprite:
			head_sprite.position.y = lerpf(head_sprite.position.y, base_head_pos.y, 12 * delta)
>>>>>>> Stashed changes
