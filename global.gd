extends Node

var fuel: int = 0
var quest_stage: int = 0

var ship_parts_collected: Dictionary = {
	"part_1": false,
	"part_2": false,
	"part_3": false
}

var dog_saved: bool = false

var active_part: String = ""   


var mountain_trigger_active: bool = false


signal quest_changed
signal part_activated(part_id: String)
signal part_collected(part_id: String)

func set_active_part(id: String) -> void:
	if active_part == id:
		return
	active_part = id
	part_activated.emit(id)
	quest_changed.emit()

func mark_part_collected(id: String) -> void:
	if ship_parts_collected.get(id, false):
		return
	ship_parts_collected[id] = true
	if active_part == id:
		set_active_part("")
	part_collected.emit(id)
	quest_changed.emit()

func set_mountain_active(v: bool) -> void:
	if mountain_trigger_active == v:
		return
	mountain_trigger_active = v
	quest_changed.emit()

func set_dog_saved(v: bool) -> void:
	if dog_saved == v:
		return
	dog_saved = v
	quest_changed.emit()

func all_parts_collected() -> bool:
	return (
		ship_parts_collected.get("part_1", false)
		and ship_parts_collected.get("part_2", false)
		and ship_parts_collected.get("part_3", false)
	)

func is_rocket_ready() -> bool:
	return all_parts_collected() and dog_saved

func is_part_visible(id: String) -> bool:
	return active_part == id and not ship_parts_collected.get(id, false)
