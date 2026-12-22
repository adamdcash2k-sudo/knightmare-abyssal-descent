extends Node
## Headless smoke test. Run:
##   godot --headless --path . res://tests/headless_test.tscn
## Prints KNIGHTMARE_TEST_PASS and exits 0, or FAIL lines and exits 1.

var failures: Array[String] = []


func check(condition: bool, label: String) -> void:
	if condition:
		print("ok - ", label)
	else:
		failures.append(label)
		printerr("FAIL - ", label)


func _ready() -> void:
	# MetSys map data loaded with our 7 cells.
	check(MetSys.map_data.cells.size() == 7,
		"MetSys MapData has 7 cells (got %d)" % MetSys.map_data.cells.size())
	check(MetSys.settings.in_game_cell_size == Vector2(960, 540),
		"MetSys cell size 960x540")

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	check(main_scene != null, "main scene loads")
	var game = main_scene.instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().physics_frame

	game.call("start_new_game")
	# load_room is async; give it frames to settle.
	for i in range(10):
		await get_tree().physics_frame

	var player: Node2D = game.get_node("Player")
	check(game.get("started"), "game started")
	check(game.get("map") != null, "first room loaded via MetSysGame.load_room")
	if game.get("map"):
		check(game.map.scene_file_path.ends_with("room_01_edge_of_wood.tscn"),
			"starting room is Edge of Wood (%s)" % game.map.scene_file_path)
	check(MetSys.get_current_room_instance() != null, "MetSys current room instance set")

	# Player physics: falls and lands on ground.
	player.position = Vector2(300, 300)
	for i in range(60):
		await get_tree().physics_frame
	check(player.is_on_floor(), "player lands on ground")
	var health_before: int = player.health
	player.call("take_damage", 10, 1)
	check(player.health == health_before - 10, "player takes damage")

	# Room transition: walk/teleport across the passage into room 2.
	player.position = Vector2(1930, 430)
	for i in range(20):
		await get_tree().physics_frame
		await get_tree().process_frame
	check(game.map != null and game.map.scene_file_path.ends_with("room_02_tunnel.tscn"),
		"MetSys room transition to Tunnel (%s)" % (game.map.scene_file_path if game.map else "none"))
	var witch_found := false
	for child in game.map.get_children():
		if child.is_in_group("enemy") and child.get("kind") == "witch":
			witch_found = true
			child.call("take_damage", 999, 1)
	check(witch_found, "witch enemy present in Tunnel")

	# Key + door flow.
	game.call("give_surrendered_key")
	check(game.get("has_surrendered_key"), "Surrendered Key granted")
	game.call("try_chapel_door")
	check(game.get("completed_slice"), "chapel door completes slice with key")
	check(FileAccess.file_exists("user://knightmare_descent_save.sav"),
		"save file written via MetSys SaveManager")

	# Each room scene loads standalone.
	for path in [
		"res://rooms/room_01_edge_of_wood.tscn",
		"res://rooms/room_02_tunnel.tscn",
		"res://rooms/room_03_lurk_and_key.tscn",
		"res://rooms/room_04_chapel_approach.tscn",
	]:
		var scene: PackedScene = load(path)
		check(scene != null, "room loads: " + path)
		if scene:
			var instance = scene.instantiate()
			add_child(instance)
			await get_tree().process_frame
			instance.queue_free()
			await get_tree().process_frame

	if failures.is_empty():
		print("KNIGHTMARE_TEST_PASS")
		get_tree().quit(0)
	else:
		printerr("KNIGHTMARE_TEST_FAIL: ", failures)
		get_tree().quit(1)
