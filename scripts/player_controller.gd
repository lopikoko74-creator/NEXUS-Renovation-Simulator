extends CharacterBody3D
class_name PlayerController

const ToolSystemScript = preload("res://scripts/tool_system.gd")
const WALK_SPEED := 3.2
const LOOK_SENSITIVITY := 0.0025
const WORK_DISTANCE := 3.2

var camera: Camera3D
var ray: RayCast3D
var hud: CanvasLayer
var mobile_move := Vector2.ZERO
var selected_tool := 0
var pitch := 0.0
var message := "Осмотрите стены и выберите инструмент."

func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.28
	shape.height = 1.65
	capsule.shape = shape
	capsule.position.y = 0.82
	add_child(capsule)
	camera = Camera3D.new()
	camera.position.y = 1.55
	camera.current = true
	add_child(camera)
	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -WORK_DISTANCE)
	ray.enabled = true
	camera.add_child(ray)

func set_hud(value: CanvasLayer) -> void:
	hud = value

func set_move_vector(value: Vector2) -> void:
	mobile_move = value.limit_length(1.0)

func select_tool(index: int) -> void:
	selected_tool = clampi(index, 0, ToolSystemScript.count() - 1)
	_update_hud()

func _physics_process(_delta: float) -> void:
	var input_vector := mobile_move
	if not OS.has_feature("mobile"):
		input_vector = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	velocity.x = direction.x * WALK_SPEED
	velocity.z = direction.z * WALK_SPEED
	if not is_on_floor():
		velocity.y -= 18.0 * get_physics_process_delta_time()
	else:
		velocity.y = -0.1
	move_and_slide()

func look_delta(delta: Vector2) -> void:
	rotate_y(-delta.x * LOOK_SENSITIVITY)
	pitch = clampf(pitch - delta.y * LOOK_SENSITIVITY, deg_to_rad(-78), deg_to_rad(78))
	camera.rotation.x = pitch

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look_delta(event.relative)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not OS.has_feature("mobile"):
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			work()

func work() -> void:
	ray.force_raycast_update()
	if not ray.is_colliding():
		message = "Нет поверхности в зоне работы."
		_update_hud()
		return
	var target := ray.get_collider()
	if target is DemolitionSurface:
		var tool: Dictionary = ToolSystemScript.get_tool(selected_tool)
		var result: Dictionary = target.apply_work(String(tool.id), float(tool.power))
		message = String(result.message)
	else:
		message = "Этот объект пока нельзя демонтировать."
	_update_hud()

func _update_hud() -> void:
	if hud and hud.has_method("set_status"):
		hud.set_status(message, String(ToolSystem.get_tool(selected_tool).name))
