extends Node3D
class_name RoomBuilder

const DemolitionSurfaceScript = preload("res://scripts/demolition_surface.gd")
const ROOM_WIDTH := 5.2
const ROOM_DEPTH := 5.8
const ROOM_HEIGHT := 2.75

func build(parent: Node3D) -> void:
	_make_box(parent, "Concrete floor", Vector3(ROOM_WIDTH, 0.16, ROOM_DEPTH), Vector3(0, -0.08, 0), Color(0.38, 0.39, 0.4), "concrete")
	_make_box(parent, "Ceiling", Vector3(ROOM_WIDTH, 0.14, ROOM_DEPTH), Vector3(0, ROOM_HEIGHT, 0), Color(0.76, 0.75, 0.71), "plaster")
	_make_wall(parent, "West wall", Vector3(0.18, ROOM_HEIGHT, ROOM_DEPTH), Vector3(-ROOM_WIDTH / 2.0, ROOM_HEIGHT / 2.0, 0), Vector3.RIGHT)
	_make_wall(parent, "East wall", Vector3(0.18, ROOM_HEIGHT, ROOM_DEPTH), Vector3(ROOM_WIDTH / 2.0, ROOM_HEIGHT / 2.0, 0), Vector3.LEFT)
	_make_wall(parent, "South wall", Vector3(ROOM_WIDTH, ROOM_HEIGHT, 0.18), Vector3(0, ROOM_HEIGHT / 2.0, ROOM_DEPTH / 2.0), Vector3.FORWARD)
	_make_window_opening(parent)
	_make_outdoor_view(parent)

func _make_wall(parent: Node3D, label: String, size: Vector3, pos: Vector3, normal: Vector3) -> void:
	var surface := DemolitionSurfaceScript.new()
	surface.name = label.replace(" ", "")
	surface.wall_size = size
	surface.position = pos
	surface.surface_normal = normal
	parent.add_child(surface)
	surface.initialize_surface()

func _make_box(parent: Node3D, label: String, size: Vector3, pos: Vector3, color: Color, texture_kind: String) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.albedo_texture = _make_texture(texture_kind, color)
	material.roughness = 0.92
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)

func _make_window_opening(parent: Node3D) -> void:
	var z := -ROOM_DEPTH / 2.0
	var center_y := 1.65
	var width := 1.75
	var height := 1.28
	var side := (ROOM_WIDTH - width) / 2.0
	_make_wall(parent, "Window left pier", Vector3(side, ROOM_HEIGHT, 0.18), Vector3(-width / 2.0 - side / 2.0, ROOM_HEIGHT / 2.0, z), Vector3.BACK)
	_make_wall(parent, "Window right pier", Vector3(side, ROOM_HEIGHT, 0.18), Vector3(width / 2.0 + side / 2.0, ROOM_HEIGHT / 2.0, z), Vector3.BACK)
	_make_wall(parent, "Window sill", Vector3(width, center_y - height / 2.0, 0.18), Vector3(0, (center_y - height / 2.0) / 2.0, z), Vector3.BACK)
	var top_height := ROOM_HEIGHT - (center_y + height / 2.0)
	_make_wall(parent, "Window header", Vector3(width, top_height, 0.18), Vector3(0, center_y + height / 2.0 + top_height / 2.0, z), Vector3.BACK)
	var frame_mat := StandardMaterial3D.new()
	frame_mat.albedo_color = Color(0.91, 0.91, 0.87)
	frame_mat.roughness = 0.4
	_make_box(parent, "Window frame", Vector3(width + 0.10, height + 0.10, 0.09), Vector3(0, center_y, z + 0.05), Color(0.91, 0.91, 0.87), "paint")
	var glass := MeshInstance3D.new()
	var glass_mesh := BoxMesh.new()
	glass_mesh.size = Vector3(width - 0.10, height - 0.10, 0.025)
	glass.mesh = glass_mesh
	glass.position = Vector3(0, center_y, z - 0.02)
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.45, 0.68, 0.82, 0.16)
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.roughness = 0.12
	glass_mat.metallic = 0.12
	glass.material_override = glass_mat
	parent.add_child(glass)

func _make_outdoor_view(parent: Node3D) -> void:
	var outside := Node3D.new()
	outside.name = "OutdoorView"
	outside.position = Vector3(0, 0, -ROOM_DEPTH / 2.0 - 8.0)
	parent.add_child(outside)
	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(42, 42)
	ground.mesh = ground_mesh
	ground.rotation_degrees.x = -90
	ground.position = Vector3(0, -0.25, -5)
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.27, 0.34, 0.27)
	ground_mat.roughness = 1.0
	ground.material_override = ground_mat
	outside.add_child(ground)
	for i in range(11):
		var h := 3.0 + float((i * 17) % 8)
		var w := 2.0 + float(i % 3)
		var building := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(w, h, 1.8)
		building.mesh = box
		building.position = Vector3(-17.0 + float(i) * 3.4, h / 2.0 - 0.2, -13.0 - float(i % 3) * 2.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.48 + float(i % 3) * 0.04, 0.50 + float(i % 2) * 0.04, 0.53 + float(i % 4) * 0.025)
		mat.roughness = 0.95
		building.material_override = mat
		outside.add_child(building)
		for floor_index in range(int(h / 1.2)):
			for col in range(maxi(1, int(w / 0.7))):
				var window := MeshInstance3D.new()
				var pane := BoxMesh.new()
				pane.size = Vector3(0.28, 0.38, 0.025)
				window.mesh = pane
				window.position = building.position + Vector3(-w / 2.0 + 0.4 + col * 0.65, -h / 2.0 + 0.8 + floor_index * 1.1, 0.92)
				var wm := StandardMaterial3D.new()
				wm.albedo_color = Color(0.28, 0.47, 0.59)
				wm.emission_enabled = true
				wm.emission = Color(0.08, 0.12, 0.16)
				window.material_override = wm
				outside.add_child(window)

func _make_texture(kind: String, base: Color) -> Texture2D:
	var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in range(64):
		for x in range(64):
			var n := sin(float(x) * 0.27) * 0.025 + cos(float(y) * 0.33) * 0.025
			if kind == "concrete":
				n += fposmod(float(x * 19 + y * 31 + x * y), 23.0) / 23.0 * 0.07 - 0.035
			elif kind == "plaster":
				n *= 0.65
			elif kind == "paint":
				n *= 0.25
			var c := Color(clampf(base.r + n, 0.0, 1.0), clampf(base.g + n, 0.0, 1.0), clampf(base.b + n, 0.0, 1.0), 1.0)
			image.set_pixel(x, y, c)
	return ImageTexture.create_from_image(image)
