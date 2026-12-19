extends CharacterBody2D

@export_group("Animation Settings")
@export var torso_node: Node2D
@export var float_amplitude: float = 4.0
@export var float_speed: float = 4.0

@export_group("Alien Translator Dialogue")
@export var chat_bubble: Control 
@export var dialogue_label: Label 
@export var voice_player: AudioStreamPlayer
@export var voice_blip: AudioStream
@export var typing_speed: float = 0.025 
@export var alien_glyphs: String = "∆ΩΨΣΦ#%@&*!?§¤"
@export var pitch_min: float = 0.85
@export var pitch_max: float = 1.35
@export var glitch_intensity: float = 0.4 

@export_group("Quest Requirements")
@export var required_fuel: int = 50

@export_group("Optional Part References (only if in same scene)")
@export var ship_part_1: Node2D
@export var ship_part_2: Node2D
@export var ship_part_3: Node2D

@export_group("Optional Map Markers")
@export var part_1_marker: Node2D
@export var part_2_marker: Node2D
@export var part_3_marker: Node2D
@export var mountain_marker: Node2D

@export_group("Boss Trigger")
@export var mountain_boss_trigger: Area2D

var player_in_range: bool = false
var can_interact: bool = false
var time_passed: float = 0.0
var torso_base_y: float = 0.0
var is_typing: bool = false
var full_target_text: String = ""

func _ready() -> void:
	if torso_node == null:
		torso_node = get_node_or_null("TorsoNode")
	if chat_bubble == null:
		chat_bubble = get_node_or_null("ChatBubble")
	if dialogue_label == null and chat_bubble != null:
		dialogue_label = chat_bubble.get_node_or_null("Label")
	if voice_player == null:
		voice_player = get_node_or_null("AudioStreamPlayer")

	var interact_area := get_node_or_null("Area2D")
	if interact_area is Area2D:
		interact_area.monitoring = true
		if not interact_area.body_entered.is_connected(_on_interaction_area_body_entered):
			interact_area.body_entered.connect(_on_interaction_area_body_entered)
		if not interact_area.body_exited.is_connected(_on_interaction_area_body_exited):
			interact_area.body_exited.connect(_on_interaction_area_body_exited)
	else:
		push_warning("NPC could not find Area2D node!")

	if mountain_boss_trigger and not mountain_boss_trigger.body_entered.is_connected(_on_mountain_boss_trigger_body_entered):
		mountain_boss_trigger.body_entered.connect(_on_mountain_boss_trigger_body_entered)

	Global.quest_changed.connect(_on_global_quest_changed)
	Global.part_collected.connect(_on_global_part_collected)

	if torso_node:
		torso_base_y = torso_node.position.y
	if chat_bubble:
		chat_bubble.visible = false
	if voice_player and voice_blip:
		voice_player.stream = voice_blip

	# Apply current global state to local visuals
	_resync_visuals()

	await get_tree().create_timer(0.2).timeout
	can_interact = true

func _process(delta: float) -> void:
	if torso_node:
		time_passed += delta * float_speed
		torso_node.position.y = torso_base_y + sin(time_passed) * float_amplitude

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range:
		return
	if is_typing and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E or event.keycode == KEY_ENTER:
			_finish_typing_immediately()
			get_viewport().set_input_as_handled()

func interact_with_npc() -> void:
	match Global.quest_stage:
		0:
			show_dialogue("Oye! Is yous the guy with the broken rocket? Go down and gets me %d fuel from the dirt, and me will help ya." % required_fuel)
			Global.quest_stage = 1
			Global.quest_changed.emit()

		1:
			if Global.fuel >= required_fuel:
				Global.fuel -= required_fuel
				show_dialogue("oj! Gracias my ami! The signals tellin' me its back in yous crash place")
				Global.quest_stage = 2
				Global.set_active_part("part_1")
			else:
				show_dialogue("Huh? %d more for me scanner amigo!" % (required_fuel - Global.fuel))

		2:
			if Global.ship_parts_collected["part_1"]:
				show_dialogue("ótimo! Yous next part shoulds be down in ze dirt!")
				Global.quest_stage = 3
				Global.set_active_part("part_2")
			else:
				show_dialogue("Watcha doing? Go get yous parts ami")

		3:
			if Global.ship_parts_collected["part_2"]:
				show_dialogue("Muy bien! Last parts of yous somewhere near agua, be carefull friend!")
				Global.quest_stage = 4
				Global.set_active_part("part_3")
			else:
				show_dialogue("Yous still missing a parts")

		4:
			if Global.ship_parts_collected["part_3"]:
				show_dialogue("Great! Woah, a new signal amigo, its your dog over up the mountain! Good luck mi amigo!")
				Global.quest_stage = 5
				Global.set_active_part("")
				Global.set_mountain_active(true)
			else:
				show_dialogue("Yous still missing a parts, go get is friend!")

		5:
			if Global.dog_saved:
				show_dialogue("¡Incredible amigo! Yous saved da dog! Me fixed up yous rocket back at ze crash site. Go check it, yous ready to take off!")
				Global.quest_stage = 7
				Global.quest_changed.emit()
			else:
				show_dialogue("Yous needa go up there and save ya dog!")

		6:
			show_dialogue("¡Incredible amigo! Yous saved da dog! Me fixed up yous rocket back at ze crash site. Go check it, yous ready to take off!")
			Global.quest_stage = 7
			Global.quest_changed.emit()

		7:
			show_dialogue("What yous still doing here? Go fly home, my friend!")

func _on_mountain_boss_trigger_body_entered(body: Node2D) -> void:
	if _is_player(body) and Global.quest_stage == 5:
		Global.set_mountain_active(false)
		Global.quest_stage = 6
		Global.dog_saved = true
		Global.quest_changed.emit()
		show_dialogue("¡Incredible amigo! Yous saved da dog! Me fixed up yous rocket back at ze crash site. Go check it, yous ready to take off!")

func _on_global_quest_changed() -> void:
	_resync_visuals()

func _on_global_part_collected(_id: String) -> void:
	# nothing needed here — visuals resync via quest_changed, but kept for extensibility
	pass

func _resync_visuals() -> void:
	# Part visuals (if referenced)
	_set_node_active_if(ship_part_1, Global.is_part_visible("part_1"))
	_set_node_active_if(ship_part_2, Global.is_part_visible("part_2"))
	_set_node_active_if(ship_part_3, Global.is_part_visible("part_3"))

	# Markers
	_set_marker_visible(part_1_marker, Global.is_part_visible("part_1"))
	_set_marker_visible(part_2_marker, Global.is_part_visible("part_2"))
	_set_marker_visible(part_3_marker, Global.is_part_visible("part_3"))
	_set_marker_visible(mountain_marker, Global.mountain_trigger_active)

	# Mountain trigger
	_set_node_active_if(mountain_boss_trigger, Global.mountain_trigger_active)

func _set_node_active_if(target: Node, active: bool) -> void:
	if target == null:
		return
	_set_node_active(target, active)

func _set_node_active(target: Node, active: bool) -> void:
	if target == null:
		return
	if target is CanvasItem:
		target.visible = active
	target.set_process(active)
	if target.has_method("set_wanted"):
		target.set_wanted(active)
	if target is Area2D:
		target.set_deferred("monitoring", active)
		target.set_deferred("monitorable", active)
	_set_active_recursive(target, active)

func _set_active_recursive(node: Node, active: bool) -> void:
	for child in node.get_children():
		if child is CanvasItem:
			child.visible = active
		if child.has_method("set_wanted"):
			child.set_wanted(active)
		child.set_process(active)
		if child is Area2D:
			child.set_deferred("monitoring", active)
			child.set_deferred("monitorable", active)
		_set_active_recursive(child, active)

func _set_marker_visible(marker: Node2D, is_visible: bool) -> void:
	if marker != null:
		marker.visible = is_visible

func _is_player(body: Node2D) -> bool:
	if body == self or body == null:
		return false
	return body is CharacterBody2D and body.name.to_lower() == "player"

func _on_interaction_area_body_entered(body: Node2D) -> void:
	if not can_interact:
		return
	if _is_player(body):
		player_in_range = true
		interact_with_npc()

func _on_interaction_area_body_exited(body: Node2D) -> void:
	if _is_player(body):
		player_in_range = false
		is_typing = false
		_hide_chat_bubble()

# ---- dialogue / typewriter code (unchanged) ----
func show_dialogue(text: String) -> void:
	full_target_text = text
	if not chat_bubble or not dialogue_label:
		print("NPC DIALOGUE (Fallback Print): ", text)
		return
	chat_bubble.visible = true
	dialogue_label.text = ""
	is_typing = true
	chat_bubble.pivot_offset = chat_bubble.size / 2.0
	chat_bubble.scale = Vector2(0.8, 0.8)
	var pop_tween = create_tween()
	pop_tween.tween_property(chat_bubble, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_run_translator_effect(dialogue_label)

func _run_translator_effect(target_label: Label) -> void:
	var total_chars := full_target_text.length()
	for i in range(total_chars + 1):
		if not is_typing:
			return
		if i > 0 and i <= total_chars:
			var prev_char = full_target_text.substr(i - 1, 1)
			if prev_char != " ":
				_play_overlapping_voice_blip()
		var current_display = ""
		for j in range(i):
			if j < total_chars:
				var target_c = full_target_text.substr(j, 1)
				if target_c == " ":
					current_display += " "
				else:
					var distance_from_head = i - 1 - j
					if distance_from_head < 8 and randf() < (glitch_intensity * (1.0 - (distance_from_head / 8.0))):
						current_display += _get_random_glyph()
					else:
						current_display += target_c
		var remaining = total_chars - i
		var tail_len = mini(4, remaining)
		for t in range(tail_len):
			var idx = i + t
			if idx < total_chars:
				var tail_c = full_target_text.substr(idx, 1)
				if tail_c != " ":
					current_display += _get_random_glyph()
				else:
					current_display += " "
		target_label.text = current_display
		await get_tree().create_timer(typing_speed).timeout
	is_typing = false
	target_label.text = full_target_text
	await get_tree().create_timer(3.0).timeout
	if not player_in_range:
		_hide_chat_bubble()

func _finish_typing_immediately() -> void:
	is_typing = false
	if dialogue_label:
		dialogue_label.text = full_target_text

func _get_random_glyph() -> String:
	if alien_glyphs.is_empty():
		return "?"
	return alien_glyphs[randi() % alien_glyphs.length()]

func _play_overlapping_voice_blip() -> void:
	if voice_player == null or voice_blip == null:
		return
	var overlap_player = voice_player.duplicate() as AudioStreamPlayer
	add_child(overlap_player)
	overlap_player.stream = voice_blip
	overlap_player.pitch_scale = randf_range(pitch_min, pitch_max)
	overlap_player.play()
	overlap_player.finished.connect(overlap_player.queue_free)

func _hide_chat_bubble() -> void:
	if chat_bubble:
		chat_bubble.visible = false
