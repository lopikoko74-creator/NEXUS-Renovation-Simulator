extends StaticBody3D
class_name DemolitionSurface

@export var wall_size := Vector3(5.2, 2.75, 0.18)
@export var wall_color := Color(0.58, 0.49, 0.39)
@export var surface_normal := Vector3.BACK

var demolition_layers: Array[Dictionary] = []
var finish_layers: Array[Dictionary] = []
var current_layer := 0
var finish_stage := -1
var health := 0.0
var stage_paid := false
var mesh_instance: MeshInstance3D
var finished := false
var stroke_marks := 0
var previous_points: Dictionary = {}
var mark_materials: Dictionary = {}

func initialize_surface() -> void:
	demolition_layers = [
		{"name": "Обои", "health": 22.0, "color": Color(0.72, 0.67, 0.57), "tool": "scraper"},
		{"name": "Штукатурка", "health": 48.0, "color": Color(0.66, 0.64, 0.58), "tool": "hammer"},
		{"name": "Кирпичная кладка", "health": 95.0, "color": Color(0.48, 0.25, 0.18), "tool": "rotary_hammer"}
	]
	finish_layers = [
		{"name": "Грунтование", "health": 30.0, "color": Color(0.56, 0.48, 0.38), "tool": "brush", "item": "primer_can"},
		{"name": "Штукатурка", "health": 70.0, "color": Color(0.72, 0.70, 0.65), "tool": "trowel", "item": "plaster_bag"},
		{"name": "Шпаклёвка", "health": 55.0, "color": Color(0.84, 0.83, 0.78), "tool": "putty_knife", "item": "putty_bag"},
		{"name": "Шлифовка", "health": 35.0, "color": Color(0.88, 0.87, 0.82), "tool": "sanding_block", "item": "sandpaper"},
		{"name": "Покраска", "health": 45.0, "color": Color(0.92, 0.90, 0.84), "tool": "roller", "item": "paint_can"}
	]
	health = float(demolition_layers[0].health)
	mesh_instance = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = wall_size
	mesh_instance.mesh = mesh
	add_child(mesh_instance)
	_apply_material(demolition_layers[0].color, "wallpaper")
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = wall_size
	collision.shape = shape
	add_child(collision)

func apply_work(tool_id: String, power: float) -> Dictionary:
	return apply_work_at(tool_id, power, Vector3.ZERO)

func apply_work_at(tool_id: String, power: float, local_point: Vector3) -> Dictionary:
	if finished:
		return {"changed": false, "finished": true, "message": "Стена уже готова."}
	if finish_stage >= 0 and not stage_paid:
		var stage: Dictionary = finish_layers[finish_stage]
		if not GameState.consume_item(String(stage.item), 1):
			return {"changed": false, "finished": false, "message": "Не хватает материала: " + String(stage.item)}
		stage_paid = true
	var result := _apply_progress(tool_id, power)
	_add_work_mark(tool_id, local_point)
	return result

func end_work_stroke(tool_id: String) -> void:
	previous_points.erase(tool_id)

func _apply_progress(tool_id: String, power: float) -> Dictionary:
	if finish_stage < 0:
		var layer: Dictionary = demolition_layers[current_layer]
		var multiplier := 1.0 if tool_id == String(layer.tool) else 0.2
		if tool_id == "rotary_hammer" and String(layer.tool) != "rotary_hammer":
			multiplier = 0.5
		health -= power * multiplier
		if health <= 0.0:
			current_layer += 1
			if current_layer >= demolition_layers.size():
				finish_stage = 0
				health = float(finish_layers[0].health)
				stage_paid = false
				_apply_material(Color(0.48, 0.46, 0.42), "concrete")
				return {"changed": true, "finished": false, "message": "Демонтаж завершён. Бетонное основание открыто."}
			health = float(demolition_layers[current_layer].health)
			_apply_material(demolition_layers[current_layer].color, String(demolition_layers[current_layer].name))
			return {"changed": true, "finished": false, "message": "Снят слой: " + String(layer.name)}
		return {"changed": true, "finished": false, "message": "Работа: " + layer_name_text()}
	var stage: Dictionary = finish_layers[finish_stage]
	var multiplier := 1.0 if tool_id == String(stage.tool) else 0.16
	health -= power * multiplier
	if health <= 0.0:
		var completed_name := String(stage.name)
		finish_stage += 1
		stage_paid = false
		if finish_stage >= finish_layers.size():
			finished = true
			_apply_material(finish_layers.back().color, "paint")
			return {"changed": true, "finished": true, "message": "Стена готова: ровная окрашенная поверхность."}
		health = float(finish_layers[finish_stage].health)
		_apply_material(finish_layers[finish_stage].color, String(finish_layers[finish_stage].name))
		return {"changed": true, "finished": false, "message": "Этап завершён: " + completed_name}
	return {"changed": true, "finished": false, "message": "Нанесение: " + String(stage.name)}

func layer_name_text() -> String:
	return String(demolition_layers[current_layer].name)

func _add_work_mark(tool_id: String, point: Vector3) -> void:
	var normal := surface_normal.normalized()
	var surface_point := point + normal * 0.092
	if tool_id == "rotary_hammer":
		_add_impact_crater(surface_point, normal)
		return
	if previous_points.has(tool_id):
		var previous: Vector3 = previous_points[tool_id]
		if previous.distance_to(surface_point) >= 0.025:
			_add_stroke_segment(tool_id, previous, surface_point, normal)
	else:
		_add_stroke_segment(tool_id, surface_point - Vector3(0.015, 0.0, 0.0), surface_point, normal)
	previous_points[tool_id] = surface_point

func _add_stroke_segment(tool_id: String, a: Vector3, b: Vector3, normal: Vector3) -> void:
	var direction := b - a
	direction -= normal * direction.dot(normal)
	if direction.length_squared() < 0.00001:
		return
	var tangent := direction.normalized()
	var side := normal.cross(tangent).normalized()
	var width := 0.16
	var color := Color(0.72, 0.67, 0.57, 0.86)
	match tool_id:
		"scraper":
			width = 0.22
			color = Color(0.48, 0.42, 0.34, 0.94)
		"hammer":
			width = 0.11
			color = Color(0.32, 0.29, 0.25, 0.92)
		"trowel":
			width = 0.34
			color = Color(0.83, 0.81, 0.75, 0.96)
		"putty_knife":
			width = 0.27
			color = Color(0.90, 0.88, 0.82, 0.97)
		"roller":
			width = 0.40
			color = Color(0.91, 0.87, 0.77, 0.95)
		"brush":
			width = 0.19
			color = Color(0.56, 0.47, 0.35, 0.90)
		"sanding_block":
			width = 0.25
			color = Color(0.67, 0.65, 0.60, 0.72)
	var half := side * width * 0.5
	var vertices := PackedVector3Array([a - half, a + half, b + half, a - half, b + half, b - half])
	var normals := PackedVector3Array()
	for i in range(6):
		normals.append(normal)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mark := MeshInstance3D.new()
	mark.mesh = mesh
	mark.material_override = _get_mark_material(tool_id, color)
	mark.name = "Stroke_" + str(stroke_marks)
	add_child(mark)
	stroke_marks += 1
	if stroke_marks > 260:
		var old := get_node_or_null("Stroke_" + str(stroke_marks - 260))
		if old:
			old.queue_free()

func _add_impact_crater(center: Vector3, normal: Vector3) -> void:
	var tangent := Vector3.RIGHT
	if absf(normal.dot(tangent)) > 0.92:
		tangent = Vector3.FORWARD
	tangent = (tangent - normal * tangent.dot(normal)).normalized()
	var side := normal.cross(tangent).normalized()
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var segments := 14
	var outer_radius := 0.105
	var inner_radius := 0.064
	var rim_depth := 0.092
	var bowl_depth := 0.048
	for ring in range(2):
		for i in range(segments):
			var angle := TAU * float(i) / float(segments)
			var radial := tangent * cos(angle) + side * sin(angle)
			var radius := outer_radius if ring == 0 else inner_radius
			var depth := rim_depth if ring == 0 else bowl_depth
			vertices.append(center + radial * radius + normal * (depth - 0.092))
			normals.append(normal)
	for i in range(segments):
		var next := (i + 1) % segments
		var a := i
		var b := next
		var c := segments + next
		var d := segments + i
		indices.append_array(PackedInt32Array([a, b, c, a, c, d]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var crater := MeshInstance3D.new()
	crater.mesh = mesh
	crater.material_override = _get_mark_material("rotary_hammer", Color(0.19, 0.17, 0.14, 1.0))
	crater.name = "Impact_" + str(stroke_marks)
	add_child(crater)
	stroke_marks += 1
	if stroke_marks > 260:
		var old := get_node_or_null("Impact_" + str(stroke_marks - 260))
		if old:
			old.queue_free()

func _get_mark_material(key: String, color: Color) -> StandardMaterial3D:
	if mark_materials.has(key):
		return mark_materials[key]
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if color.a < 0.99 else BaseMaterial3D.TRANSPARENCY_DISABLED
	material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	material.roughness = 0.96
	mark_materials[key] = material
	return material

func _apply_material(color: Color, texture_kind: String) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.albedo_texture = _make_surface_texture(texture_kind, color)
	material.roughness = 0.88
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	material.uv1_scale = Vector3(3.0, 2.0, 1.0)
	mesh_instance.material_override = material

func _make_surface_texture(kind: String, base: Color) -> Texture2D:
	var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in range(64):
		for x in range(64):
			var wave := sin(float(x) * 0.31 + sin(float(y) * 0.17)) * 0.035
			var grain := fposmod(float(x * 37 + y * 71 + x * y * 3), 29.0) / 29.0 * 0.055
			var variation := wave + grain - 0.035
			if kind == "brick":
				var row := y / 16
				var offset := 16 if row % 2 == 1 else 0
				var seam := ((x + offset) % 32 < 2) or (y % 16 < 2)
				variation += -0.22 if seam else 0.025
			elif kind == "concrete":
				variation += sin(float(x * 5 + y * 9)) * 0.045
			elif kind == "paint":
				variation *= 0.35
			var c := Color(clampf(base.r + variation, 0.0, 1.0), clampf(base.g + variation, 0.0, 1.0), clampf(base.b + variation, 0.0, 1.0), 1.0)
			image.set_pixel(x, y, c)
	return ImageTexture.create_from_image(image)
