extends Area2D
## Slice interactables, placeholder-drawn.
## kind: "key" | "door" | "save" | "whisper" | "thorn"

var kind := "whisper"
var whisper_text := ""
var _phase := 0.0
var _triggered := false
var _player_inside := false


func setup(p_kind: String, p_text: String = "") -> void:
	kind = p_kind
	whisper_text = p_text


func _ready() -> void:
	collision_layer = 32 # interactable
	collision_mask = 2 # player
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	match kind:
		"key":
			rect.size = Vector2(44, 44)
			# Runtime-spawned, so give MetSys a stable ID + map coords.
			set_meta(&"object_id", &"circle_of_lilith/surrendered_key")
			set_meta(&"object_coords", Vector3i(5, 0, 0))
			MetSys.register_storable_object_with_marker(self)
		"door":
			rect.size = Vector2(90, 170)
		"save":
			rect.size = Vector2(70, 110)
		"thorn":
			rect.size = Vector2(120, 36)
			collision_layer = 16 # hazard
		_:
			rect.size = Vector2(160, 300)
	shape.shape = rect
	add_child(shape)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	_phase += delta * 2.5
	if _player_inside and Input.is_action_just_pressed("interact"):
		var game := get_tree().get_first_node_in_group("game")
		if game:
			if kind == "door":
				game.call("try_chapel_door")
			elif kind == "save":
				game.call("save_at_point", global_position)
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_inside = true
	var game := get_tree().get_first_node_in_group("game")
	match kind:
		"key":
			MetSys.store_object(self)
			if game:
				game.call("give_surrendered_key")
			queue_free()
		"thorn":
			if body.has_method("take_damage"):
				body.take_damage(12, 1 if body.global_position.x > global_position.x else -1)
		"whisper":
			if not _triggered and game:
				_triggered = true
				game.call("show_whisper", whisper_text)
		"door", "save":
			if game:
				game.call("show_hint",
					"E — Open the chapel door" if kind == "door" else "E — Rest / save")


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_inside = false


func _draw() -> void:
	match kind:
		"key":
			var bob := sin(_phase) * 5.0
			draw_circle(Vector2(0, bob - 8), 11.0, Color(0, 0, 0, 0))
			draw_arc(Vector2(0, bob - 8), 11.0, 0, TAU, 24, Color(0.92, 0.78, 0.35), 4.0)
			draw_line(Vector2(0, bob + 2), Vector2(0, bob + 30), Color(0.92, 0.78, 0.35), 5.0)
			draw_line(Vector2(0, bob + 20), Vector2(12, bob + 20), Color(0.92, 0.78, 0.35), 4.0)
			draw_line(Vector2(0, bob + 30), Vector2(10, bob + 30), Color(0.92, 0.78, 0.35), 4.0)
			draw_circle(Vector2(0, bob), 30.0, Color(0.92, 0.78, 0.35, 0.10))
		"door":
			# Small white chapel, dimly lit, red-lit door.
			draw_rect(Rect2(-70, -150, 140, 150), Color(0.88, 0.86, 0.80))
			draw_colored_polygon(PackedVector2Array([
				Vector2(-82, -150), Vector2(82, -150), Vector2(0, -205)]),
				Color(0.16, 0.14, 0.20))
			draw_rect(Rect2(-8, -196, 16, 34), Color(0.88, 0.86, 0.80))
			draw_line(Vector2(0, -214), Vector2(0, -188), Color(0.92, 0.78, 0.35), 4.0)
			draw_line(Vector2(-10, -204), Vector2(10, -204), Color(0.92, 0.78, 0.35), 4.0)
			draw_rect(Rect2(-52, -118, 26, 40), Color(0.98, 0.80, 0.42, 0.9))
			draw_rect(Rect2(26, -118, 26, 40), Color(0.98, 0.80, 0.42, 0.9))
			draw_rect(Rect2(-24, -104, 48, 104), Color(0.42, 0.04, 0.08))
			draw_rect(Rect2(-24, -104, 48, 104), Color(0.85, 0.15, 0.22), false, 3.0)
			draw_circle(Vector2(14, -52), 4.0, Color(0.92, 0.78, 0.35))
		"save":
			var glow := 0.55 + sin(_phase) * 0.2
			draw_rect(Rect2(-22, -58, 44, 58), Color(0.20, 0.18, 0.26))
			draw_colored_polygon(PackedVector2Array([
				Vector2(-28, -58), Vector2(28, -58), Vector2(0, -92)]),
				Color(0.30, 0.08, 0.14))
			draw_circle(Vector2(0, -34), 10.0, Color(0.95, 0.55, 0.20, glow))
			draw_circle(Vector2(0, -34), 22.0, Color(0.95, 0.45, 0.15, glow * 0.25))
		"thorn":
			for i in range(7):
				var x := -54.0 + i * 18.0
				var h := 26.0 + fmod(float(i) * 13.0, 16.0)
				draw_colored_polygon(PackedVector2Array([
					Vector2(x - 8, 18), Vector2(x + 8, 18), Vector2(x + 3, 18 - h)]),
					Color(0.10, 0.16, 0.10))
				draw_circle(Vector2(x + 3, 18 - h), 2.5, Color(0.65, 0.08, 0.14))
		_:
			pass
