extends Node2D

@export_group("Zone Areas")
@export var start_zone_area: Area2D
@export var cave_area: Area2D
@export var crash_area: Area2D
@export var mountain_area: Area2D
@export var hidey_hole_area: Area2D
@export var mountain_caves_area: Area2D

@export_group("Zone Music Streams")
@export var start_zone_stream: AudioStream
@export var cave_stream: AudioStream
@export var crash_stream: AudioStream
@export var mountain_stream: AudioStream
@export var hidey_hole_stream: AudioStream
@export var mountain_caves_stream: AudioStream

@export_group("Crossfade Settings")
@export var audio_bus: StringName = &"Music"
@export var fade_duration: float = 0.8
@export var active_volume_db: float = 0.0
@export var silent_volume_db: float = -40.0
@export var stop_other_scene_audio: bool = true
@export var check_shape_geometry: bool = true
@export var disable_cave_music: bool = false
@export var debug_area_logs: bool = false

@onready var rocket: Area2D = get_node_or_null("Area2D") as Area2D
@onready var dog_happy: Sprite2D = get_node_or_null("dog_happy") as Sprite2D

var _start_player: AudioStreamPlayer
var _cave_player: AudioStreamPlayer
var _crash_player: AudioStreamPlayer
var _mountain_player: AudioStreamPlayer
var _hidey_hole_player: AudioStreamPlayer
var _mountain_caves_player: AudioStreamPlayer
var _music_players: Array[AudioStreamPlayer] = []
var _fade_tweens: Dictionary = {}
var _current_active_player: AudioStreamPlayer = null
var _last_debug_summary: String = ""

const DOG_PICKUP_DISTANCE: float = 160.0
var player: CharacterBody2D
var dog_sad: Node2D

func _resolve_music_bus() -> StringName:
	if audio_bus != &"" and AudioServer.get_bus_index(audio_bus) != -1:
		return audio_bus
	if AudioServer.get_bus_index(&"Music") != -1:
		return &"Music"
	return &"Master"

func _find_area_by_names(names: Array[String], search_root: Node) -> Area2D:
	for n in names:
		var found := get_node_or_null(NodePath("music areas/%s" % n)) as Area2D
		if found != null:
			return found
		found = get_node_or_null(NodePath(n)) as Area2D
		if found != null:
			return found
		if search_root != null:
			found = search_root.find_child(n, true, false) as Area2D
			if found != null:
				return found
	return null

func _create_music_player(audio_stream: AudioStream, player_name: String) -> AudioStreamPlayer:
	if audio_stream == null:
		return null
	var audio_player := AudioStreamPlayer.new()
	audio_player.name = player_name
	audio_player.stream = audio_stream
	audio_player.bus = _resolve_music_bus()
	audio_player.volume_db = silent_volume_db
	audio_player.autoplay = false
	add_child(audio_player)
	_music_players.append(audio_player)
	return audio_player

func _stop_blocked_cave_sources(allow_cave_now: bool) -> void:
	if _cave_player != null and (disable_cave_music or not allow_cave_now):
		_kill_player_tween(_cave_player)
		_cave_player.volume_db = silent_volume_db
		if _cave_player.playing:
			_cave_player.stop()

	if not disable_cave_music and allow_cave_now:
		return

	var root := get_tree().current_scene
	if root == null:
		root = self
	for node in root.find_children("*", "", true, false):
		if node == _cave_player:
			continue
		if node is AudioStreamPlayer:
			var asp := node as AudioStreamPlayer
			var is_cave_node := (cave_stream != null and asp.stream == cave_stream) or "cave" in asp.name.to_lower()
			if is_cave_node and asp.playing:
				asp.stop()
		elif node is AudioStreamPlayer2D:
			var asp2d := node as AudioStreamPlayer2D
			var is_cave_node2d := (cave_stream != null and asp2d.stream == cave_stream) or "cave" in asp2d.name.to_lower()
			if is_cave_node2d and asp2d.playing:
				asp2d.stop()

func _stop_unmanaged_audio_players() -> void:
	if not stop_other_scene_audio:
		return
	var root := get_tree().current_scene
	if root == null:
		return
	for node in root.find_children("*", "AudioStreamPlayer", true, false):
		var asp := node as AudioStreamPlayer
		if asp != null and not _music_players.has(asp) and asp.playing:
			asp.stop()

func _ready() -> void:
	var search_root: Node = get_tree().current_scene
	if search_root == null:
		search_root = get_parent()
	if search_root != null:
		player = search_root.get_node_or_null("player") as CharacterBody2D
		if player == null:
			player = search_root.find_child("player", true, false) as CharacterBody2D
		dog_sad = search_root.find_child("dog_sad", true, false) as Node2D
	if dog_sad == null:
		dog_sad = get_node_or_null("dog_sad") as Node2D

	if start_zone_area == null:
		start_zone_area = _find_area_by_names(["startzone song", "start_zone_area", "startzone"], search_root)
	if cave_area == null:
		cave_area = _find_area_by_names(["cave song", "cave_area", "cave"], search_root)
	if crash_area == null:
		crash_area = _find_area_by_names(["crash song", "crash_area", "crash"], search_root)
	if mountain_area == null:
		mountain_area = _find_area_by_names(["mountain", "mountain_area"], search_root)
	if hidey_hole_area == null:
		hidey_hole_area = _find_area_by_names(["hidey hole", "hidey_hole_area", "hidey_hole"], search_root)
	if mountain_caves_area == null:
		mountain_caves_area = _find_area_by_names(["mountain caves", "mountain_caves_area", "mountain_caves"], search_root)

	_music_players.clear()
	_fade_tweens.clear()
	_start_player = _create_music_player(start_zone_stream, "_StartZoneMusicPlayer")
	_cave_player = null if disable_cave_music else _create_music_player(cave_stream, "_CaveMusicPlayer")
	_crash_player = _create_music_player(crash_stream, "_CrashMusicPlayer")
	_mountain_player = _create_music_player(mountain_stream, "_MountainMusicPlayer")
	_hidey_hole_player = _create_music_player(hidey_hole_stream, "_HideyHoleMusicPlayer")
	_mountain_caves_player = _create_music_player(mountain_caves_stream, "_MountainCavesMusicPlayer")

	_stop_unmanaged_audio_players()
	_stop_blocked_cave_sources(false)

	var handle_plain_dog_sad := dog_sad != null and dog_sad.get_script() == null
	if handle_plain_dog_sad and dog_sad is Area2D:
		(dog_sad as Area2D).body_entered.connect(_on_dog_sad_body_entered)

	if Global != null and Global.has_signal("quest_changed"):
		Global.quest_changed.connect(_update_rocket)
	_update_rocket()

	set_process(not _music_players.is_empty() or disable_cave_music)

func _physics_process(_delta: float) -> void:
	if Global.dog_saved or dog_sad == null or not is_instance_valid(dog_sad):
		set_physics_process(false)
		return
	if not Global.all_parts_collected():
		return
	if player != null and dog_sad.global_position.distance_to(player.global_position) <= DOG_PICKUP_DISTANCE:
		_collect_dog_sad()

func _on_dog_sad_body_entered(body: Node2D) -> void:
	if not Global.all_parts_collected():
		return
	if body == player or body.is_in_group("player") or body.name.to_lower() == "player":
		_collect_dog_sad()

func _collect_dog_sad() -> void:
	set_physics_process(false)
	if dog_sad != null and is_instance_valid(dog_sad):
		dog_sad.visible = false
	Global.set_dog_saved(true)

func _update_rocket() -> void:
	if Global == null:
		return
	var ready := Global.is_rocket_ready()
	if dog_happy != null:
		dog_happy.visible = ready
	if rocket != null:
		rocket.visible = ready
		rocket.set_deferred("monitoring", ready)
	var handle_plain_dog_sad := dog_sad != null and is_instance_valid(dog_sad) and dog_sad.get_script() == null
	var can_find_dog := handle_plain_dog_sad and Global.all_parts_collected() and not Global.dog_saved
	if handle_plain_dog_sad:
		dog_sad.visible = can_find_dog
	set_physics_process(can_find_dog)

func _is_point_inside_area_shape(area: Area2D, world_pt: Vector2) -> bool:
	for child in area.get_children():
		if child is CollisionPolygon2D:
			var poly_node := child as CollisionPolygon2D
			if not poly_node.disabled and poly_node.polygon.size() >= 3:
				var local_pt := poly_node.to_local(world_pt)
				if Geometry2D.is_point_in_polygon(local_pt, poly_node.polygon):
					return true
		elif child is CollisionShape2D:
			var shape_node := child as CollisionShape2D
			if shape_node.disabled or shape_node.shape == null:
				continue
			var local_pt := shape_node.to_local(world_pt)
			if shape_node.shape is RectangleShape2D:
				var half_extents: Vector2 = (shape_node.shape as RectangleShape2D).size * 0.5
				if absf(local_pt.x) <= half_extents.x and absf(local_pt.y) <= half_extents.y:
					return true
			elif shape_node.shape is CircleShape2D:
				var radius: float = (shape_node.shape as CircleShape2D).radius
				if local_pt.length() <= radius:
					return true
			elif shape_node.shape is CapsuleShape2D:
				var cap := shape_node.shape as CapsuleShape2D
				var half_h: float = maxf(cap.height * 0.5 - cap.radius, 0.0)
				var clamped_y := clampf(local_pt.y, -half_h, half_h)
				if local_pt.distance_to(Vector2(0.0, clamped_y)) <= cap.radius:
					return true
	return false

func _is_player_in_area(area: Area2D) -> bool:
	if area == null or player == null or not is_instance_valid(player):
		return false
	if area.monitoring and area.overlaps_body(player):
		return true
	if check_shape_geometry and _is_point_inside_area_shape(area, player.global_position):
		return true
	return false

func _kill_player_tween(audio_player: AudioStreamPlayer) -> void:
	if _fade_tweens.has(audio_player):
		var existing := _fade_tweens[audio_player] as Tween
		if existing != null and existing.is_valid():
			existing.kill()
		_fade_tweens.erase(audio_player)

func _fade_to_active(audio_player: AudioStreamPlayer) -> void:
	if audio_player == null:
		return
	_kill_player_tween(audio_player)
	if not audio_player.playing:
		audio_player.volume_db = silent_volume_db
		audio_player.play()
	var duration := maxf(fade_duration, 0.01)
	var tween := create_tween()
	tween.tween_property(audio_player, "volume_db", active_volume_db, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_fade_tweens[audio_player] = tween

func _fade_to_silent(audio_player: AudioStreamPlayer) -> void:
	if audio_player == null:
		return
	_kill_player_tween(audio_player)
	if not audio_player.playing:
		audio_player.volume_db = silent_volume_db
		return
	var duration := maxf(fade_duration, 0.01)
	var tween := create_tween()
	tween.tween_property(audio_player, "volume_db", silent_volume_db, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void:
		if _current_active_player != audio_player and is_instance_valid(audio_player):
			audio_player.stop()
	)
	_fade_tweens[audio_player] = tween

func _apply_crossfade(new_active: AudioStreamPlayer) -> void:
	_current_active_player = new_active
	for audio_player in _music_players:
		if audio_player == null:
			continue
		if audio_player == new_active:
			_fade_to_active(audio_player)
		else:
			_fade_to_silent(audio_player)
	_stop_blocked_cave_sources(new_active == _cave_player)

func _process(_delta: float) -> void:
	_stop_unmanaged_audio_players()

	var in_mountain_caves := _is_player_in_area(mountain_caves_area)
	var in_hidey_hole := _is_player_in_area(hidey_hole_area)
	var in_crash := _is_player_in_area(crash_area)
	var in_cave := _is_player_in_area(cave_area) and not disable_cave_music
	var in_mountain := _is_player_in_area(mountain_area)
	var in_start := _is_player_in_area(start_zone_area)

	var active_player: AudioStreamPlayer = _start_player

	if in_mountain_caves and _mountain_caves_player != null:
		active_player = _mountain_caves_player
	elif in_hidey_hole and _hidey_hole_player != null:
		active_player = _hidey_hole_player
	elif in_crash and _crash_player != null:
		active_player = _crash_player
	elif in_cave and _cave_player != null:
		active_player = _cave_player
	elif in_mountain and _mountain_player != null:
		active_player = _mountain_player
	elif in_start and _start_player != null:
		active_player = _start_player

	_stop_blocked_cave_sources(active_player == _cave_player)

	if debug_area_logs:
		var summary := "bus=%s | crash=(in:%s) | cave=(in:%s disabled:%s) | start=(in:%s) -> active=%s" % [
			_resolve_music_bus(),
			in_crash,
			in_cave,
			disable_cave_music,
			in_start,
			active_player.name if active_player != null else "null",
		]
		if summary != _last_debug_summary:
			_last_debug_summary = summary
			print("[MUSIC DEBUG] ", summary)
			
