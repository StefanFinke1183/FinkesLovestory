extends Node
## Lädt alle datengetriebenen Inhalte (Dialoge, Chats, Hotspots, Quests, Hinweise, Items, Figuren).
## Inhalte werden nie in GDScript verdrahtet – Kapitel-Skripte referenzieren nur IDs.

const DATA_DIR := "res://data/"

var config: Dictionary = {}
var items: Dictionary = {}
var characters: Dictionary = {}
var chapters: Array = []
var scenes: Dictionary = {}          # scene_id -> entry
var quests: Dictionary = {}          # scene_id -> Array[objective]
var hints: Dictionary = {}           # objective_id -> Array[String]
var dialogues: Dictionary = {}       # dialogue_id -> {start, nodes, chapter}
var chat_messages: Dictionary = {}   # msg_id -> message
var chat_order: Array = []           # msg ids sortiert nach Zeit
var phone_views: Dictionary = {}
var interactions: Dictionary = {}    # scene_id -> {hotspot_id -> def}
var journal_entries: Dictionary = {}
var credits: Dictionary = {}
var load_errors: Array = []


func _ready() -> void:
	reload()


func reload() -> void:
	load_errors.clear()
	config = _load_json("config.json")
	items = _load_json("items.json").get("items", {})
	characters = _load_json("characters.json")
	var ch := _load_json("chapters.json")
	chapters = ch.get("chapters", [])
	scenes.clear()
	for s in ch.get("scenes", []):
		scenes[s["id"]] = s
	quests = _load_json("quests.json").get("scenes", {})
	hints = _load_json("hints.json").get("hints", {})
	journal_entries = _load_json("journal.json").get("entries", {})
	credits = _load_json("credits.json")

	dialogues.clear()
	for f in _list_json("dialogues"):
		var d := _load_json("dialogues/" + f)
		var chapter: String = d.get("chapter", "")
		for id in d.get("dialogues", {}):
			var dlg: Dictionary = d["dialogues"][id]
			dlg["chapter"] = chapter
			dlg["id"] = id
			if dialogues.has(id):
				load_errors.append("Doppelte Dialog-ID: %s" % id)
			dialogues[id] = dlg

	chat_messages.clear()
	chat_order.clear()
	var chat := _load_json("chats/chat_juli_2015.json")
	for m in chat.get("messages", []):
		chat_messages[m["id"]] = m
		chat_order.append(m["id"])
	chat_order.sort_custom(func(a, b): return str(chat_messages[a].get("sort", chat_messages[a]["timestamp"])) < str(chat_messages[b].get("sort", chat_messages[b]["timestamp"])))
	phone_views = _load_json("chats/phone_views.json").get("views", {})

	interactions.clear()
	for f in _list_json("interactions"):
		var d := _load_json("interactions/" + f)
		var sid: String = d.get("scene", f.get_basename())
		interactions[sid] = d.get("hotspots", {})


func _list_json(sub: String) -> Array:
	var out: Array = []
	var dir := DirAccess.open(DATA_DIR + sub)
	if dir == null:
		load_errors.append("Ordner fehlt: " + sub)
		return out
	for f in dir.get_files():
		# Im Export liegen JSON-Dateien unverändert vor; .remap tritt hier nicht auf.
		if f.ends_with(".json"):
			out.append(f)
	out.sort()
	return out


func _load_json(rel: String) -> Dictionary:
	var path := DATA_DIR + rel
	if not FileAccess.file_exists(path):
		load_errors.append("Datei fehlt: " + path)
		return {}
	var txt := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	var err := json.parse(txt)
	if err != OK:
		load_errors.append("JSON-Fehler in %s Zeile %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	if typeof(json.data) != TYPE_DICTIONARY:
		load_errors.append("JSON-Wurzel ist kein Objekt: " + path)
		return {}
	return json.data


# ---------- Lookups ----------

func item(id: String) -> Dictionary:
	return items.get(id, {"name": id, "desc": ""})


func item_name(id: String) -> String:
	return str(item(id).get("name", id))


func dialogue(id: String) -> Dictionary:
	return dialogues.get(id, {})


func chat(id: String) -> Dictionary:
	return chat_messages.get(id, {})


func hotspot_def(scene_id: String, hotspot_id: String) -> Dictionary:
	var sc: Dictionary = interactions.get(scene_id, {})
	return sc.get(hotspot_id, {})


func scene_entry(id: String) -> Dictionary:
	return scenes.get(id, {})


func objectives(scene_id: String) -> Array:
	return quests.get(scene_id, [])


func hint_list(objective_id: String) -> Dictionary:
	return hints.get(objective_id, {})


func character(id: String) -> Dictionary:
	return characters.get("characters", {}).get(id, {})


func speaker_color(speaker: String) -> Color:
	var c: Dictionary = character(speaker)
	return Color(str(c.get("ui_color", "#f6efe3")))


func speaker_display(speaker: String) -> String:
	var c: Dictionary = character(speaker)
	return str(c.get("display_name", speaker))
