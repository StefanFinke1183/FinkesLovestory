extends Node
## Szenenwechsel mit Überblendung, Kapitel-Presets für die Kapitelauswahl.

signal scene_changing(scene_id: String)

var current_scene_id := ""
var restoring := false        # true, wenn aus Spielstand geladen wird
var _changing := false


func entry() -> Dictionary:
	return Data.scene_entry(current_scene_id)


func goto(scene_id: String, from_save: bool = false) -> void:
	var e: Dictionary = Data.scene_entry(scene_id)
	if e.is_empty():
		push_error("Unbekannte Szene: " + scene_id)
		return
	if _changing:
		return
	_changing = true
	scene_changing.emit(scene_id)
	if not Story.fast_mode:
		await UI.fade_out(0.8)
	Story.reset_runtime()
	UI.close_all_overlays()
	current_scene_id = scene_id
	restoring = from_save
	GameState.scene_id = scene_id
	if not from_save:
		GameState.player_position = null
	get_tree().change_scene_to_file(str(e["path"]))
	_changing = false


func goto_menu() -> void:
	if not Story.fast_mode:
		await UI.fade_out(0.6)
	Story.reset_runtime()
	UI.close_all_overlays()
	current_scene_id = ""
	GameState.scene_id = ""
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func new_game() -> void:
	GameState.reset()
	goto(str(Data.chapters[0]["first_scene"]))


## Kapitelauswahl: setzt einen sinnvollen Vorzustand (Inventar, Flags, Chatfortschritt).
func start_chapter(chapter_id: String) -> void:
	GameState.reset()
	for c in Data.chapters:
		if c["id"] == chapter_id:
			var preset: Dictionary = c.get("preset", {})
			for f in preset.get("flags", []):
				GameState.set_flag(f)
			for i in preset.get("items", []):
				GameState.add_item(i)
			for m in preset.get("chat", []):
				GameState.unlock_chat(m)
			for j in preset.get("journal", []):
				GameState.add_journal(j)
			goto(str(c["first_scene"]))
			return


func is_changing() -> bool:
	return _changing
