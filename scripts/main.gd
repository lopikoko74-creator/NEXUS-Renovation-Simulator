extends Node3D

const PlayerControllerScript = preload("res://scripts/player_controller.gd")
const MobileHUDScript = preload("res://scripts/mobile_hud.gd")
const RoomBuilderScript = preload("res://scripts/room_builder.gd")

var player: PlayerController
var hud: MobileHUD

func _ready() -> void:
	_build_environment()
	var room := RoomBuilderScript.new()
	room.name = "Apartment"
	add_child(room)
	room.build(self)
	player = PlayerControllerScript.new()
	player.name = "Player"
	add_child(player)
	player.global_position = Vector3(0.0, 0.1, 2.4)
	hud = MobileHUDScript.new()
	hud.name = "MobileHUD"
	add_child(hud)
	hud.bind_player(player)
	player.set_hud(hud)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not OS.has_feature("mobile") else Input.MOUSE_MODE_VISIBLE

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.68, 0.72, 0.78)
	environment.ambient_light_energy = 0.65
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)
