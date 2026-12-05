extends Node
## Lädt alle Skripte und Shader des Projekts und meldet Parse-/Kompilierfehler (Headless-Check).

func _ready() -> void:
	var failed := 0
	var files: Array = []
	_collect("res://scripts", files)
	_collect("res://tests", files)
	_collect("res://shaders", files)
	for f in files:
		var r = load(f)
		if r == null:
			failed += 1
			printerr("FEHLER: ", f)
		elif r is GDScript and not (r as GDScript).can_instantiate():
			failed += 1
			printerr("NICHT INSTANZIIERBAR: ", f)
	print("Geprüft: %d Dateien, Fehler: %d" % [files.size(), failed])
	get_tree().quit(1 if failed > 0 else 0)


func _collect(dir: String, out: Array) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	for sub in d.get_directories():
		_collect(dir + "/" + sub, out)
	for f in d.get_files():
		if f.ends_with(".gd") or f.ends_with(".gdshader"):
			out.append(dir + "/" + f)
