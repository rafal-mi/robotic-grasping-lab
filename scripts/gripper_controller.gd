extends Node

enum State {
	APPROACH,
	CONTACT_ACQUISITION,
	FORCE_BUILDUP,
	HOLD
}

@export_range(0.0, 0.01, 0.00001)
var approach_torque: float = 0.0001

@export_range(0.0, 0.2, 0.0001)
var gripping_torque: float = 0.01

@export_range(0.1, 10.0, 0.1)
var buildup_duration: float = 2.0

@onready var finger_left = $"../FingerLeft"
@onready var finger_right = $"../FingerRight"

var state: State = State.APPROACH
var buildup_elapsed: float = 0.0


func _ready() -> void:
	print("GripperController initialized")

	set_finger_torques(approach_torque)

	print("Left commanded torque: ", finger_left.commanded_torque)
	print("Right commanded torque: ", finger_right.commanded_torque)
	

func _physics_process(delta: float) -> void:
	var left_contact: bool = finger_left.touching_bottle
	var right_contact: bool = finger_right.touching_bottle

	var both_contacts := left_contact and right_contact

	match state:
		State.APPROACH:
			set_finger_torques(approach_torque)

			if left_contact or right_contact:
				change_state(State.CONTACT_ACQUISITION)

		State.CONTACT_ACQUISITION:
			set_finger_torques(approach_torque)

			if both_contacts:
				buildup_elapsed = 0.0
				change_state(State.FORCE_BUILDUP)
			elif not left_contact and not right_contact:
				change_state(State.APPROACH)

		State.FORCE_BUILDUP:
			if not both_contacts:
				set_finger_torques(approach_torque)
				change_state(State.CONTACT_ACQUISITION)
				return

			buildup_elapsed += delta

			var progress := clampf(
				buildup_elapsed / buildup_duration,
				0.0,
				1.0
			)

			var torque := lerpf(
				approach_torque,
				gripping_torque,
				progress
			)

			set_finger_torques(torque)

			if progress >= 1.0:
				change_state(State.HOLD)

		State.HOLD:
			if not both_contacts:
				set_finger_torques(approach_torque)
				change_state(State.CONTACT_ACQUISITION)
				return

			set_finger_torques(gripping_torque)


func set_finger_torques(torque: float) -> void:
	finger_left.commanded_torque = torque
	finger_right.commanded_torque = torque


func change_state(new_state: State) -> void:
	print(
		"GripperController | ",
		State.keys()[state],
		" -> ",
		State.keys()[new_state]
	)

	state = new_state
