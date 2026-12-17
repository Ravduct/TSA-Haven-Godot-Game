extends Area2D

@export var text_node: Control
@export var fade_duration: float = 0.4
@export var type_speed: float = 0.02

var active_tween: Tween
var has_triggered: bool = false

func _ready() -> void:
	if text_node:
		text_node.modulate.a = 0.0
		text_node.visible_ratio = 0.0

	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# Only allow CharacterBody2D nodes whose name is strictly "player"
	if not (body is CharacterBody2D) or body.name != "player":
		return

	if has_triggered:
		return

	has_triggered = true
	show_text()

func show_text() -> void:
	if text_node == null:
		return

	if active_tween:
		active_tween.kill()

	text_node.visible_ratio = 0.0
	var type_duration = text_node.text.length() * type_speed

	active_tween = create_tween().set_parallel(true)
	active_tween.tween_property(text_node, "modulate:a", 1.0, fade_duration)
	active_tween.tween_property(text_node, "visible_ratio", 1.0, type_duration)
