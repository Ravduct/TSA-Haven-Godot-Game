extends CharacterBody2D

const WATER_DAMAGE := 2.0
const WATER_DAMAGE_INTERVAL := 1.0
const WATER_SINK_SPEED := 45.0
const WATER_SWIM_SPEED := 380.0
const WATER_HORIZONTAL_SPEED := 190.0
const WATER_EXIT_SPEED := 680.0
const WATER_DIVE_SPEED := 180.0
const WATER_ACCELERATION := 1200.0

@export var speed = 100
@export var sprint = 150
@export var air_speed = 11
@export var current_speed = speed
@export var speed_modifier = 0

@export var jump_power = 700
@export var current_jump_power = jump_power
@export var jump_power_modifier = 0

@export var gravity: float = 980.0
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
@export var tile_type = TileType.NONE
@export var on_ceiling = false
@export var stuck_to_ceiling = false
@export var spawn_position = null
@onready var respawnNode = get_node("../respawn")

signal TileChanged(tile_type: TileType)
enum TileType { NONE, BOUNCY, EXTRABOUNCY, ICE, STICKY, HURT }

signal StateChanged
enum PlayerState { IDLE, WALL, WALKING, RUNNING, JUMPING, FALLING, CLIMBING, LOWERING, LAND, CEILING, DEATH }

# --- ANIMATION VARIABLES ---
@onready var hitbox: Node2D = $hitbox
@onready var body_sprite: Sprite2D = $hitbox/body
@onready var head_sprite: Sprite2D = $hitbox/head
@onready var left_arm: Sprite2D = $hitbox/"left arm"
@onready var right_arm: Sprite2D = $hitbox/"right arm"
@onready var left_leg: Sprite2D = $hitbox/"left leg"
@onready var right_leg: Sprite2D = $hitbox/"right leg"

var walk_cycle: float = 0.0
var base_body_pos: Vector2
var base_head_pos: Vector2

@onready var water_layers := get_tree().current_scene.find_children("water", "TileMapLayer", true, false)
var water_damage_elapsed := 0.0
var water_surface_y := -INF
var is_in_water: bool = false
var facing_right: bool = true

# --- MOUSE LOOK VARIABLES ---
var time_since_move: float = 0.0
var base_head_rotation: float = 0.0

func respawn():
	water_damage_elapsed = 0.0
	water_surface_y = -INF
	global_position = respawnNode.global_position
	health = 100

func on_state_change(s):
	if s == PlayerState.DEATH: respawn()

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

func _ready():
	spawn_position = self.global_position
	StateChanged.connect(on_state_change)
	
	if body_sprite: base_body_pos = body_sprite.position
	if head_sprite: 
		base_head_pos = head_sprite.position
		base_head_rotation = head_sprite.rotation_degrees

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
	var previous_surface_y := water_surface_y
	update_water(delta)

	if !on_floor:
		current_friction = air_friction
		current_speed = air_speed
	else:
		current_friction = friction
		current_speed = sprint if Input.is_action_pressed("run") else speed
	
	current_friction += friction_modifier
	current_friction = clamp(current_friction, 0.1, 0.99)
	
	current_speed += speed_modifier
	current_speed = clamp(current_speed, 10, INF)
	
	current_jump_power = jump_power + jump_power_modifier
	current_jump_power = clamp(current_jump_power, 0, INF)
	
	current_gravity = gravity + gravity_modifier
	current_gravity = clamp(current_gravity, 0, INF)
	
	var dir = int(Input.is_action_pressed("right")) - int(Input.is_action_pressed("left"))
	
	if is_in_water:
		velocity.x = move_toward(velocity.x, WATER_HORIZONTAL_SPEED * dir, WATER_ACCELERATION * delta)
		var target_velocity_y := WATER_SINK_SPEED
		if jump_held:
			target_velocity_y = -WATER_SWIM_SPEED
		elif Input.is_action_pressed("down"):
			target_velocity_y = WATER_DIVE_SPEED
		velocity.y = move_toward(velocity.y, target_velocity_y, WATER_ACCELERATION * delta)
	else:
		velocity.x += current_speed * dir
		velocity.x *= current_friction
		
		if jump_held and global_position.y <= previous_surface_y and velocity.y < 0.0:
			velocity.y = minf(velocity.y, -WATER_EXIT_SPEED)
		elif (on_floor || (on_ceiling && stuck_to_ceiling) || side_friction == 0.5) && jump_held:
			velocity.y -= current_jump_power
		else:
			velocity.y += current_gravity * delta
			
	velocity.y *= side_friction
	
	if stuck_to_ceiling and jump_held:
		velocity.y -= 20
	
	var last_v = velocity
	move_and_slide()
	
	# --- PERFECT NO-OFFSET FLIP ---
	if dir > 0 and not facing_right:
		facing_right = true
		hitbox.scale.x = 1
	elif dir < 0 and facing_right:
		facing_right = false
		hitbox.scale.x = -1
		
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
		
		if collision:
			if normal.dot(Vector2.UP) > 0:
				on_floor = true
			elif normal.dot(Vector2.DOWN) > 0:
				on_ceiling = true
			else:
				hori = true
		
		if collider.is_in_group("physics_slime"):
			collider.apply_central_force(-normal * 500)
		
		if collider.is_in_group("boing_slime"):
			var bounce = 0.1 if Input.is_action_pressed("down") else 0.65
			if hori:
				if abs(last_v.x) > 100: velocity.x = -last_v.x * bounce
			else:
				if abs(last_v.y) > 100: velocity.y = -last_v.y * bounce
		
		if collider is TileMapLayer && collider.name == "terrain":
			var tile = get_tile_type(collider, collision.get_position() - normal * 2)
			match tile:
				"bouncy":
					tile_type = TileType.BOUNCY
					var bounce = 0.1 if Input.is_action_pressed("down") else 0.5
					if hori:
						if abs(last_v.x) > 100: velocity.x = -last_v.x * bounce
					else:
						if abs(last_v.y) > 100: velocity.y = -last_v.y * bounce
				"extrabouncy":
					tile_type = TileType.EXTRABOUNCY
					var bounce = 0.1 if Input.is_action_pressed("down") else 0.65
					if hori:
						if abs(last_v.x) > 100: velocity.x = -last_v.x * bounce
					else:
						if abs(last_v.y) > 100: velocity.y = -last_v.y * bounce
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
							stuck_to_ceiling = jump_held
							friction_modifier = -0.1
						if hori:
							side_friction = 0.5
				"hurt":
					tile_type = TileType.HURT
					friction_modifier = -0.5
					health -= 1
				_:
					tile_type = TileType.NONE
	
	for body in $hurtbox.get_overlapping_bodies():
		if body.is_in_group("hurt_slime"):
			side_friction = 0.55
			friction_modifier = -0.2
			health -= 1
		if body.is_in_group("hatred_slime"):
			side_friction = 0.8
			friction_modifier = -0.07
			health -= 1
			
	_animate_limbs(delta, dir)
	_handle_mouse_look(delta, dir)
	
	evaluateTileType()
	evaulateState()

# --- MOUSE LOOK LOGIC ---
func _handle_mouse_look(delta: float, dir: int) -> void:
	if dir != 0:
		time_since_move = 0.0
	else:
		time_since_move += delta

	var target_rotation = base_head_rotation
	
	if time_since_move < 5.0:
		var mouse_pos = get_global_mouse_position()
		var world_diff = mouse_pos - global_position
		
		if (facing_right and world_diff.x < 0) or (not facing_right and world_diff.x > 0):
			target_rotation = base_head_rotation - 30.0
		else:
			var angle = world_diff.angle()
			var angle_deg = clamp(rad_to_deg(angle), -25.0, 25.0)
			
			if not facing_right:
				angle_deg = -angle_deg
				
			target_rotation = base_head_rotation + angle_deg

	if head_sprite:
		head_sprite.rotation_degrees = lerpf(head_sprite.rotation_degrees, target_rotation, 5.0 * delta)

func _animate_limbs(delta: float, dir: int) -> void:
	var is_moving = abs(velocity.x) > 20.0
	
	# THE MAGIC DOUBLE NEGATIVE: Prevents the squishing
	var rot_mult = 1.0 if facing_right else -1.0
	
	if is_in_water:
		walk_cycle += delta * 5.0 
		var swing = sin(walk_cycle) * 30.0
		left_arm.rotation_degrees = (swing - 45) * rot_mult
		right_arm.rotation_degrees = (-swing - 45) * rot_mult
		left_leg.rotation_degrees = (-swing) * rot_mult
		right_leg.rotation_degrees = (swing) * rot_mult
		
	elif is_moving and on_floor:
		walk_cycle += delta * (9.0 if velocity.x > 100 else 6.0)
		var swing = sin(walk_cycle) * 45.0
		
		left_arm.rotation_degrees = swing * rot_mult
		right_arm.rotation_degrees = -swing * rot_mult
		left_leg.rotation_degrees = -swing * rot_mult
		right_leg.rotation_degrees = swing * rot_mult
		
		var bob = abs(sin(walk_cycle)) * 4.0
		body_sprite.position.y = base_body_pos.y - bob
		head_sprite.position.y = base_head_pos.y - bob
		
	elif !on_floor and !is_in_water:
		left_arm.rotation_degrees = lerpf(left_arm.rotation_degrees, -30.0 * rot_mult, 10 * delta)
		right_arm.rotation_degrees = lerpf(right_arm.rotation_degrees, -30.0 * rot_mult, 10 * delta)
		left_leg.rotation_degrees = lerpf(left_leg.rotation_degrees, 15.0 * rot_mult, 10 * delta)
		right_leg.rotation_degrees = lerpf(right_leg.rotation_degrees, 15.0 * rot_mult, 10 * delta)
		body_sprite.position.y = lerpf(body_sprite.position.y, base_body_pos.y, 15 * delta)
		head_sprite.position.y = lerpf(head_sprite.position.y, base_head_pos.y, 15 * delta)
		
	else:
		left_arm.rotation_degrees = lerpf(left_arm.rotation_degrees, 0.0, 15 * delta)
		right_arm.rotation_degrees = lerpf(right_arm.rotation_degrees, 0.0, 15 * delta)
		left_leg.rotation_degrees = lerpf(left_leg.rotation_degrees, 0.0, 15 * delta)
		right_leg.rotation_degrees = lerpf(right_leg.rotation_degrees, 0.0, 15 * delta)
		body_sprite.position.y = lerpf(body_sprite.position.y, base_body_pos.y, 15 * delta)
		head_sprite.position.y = lerpf(head_sprite.position.y, base_head_pos.y, 15 * delta)
