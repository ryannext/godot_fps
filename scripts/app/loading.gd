class_name LoadingScreen extends Control

@export var auto_advance_delay: float = 0.6

func _ready() -> void:
	await get_tree().create_timer(auto_advance_delay).timeout
	get_node("/root/GameFlow").show_game()
