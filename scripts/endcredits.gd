extends Node2D

# --------------------------------------------------
# TIMING & BEAT SYNC
# --------------------------------------------------

@export_group("Timing & Beat Sync")

@export var beatdrop_time: float = 22.0
@export var fade_to_black_time: float = 2.0
@export var darkness_duration: float = 0.5
@export var reveal_duration: float = 0.5


# --------------------------------------------------
# FLIGHT TIMING
# --------------------------------------------------

@export_group("Flight Timing")

@export var takeoff_start_time: float = 3.0
@export var takeoff_end_time: float = 7.0
@export var approach_start_time: float = 12.0


# --------------------------------------------------
# ROCKET ANIMATION
# --------------------------------------------------

@export_group("Rocket Animation")

@export var takeoff_movement: Vector2 = Vector2(0, -500)
@export var travel_velocity: Vector2 = Vector2(150, -60)

@export var takeoff_ease_curve: float = 2.0

# Rocket sizes during different phases
@export var rocket_launch_scale: Vector2 = Vector2(0.01, 0.01)
@export var rocket_flight_scale: Vector2 = Vector2(0.1, 0.1)
@export var rocket_target_scale: Vector2 = Vector2(0.075, 0.075)

@export var rocket_travel_rotation: float = 60.0

@export_range(0.0, 0.95, 0.05)
var takeoff_rotation_delay: float = 0.75


# --------------------------------------------------
# CAMERA ANIMATION
# --------------------------------------------------

@export_group("Intro Camera Animation")

@export var closeup_zoom: Vector2 = Vector2(2, 2)
@export var travel_zoom: Vector2 = Vector2(1, 1)

@export var camera_follow_offset: Vector2 = Vector2(100, 0)

@export var zoom_duration: float = 2.0
@export var target_zoom: Vector2 = Vector2(5, 5)
@export var zoom_ease_curve: float = 1.0


# --------------------------------------------------
# DESTINATION PLANET
# --------------------------------------------------

@export_group("Destination Planet")

@export var planet_start_offset: Vector2 = Vector2(900, -300)
@export var planet_end_offset: Vector2 = Vector2(200, -100)

@export var planet_start_scale_factor: float = 0.1
@export var planet_end_scale_factor: float = 1.2

@export var planet_approach_ease: float = 1.0


# --------------------------------------------------
# PARALLAX ANIMATION
# --------------------------------------------------

@export_group("Parallax Animation")

@export var far_speed: float = 120.0
@export var middle_speed: float = 240.0
@export var front_speed: float = 500.0


# --------------------------------------------------
# CREDITS ANIMATION
# --------------------------------------------------

@export_group("Credits Animation")

@export var credits_scroll_speed: float = 60.0
@export var credits_start_delay: float = 0.2


# --------------------------------------------------
# NODE REFERENCES
# --------------------------------------------------

@onready var music: AudioStreamPlayer = $AudioStreamPlayer

@onready var intro: Node2D = $Intro
@onready var rocket: Node2D = $Intro/Rocket
@onready var planet: Node2D = $Intro/Planet
@onready var planet_from: Node2D = $Intro/planet_from

@onready var intro_camera: Camera2D = $Intro/IntroCamera

@onready var credits_part: Node2D = $CreditsPart
@onready var bg_node: CanvasLayer = $CreditsPart/BG
@onready var parallax: Parallax2D = $CreditsPart/Parallax2D

@onready var far_sprite: Sprite2D = $CreditsPart/Parallax2D/back
@onready var middle_sprite: Sprite2D = $CreditsPart/Parallax2D/mid
@onready var front_sprite: Sprite2D = $CreditsPart/Parallax2D/front

@onready var camera: Camera2D = $CreditsPart/Camera2D

@onready var credits_label: RichTextLabel = $CreditsPart/CanvasLayer/RichTextLabel

@onready var fade_rect: ColorRect = $CanvasLayer2/ColorRect


# --------------------------------------------------
# STATE
# --------------------------------------------------

var landscape_active: bool = false
var credits_finished: bool = false
var fade_started: bool = false

var music_time: float = 0.0
var credits_delay_timer: float = 0.0

var fade_start_time: float
var flight_end_time: float

var rocket_start_position: Vector2
var rocket_takeoff_position: Vector2
var rocket_start_rotation: float

var camera_start_position: Vector2
var camera_start_offset: Vector2

var planet_original_scale: Vector2

var fade_tween: Tween


# --------------------------------------------------
# READY
# --------------------------------------------------

func _ready() -> void:

	intro.show()

	credits_part.hide()
	bg_node.hide()
	credits_label.hide()

	planet_from.show()
	rocket.show()
	planet.hide()

	fade_rect.modulate.a = 0.0

	parallax.autoscroll = Vector2.ZERO

	# Configure cameras

	camera.enabled = false
	camera.position_smoothing_enabled = false

	intro_camera.enabled = true
	intro_camera.position_smoothing_enabled = false
	intro_camera.zoom = closeup_zoom
	intro_camera.make_current()

	# Save rocket's initial position

	rocket_start_position = rocket.global_position

	rocket_takeoff_position = (
		rocket_start_position + takeoff_movement
	)

	rocket_start_rotation = rocket.rotation_degrees

	# Start with a small rocket on the jelly planet

	rocket.scale = rocket_launch_scale

	# Save the camera's initial position

	camera_start_position = intro_camera.global_position

	camera_start_offset = (
		camera_start_position - rocket_start_position
	)

	# Save the destination planet's original scale

	planet_original_scale = planet.scale

	# Calculate animation timing

	fade_start_time = (
		beatdrop_time
		- fade_to_black_time
		- darkness_duration
	)

	flight_end_time = beatdrop_time - darkness_duration

	music.play()


# --------------------------------------------------
# MAIN PROCESS
# --------------------------------------------------

func _process(delta: float) -> void:

	# Credits phase

	if landscape_active:

		update_parallax(delta)

		if not credits_finished:
			update_credits(delta)

		return

	# Intro phase

	if music.playing:
		music_time = music.get_playback_position()

	update_rocket()
	update_destination_planet()
	update_intro_camera()

	if not fade_started and music_time >= fade_start_time:
		start_fade()

	if music_time >= beatdrop_time:
		start_landscape_transition()


# --------------------------------------------------
# REUSABLE PROGRESS FUNCTION
# --------------------------------------------------

func get_progress(
	elapsed_time: float,
	duration: float
) -> float:

	return clampf(
		elapsed_time / maxf(duration, 0.001),
		0.0,
		1.0
	)


# --------------------------------------------------
# ROCKET ANIMATION
# --------------------------------------------------

func update_rocket() -> void:

	# PHASE 1:
	# Small rocket resting on the jelly planet

	if music_time < takeoff_start_time:

		rocket.global_position = rocket_start_position
		rocket.scale = rocket_launch_scale
		rocket.rotation_degrees = rocket_start_rotation

		return

	# PHASE 2:
	# Rocket takes off and gradually becomes larger

	if music_time < takeoff_end_time:

		var progress: float = get_progress(
			music_time - takeoff_start_time,
			takeoff_end_time - takeoff_start_time
		)

		var movement_progress: float = ease(
			progress,
			takeoff_ease_curve
		)

		var smooth_progress: float = smoothstep(
			0.0,
			1.0,
			progress
		)

		# Move away from the jelly planet

		rocket.global_position = rocket_start_position.lerp(
			rocket_takeoff_position,
			movement_progress
		)

		# Increase rocket size during takeoff

		rocket.scale = rocket_launch_scale.lerp(
			rocket_flight_scale,
			smooth_progress
		)

		# Rotate toward flight direction

		var rotation_progress: float = get_progress(
			progress - takeoff_rotation_delay,
			1.0 - takeoff_rotation_delay
		)

		rocket.rotation_degrees = lerpf(
			rocket_start_rotation,
			rocket_travel_rotation,
			smoothstep(0.0, 1.0, rotation_progress)
		)

		return

	# PHASE 3:
	# Space travel and approaching the destination

	var travel_time: float = (
		minf(music_time, flight_end_time)
		- takeoff_end_time
	)

	rocket.global_position = (
		rocket_takeoff_position
		+ travel_velocity * travel_time
	)

	rocket.rotation_degrees = rocket_travel_rotation

	# Maintain the larger rocket size during space travel

	if music_time < approach_start_time:

		rocket.scale = rocket_flight_scale

		return

	# PHASE 4:
	# Gradually shrink while approaching the next planet

	var approach_progress: float = get_progress(
		music_time - approach_start_time,
		flight_end_time - approach_start_time
	)

	rocket.scale = rocket_flight_scale.lerp(
		rocket_target_scale,
		approach_progress
	)


# --------------------------------------------------
# DESTINATION PLANET ANIMATION
# --------------------------------------------------

func update_destination_planet() -> void:

	# Hide destination until the approach begins

	if music_time < approach_start_time:

		planet.hide()

		return

	planet.show()

	var progress: float = get_progress(
		music_time - approach_start_time,
		fade_start_time - approach_start_time
	)

	progress = ease(progress, planet_approach_ease)

	# Move the destination planet closer

	var planet_offset: Vector2 = planet_start_offset.lerp(
		planet_end_offset,
		progress
	)

	planet.global_position = (
		rocket.global_position + planet_offset
	)

	# Gradually increase destination planet size

	var scale_factor: float = lerpf(
		planet_start_scale_factor,
		planet_end_scale_factor,
		progress
	)

	planet.scale = planet_original_scale * scale_factor


# --------------------------------------------------
# INTRO CAMERA
# --------------------------------------------------

func update_intro_camera() -> void:

	# PHASE 1:
	# Close-up on the jelly planet and small rocket

	if music_time < takeoff_start_time:

		intro_camera.global_position = camera_start_position
		intro_camera.zoom = closeup_zoom

		return

	# PHASE 2:
	# Follow the rocket as it takes off

	if music_time < takeoff_end_time:

		var progress: float = get_progress(
			music_time - takeoff_start_time,
			takeoff_end_time - takeoff_start_time
		)

		progress = smoothstep(0.0, 1.0, progress)

		var follow_offset: Vector2 = camera_start_offset.lerp(
			camera_follow_offset,
			progress
		)

		intro_camera.global_position = (
			rocket.global_position + follow_offset
		)

		# Gradually zoom out during takeoff

		intro_camera.zoom = closeup_zoom.lerp(
			travel_zoom,
			progress
		)

		return

	# PHASE 3:
	# Follow rocket through space

	var follow_position: Vector2 = (
		rocket.global_position + camera_follow_offset
	)

	if music_time < fade_start_time:

		intro_camera.global_position = follow_position
		intro_camera.zoom = travel_zoom

		return

	# PHASE 4:
	# Zoom directly into destination planet

	var progress: float = get_progress(
		music_time - fade_start_time,
		zoom_duration
	)

	progress = ease(progress, zoom_ease_curve)

	intro_camera.zoom = travel_zoom.lerp(
		target_zoom,
		progress
	)

	intro_camera.global_position = planet.global_position + (
		follow_position - planet.global_position
	) * (
		travel_zoom / intro_camera.zoom
	) * (1.0 - progress)


# --------------------------------------------------
# FADE TO BLACK
# --------------------------------------------------

func start_fade() -> void:

	fade_started = true

	fade_tween = create_tween()

	fade_tween.tween_property(
		fade_rect,
		"modulate:a",
		1.0,
		fade_to_black_time
	)


# --------------------------------------------------
# SWITCH TO CREDITS
# --------------------------------------------------

func start_landscape_transition() -> void:

	landscape_active = true

	if fade_tween != null and fade_tween.is_valid():
		fade_tween.kill()

	fade_rect.modulate.a = 1.0

	intro.hide()
	credits_part.show()
	bg_node.show()

	# Switch cameras

	intro_camera.enabled = false

	camera.enabled = true
	camera.make_current()

	# Prepare credits

	credits_label.position.y = get_viewport_rect().size.y
	credits_label.show()

	credits_delay_timer = 0.0

	# Fade into the landscape

	var reveal_tween: Tween = create_tween()

	reveal_tween.tween_property(
		fade_rect,
		"modulate:a",
		0.0,
		reveal_duration
	)


# --------------------------------------------------
# PARALLAX MOVEMENT
# --------------------------------------------------

func update_parallax(delta: float) -> void:

	far_sprite.position.x -= far_speed * delta

	middle_sprite.position.x -= middle_speed * delta

	front_sprite.position.x -= front_speed * delta


# --------------------------------------------------
# ROLLING CREDITS
# --------------------------------------------------

func update_credits(delta: float) -> void:

	if credits_delay_timer < credits_start_delay:

		credits_delay_timer += delta

		return

	credits_label.position.y -= credits_scroll_speed * delta

	if credits_label.position.y + credits_label.size.y < 0:

		credits_finished = true