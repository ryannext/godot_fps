class_name ResultScreen extends Control

@onready var _lobby_button: Button = %LobbyButton
@onready var _play_again_button: Button = %PlayAgainButton

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_lobby_button.pressed.connect(_on_lobby_pressed)
	_play_again_button.pressed.connect(_on_play_again_pressed)

func _on_lobby_pressed() -> void:
	get_node("/root/GameFlow").show_lobby()

func _on_play_again_pressed() -> void:
	get_node("/root/GameFlow").show_loading()
