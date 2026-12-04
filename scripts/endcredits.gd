extends Node2D

# ========================================
# DEBUG SETTINGS
# ========================================

@export_group("Debug Settings")
@export var test_credits_only: bool = false
@export var play_music_in_test: bool = false

# ========================================
# MUSIC AND TIMING
# ========================================

@export_group("Music and Timing")
@export var beatdrop_time: float = 22.0
@export var fade_to_black_time: float = 1.0
@export var darkness_duration: float = 0.5
@export var reveal_duration: float = 0.2
@export var music_sync_offset: float = 0.0

# ========================================
# ROCKET ANIMATION
# ========================================

@export_group("Rocket Animation")
@export var rocket_duration: float = 8.0

@export var rocket_start: Vector2 = Vector2(100, 500)
@export var rocket_end: Vector2 = Vector2(900, 150)

@export var rocket_start_scale: Vector2 = Vector2(1, 1)
@export var rocket_end_scale: Vector2 = Vector2(0.2, 0.2)

@export var rocket_start_rotation: float = 0.0
@export var rocket_end_rotation: float = 0.0

# ========================================
# PLANET ANIMATION
# ========================================

@export_group("Planet Animation")
@export var planet_start_scale: Vector2 = Vector2(1, 1)
@export var planet_end_scale: Vector2 = Vector2(1.2, 1.2)

# ========================================
# PARALLAX NODES
# ========================================

@export_group("Parallax Nodes")
@export var far_layer: ParallaxLayer
@export var middle_layer: ParallaxLayer
@export var front_layer: ParallaxLayer

# ========================================
# PARALLAX ANIMATION
# ========================================

@export_group("Parallax Animation")
@export var camera_start: Vector2 = Vector2(0, 0)
@export var camera_speed: Vector2 = Vector2(100, 0)

@export var far_layer_speed: float = 0.5
@export var middle_layer_speed: float = 2.0
@export var front_layer_speed: float = 4.0

# ========================================
# CREDITS ANIMATION
# ========================================

@export_group("Credits Animation")
@export var credits_speed: float = 60.0
@export var credits_delay: float = 1.0
@export var credits_extra_space: float = 50.0

# ========================================
# NODE REFERENCES
# ========================================

@onready var music: AudioStreamPlayer = $AudioStreamPlayer

@onready var intro: Node2D = $Intro
@onready var rocket: Sprite2D = $Intro/Rocket
@onready var planet: Sprite2D = $Intro/Planet

@onready var credits_part: Node2D = $CreditsPart
@onready var camera: Camera2D = $CreditsPart/Camera2D

@onready var parallax: ParallaxBackground = $CreditsPart/ParallaxBackground

@onready var credits_ui: CanvasLayer = $CreditsPart/CanvasLayer
@onready var credits: RichTextLabel = $CreditsPart/CanvasLayer/RichTextLabel

@onready var fade: ColorRect = $CanvasLayer2/ColorRect

# ========================================
# INTERNAL VARIABLES
# ========================================

var landscape_active: bool = false
var fade_started: bool = false
var sequence_switched: bool = false

var song_time: float = 0.0
var fade_tween: Tween

# ========================================
# INITIAL SETUP
# ========================================

func _ready() -> void:
	intro.show()

	credits_part.hide()
	parallax.hide()
	credits_ui.hide()

	camera.enabled = false

	fade.show()
	fade.modulate.a = 0.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE

	rocket.position = rocket_start
	rocket.scale = rocket_start_scale
	rocket.rotation_degrees = rocket_start_rotation

	planet.scale = planet_start_scale

	setup_parallax()

	camera.position = camera_start

	credits.fit_content = true
	credits.scroll_active = false
	credits.hide()

	music.stop()

	if test_credits_only:
		fade_started = true
		sequence_switched = true

		if play_music_in_test:
			music.play()

		reveal_landscape()

	else:
		music.play()
		animate_rocket()


# ========================================
# SETUP PARALLAX
# ========================================

func setup_parallax() -> void:
	if far_layer != null:
		far_layer.motion_scale = Vector2(far_layer_speed, 0)
	else:
		push_warning("Far Layer is not assigned.")

	if middle_layer != null:
		middle_layer.motion_scale = Vector2(middle_layer_speed, 0)
	else:
		push_warning("Middle Layer is not assigned.")

	if front_layer != null:
		front_layer.motion_scale = Vector2(front_layer_speed, 0)
	else:
		push_warning("Front Layer is not assigned.")


# ========================================
# UPDATE EVERY FRAME
# ========================================

func _process(delta: float) -> void:

	# Move the landscape continuously
	if landscape_active:
		camera.position += camera_speed * delta

	# Skip intro logic during test mode
	if test_credits_only:
		return

	# Stop checking transitions after switching
	if sequence_switched:
		return

	# Synchronize with the music
	if music.playing:
		var current_time: float = (
			music.get_playback_position()
			+ AudioServer.get_time_since_last_mix()
			- AudioServer.get_output_latency()
			+ music_sync_offset
		)

		song_time = maxf(song_time, current_time)

	else:
		song_time += delta

	# Calculate when the fade should begin
	var fade_start_time: float = maxf(
		0.0,
		beatdrop_time
		- darkness_duration
		- fade_to_black_time
	)

	if not fade_started and song_time >= fade_start_time:
		fade_started = true
		fade_to_black()

	if song_time >= beatdrop_time:
		sequence_switched = true
		reveal_landscape()


# ========================================
# ROCKET ANIMATION
# ========================================

func animate_rocket() -> void:
	var tween: Tween = create_tween()

	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
		rocket,
		"position",
		rocket_end,
		rocket_duration
	)

	tween.tween_property(
		rocket,
		"scale",
		rocket_end_scale,
		rocket_duration
	)

	tween.tween_property(
		rocket,
		"rotation_degrees",
		rocket_end_rotation,
		rocket_duration
	)

	tween.tween_property(
		planet,
		"scale",
		planet_end_scale,
		rocket_duration
	)


# ========================================
# FADE TO BLACK
# ========================================

func fade_to_black() -> void:

	if fade_to_black_time <= 0.0:
		fade.modulate.a = 1.0
		return

	fade_tween = create_tween()

	fade_tween.tween_property(
		fade,
		"modulate:a",
		1.0,
		fade_to_black_time
	)


# ========================================
# REVEAL THE LANDSCAPE
# ========================================

func reveal_landscape() -> void:

	if fade_tween != null and fade_tween.is_valid():
		fade_tween.kill()

	intro.hide()

	credits_part.show()
	parallax.show()
	credits_ui.show()

	camera.enabled = true
	camera.make_current()

	landscape_active = true

	# Skip the fade when testing
	if test_credits_only:
		fade.modulate.a = 0.0

	else:
		fade.modulate.a = 1.0

		if reveal_duration > 0.0:
			var tween: Tween = create_tween()

			tween.tween_property(
				fade,
				"modulate:a",
				0.0,
				reveal_duration
			)

			await tween.finished

		else:
			fade.modulate.a = 0.0

	# Wait before starting credits
	if credits_delay > 0.0:
		await get_tree().create_timer(credits_delay).timeout

	roll_credits()


# ========================================
# ROLLING CREDITS
# ========================================

func roll_credits() -> void:

	var screen_height: float = get_viewport_rect().size.y

	credits.position.y = screen_height + credits_extra_space

	credits.show()

	await get_tree().process_frame
	await get_tree().process_frame

	var end_position: float = (
		-credits.size.y - credits_extra_space
	)

	var distance: float = credits.position.y - end_position

	var duration: float = distance / maxf(credits_speed, 1.0)

	var tween: Tween = create_tween()

	tween.tween_property(
		credits,
		"position:y",
		end_position,
		duration
	)

	await tween.finished

	credits.hide()
