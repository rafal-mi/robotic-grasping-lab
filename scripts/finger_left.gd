extends RigidBody3D

@export_range(0.0, 1.0, 0.00001)
var motor_torque: float = 0.0001

@export_range(0.0, 0.01, 0.00001) 
var impulse_threshold: float = 0.0001
@export_range(0.0, 0.01, 0.00001)
var braking_gain: float = 0.0003
@export_range(-1.0, 1.0, 2.0)
var closing_direction: float = 1.0
@export_range(0.0, 0.2, 0.0001)
var gripping_torque: float = 0.01

var contact_detected: bool = false
var physics_frames: int = 0

@export var show_contact_normals: bool = true
@export var normal_length: float = 0.05

var normal_mesh := ImmediateMesh.new()
var normal_mesh_instance := MeshInstance3D.new()
var normal_material := StandardMaterial3D.new()
var contact_lines := PackedVector3Array()
var normal_force: float = 0.0

var commanded_torque: float = 0.0
var touching_bottle: bool = false


func _ready() -> void:
	can_sleep = false
	print("Actual braking gain: ", braking_gain)

	normal_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	normal_material.albedo_color = Color.GREEN
	normal_material.no_depth_test = true

	normal_mesh_instance.mesh = normal_mesh
	normal_mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	add_child(normal_mesh_instance)
	normal_mesh_instance.top_level = true
	normal_mesh_instance.global_transform = Transform3D.IDENTITY	


func _physics_process(_delta: float) -> void:
	var torque := (
		closing_direction * commanded_torque
		- braking_gain * angular_velocity.z
	)

	apply_torque(Vector3(0.0, 0.0, torque))
		
	physics_frames += 1

	if physics_frames % 60 == 0:
		print(
			name,
			" | Commanded torque: ", commanded_torque,
			" | Applied torque: ", torque,
			" | Normal force [N]: ", normal_force,
			" | Angle [deg]: ", rad_to_deg(rotation.z),
			" | Angular velocity: ", angular_velocity.z
		)

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	normal_force = 0.0
	touching_bottle = false
	contact_lines.clear()

	for i in range(state.get_contact_count()):
		var collider := state.get_contact_collider_object(i)

		if collider == null or collider.name != "Bottle":
			continue

		# Contact visualization
		var point := state.get_contact_local_position(i)
		var local_normal := state.get_contact_local_normal(i)

		var normal := state.get_contact_local_normal(i).normalized()
		var contact_impulse := state.get_contact_impulse(i)
		var normal_impulse := absf(contact_impulse.dot(normal))
		if normal_impulse > 0.0:
			touching_bottle = true
			
		normal_force += normal_impulse / state.step
		
		
		var collider_point := state.get_contact_collider_position(i)
		var separation := (point - collider_point).dot(normal)

		contact_lines.append(point)
		contact_lines.append(point + normal * normal_length)

		# Existing contact detection
		if contact_detected:
			continue

		var impulse := state.get_contact_impulse(i)
		var magnitude := impulse.length()

		if magnitude >= impulse_threshold:
			contact_detected = true

			print(
				name,
				" | CONTACT THRESHOLD REACHED",
				" | Frame: ", physics_frames,
				" | Impulse: ", magnitude,
				" | Angle: ", rad_to_deg(rotation.z),
				" | Angular velocity: ", angular_velocity,
				" | Contact point: ", point,
				" | Normal: ", normal,
				" | Raw normal: ", local_normal,
				" | Transformed normal: ",
				state.transform.basis * local_normal,
				" | Finger point: ", point,
				" | Bottle point: ", collider_point,
				" | Signed separation [mm]: ", separation * 1000.0,
				
			)


func _process(_delta: float) -> void:
	draw_contact_normals()


func draw_contact_normals() -> void:
	normal_mesh.clear_surfaces()

	if not show_contact_normals:
		return

	if contact_lines.is_empty():
		return

	normal_mesh.surface_begin(
		Mesh.PRIMITIVE_LINES,
		normal_material
	)

	for vertex in contact_lines:
		normal_mesh.surface_add_vertex(vertex)

	normal_mesh.surface_end()
