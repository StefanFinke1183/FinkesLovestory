extends Node
## Zentraler, serialisierbarer Spielzustand: Flags, Inventar, Chatfortschritt, Tagebuch, Album.

signal state_changed
signal inventory_changed
signal selected_item_changed(item_id: String)
signal journal_added(entry_id: String)

var flags: Dictionary = {}
var inventory: Array = []
var selected_item: String = ""
var scene_id: String = ""
var chat_unlocked: Array = []
var journal: Array = []
var dialogue_log: Array = []
var hint_level: Dictionary = {}
var album: Dictionary = {}
var player_position: Variant = null
var playtime: float = 0.0
var counters: Dictionary = {}

const LOG_LIMIT := 200


func _process(delta: float) -> void:
	if scene_id != "" and not get_tree().paused:
		playtime += delta


func reset() -> void:
	flags.clear()
	inventory.clear()
	selected_item = ""
	scene_id = ""
	chat_unlocked.clear()
	journal.clear()
	dialogue_log.clear()
	hint_level.clear()
	album.clear()
	counters.clear()
	player_position = null
	playtime = 0.0
	inventory_changed.emit()
	state_changed.emit()


# ---------- Flags ----------

func set_flag(f: String, v: Variant = true) -> void:
	if flags.get(f) == v:
		return
	flags[f] = v
	state_changed.emit()


func clear_flag(f: String) -> void:
	if flags.erase(f):
		state_changed.emit()


func has_flag(f: String) -> bool:
	var v: Variant = flags.get(f, false)
	match typeof(v):
		TYPE_NIL:
			return false
		TYPE_BOOL:
			return v
		TYPE_INT, TYPE_FLOAT:
			return v != 0
		TYPE_STRING, TYPE_STRING_NAME:
			return str(v) != ""
	return true


func inc(counter: String, by: int = 1) -> int:
	counters[counter] = int(counters.get(counter, 0)) + by
	state_changed.emit()
	return counters[counter]


# ---------- Inventar ----------

func add_item(id: String) -> void:
	if id in inventory:
		return
	inventory.append(id)
	inventory_changed.emit()
	state_changed.emit()


func remove_item(id: String) -> void:
	if id in inventory:
		inventory.erase(id)
		if selected_item == id:
			select_item("")
		inventory_changed.emit()
		state_changed.emit()


func has_item(id: String) -> bool:
	return id in inventory


func select_item(id: String) -> void:
	selected_item = id
	selected_item_changed.emit(id)


# ---------- Chat / Tagebuch ----------

func unlock_chat(msg_id: String) -> void:
	if msg_id in chat_unlocked:
		return
	chat_unlocked.append(msg_id)
	state_changed.emit()


func add_journal(entry_id: String) -> void:
	if entry_id in journal:
		return
	journal.append(entry_id)
	journal_added.emit(entry_id)
	state_changed.emit()


func log_line(speaker: String, text: String, historical: bool) -> void:
	dialogue_log.append({"speaker": speaker, "text": text, "historical": historical})
	if dialogue_log.size() > LOG_LIMIT:
		dialogue_log.pop_front()


# ---------- Bedingungen ----------
## Grammatik: "flag", "!flag", "has:item", "!has:item", "dog:Rocky", "scene:id", "count:name>=n"

func check(conds: Variant) -> bool:
	if conds == null:
		return true
	if typeof(conds) == TYPE_STRING:
		return check_one(conds)
	for c in conds:
		if not check_one(str(c)):
			return false
	return true


func check_one(c: String) -> bool:
	c = c.strip_edges()
	if c == "":
		return true
	var negate := c.begins_with("!")
	if negate:
		c = c.substr(1)
	var result := false
	if c.begins_with("has:"):
		result = has_item(c.substr(4))
	elif c.begins_with("dog:"):
		result = first_meeting_dog() == c.substr(4)
	elif c.begins_with("scene:"):
		result = scene_id == c.substr(6)
	elif c.begins_with("count:"):
		var expr := c.substr(6)
		var parts := expr.split(">=")
		if parts.size() == 2:
			result = int(counters.get(parts[0], 0)) >= int(parts[1])
	else:
		result = has_flag(c)
	return not result if negate else result


func first_meeting_dog() -> String:
	return Settings.get_value("first_meeting_dog")


# ---------- Serialisierung ----------

func to_dict() -> Dictionary:
	var pos: Variant = null
	if player_position is Vector3:
		pos = [player_position.x, player_position.y, player_position.z]
	return {
		"version": 1,
		"flags": flags.duplicate(true),
		"inventory": inventory.duplicate(),
		"scene_id": scene_id,
		"chat_unlocked": chat_unlocked.duplicate(),
		"journal": journal.duplicate(),
		"dialogue_log": dialogue_log.duplicate(true),
		"hint_level": hint_level.duplicate(),
		"album": album.duplicate(),
		"counters": counters.duplicate(),
		"player_position": pos,
		"playtime": playtime,
	}


func from_dict(d: Dictionary) -> void:
	flags = d.get("flags", {}).duplicate(true)
	inventory = Array(d.get("inventory", [])).duplicate()
	scene_id = str(d.get("scene_id", ""))
	chat_unlocked = Array(d.get("chat_unlocked", [])).duplicate()
	journal = Array(d.get("journal", [])).duplicate()
	dialogue_log = Array(d.get("dialogue_log", [])).duplicate(true)
	hint_level = d.get("hint_level", {}).duplicate()
	album = d.get("album", {}).duplicate()
	counters = d.get("counters", {}).duplicate()
	var p: Variant = d.get("player_position")
	player_position = Vector3(p[0], p[1], p[2]) if p is Array and p.size() == 3 else null
	playtime = float(d.get("playtime", 0.0))
	selected_item = ""
	inventory_changed.emit()
	state_changed.emit()
