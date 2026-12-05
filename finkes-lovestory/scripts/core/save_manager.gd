extends Node
## Speichern/Laden als JSON in user://saves. Slot 0 = automatischer Checkpoint.

const DIR := "user://saves/"
const SLOTS := 3


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)


func slot_path(slot: int) -> String:
	return DIR + ("autosave.json" if slot == 0 else "slot_%d.json" % slot)


func _capture() -> Dictionary:
	if Story.controller and Story.controller.has_method("player_position"):
		GameState.player_position = Story.controller.player_position()
	var e: Dictionary = Data.scene_entry(GameState.scene_id)
	return {
		"meta": {
			"scene_id": GameState.scene_id,
			"title": str(e.get("title", GameState.scene_id)),
			"chapter": str(e.get("chapter", "")),
			"saved_at": Time.get_datetime_string_from_system(false, true),
			"playtime": GameState.playtime,
		},
		"state": GameState.to_dict(),
	}


func save(slot: int) -> bool:
	if GameState.scene_id == "":
		return false
	var f := FileAccess.open(slot_path(slot), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(_capture(), "\t"))
	f.close()
	return true


func autosave() -> void:
	if save(0) and not Story.fast_mode:
		UI.toast("Checkpoint gespeichert")


func read_slot(slot: int) -> Dictionary:
	var p := slot_path(slot)
	if not FileAccess.file_exists(p):
		return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(p)) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return {}
	return j.data


func has_any_save() -> bool:
	return latest_slot() >= 0


func latest_slot() -> int:
	var best := -1
	var best_time := ""
	for s in range(0, SLOTS + 1):
		var d := read_slot(s)
		if d.is_empty():
			continue
		var t := str(d.get("meta", {}).get("saved_at", ""))
		if best == -1 or t > best_time:
			best = s
			best_time = t
	return best


func load_slot(slot: int) -> bool:
	var d := read_slot(slot)
	if d.is_empty():
		return false
	GameState.from_dict(d.get("state", {}))
	var sid := str(d.get("meta", {}).get("scene_id", GameState.scene_id))
	if Data.scene_entry(sid).is_empty():
		return false
	get_tree().paused = false
	SceneFlow.goto(sid, true)
	return true


func delete_slot(slot: int) -> void:
	var p := slot_path(slot)
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(p)
