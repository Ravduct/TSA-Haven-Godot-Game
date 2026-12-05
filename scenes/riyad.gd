extends Node2D

@export var return_destination: Marker2D

func _enter_tree() -> void:
	if return_destination == null:
		return

	$"transition right".destination = return_destination
	$"transition right".collision_layer = 0
	$"transition right".collision_mask = 8

	# The containing level supplies the player, camera, and interface.
	for node in [$player, $backgound, $respawn, $AudioStreamPlayer, $CanvasLayer, $win]:
		remove_child(node)
		node.free()
