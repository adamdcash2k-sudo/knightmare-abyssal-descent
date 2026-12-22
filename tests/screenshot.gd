extends Node
## Visual check: renders title + gameplay and saves PNGs to docs/.
## Run windowed (or under Xvfb):
##   godot --path . res://tests/screenshot.tscn


func _ready() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	add_child(game)
	for i in range(20):
		await get_tree().process_frame
	_save("res://docs/screenshot-title.png")
	game.call("start_new_game")
	for i in range(30):
		await get_tree().physics_frame
	var player: Node2D = game.get_node("Player")
	player.position = Vector2(620, 430)
	for i in range(30):
		await get_tree().physics_frame
	_save("res://docs/screenshot-circle-of-lilith.png")
	print("KNIGHTMARE_SCREENSHOTS_DONE")
	get_tree().quit(0)


func _save(path: String) -> void:
	var image := get_viewport().get_texture().get_image()
	var err := image.save_png(path)
	print("saved ", path, " err=", err)
