extends Node3D
class_name ToolVisual

var tool_id := "scraper"
var pivot: Node3D
var animated_parts: Array[Node3D] = []
var busy := false

func setup(id: String) -> void:
	tool_id = id
	_build_model()

func _build_model() -> void:
	for child in get_children():
		child.queue_free()
	animated_parts.clear()
	pivot = Node3D.new()
	add_child(pivot)
	var handle := _box(Vector3(0.075, 0.075, 0.34), Vector3(0.0, -0.12, -0.25), Color(0.42, 0.22, 0.10))
	pivot.add_child(handle)
	match tool_id:
		"rotary_hammer":
			_box(Vector3(0.16, 0.18, 0.42), Vector3(0.0, 0.0, -0.32), Color(0.92, 0.55, 0.08), pivot)
			_box(Vector3(0.055, 0.055, 0.43), Vector3(0.0, 0.02, -0.72), Color(0.56, 0.58, 0.60), pivot)
			_box(Vector3(0.13, 0.16, 0.14), Vector3(0.0, -0.13, -0.30), Color(0.16, 0.17, 0.18), pivot)
		"hammer":
			_box(Vector3(0.32, 0.10, 0.12), Vector3(0.0, 0.08, -0.28), Color(0.42, 0.44, 0.46), pivot)
		"roller":
			_box(Vector3(0.07, 0.07, 0.35), Vector3(0.0, 0.0, -0.26), Color(0.55, 0.31, 0.12), pivot)
			_box(Vector3(0.34, 0.12, 0.12), Vector3(0.0, 0.16, -0.51), Color(0.88, 0.83, 0.68), pivot)
		"brush":
			_box(Vector3(0.11, 0.10, 0.27), Vector3(0.0, 0.0, -0.28), Color(0.55, 0.32, 0.12), pivot)
			_box(Vector3(0.22, 0.12, 0.12), Vector3(0.0, 0.06, -0.48), Color(0.78, 0.68, 0.46), pivot)
		"sanding_block":
			_box(Vector3(0.22, 0.09, 0.16), Vector3(0.0, 0.0, -0.38), Color(0.82, 0.67, 0.35), pivot)
		"trowel", "putty_knife":
			_box(Vector3(0.34, 0.025, 0.20), Vector3(0.0, 0.03, -0.47), Color(0.68, 0.72, 0.75), pivot)
		_:
			_box(Vector3(0.34, 0.035, 0.18), Vector3(0.0, 0.06, -0.47), Color(0.66, 0.69, 0.71), pivot)
	pivot.position = Vector3(0.38, -0.34, -0.55)
	pivot.rotation_degrees = Vector3(-8.0, -12.0, -8.0)

func _box(size: Vector3, pos: Vector3, color: Color, parent: Node3D = null) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.18 if color.r > 0.6 and color.g > 0.6 else 0.0
	mat.roughness = 0.48
	mesh_node.material_override = mat
	(parent if parent else pivot).add_child(mesh_node)
	return mesh_node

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
