extends Node2D

# --------------------------------------------------
# TIMING & BEAT SYNC
# --------------------------------------------------

@export var beatdrop_time: float = 22
@export var transition_lead_time: float = 3.3

@export var fade_to_black_time: float = 3
@export var darkness_duration: float = 0.5
@export var reveal_duration: float = 0.3

@export var rocket_duration: float = 8.0
@export var credits_scroll_speed: float = 60.0
@export var credits_start_delay: float = 0.2

# --------------------------------------------------
# PARALLAX SPEEDS
# --------------------------------------------------

@export var far_speed: float = 120
@export var middle_speed: float = 240
@export var front_speed: float = 500

# --------------------------------------------------
# NODES
# --------------------------------------------------

@onready var music: AudioStreamPlayer = $AudioStreamPlayer

@onready var intro: Node2D = $Intro
@onready var rocket: Node2D = $Intro/Rocket
@onready var planet: Node2D = $Intro/Planet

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

var intro_started := false
var landscape_active := false
var credits_started := false
var credits_finished := false

var music_time := 0.0
var credits_delay_timer := 0.0

var rocket_start_position: Vector2
var rocket_end_position: Vector2

# --------------------------------------------------
# READY
# --------------------------------------------------

func _ready() -> void:
	intro.visible = true
	credits_part.visible = false
	if bg_node:
		bg_node.visible = false

	parallax.autoscroll = Vector2.ZERO
	camera.position_smoothing_enabled = false

	# Ensure fade rect starts completely transparent
	fade_rect.modulate.a = 0.0

	rocket_start_position = rocket.position
	rocket_end_position = rocket_start_position + Vector2(0, -500)

	credits_label.visible = false

	music.play()
	intro_started = true


# --------------------------------------------------
# PROCESS
# --------------------------------------------------

func _process(delta: float) -> void:
	if music.playing:
		music_time = music.get_playback_position()

	if intro_started and music_time < rocket_duration:
		update_rocket(delta)

	if music_time >= (beatdrop_time - transition_lead_time) and not landscape_active:
		start_landscape_transition()

	if landscape_active:
		update_parallax(delta)

	if credits_started and not credits_finished:
		update_credits(delta)


# --------------------------------------------------
# ROCKET INTRO
# --------------------------------------------------

func update_rocket(delta: float) -> void:
	var progress: float = clampf(music_time / rocket_duration, 0.0, 1.0)
	rocket.position = rocket_start_position.lerp(rocket_end_position, progress)


# --------------------------------------------------
# LANDSCAPE TRANSITION & FADE
# --------------------------------------------------

func start_landscape_transition() -> void:
	landscape_active = true 

	var tween := create_tween()
	
	# 1. Fade to black using modulate.a
	tween.tween_property(fade_rect, "modulate:a", 1.0, fade_to_black_time)
	
	# 2. Swap scenes and position the credits label at the very bottom while screen is black
	tween.tween_callback(func():
		intro.visible = false
		credits_part.visible = true
		parallax.autoscroll = Vector2.ZERO
		if bg_node:
			bg_node.visible = true
			
		var viewport_height = get_viewport_rect().size.y
		credits_label.position.y = viewport_height
		credits_label.visible = true
	)
	
	tween.tween_interval(darkness_duration)
	
	# 3. Fade back in from black to reveal the scrolling landscape and credits
	tween.tween_property(fade_rect, "modulate:a", 0.0, reveal_duration)

	await tween.finished

	# 4. Start scrolling loops
	credits_delay_timer = 0.0
	credits_started = true


# --------------------------------------------------
# INDEPENDENT PARALLAX MOVEMENT
# --------------------------------------------------

func update_parallax(delta: float) -> void:
	if far_sprite == null or middle_sprite == null or front_sprite == null:
		return

	far_sprite.position.x -= far_speed * delta
	middle_sprite.position.x -= middle_speed * delta
	front_sprite.position.x -= front_speed * delta


# --------------------------------------------------
# CREDITS SCROLL
# --------------------------------------------------

func update_credits(delta: float) -> void:
	if credits_delay_timer < credits_start_delay:
		credits_delay_timer += delta
		return

	# Smoothly scroll the credits up from the bottom
	credits_label.position.y -= credits_scroll_speed * delta

	# Stop once the credits have fully scrolled past the top of the screen
	if credits_label.position.y + credits_label.size.y < 0:
		credits_finished = true
