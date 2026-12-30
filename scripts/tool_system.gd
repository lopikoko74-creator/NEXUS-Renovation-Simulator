extends RefCounted
class_name ToolSystem

const TOOLS := [
	{"id": "scraper", "name": "Шпатель", "power": 8.0, "description": "Снимает обои и слабые покрытия."},
	{"id": "hammer", "name": "Молоток", "power": 12.0, "description": "Демонтаж штукатурки и мелких элементов."},
	{"id": "rotary_hammer", "name": "Перфоратор", "power": 19.0, "description": "Работа по прочным основаниям."}
]

static func get_tool(index: int) -> Dictionary:
	return TOOLS[clampi(index, 0, TOOLS.size() - 1)]

static func count() -> int:
	return TOOLS.size()
