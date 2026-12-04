extends Area2D

func _ready() -> void:
	# Force monitoring on so the area actively scans for bodies
	monitoring = true

func _on_body_entered(body: Node2D) -> void:
	print("SUCCESS! Body entered Area2D: ", body.name, " | Groups: ", body.get_groups())

func _on_body_exited(body: Node2D) -> void:
	print("Body exited Area2D: ", body.name)
