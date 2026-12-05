extends Node
## Startet tests/shot_runner.gd als dauerhaften Knoten (überlebt Szenenwechsel).

func _ready() -> void:
	var r := Node.new()
	r.set_script(load("res://tests/shot_runner.gd"))
	r.name = "ShotRunner"
	get_tree().root.add_child.call_deferred(r)
	await get_tree().process_frame
	await get_tree().process_frame
	r.run(OS.get_cmdline_user_args())
