extends CharacterBody2D 
	
@export var speed = 100
@export var sprint = 150
@export var air_speed = 10
@export var current_speed = speed
@export var speed_modifier = 0

@export var jump_power = 700
@export var current_jump_power = jump_power
@export var jump_power_modifier = 0

@export var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
@export var current_gravity = gravity
@export var gravity_modifier = 0

@export var friction = 0.8
@export var air_friction = 0.99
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

# --- WATER VARIABLES ---
@export_group("Water Physics")
@export var water_tilemap: TileMapLayer
@export var water_gravity_scale: float = 0.3
@export var water_max_fall_speed: float = 100.0
@export var swim_up_speed: float = 150.0
@export var water_jump_power: float = 450.0 # Weaker than normal jump_power (700)

var is_underwater: bool = false
var is_at_water_surface: bool = false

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

# --- WATER CHECKING ---
func check_water() -> void:
	if water_tilemap == null:
		water_tilemap = get_tree().current_scene.find_child("water", true, false) as TileMapLayer
		if water_tilemap == null:
			is_underwater = false
			is_at_water_surface = false
			return
			
	# Check center for underwater status
	var cell = water_tilemap.local_to_map(water_tilemap.to_local(global_position))
	is_underwater = water_tilemap.get_cell_source_id(cell) != -1
	
	# Check if the tile ABOVE the player is empty. If so, they are at the surface!
	var above_cell = cell + Vector2i(0, -1)
	is_at_water_surface = is_underwater and water_tilemap.get_cell_source_id(above_cell) == -1

func _ready():
	spawn_position = self.global_position
	StateChanged.connect(on_state_change)

func _physics_process(delta: float):
	check_water()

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
	
	current_jump_power = jump_power
	current_jump_power += jump_power_modifier
	current_jump_power = clamp(current_jump_power, 0, INF)
	
	current_gravity = gravity
	current_gravity += gravity_modifier
	current_gravity = clamp(current_gravity, 0, INF)
	
	if is_underwater:
		current_gravity *= water_gravity_scale
	
	velocity.x += current_speed * (int(Input.is_action_pressed("right")) - int(Input.is_action_pressed("left")))
	velocity.x *= current_friction
	
	var can_jump = (on_floor || (on_ceiling && stuck_to_ceiling) || side_friction == 0.5)
	
	# --- WATER / JUMP LOGIC ---
	if is_underwater:
		if Input.is_action_just_pressed("jump") and is_at_water_surface:
			# JUMP OUT OF WATER
			velocity.y = -water_jump_power
		elif Input.is_action_pressed("jump"):
			# Swim up
			velocity.y = move_toward(velocity.y, -swim_up_speed, 800 * delta)
		else:
			# Sink slowly
			velocity.y += current_gravity * delta
			if velocity.y > water_max_fall_speed:
				velocity.y = water_max_fall_speed
	elif can_jump && Input.is_action_pressed("jump"):
		# Normal jump
		velocity.y -= current_jump_power
	else:
		# Normal gravity
		velocity.y += current_gravity * delta
	# ---------------------------
		
	velocity.y *= side_friction
	
	if stuck_to_ceiling:
		velocity.y -= 20
	
	var last_v = velocity
	move_and_slide()
	
	if velocity.x != 0: $hitbox/sprite.flip_h = velocity.x > 0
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
					var bounce = 0.1 if Input.is_action_pressed("down") else 0.3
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
					speed_modifier = -100
					jump_power_modifier = -700
					if !on_floor: 
						if on_ceiling:
							stuck_to_ceiling = true
							friction_modifier = -0.1
						if hori:
							side_friction = 0.5
				"hurt":
					tile_type = TileType.HURT
					friction_modifier = -0.5
				_:
					tile_type = TileType.NONE
	
	for body in $hurtbox.get_overlapping_bodies():
		if body.is_in_group("hurt_slime"):
			side_friction = 0.55
			friction_modifier = -0.2
	
	evaluateTileType()
	evaulateState()
