extends CanvasLayer
class_name MobileHUD

const ToolSystemScript = preload("res://scripts/tool_system.gd")
const TOOL_ICONS := ["▱", "🔨", "⚒", "🖌", "▰", "▱", "▤", "🖍"]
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
var action_button: Button
var hotbar: HBoxContainer

func _ready() -> void:
	_build_ui()

func bind_player(value: PlayerController) -> void:
	player = value

func _panel(parent: Control, pos: Vector2, size: Vector2, color: Color, radius: int = 12) -> Panel:
	var panel := Panel.new()
	panel.position = pos
	panel.size = size
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.07, 0.08, 0.09, 0.9)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)
	var info := _panel(root, Vector2(16, 14), Vector2(520, 66), Color(0.035, 0.045, 0.055, 0.78), 9)
	status_label = Label.new()
	status_label.position = Vector2(14, 8)
	status_label.size = Vector2(490, 28)
	status_label.add_theme_font_size_override("font_size", 17)
	status_label.add_theme_color_override("font_color", Color(0.94, 0.94, 0.88))
	status_label.text = "NEXUS • ОСМОТР КВАРТИРЫ"
	info.add_child(status_label)
	tool_label = Label.new()
	tool_label.position = Vector2(14, 36)
	tool_label.size = Vector2(490, 22)
	tool_label.add_theme_font_size_override("font_size", 14)
	tool_label.add_theme_color_override("font_color", Color(0.77, 0.83, 0.86))
	tool_label.text = "Инструмент: Шпатель"
	info.add_child(tool_label)
	var pad := _panel(root, Vector2(24, -190), Vector2(166, 150), Color(0.08, 0.10, 0.12, 0.48), 84)
	pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	pad.position = Vector2(24, -190)
	move_pad = pad
	var center := ColorRect.new()
	center.color = Color(0.65, 0.69, 0.68, 0.28)
	center.position = Vector2(56, 56)
	center.size = Vector2(54, 38)
	pad.add_child(center)
	var look := Control.new()
	look.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	look.anchor_left = 0.48
	look.anchor_right = 1.0
	look.offset_top = 90
	look.offset_bottom = -100
	look.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(look)
	look_area = look
	action_button = _make_button("УДЕРЖИВАТЬ • РАБОТА", Vector2(-226, -112), Vector2(206, 76), 17)
	action_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	action_button.position = Vector2(-226, -112)
	action_button.button_down.connect(_on_work_down)
	action_button.button_up.connect(_on_work_up)
	root.add_child(action_button)
	hotbar = HBoxContainer.new()
	hotbar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hotbar.anchor_left = 0.5
	hotbar.anchor_right = 0.5
	hotbar.position = Vector2(-246, -84)
	hotbar.size = Vector2(492, 66)
	hotbar.add_theme_constant_override("separation", 4)
	root.add_child(hotbar)
	for i in range(ToolSystemScript.count()):
		var button := Button.new()
		button.custom_minimum_size = Vector2(58, 58)
		button.text = TOOL_ICONS[i] + "\n" + str(i + 1)
		button.add_theme_font_size_override("font_size", 16)
		button.add_theme_color_override("font_color", Color(0.95, 0.93, 0.84))
		_style_slot(button, i == 0)
		button.pressed.connect(_on_select_tool.bind(i))
		hotbar.add_child(button)
		tool_buttons.append(button)

func _style_slot(button: Button, selected: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.25, 0.30, 0.31, 0.92) if selected else Color(0.08, 0.10, 0.11, 0.88)
	style.border_color = Color(0.88, 0.76, 0.42) if selected else Color(0.42, 0.47, 0.48)
	style.set_border_width_all(3 if selected else 1)
	style.set_corner_radius_all(5)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)

func _make_button(caption: String, pos: Vector2, dimensions: Vector2, font_size: int) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = dimensions
	button.add_theme_font_size_override("font_size", font_size)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.47, 0.31, 0.12, 0.94)
	style.border_color = Color(0.12, 0.09, 0.05)
	style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("pressed", style)
	return button

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and move_pad and move_pad.get_global_rect().has_point(event.position):
			move_touch = event.index
			move_origin = event.position
		elif event.pressed and look_area and look_area.get_global_rect().has_point(event.position) and not action_button.get_global_rect().has_point(event.position) and not hotbar.get_global_rect().has_point(event.position):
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

func _on_work_down() -> void:
	if player:
		player.set_working(true)

func _on_work_up() -> void:
	if player:
		player.set_working(false)

func _on_select_tool(index: int) -> void:
	if player:
		player.select_tool(index)
	for i in range(tool_buttons.size()):
		_style_slot(tool_buttons[i], i == index)
	set_status("Инструмент выбран.", String(ToolSystemScript.get_tool(index).name))

func set_status(message: String, tool_name: String) -> void:
	if status_label:
		status_label.text = message
	if tool_label:
		tool_label.text = "Инструмент: " + tool_name
