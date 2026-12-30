extends Node
class_name NexusGameState

signal cash_changed(value: int)
signal inventory_changed
signal project_saved(path: String)

const SAVE_PATH := "user://renovation_save.json"
var cash := 25000
var inventory: Dictionary = {
	"wallpaper_roll": 4,
	"plaster_bag": 8,
	"primer_can": 2,
	"putty_bag": 5,
	"sandpaper": 20,\n\t"paint_can": 2,
	"tile_box": 3,
	"laminate_pack": 4,
	"scraper_blade": 6
}
var completed_tasks: Array[String] = []
var apartment_data: Dictionary = {"width": 5.2, "depth": 5.8, "height": 2.75, "room_count": 1}

func add_cash(amount: int) -> void:
	cash = maxi(0, cash + amount)
	cash_changed.emit(cash)

func spend_cash(amount: int) -> bool:
	if amount < 0 or cash < amount:
		return false
	cash -= amount
	cash_changed.emit(cash)
	return true

func add_item(item_id: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	inventory[item_id] = int(inventory.get(item_id, 0)) + amount
	inventory_changed.emit()

func consume_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0 or int(inventory.get(item_id, 0)) < amount:
		return false
	inventory[item_id] = int(inventory[item_id]) - amount
	inventory_changed.emit()
	return true

func complete_task(task_id: String) -> void:
	if not completed_tasks.has(task_id):
		completed_tasks.append(task_id)

func save_project() -> bool:
	var payload := {
		"version": 1,
		"cash": cash,
		"inventory": inventory,
		"completed_tasks": completed_tasks,
		"apartment": apartment_data
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Cannot write renovation save: " + error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	project_saved.emit(SAVE_PATH)
	return true

func load_project() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("Cannot read renovation save: " + error_string(FileAccess.get_open_error()))
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY or int(parsed.get("version", 0)) != 1:
		push_warning("Save file is invalid or uses an unsupported version.")
		return false
	cash = int(parsed.get("cash", cash))
	inventory = parsed.get("inventory", inventory)
	completed_tasks = parsed.get("completed_tasks", [])
	apartment_data = parsed.get("apartment", apartment_data)
	cash_changed.emit(cash)
	inventory_changed.emit()
	return true
