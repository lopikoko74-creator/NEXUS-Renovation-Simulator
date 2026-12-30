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
	_apply_material(demolition_layers[0].color)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = wall_size
	collision.shape = shape
	add_child(collision)

func apply_work(tool_id: String, power: float) -> Dictionary:
	if finished:
		return {"changed": false, "finished": true, "message": "Стена уже готова."}
	if finish_stage < 0:
		return _apply_demolition(tool_id, power)
	return _apply_finish(tool_id, power)

func _apply_demolition(tool_id: String, power: float) -> Dictionary:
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
			_apply_material(Color(0.48, 0.46, 0.42))
			return {"changed": true, "finished": false, "message": "Демонтаж завершён. Открыто бетонное основание. Можно грунтовать."}
		health = float(demolition_layers[current_layer].health)
		_apply_material(demolition_layers[current_layer].color)
		return {"changed": true, "finished": false, "message": "Снят слой: " + String(layer.name)}
	return {"changed": false, "finished": false, "message": "%s: осталось %.0f%%" % [layer.name, maxf(0.0, health / float(layer.health) * 100.0)]}

func _apply_finish(tool_id: String, power: float) -> Dictionary:
	var stage: Dictionary = finish_layers[finish_stage]
	var required_item := String(stage.item)
	if not stage_paid:
		if not GameState.consume_item(required_item, 1):
			return {"changed": false, "finished": false, "message": "Не хватает материала: " + required_item}
		stage_paid = true
	var multiplier := 1.0 if tool_id == String(stage.tool) else 0.16
	health -= power * multiplier
	if health <= 0.0:
		var completed_name := String(stage.name)
		finish_stage += 1
		stage_paid = false
		if finish_stage >= finish_layers.size():
			finished = true
			_apply_material(finish_layers.back().color)
			return {"changed": true, "finished": true, "message": "Стена готова: грунт, штукатурка, шпаклёвка, шлифовка и краска."}
		health = float(finish_layers[finish_stage].health)
		_apply_material(finish_layers[finish_stage].color)
		return {"changed": true, "finished": false, "message": "Этап завершён: " + completed_name}
	return {"changed": false, "finished": false, "message": "%s: осталось %.0f%%" % [stage.name, maxf(0.0, health / float(stage.health) * 100.0)]}

func _apply_material(color: Color) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.94
	mesh_instance.material_override = material
