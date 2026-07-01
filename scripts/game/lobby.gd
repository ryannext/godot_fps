class_name Lobby extends Control

@onready var _start_game_button: Button = %StartGameButton

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_start_game_button.pressed.connect(_on_start_game_pressed)

func _on_start_game_pressed() -> void:
	get_node("/root/GameFlow").show_loading()
