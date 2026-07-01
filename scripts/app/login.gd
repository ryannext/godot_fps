class_name LoginScreen extends Control

@onready var _enter_lobby_button: Button = %EnterLobbyButton

func _ready() -> void:
	_enter_lobby_button.pressed.connect(_on_enter_lobby_pressed)

func _on_enter_lobby_pressed() -> void:
	get_node("/root/GameFlow").show_lobby()
