extends CanvasLayer
class_name MobileHUD

const ToolSystemScript = preload("res://scripts/tool_system.gd")
var player: PlayerController
var status_label: Label
var tool_label: Label
var move_pad: Control
var look_area: Control
var move_origin := Vector2.ZERO
var move_touch := -1
var look_touch := -1
var look_last := Vector2.ZERO
var tool_buttons: Array[Button] = []

func _ready() -> void:
	_build_ui()

func bind_player(value: PlayerController) -> void:
	player = value

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)
	status_label = Label.new()
	status_label.position = Vector2(18, 18)
	status_label.size = Vector2(700, 42)
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.text = "NEXUS RENOVATION  |  Осмотр помещения"
	root.add_child(status_label)
	tool_label = Label.new()
	tool_label.position = Vector2(18, 58)
	tool_label.add_theme_font_size_override("font_size", 17)
	tool_label.text = "Инструмент: Шпатель"
	root.add_child(tool_label)
	var pad := ColorRect.new()
	pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	pad.position = Vector2(30, -190)
	pad.size = Vector2(170, 150)
	pad.color = Color(0.1, 0.12, 0.15, 0.38)
	pad.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(pad)
	move_pad = pad
	var look := Control.new()
	look.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	look.anchor_left = 0.48
	look.anchor_right = 1.0
	look.offset_left = 0
	look.offset_right = 0
	look.offset_top = 90
	look.offset_bottom = -100
	look.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(look)
	look_area = look
	var action := _make_button("РАБОТАТЬ", Vector2(-190, -190), Vector2(160, 76))
	action.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	action.position = Vector2(-190, -190)
	action.pressed.connect(_on_work)
	root.add_child(action)
	for i in range(ToolSystemScript.count()):
		var button := _make_button(str(i + 1), Vector2(-190 - i * 58, 22), Vector2(50, 48))
		button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		button.position = Vector2(-66 - i * 48, 22)
		button.pressed.connect(_on_select_tool.bind(i))
		root.add_child(button)

func _make_button(caption: String, pos: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = dimensions
	button.add_theme_font_size_override("font_size", 16)
	return button

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and move_pad and move_pad.get_global_rect().has_point(event.position):
			move_touch = event.index
			move_origin = event.position
		elif event.pressed and look_area and look_area.get_global_rect().has_point(event.position):
			look_touch = event.index
			look_last = event.position
		elif not event.pressed:
			if event.index == move_touch:
				move_touch = -1
				if player:
					player.set_move_vector(Vector2.ZERO)
			if event.index == look_touch:
				look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch and player:
			player.set_move_vector((event.position - move_origin) / 58.0)
		elif event.index == look_touch and player:
			player.look_delta(event.position - look_last)
			look_last = event.position

func _on_work() -> void:
	if player:
		player.work()

func _on_select_tool(index: int) -> void:
	if player:
		player.select_tool(index)
		set_status("Инструмент выбран.", String(ToolSystemScript.get_tool(index).name))

func set_status(message: String, tool_name: String) -> void:
	if status_label:
		status_label.text = message
	if tool_label:
		tool_label.text = "Инструмент: " + tool_name
