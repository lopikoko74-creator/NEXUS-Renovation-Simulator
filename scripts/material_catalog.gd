extends RefCounted
class_name MaterialCatalog

const MATERIALS := {
	"wallpaper": {"name": "Бумажные обои", "unit": "рулон", "price": 480, "coverage_m2": 5.0, "drying_hours": 0.0, "roughness": 0.92},
	"primer": {"name": "Грунтовка глубокого проникновения", "unit": "канистра 10 л", "price": 1150, "coverage_m2": 50.0, "drying_hours": 4.0, "roughness": 0.78},
	"plaster": {"name": "Штукатурка гипсовая", "unit": "мешок 30 кг", "price": 520, "coverage_m2": 3.0, "drying_hours": 24.0, "roughness": 0.98},
	"putty": {"name": "Шпаклёвка финишная", "unit": "мешок 20 кг", "price": 610, "coverage_m2": 18.0, "drying_hours": 12.0, "roughness": 0.88},
	"tile": {"name": "Керамическая плитка", "unit": "коробка", "price": 1450, "coverage_m2": 1.44, "drying_hours": 24.0, "roughness": 0.24},
	"laminate": {"name": "Ламинат 33 класса", "unit": "упаковка", "price": 1890, "coverage_m2": 2.2, "drying_hours": 0.0, "roughness": 0.32}
}

static func get_material(material_id: String) -> Dictionary:
	return MATERIALS.get(material_id, {})

static func estimate_quantity(material_id: String, area_m2: float, waste_percent: float = 10.0) -> int:
	var material := get_material(material_id)
	if material.is_empty() or area_m2 <= 0.0:
		return 0
	var coverage := float(material.get("coverage_m2", 1.0))
	return ceili(area_m2 * (1.0 + maxf(0.0, waste_percent) / 100.0) / coverage)

static func estimate_cost(material_id: String, area_m2: float, waste_percent: float = 10.0) -> int:
	var material := get_material(material_id)
	return estimate_quantity(material_id, area_m2, waste_percent) * int(material.get("price", 0))
