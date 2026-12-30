extends Node3D
class_name RoomBuilder

const DemolitionSurfaceScript = preload("res://scripts/demolition_surface.gd")
const ROOM_WIDTH := 5.2
const ROOM_DEPTH := 5.8
const ROOM_HEIGHT := 2.75

func build(parent: Node3D) -> void:
	_make_box(parent, "Concrete floor", Vector3(ROOM_WIDTH, 0.16, ROOM_DEPTH), Vector3(0, -0.08, 0), Color(0.38, 0.39, 0.4))
	_make_box(parent, "Ceiling", Vector3(ROOM_WIDTH, 0.14, ROOM_DEPTH), Vector3(0, ROOM_HEIGHT, 0), Color(0.76, 0.75, 0.71))
	_make_wall(parent, "North wall", Vector3(ROOM_WIDTH, ROOM_HEIGHT, 0.18), Vector3(0, ROOM_HEIGHT / 2.0, -ROOM_DEPTH / 2.0), Vector3.BACK)
	_make_wall(parent, "West wall", Vector3(0.18, ROOM_HEIGHT, ROOM_DEPTH), Vector3(-ROOM_WIDTH / 2.0, ROOM_HEIGHT / 2.0, 0), Vector3.RIGHT)
	_make_wall(parent, "East wall", Vector3(0.18, ROOM_HEIGHT, ROOM_DEPTH), Vector3(ROOM_WIDTH / 2.0, ROOM_HEIGHT / 2.0, 0), Vector3.LEFT)
	_make_box(parent, "South half wall", Vector3(ROOM_WIDTH, ROOM_HEIGHT, 0.18), Vector3(0, ROOM_HEIGHT / 2.0, ROOM_DEPTH / 2.0), Color(0.56, 0.5, 0.42))
	_make_window(parent)

func _make_wall(parent: Node3D, label: String, size: Vector3, pos: Vector3, normal: Vector3) -> void:
	var surface := DemolitionSurfaceScript.new()
	surface.name = label.replace(" ", "")
	surface.wall_size = size
	surface.wall_color = Color(0.58, 0.49, 0.39)
	surface.position = pos
	surface.surface_normal = normal
	parent.add_child(surface)
	surface.initialize_surface()

func _make_box(parent: Node3D, label: String, size: Vector3, pos: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)

func _make_window(parent: Node3D) -> void:
	var frame := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.45, 1.15, 0.06)
	frame.mesh = mesh
	frame.position = Vector3(0.0, 1.65, -ROOM_DEPTH / 2.0 + 0.13)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.38, 0.56, 0.68, 0.42)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.18
	frame.material_override = glass
	parent.add_child(frame)
