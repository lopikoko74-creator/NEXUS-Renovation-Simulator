extends Node3D
class_name ToolVisual

var tool_id := "scraper"
var pivot: Node3D
var busy := false

func setup(id: String) -> void:
	tool_id = id
	_build_model()

func _build_model() -> void:
	for child in get_children():
		child.queue_free()
	pivot = Node3D.new()
	add_child(pivot)
	match tool_id:
		"rotary_hammer":
			_box(Vector3(0.19, 0.20, 0.40), Vector3(0.0, 0.03, -0.34), Color(0.91, 0.48, 0.045))
			_box(Vector3(0.15, 0.18, 0.19), Vector3(0.0, -0.14, -0.30), Color(0.12, 0.14, 0.15))
			_box(Vector3(0.11, 0.23, 0.12), Vector3(0.0, -0.20, -0.19), Color(0.17, 0.18, 0.18))
			_box(Vector3(0.07, 0.08, 0.20), Vector3(0.0, 0.04, -0.64), Color(0.28, 0.30, 0.31))
			_box(Vector3(0.035, 0.035, 0.36), Vector3(0.0, 0.04, -0.91), Color(0.62, 0.64, 0.66))
			_box(Vector3(0.12, 0.07, 0.16), Vector3(0.0, 0.16, -0.28), Color(0.18, 0.19, 0.20))
			_box(Vector3(0.12, 0.10, 0.13), Vector3(0.0, -0.32, -0.25), Color(0.10, 0.11, 0.12))
		"hammer":
			_box(Vector3(0.075, 0.075, 0.43), Vector3(0.0, -0.10, -0.28), Color(0.42, 0.22, 0.10))
			_box(Vector3(0.34, 0.12, 0.14), Vector3(0.0, 0.13, -0.43), Color(0.38, 0.40, 0.42))
			_box(Vector3(0.12, 0.16, 0.14), Vector3(-0.12, 0.13, -0.43), Color(0.28, 0.30, 0.32))
			_box(Vector3(0.12, 0.16, 0.14), Vector3(0.12, 0.13, -0.43), Color(0.28, 0.30, 0.32))
		"roller":
			_box(Vector3(0.07, 0.07, 0.36), Vector3(0.0, -0.02, -0.25), Color(0.47, 0.25, 0.10))
			_box(Vector3(0.035, 0.035, 0.29), Vector3(0.0, 0.16, -0.49), Color(0.63, 0.65, 0.66))
			_box(Vector3(0.035, 0.035, 0.13), Vector3(0.0, 0.22, -0.62), Color(0.63, 0.65, 0.66))
			_cylinder(0.105, 0.30, Vector3(0.0, 0.22, -0.77), Color(0.91, 0.85, 0.70), Vector3(0.0, 0.0, 90.0))
			_cylinder(0.11, 0.035, Vector3(0.0, 0.22, -0.92), Color(0.42, 0.43, 0.43), Vector3(0.0, 0.0, 90.0))
		"brush":
			_box(Vector3(0.10, 0.11, 0.32), Vector3(0.0, -0.03, -0.27), Color(0.48, 0.27, 0.11))
			_box(Vector3(0.25, 0.12, 0.16), Vector3(0.0, 0.04, -0.52), Color(0.68, 0.43, 0.18))
			for i in range(7):
				_box(Vector3(0.025, 0.10, 0.12), Vector3(-0.09 + float(i) * 0.03, -0.01, -0.65), Color(0.82, 0.76, 0.57))
		"sanding_block":
			_box(Vector3(0.25, 0.12, 0.19), Vector3(0.0, -0.02, -0.42), Color(0.80, 0.66, 0.35))
			_box(Vector3(0.22, 0.035, 0.17), Vector3(0.0, -0.10, -0.42), Color(0.53, 0.47, 0.36))
			_box(Vector3(0.16, 0.07, 0.10), Vector3(0.0, 0.07, -0.42), Color(0.55, 0.37, 0.20))
		"trowel":
			_box(Vector3(0.08, 0.08, 0.27), Vector3(0.0, 0.12, -0.28), Color(0.43, 0.24, 0.11))
			_box(Vector3(0.37, 0.025, 0.25), Vector3(0.0, 0.04, -0.53), Color(0.68, 0.72, 0.75))
			_box(Vector3(0.34, 0.012, 0.018), Vector3(0.0, 0.06, -0.65), Color(0.84, 0.86, 0.87))
		"putty_knife":
			_box(Vector3(0.075, 0.075, 0.25), Vector3(0.0, 0.08, -0.26), Color(0.43, 0.24, 0.11))
			_box(Vector3(0.25, 0.018, 0.25), Vector3(0.0, 0.02, -0.48), Color(0.72, 0.75, 0.77))
			_box(Vector3(0.23, 0.012, 0.018), Vector3(0.0, 0.03, -0.60), Color(0.88, 0.89, 0.90))
		_:
			_box(Vector3(0.075, 0.075, 0.30), Vector3(0.0, -0.08, -0.25), Color(0.42, 0.22, 0.10))
			_box(Vector3(0.32, 0.025, 0.19), Vector3(0.0, 0.05, -0.49), Color(0.68, 0.72, 0.75))
	pivot.position = Vector3(0.38, -0.34, -0.55)
	pivot.rotation_degrees = Vector3(-8.0, -12.0, -8.0)

func _box(size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.28 if color.r > 0.6 and color.g > 0.6 else 0.0
	mat.roughness = 0.46
	mesh_node.material_override = mat
	pivot.add_child(mesh_node)
	return mesh_node

func _cylinder(radius: float, height: float, pos: Vector3, color: Color, rotation: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	node.mesh = mesh
	node.position = pos
	node.rotation_degrees = rotation
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.72
	node.material_override = mat
	pivot.add_child(node)
	return node

func play_use() -> void:
	if busy or pivot == null:
		return
	busy = true
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var original := pivot.position
	var original_rotation := pivot.rotation
	if tool_id == "rotary_hammer":
		tween.tween_property(pivot, "position", original + Vector3(0.0, 0.0, -0.13), 0.07)
		tween.tween_property(pivot, "position", original, 0.07)
		tween.tween_property(pivot, "rotation", original_rotation + Vector3(0.07, 0.0, 0.0), 0.05)
		tween.tween_property(pivot, "rotation", original_rotation, 0.05)
	else:
		tween.tween_property(pivot, "rotation", original_rotation + Vector3(0.18, 0.0, 0.08), 0.10)
		tween.tween_property(pivot, "rotation", original_rotation, 0.12)
	tween.finished.connect(func(): busy = false)
