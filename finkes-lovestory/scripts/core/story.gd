extends Node
## Story-Engine: führt datengetriebene Dialoge, Hotspot-Regeln und Effekte aus.
##
## Effekt-Grammatik (Strings):
##   set:flag  clear:flag  add_item:id  remove_item:id  dialogue:id  phone:view  map:mode  album
##   journal:id  unlock_chat:id  emotion:Actor|emo  gesture:Actor|name  look:Actor|Target
##   cam:cue  cam_release  call:method  sfx:name  music:name  music_stop  ambience:a,b
##   wait:sec  autosave  goto:scene  title:Text|Untertitel  toast:Text  inc:counter  snapshot:name
## Zeilen (Dictionaries) mit speaker/text/emotion/gesture/camera_cue/is_historical_quote werden gesprochen.

signal line_requested(line: Dictionary)
signal line_closed
signal choices_requested(options: Array)
signal busy_changed(busy: bool)
signal objective_changed
signal hint_shown(text: String, tier: int)
signal _advanced
signal _picked(index: int)

var controller: Node = null        # aktueller ChapterBase
var fast_mode := false             # Tests: keine Wartezeiten, Auto-Auswahl
var forced_choices: Array = []     # Tests: vorgegebene Auswahl (Index oder Textfragment)
var choice_log: Array = []
var _busy_count := 0
var _waiting_line := false
var _waiting_choice := false
var _last_objective := ""


func _ready() -> void:
	GameState.state_changed.connect(_on_state_changed)


func is_busy() -> bool:
	return _busy_count > 0


func push_busy() -> void:
	_busy_count += 1
	if _busy_count == 1:
		busy_changed.emit(true)


func pop_busy() -> void:
	_busy_count = maxi(0, _busy_count - 1)
	if _busy_count == 0:
		busy_changed.emit(false)


func reset_runtime() -> void:
	_busy_count = 0
	_waiting_line = false
	_waiting_choice = false
	busy_changed.emit(false)


func player_id() -> String:
	if controller and controller.get("player_id"):
		return controller.player_id
	return "Stefan"


# ---------- Zeilen & Auswahl ----------

func say(line: Dictionary) -> void:
	var l := line.duplicate()
	var sp := str(l.get("speaker", "@player"))
	if sp == "@player":
		sp = player_id()
	l["speaker"] = sp
	var text := str(l.get("text", ""))
	if text.contains("{dog}"):
		text = text.replace("{dog}", GameState.first_meeting_dog())
	l["text"] = text
	GameState.log_line(sp, text, bool(l.get("is_historical_quote", false)))
	if controller and controller.has_method("on_line_start"):
		controller.on_line_start(l)
	if fast_mode:
		if controller and controller.has_method("on_line_end"):
			controller.on_line_end(l)
		return
	_waiting_line = true
	line_requested.emit(l)
	await _advanced
	_waiting_line = false
	line_closed.emit()
	if controller and controller.has_method("on_line_end"):
		controller.on_line_end(l)


func advance() -> void:
	if _waiting_line:
		_advanced.emit()


func choose(options: Array) -> int:
	## options: Array[String] – gibt den Index zurück
	if options.is_empty():
		return -1
	if fast_mode:
		var idx := 0
		if not forced_choices.is_empty():
			var want: Variant = forced_choices.pop_front()
			if typeof(want) == TYPE_INT or typeof(want) == TYPE_FLOAT:
				idx = clampi(int(want), 0, options.size() - 1)
			else:
				for i in options.size():
					if str(options[i]).findn(str(want)) >= 0:
						idx = i
						break
		choice_log.append(options[idx])
		return idx
	_waiting_choice = true
	choices_requested.emit(options)
	var picked: int = await _picked
	_waiting_choice = false
	choice_log.append(options[picked])
	return picked


func pick(index: int) -> void:
	if _waiting_choice:
		_picked.emit(index)


func wait(sec: float) -> void:
	if fast_mode or sec <= 0.0:
		return
	await get_tree().create_timer(sec).timeout


# ---------- Dialoge ----------

func run_dialogue(id: String) -> void:
	var d: Dictionary = Data.dialogue(id)
	if d.is_empty():
		push_warning("Dialog fehlt: " + id)
		return
	push_busy()
	var nodes: Dictionary = d.get("nodes", {})
	var node_id: String = str(d.get("start", ""))
	var guard := 0
	while node_id != "" and guard < 500:
		guard += 1
		if not nodes.has(node_id):
			push_warning("Dialogknoten fehlt: %s/%s" % [id, node_id])
			break
		var node: Dictionary = nodes[node_id]
		if node.has("conditions") and not GameState.check(node["conditions"]):
			node_id = str(node.get("else", ""))
			continue
		if node.has("branch"):
			var nxt := str(node.get("next", ""))
			for b in node["branch"]:
				if GameState.check(b.get("if", [])):
					nxt = str(b.get("next", ""))
					break
			node_id = nxt
			continue
		if node.has("text"):
			var l: Dictionary = node.duplicate()
			l["id"] = id + "/" + node_id
			if not l.has("chapter"):
				l["chapter"] = d.get("chapter", "")
			await say(l)
		if node.has("effects"):
			await run_effects(node["effects"])
		if node.has("choices"):
			var avail: Array = []
			for i in node["choices"].size():
				var c: Dictionary = node["choices"][i]
				var once_flag := "_chose:%s:%s:%d" % [id, node_id, i]
				if c.get("once", false) and GameState.has_flag(once_flag):
					continue
				if not GameState.check(c.get("conditions", [])):
					continue
				avail.append({"c": c, "flag": once_flag})
			if avail.is_empty():
				node_id = str(node.get("next", ""))
				continue
			var labels: Array = []
			for a in avail:
				labels.append(str(a["c"]["text"]))
			var idx := await choose(labels)
			var chosen: Dictionary = avail[idx]["c"]
			GameState.set_flag(avail[idx]["flag"])
			if chosen.has("effects"):
				await run_effects(chosen["effects"])
			node_id = str(chosen.get("next", ""))
		else:
			node_id = str(node.get("next", ""))
	pop_busy()


# ---------- Hotspot-Interaktionen ----------

func run_interaction(scene_id: String, hotspot_id: String, verb: String, item_id: String = "") -> void:
	var def: Dictionary = Data.hotspot_def(scene_id, hotspot_id)
	push_busy()
	var rules: Variant = null
	if verb == "look":
		rules = def.get("look")
	elif verb == "item":
		var items: Dictionary = def.get("items", {})
		rules = items.get(item_id, def.get("item_default"))
		if rules == null:
			rules = [{"do": [{"speaker": "@player", "text": _default_item_text(item_id, def)}]}]
	else:
		rules = def.get("use")
		if rules == null:
			rules = def.get("look")
	if rules == null:
		rules = [{"do": [{"speaker": "@player", "text": "Nichts Besonderes."}]}]
	if typeof(rules) == TYPE_STRING:
		rules = [{"do": [{"speaker": "@player", "text": rules}]}]
	for r in rules:
		var once_flag := "_rule:%s:%s:%s:%s" % [scene_id, hotspot_id, verb, str(rules.find(r))]
		if r.get("once", false) and GameState.has_flag(once_flag):
			continue
		if GameState.check(r.get("if", [])):
			if r.get("once", false):
				GameState.set_flag(once_flag)
			await run_effects(r.get("do", []))
			break
	pop_busy()


func _default_item_text(item_id: String, def: Dictionary) -> String:
	var lines := [
		"%s und %s? Das ergibt keinen Sinn.",
		"Ich glaube nicht, dass %s hier hilft – auch nicht bei %s.",
		"Hm. %s an %s? Lieber nicht.",
	]
	var t: String = lines[randi() % lines.size()]
	return t % [Data.item_name(item_id), str(def.get("label", "das hier"))]


# ---------- Effekte ----------

func run_effects(list: Variant) -> void:
	if list == null:
		return
	if typeof(list) != TYPE_ARRAY:
		list = [list]
	push_busy()
	for e in list:
		if typeof(e) == TYPE_DICTIONARY:
			if e.has("if") and not GameState.check(e["if"]):
				continue
			if e.has("text"):
				await say(e)
			elif e.has("effects"):
				await run_effects(e["effects"])
			continue
		await _effect(str(e))
	pop_busy()


func _effect(e: String) -> void:
	var cmd := e
	var arg := ""
	var p := e.find(":")
	if p >= 0:
		cmd = e.substr(0, p)
		arg = e.substr(p + 1)
	match cmd:
		"set":
			GameState.set_flag(arg)
		"clear":
			GameState.clear_flag(arg)
		"inc":
			GameState.inc(arg)
		"add_item":
			GameState.add_item(arg)
			Audio.play_sfx("pickup")
			UI.toast("Neu im Inventar: %s" % Data.item_name(arg))
		"remove_item":
			GameState.remove_item(arg)
		"dialogue":
			await run_dialogue(arg)
		"phone":
			await UI.open_phone(arg)
		"map":
			await UI.open_map(arg)
		"album":
			await UI.open_album()
		"journal":
			GameState.add_journal(arg)
			UI.toast("Tagebuch: %s" % str(Data.journal_entries.get(arg, {}).get("title", arg)))
		"unlock_chat":
			GameState.unlock_chat(arg)
		"emotion", "gesture", "look", "pose":
			var parts := arg.split("|")
			if controller and parts.size() >= 2 and controller.has_method("actor_cue"):
				controller.actor_cue(parts[0], cmd, parts[1])
		"cam":
			if controller and controller.has_method("camera_cue"):
				controller.camera_cue(arg)
		"cam_release":
			if controller and controller.has_method("camera_release"):
				controller.camera_release()
		"call":
			if controller and controller.has_method(arg):
				await controller.call(arg)
			else:
				push_warning("Controller-Methode fehlt: " + arg)
		"sfx":
			Audio.play_sfx(arg)
		"music":
			Audio.play_music(arg)
		"music_stop":
			Audio.stop_music()
		"ambience":
			Audio.set_ambience(Array(arg.split(",", false)))
		"wait":
			await wait(float(arg))
		"autosave":
			SaveManager.autosave()
		"goto":
			SceneFlow.goto(arg)
		"title":
			var parts := arg.split("|")
			await UI.title_card(parts[0], parts[1] if parts.size() > 1 else "")
		"toast":
			UI.toast(arg)
		"snapshot":
			UI.snapshot(arg)
		"album_solve":
			for s in AlbumUI.SLOTS:
				GameState.add_item(s["item"])
				GameState.album[s["id"]] = s["item"]
			GameState.set_flag("ch4_album_done")
			UI.toast("Das Album wurde für dich einsortiert.")
		"fullscreen_text":
			var parts := arg.split("|")
			await UI.fullscreen_text(parts[0], parts[1] if parts.size() > 1 else "")
		"time_overlay":
			await UI.time_overlay(arg)
		"hide", "show":
			if controller and controller.has_method("refresh_hotspots"):
				controller.refresh_hotspots()
		_:
			push_warning("Unbekannter Effekt: " + e)


# ---------- Ziele & Hinweise ----------

func current_objective() -> Dictionary:
	for o in Data.objectives(GameState.scene_id):
		if GameState.check(o.get("if", [])) and not GameState.check(o.get("done", "__never__")):
			return o
	return {}


func _on_state_changed() -> void:
	var o := current_objective()
	var oid := str(o.get("id", ""))
	if oid != _last_objective:
		_last_objective = oid
		objective_changed.emit()


func request_hint() -> void:
	var o := current_objective()
	if o.is_empty():
		hint_shown.emit("Gerade gibt es nichts zu lösen – genieß den Moment.", 0)
		return
	var oid := str(o["id"])
	var h: Dictionary = Data.hint_list(oid)
	var tiers: Array = h.get("tiers", [])
	if tiers.is_empty():
		hint_shown.emit(str(o.get("text", "")), 0)
		return
	var lvl := int(GameState.hint_level.get(oid, 0))
	var tier := mini(lvl, tiers.size() - 1)
	GameState.hint_level[oid] = lvl + 1
	hint_shown.emit(str(tiers[tier]), tier + 1)
	var auto_after := int(h.get("auto_solve_after", 0))
	if auto_after > 0 and lvl + 1 >= auto_after and h.has("auto_effects"):
		await get_tree().create_timer(0.1).timeout
		await run_effects(h["auto_effects"])
