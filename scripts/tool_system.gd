extends RefCounted
class_name ToolSystem

const TOOLS := [
	{"id": "scraper", "name": "Шпатель", "power": 8.0, "description": "Снимает обои и слабые покрытия."},
	{"id": "hammer", "name": "Молоток", "power": 12.0, "description": "Демонтаж штукатурки и мелких элементов."},
	{"id": "rotary_hammer", "name": "Перфоратор", "power": 19.0, "description": "Работа по прочным основаниям."},
	{"id": "brush", "name": "Кисть", "power": 12.0, "description": "Нанесение грунтовки."},
	{"id": "trowel", "name": "Кельма", "power": 14.0, "description": "Нанесение штукатурки."},
	{"id": "putty_knife", "name": "Шпатель финишный", "power": 13.0, "description": "Финишная шпаклёвка."},
	{"id": "sanding_block", "name": "Тёрка", "power": 10.0, "description": "Шлифовка поверхности."},
	{"id": "roller", "name": "Валик", "power": 12.0, "description": "Окраска стен."}
]

static func get_tool(index: int) -> Dictionary:
	return TOOLS[clampi(index, 0, TOOLS.size() - 1)]

static func count() -> int:
	return TOOLS.size()
