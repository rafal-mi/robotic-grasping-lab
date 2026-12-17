
extends RigidBody3D

var physics_frames: int = 0

func _physics_process(_delta: float) -> void:
	physics_frames += 1

	if physics_frames % 60 == 0:
		print(
			"Bottle position: ", global_position,
			" | Linear velocity: ", linear_velocity,
			" | Angular velocity: ", angular_velocity
		)
