extends Node

var quest_stage: int = 0
var fuel: int = 0

# Dictionary tracking which ship parts have been collected anywhere in the game
var ship_parts_collected: Dictionary = {
	"part_1": false,
	"part_2": false,
	"part_3": false
}
