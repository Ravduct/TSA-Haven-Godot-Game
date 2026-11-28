extends RigidBody2D
const max = 300.0

func _integrate_forces(state):
	state.angular_velocity = 0
	if state.linear_velocity.length() > max:
		state.linear_velocity = state.linear_velocity.normalized() * max   
