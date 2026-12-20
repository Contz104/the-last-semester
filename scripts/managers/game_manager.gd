extends Node

## Global GameManager foundation for The Last Semester.
## Tracks high-level game state (menu, playing, paused) and coordinates session lifecycle.

signal state_changed(new_state: GameState)
signal pause_toggled(is_paused: bool)

enum GameState {
	BOOT,
	MAIN_MENU,
	PLAYING,
	PAUSED,
	ENDING,
}

const GAME_TITLE := "The Last Semester"
const STUDIO_NAME := "Starless Studio"
const GAME_VERSION := "0.1.0"

var current_state: GameState = GameState.BOOT

func _ready() -> void:
	set_state(GameState.MAIN_MENU)

func set_state(new_state: GameState) -> void:
	if current_state == new_state:
		return
	current_state = new_state
	state_changed.emit(current_state)

func set_paused(paused: bool) -> void:
	if paused and current_state == GameState.PLAYING:
		set_state(GameState.PAUSED)
		pause_toggled.emit(true)
	elif not paused and current_state == GameState.PAUSED:
		set_state(GameState.PLAYING)
		pause_toggled.emit(false)

func is_in_gameplay() -> bool:
	return current_state == GameState.PLAYING or current_state == GameState.PAUSED
