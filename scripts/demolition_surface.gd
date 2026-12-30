extends StaticBody3D
class_name DemolitionSurface

@export var wall_size := Vector3(5.2, 2.75, 0.18)
@export var wall_color := Color(0.58, 0.49, 0.39)
@export var surface_normal := Vector3.BACK

var layers: Array[Dictionary] = []
var current_layer := 0
var mesh_instance: MeshInstance3D
var health := 0.0

func initialize_surface() -> void:
	layers = [
		{"name": "Обои", "health": 22.0, "color": Color(0.72, 0.67, 0.57), "tool": "scraper"},
		{"name": "Штукатурка", "health": 48.0, "color": Color(0.66, 0.64, 0.58), "tool": "hammer"},
		{"name": "Кирпичная кладка", "health": 95.0, "color": Color(0.48, 0.25, 0.18), "tool": "rotary_hammer"}
	]
	health = float(layers[0].health)
	mesh_instance = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = wall_size
	mesh_instance.mesh = mesh
	add_child(mesh_instance)
	_apply_layer_material()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = wall_size
	collision.shape = shape
	add_child(collision)

func apply_work(tool_id: String, power: float) -> Dictionary:
	if current_layer >= layers.size():
		return {"changed": false, "finished": true, "message": "Основание очищено"}
	var layer: Dictionary = layers[current_layer]
	var required: String = layer.tool
	var multiplier := 1.0 if tool_id == required else 0.22
	if tool_id == "rotary_hammer" and required != "rotary_hammer":
		multiplier = 0.55
	health -= power * multiplier
	if health <= 0.0:
		current_layer += 1
		if current_layer >= layers.size():
			mesh_instance.visible = false
			collision_layer = 0
			collision_mask = 0
			return {"changed": true, "finished": true, "message": "Слой снят. Основание открыто."}
		health = float(layers[current_layer].health)
		_apply_layer_material()
		return {"changed": true, "finished": false, "message": "Слой снят: " + String(layer.name)}
	return {"changed": false, "finished": false, "message": "%s: осталось %.0f%%" % [layer.name, maxf(0.0, health / float(layer.health) * 100.0)]}

func _apply_layer_material() -> void:
	if current_layer >= layers.size():
		return
	var material := StandardMaterial3D.new()
	material.albedo_color = layers[current_layer].color
	material.roughness = 0.96
	mesh_instance.material_override = material
