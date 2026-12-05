extends Area2D

@export_file("*.tscn") var target_scene: String = "startzone"
@export var spawn_marker_name: String = ""
@export var transition_style: SceneTransition.Style = SceneTransition.Style.IRIS
@export var one_shot: bool = true

var _used: bool = false
var _busy: bool = false

func _ready() -> void:
	# Connect the Area2D's built-in signal
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	if target_scene == "":
		push_warning("No target_scene set on " + name)

func _on_body_entered(body: Node2D) -> void:
	if _busy or (one_shot and _used):
		return
		
	if not body.is_in_group("player"):
		return
		
	_busy = true
	_used = true

	if spawn_marker_name != "":
		Global.next_spawn_marker = spawn_marker_name

	# Trigger the cool transition!
	if has_node("/root/SceneTransition"):
		await SceneTransition.go_to_scene(target_scene, transition_style, body.global_position)
	else:
		# Fallback if SceneTransition autoload isn't set up yet
		get_tree().change_scene_to_file(target_scene)
