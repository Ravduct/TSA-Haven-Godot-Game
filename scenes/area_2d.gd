extends Area2D

@export_file("*.tscn") var target_scene: String = "startzone"
@export var spawn_marker_name: String = ""   # optional: name of a Node2D in the target scene to spawn at
@export var one_shot: bool = true
@export var play_fade: bool = true
@export var fade_time: float = 0.35

var _used: bool = false
var _busy: bool = false

func _ready() -> void:
	self.body_entered.connect(_on_body_entered)
	if target_scene == "":
		push_warning("Teleporter has no target_scene set: " + name)

func _on_body_entered(body: Node2D) -> void:
	print("Teleporter: body entered: " + str(body))
	if _busy:
		return
	if one_shot and _used:
		return
	if not body.is_in_group("player"):
		return
	print("Teleporter: traveling...")
	self._travel()

func _travel() -> void:
	_busy = true
	_used = true

	if play_fade:
		await self._fade_out()

	# Persist where the player should appear
	if spawn_marker_name != "":
		Global.next_spawn_marker = spawn_marker_name

	# Change scene
	var err := get_tree().change_scene_to_file(target_scene)
	if err != OK:
		push_error("Teleporter failed to load scene: " + target_scene)
		_busy = false
		return

	await get_tree().process_frame
	await get_tree().process_frame
	if play_fade:
		await self._fade_in()
	_busy = false

func _fade_out() -> void:
	var rect := _make_fade_rect()
	var tween := create_tween()
	tween.tween_property(rect, "color:a", 1.0, fade_time)
	await tween.finished

func _fade_in() -> void:
	var rect := _make_fade_rect()
	rect.color.a = 1.0
	var tween := create_tween()
	tween.tween_property(rect, "color:a", 0.0, fade_time)
	await tween.finished
	rect.queue_free()

func _make_fade_rect() -> ColorRect:
	# Reuse one if it exists, otherwise make it
	var existing := get_tree().current_scene.find_child("__FadeRect", true, false)
	if existing is ColorRect:
		return existing
	var canvas := CanvasLayer.new()
	canvas.name = "__FadeLayer"
	canvas.layer = 1000
	var rect := ColorRect.new()
	rect.name = "__FadeRect"
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.color = Color(0, 0, 0, 0)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(rect)
	get_tree().current_scene.add_child(canvas)
	return rect


