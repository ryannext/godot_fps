extends Node

const STARTUP_SCENE: String = "res://scenes/app/startup.tscn"
const LOGIN_SCENE: String = "res://scenes/app/login.tscn"
const LOBBY_SCENE: String = "res://scenes/game/lobby.tscn"
const LOADING_SCENE: String = "res://scenes/app/loading.tscn"
const GAME_SCENE: String = "res://stages/game.tscn"
const RESULT_SCENE: String = "res://scenes/game/result.tscn"

var next_scene_after_loading: String = GAME_SCENE

func show_startup() -> void:
	_change_scene(STARTUP_SCENE)

func show_login() -> void:
	_change_scene(LOGIN_SCENE)

func show_lobby() -> void:
	_change_scene(LOBBY_SCENE)

func show_loading(next_scene: String = GAME_SCENE) -> void:
	next_scene_after_loading = next_scene
	_change_scene(LOADING_SCENE)

func show_game() -> void:
	_change_scene(GAME_SCENE)

func show_result() -> void:
	_change_scene(RESULT_SCENE)

func _change_scene(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)
