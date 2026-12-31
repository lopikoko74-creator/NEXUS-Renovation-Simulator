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
var last_mark := Vector3.ZERO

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
	var before := finish_stage
	var layer_name := "Демонтаж"
	if finish_stage < 0:
		layer_name = String(demolition_layers[current_layer].name)
	else:
		layer_name = String(finish_layers[finish_stage].name)
		var stage: Dictionary = finish_layers[finish_stage]
		if not stage_paid:
			if not GameState.consume_item(String(stage.item), 1):
				return {"changed": false, "finished": false, "message": "Не хватает материала: " + String(stage.item)}
			stage_paid = true
	var result := _apply_progress(tool_id, power)
	_add_work_mark(tool_id, local_point, before)
	return result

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

func _add_work_mark(tool_id: String, point: Vector3, stage_before: int) -> void:
	stroke_marks += 1
	var mark := MeshInstance3D.new()
	var quad := QuadMesh.new()
	var width := 0.13
	var height := 0.24
	var color := Color(0.78, 0.73, 0.64, 0.88)
	if tool_id in ["trowel", "putty_knife", "scraper", "roller", "brush"]:
		width = 0.34 if tool_id != "roller" else 0.42
		height = 0.20
	if tool_id == "rotary_hammer":
		width = 0.11
		height = 0.11
		color = Color(0.10, 0.095, 0.085, 0.96)
	elif tool_id == "sanding_block":
		width = 0.28
		height = 0.16
		color = Color(0.65, 0.63, 0.58, 0.55)
	elif tool_id in ["trowel", "putty_knife"]:
		color = Color(0.86, 0.84, 0.78, 0.92)
	elif tool_id == "roller":
		color = Color(0.91, 0.88, 0.79, 0.92)
	elif tool_id == "brush":
		color = Color(0.58, 0.49, 0.37, 0.82)
	quad.size = Vector2(width, height)
	mark.mesh = quad
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.roughness = 1.0
	mark.material_override = material
	mark.position = point + surface_normal.normalized() * 0.096
	add_child(mark)
	mark.look_at(mark.global_position + global_transform.basis * surface_normal.normalized(), Vector3.UP)
	if stroke_marks > 180:
		var old := get_node_or_null("WorkMark_" + str(stroke_marks - 180))
		if old:
			old.queue_free()
	mark.name = "WorkMark_" + str(stroke_marks)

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
