extends Node2D

#tweak this for kyle's song

@export_group("Music and Timing")
@export var beatdrop_time: float = 10.0
@export var fade_to_black_time: float = 1.0
@export var darkness_duration: float = 0.5
@export var reveal_duration: float = 0.2
@export var music_sync_offset: float = 0.0

#anim stuff

@export_group("Rocket Animation")
@export var rocket_duration: float = 8.0
@export var rocket_start: Vector2 = Vector2(100, 500)
@export var rocket_end: Vector2 = Vector2(900, 150)

@export var rocket_start_scale: Vector2 = Vector2(1, 1)
@export var rocket_end_scale: Vector2 = Vector2(0.2, 0.2)

@export var rocket_start_rotation: float = 0.0
@export var rocket_end_rotation: float = 0.0

# ==============================
# PLANET ANIMATION
# ==============================

@export_group("Planet Animation")
@export var planet_start_scale: Vector2 = Vector2(1, 1)
@export var planet_end_scale: Vector2 = Vector2(1.2, 1.2)

# ==============================
# PARALLAX
# ==============================

@export_group("Parallax Animation")
@export var camera_start: Vector2 = Vector2(0, 0)
@export var camera_speed: Vector2 = Vector2(150, 0)

@export var far_layer_speed: float = 0.5
@export var middle_layer_speed: float = 1
@export var front_layer_speed: float = 2.0

# ==============================
# CREDITS
# ==============================

@export_group("Credits Animation")
@export var credits_speed: float = 60.0
@export var credits_delay: float = 1.0
@export var credits_extra_space: float = 50.0

# ==============================
# NODE REFERENCES
# ==============================

@onready var music = $AudioStreamPlayer

@onready var intro = $Intro
@onready var rocket = $Intro/Rocket
@onready var planet = $Intro/Planet

@onready var credits_part = $CreditsPart
@onready var camera = $CreditsPart/Camera2D

@onready var parallax = $CreditsPart/ParallaxBackground
@onready var far_layer = parallax.get_node("ParallaxLayer")
@onready var middle_layer = parallax.get_node("ParallaxLayer2")
@onready var front_layer = parallax.get_node("ParallaxLayer3")

@onready var credits_ui = $CreditsPart/CanvasLayer
@onready var credits = credits_ui.get_node("RichTextLabel")

@onready var fade = $CanvasLayer2/ColorRect

# ==============================
# INTERNAL VARIABLES
# ==============================

var landscape_active: bool = false
var fade_started: bool = false
var sequence_switched: bool = false
var song_time: float = 0.0
var fade_tween: Tween

# ==============================
# INITIAL SETUP
# ==============================

func _ready() -> void:
    intro.show()

    credits_part.hide()
    parallax.hide()
    credits_ui.hide()

    camera.enabled = false

    fade.modulate.a = 0.0
    fade.show()

    rocket.position = rocket_start
    rocket.scale = rocket_start_scale
    rocket.rotation_degrees = rocket_start_rotation

    planet.scale = planet_start_scale

    far_layer.motion_scale = Vector2(far_layer_speed, 0)
    middle_layer.motion_scale = Vector2(middle_layer_speed, 0)
    front_layer.motion_scale = Vector2(front_layer_speed, 0)

    camera.position = camera_start

    credits.hide()

    music.play()
    animate_rocket()

# ==============================
# UPDATE EVERY FRAME
# ==============================

func _process(delta: float) -> void:

    # Synchronize animation with music
    if music.playing:
        var current_time = (
            music.get_playback_position()
            + AudioServer.get_time_since_last_mix()
            - AudioServer.get_output_latency()
            + music_sync_offset
        )

        song_time = maxf(song_time, current_time)
    else:
        song_time += delta

    # Calculate when the darkness begins
    var fade_start_time = maxf(
        0.0,
        beatdrop_time
        - darkness_duration
        - fade_to_black_time
    )

    # Fade to black before the beatdrop
    if not fade_started and song_time >= fade_start_time:
        fade_started = true
        fade_to_black()

    # Reveal landscape on the beatdrop
    if not sequence_switched and song_time >= beatdrop_time:
        sequence_switched = true
        reveal_landscape()

    # Move camera continuously
    if landscape_active:
        camera.position += camera_speed * delta

# ==============================
# ROCKET ANIMATION
# ==============================

func animate_rocket() -> void:
    var tween = create_tween()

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

# ==============================
# DARKNESS TRANSITION
# ==============================

func fade_to_black() -> void:
    fade_tween = create_tween()

    fade_tween.tween_property(
        fade,
        "modulate:a",
        1.0,
        fade_to_black_time
    )

# ==============================
# REVEAL LANDSCAPE
# ==============================

func reveal_landscape() -> void:

    if fade_tween and fade_tween.is_running():
        fade_tween.kill()

    fade.modulate.a = 1.0

    intro.hide()

    credits_part.show()
    parallax.show()
    credits_ui.show()

    camera.enabled = true
    camera.make_current()

    landscape_active = true

    var tween = create_tween()

    tween.tween_property(
        fade,
        "modulate:a",
        0.0,
        reveal_duration
    )

    await get_tree().create_timer(credits_delay).timeout

    roll_credits()

# ==============================
# ROLLING CREDITS
# ==============================

func roll_credits() -> void:

    credits.position.y = get_viewport_rect().size.y + credits_extra_space

    credits.show()

    await get_tree().process_frame
    await get_tree().process_frame

    var end_position = -credits.size.y - credits_extra_space

    var distance = credits.position.y - end_position

    var duration = distance / maxf(credits_speed, 1.0)

    var tween = create_tween()

    tween.tween_property(
        credits,
        "position:y",
        end_position,
        duration
    )

    await tween.finished

    credits.hide()