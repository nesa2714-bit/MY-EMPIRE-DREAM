extends Node

const SAVE_PATH := "user://my_empire_save.json"

func save_game(player_data: Dictionary = {}) -> bool:
	var save_data := {
		"player": player_data,
		"chapter": 1,
		"location": "Jiol Village",
		"money": 0,
		"game_mode": "story"
	}

	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not create save file.")
		return false

	file.store_string(JSON.stringify(save_data))
	file.close()
	return true


func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}

	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}

	var content = file.get_as_text()
	file.close()

	var result = JSON.parse_string(content)
	if result is Dictionary:
		return result

	return {}


func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(SAVE_PATH)
		)
