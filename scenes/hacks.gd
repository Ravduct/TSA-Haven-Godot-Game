extends Node

# Attach this to your Player, or any node in the scene.
# Press 1-6 on your keyboard to skip quest stages.

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		
		# Skip to Stage 1: Waiting for Fuel
		if event.keycode == KEY_1:
			print("CHEAT: Skipped to Stage 1 (Give Fuel)")
			Global.quest_stage = 1
			Global.fuel = 0
			Global.dog_saved = false
			Global.set_active_part("")
			Global.set_mountain_active(false)
			
		# Skip to Stage 2: Collect Part 1
		elif event.keycode == KEY_2:
			print("CHEAT: Skipped to Stage 2 (Get Part 1)")
			Global.quest_stage = 2
			Global.fuel = 50 # Give enough fuel for the NPC
			Global.ship_parts_collected = {"part_1": false, "part_2": false, "part_3": false}
			Global.dog_saved = false
			Global.set_active_part("part_1")
			Global.set_mountain_active(false)
			
		# Skip to Stage 3: Collect Part 2
		elif event.keycode == KEY_3:
			print("CHEAT: Skipped to Stage 3 (Get Part 2)")
			Global.quest_stage = 3
			Global.ship_parts_collected = {"part_1": true, "part_2": false, "part_3": false}
			Global.dog_saved = false
			Global.set_active_part("part_2")
			Global.set_mountain_active(false)
			
		# Skip to Stage 4: Collect Part 3
		elif event.keycode == KEY_4:
			print("CHEAT: Skipped to Stage 4 (Get Part 3)")
			Global.quest_stage = 4
			Global.ship_parts_collected = {"part_1": true, "part_2": true, "part_3": false}
			Global.dog_saved = false
			Global.set_active_part("part_3")
			Global.set_mountain_active(false)
			
		# Skip to Stage 5: Go up the Mountain (Save Dog)
		elif event.keycode == KEY_5:
			print("CHEAT: Skipped to Stage 5 (Save Dog)")
			Global.quest_stage = 5
			Global.ship_parts_collected = {"part_1": true, "part_2": true, "part_3": true}
			Global.dog_saved = false
			Global.set_active_part("")
			Global.set_mountain_active(true)
			
		# Skip to Stage 6: Dog Saved, Ship Ready
		elif event.keycode == KEY_6:
			print("CHEAT: Skipped to Stage 6 (Ship Ready)")
			Global.quest_stage = 6
			Global.ship_parts_collected = {"part_1": true, "part_2": true, "part_3": true}
			Global.dog_saved = true
			Global.set_active_part("")
			Global.set_mountain_active(false)
			
		# Force update everything in the scene immediately
		if event.keycode >= KEY_1 and event.keycode <= KEY_6:
			Global.quest_changed.emit()
