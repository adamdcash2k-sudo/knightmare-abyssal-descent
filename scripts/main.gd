extends "res://addons/MetroidvaniaSystem/Template/Scripts/MetSysGame.gd"
## Knightmare: Abyssal Descent — main game node.
## MetSys handles map/rooms/save scaffolding; this script owns title, HUD,
## whisper text, key/door state, and save/load values.

const SaveManager := preload("res://addons/MetroidvaniaSystem/Template/Scripts/SaveManager.gd")
const MinimapScene := preload("res://addons/MetroidvaniaSystem/Template/Nodes/Minimap.tscn")
const FIRST_ROOM := "res://rooms/room_01_edge_of_wood.tscn"
const SAVE_PATH := "user://knightmare_descent_save.sav"

var has_surrendered_key := false
var completed_slice := false
var started := false
var respawn_room := FIRST_ROOM
var respawn_position := Vector2(140, 430)

var _player: CharacterBody2D
var _hud: CanvasLayer
var _health_label: Label
var _health_bar_bg: ColorRect
var _health_bar: ColorRect
var _minimap: Control
var _key_label: Label
var _whisper_label: Label
var _hint_label: Label
var _overlay: PanelContainer
var _overlay_title: Label
var _overlay_body: Label
var _map_panel: PanelContainer
var _whisper_timer := 0.0
var _hint_timer := 0.0


func _ready() -> void:
	add_to_group("game")
	_player = $Player
	_player.z_index = 10
	_build_ui()
	MetSys.reset_state()
	MetSys.set_save_data()
	set_player(_player)
	add_module("RoomTransitions.gd")
	room_loaded.connect(_on_room_loaded)
	_player.health_changed.connect(_on_health_changed)
	_player.died.connect(_on_player_died)
	_on_health_changed(_player.health, _player.max_health)
	_health_label.visible = false
	_health_bar_bg.visible = false
	_health_bar.visible = false
	_key_label.visible = false
	_minimap.visible = false
	_show_title()


func _process(delta: float) -> void:
	if _whisper_timer > 0.0:
		_whisper_timer -= delta
		if _whisper_timer <= 0.0:
			_whisper_label.text = ""
	if _hint_timer > 0.0:
		_hint_timer -= delta
		if _hint_timer <= 0.0:
			_hint_label.text = ""


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and started and not _overlay.visible:
		_toggle_map()
		return
	if event.is_action_pressed("map") and started and not _overlay.visible:
		_toggle_map()
		return
	if _map_panel.visible and (event.is_action_pressed("pause") or event.is_action_pressed("map")):
		_toggle_map()
		return
	if not started:
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("attack"):
			start_new_game()
		elif event is InputEventKey and event.pressed and event.keycode == KEY_C:
			if FileAccess.file_exists(SAVE_PATH):
				continue_game()
	elif _overlay.visible and event.is_action_pressed("ui_accept"):
		_overlay.visible = false
		_player.controls_enabled = true
		if _player.dead:
			_respawn()


# --- Game flow -------------------------------------------------------------

func start_new_game() -> void:
	has_surrendered_key = false
	completed_slice = false
	respawn_room = FIRST_ROOM
	respawn_position = Vector2(140, 430)
	MetSys.reset_state()
	MetSys.set_save_data()
	_player.heal_full()
	_begin(FIRST_ROOM, respawn_position)


func continue_game() -> void:
	var manager := SaveManager.new()
	manager.load_from_text(SAVE_PATH)
	has_surrendered_key = bool(manager.get_value("has_surrendered_key", false))
	completed_slice = bool(manager.get_value("completed_slice", false))
	respawn_room = str(manager.get_value("respawn_room", FIRST_ROOM))
	var pos: Variant = manager.get_value("respawn_position", respawn_position)
	if pos is Vector2:
		respawn_position = pos
	_player.health = int(manager.get_value("health", _player.max_health))
	_player.dead = false
	_player.health_changed.emit(_player.health, _player.max_health)
	var room_path := str(manager.get_value("current_room_path", respawn_room))
	var player_pos: Variant = manager.get_value("player_position", respawn_position)
	_begin(room_path, player_pos if player_pos is Vector2 else respawn_position)
	show_hint("Save loaded.")


func _begin(room_path: String, player_position: Vector2) -> void:
	started = true
	_overlay.visible = false
	_health_label.visible = true
	_health_bar_bg.visible = true
	_health_bar.visible = true
	_key_label.visible = true
	_minimap.visible = true
	_player.position = player_position
	_player.velocity = Vector2.ZERO
	_player.controls_enabled = true
	_update_key_label()
	await load_room(room_path)
	MetSys.room_changed.emit(room_path)
	_player.position = player_position
	if MetSys.last_player_position.x == Vector2i.MAX.x:
		MetSys.set_player_position(_player.position)


func _on_room_loaded() -> void:
	var instance := MetSys.get_current_room_instance()
	if instance:
		instance.adjust_camera_limits(_player.get_node("Camera2D"))
	MetSys.set_player_position(_player.position)


func _respawn() -> void:
	_player.heal_full()
	_player.position = respawn_position
	_player.velocity = Vector2.ZERO
	_player.controls_enabled = true
	await load_room(respawn_room)
	MetSys.room_changed.emit(respawn_room)
	_player.position = respawn_position


func _on_player_died() -> void:
	_player.controls_enabled = false
	_show_overlay("The wood keeps what it catches.",
		"Love died at the gate of this place, and none would bury it.\n\nEnter — rise at the last save point")


# --- Slice events ----------------------------------------------------------

func show_whisper(text: String) -> void:
	_whisper_label.text = "“" + text + "”"
	_whisper_timer = 6.5


func show_hint(text: String) -> void:
	_hint_label.text = text
	_hint_timer = 3.5


func give_surrendered_key() -> void:
	has_surrendered_key = true
	_update_key_label()
	show_whisper("Do not quicken your step. The hurried here are those still hoping to arrive.")
	show_hint("Surrendered Key taken.")


func try_chapel_door() -> void:
	if not has_surrendered_key:
		show_whisper("Here no god keeps watch. No altar smokes. No name is prayed.")
		show_hint("Locked. The Surrendered Key is somewhere in the wood.")
		return
	completed_slice = true
	_player.controls_enabled = false
	save_game()
	_show_overlay("K.I.S.A. Beyond",
		"What you hear next is not the wood. Come.\n\n"
		+ "Circle of Lilith crossed. The chapel interior is the next build.\n\n"
		+ "Enter — keep walking the wood")


func save_at_point(point_position: Vector2) -> void:
	respawn_room = _current_room_path()
	respawn_position = point_position + Vector2(0, -10)
	_player.heal_full()
	save_game()
	show_hint("Rested. Saved.")


func save_game() -> void:
	var manager := SaveManager.new()
	manager.store_game(self)
	manager.set_value("has_surrendered_key", has_surrendered_key)
	manager.set_value("completed_slice", completed_slice)
	manager.set_value("health", _player.health)
	manager.set_value("current_room_path", _current_room_path())
	manager.set_value("player_position", _player.position)
	manager.set_value("respawn_room", respawn_room)
	manager.set_value("respawn_position", respawn_position)
	manager.save_as_text(SAVE_PATH)


func _current_room_path() -> String:
	if map and not map.scene_file_path.is_empty():
		return map.scene_file_path
	return respawn_room


func _get_save_data() -> Dictionary:
	return {}


# --- UI --------------------------------------------------------------------

func _on_health_changed(current: int, maximum: int) -> void:
	if _health_label:
		_health_label.text = "MOURNINGSTAR  %d/%d" % [current, maximum]
	if _health_bar:
		_health_bar.size.x = 180.0 * clampf(float(current) / float(maximum), 0.0, 1.0)


func _update_key_label() -> void:
	_key_label.text = "⚷ Surrendered Key" if has_surrendered_key else ""


func _toggle_map() -> void:
	_map_panel.visible = not _map_panel.visible
	get_tree().paused = _map_panel.visible


func _show_title() -> void:
	var continue_line := "\nC — Continue" if FileAccess.file_exists(SAVE_PATH) else ""
	_show_overlay("KNIGHTMARE\nAbyssal Descent",
		"Circle of Lilith — the second circle\n\n"
		+ "Enter / J — Begin" + continue_line + "\n\n"
		+ "A/D or ←/→ move · Space/W jump · S crouch · J/X attack (Lilith)\n"
		+ "E interact · M/Tab map · Esc/P pause-map")


func _show_overlay(title: String, body: String) -> void:
	_overlay_title.text = title
	_overlay_body.text = body
	_overlay.visible = true


func _build_ui() -> void:
	_hud = CanvasLayer.new()
	_hud.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_hud)

	_health_label = _make_label(Vector2(18, 8), 20, Color(0.92, 0.88, 0.82))
	_hud.add_child(_health_label)
	_health_bar_bg = ColorRect.new()
	_health_bar_bg.position = Vector2(18, 38)
	_health_bar_bg.size = Vector2(180, 10)
	_health_bar_bg.color = Color(0.12, 0.10, 0.14, 0.9)
	_hud.add_child(_health_bar_bg)
	_health_bar = ColorRect.new()
	_health_bar.position = Vector2(18, 38)
	_health_bar.size = Vector2(180, 10)
	_health_bar.color = Color(0.72, 0.10, 0.16)
	_hud.add_child(_health_bar)
	_key_label = _make_label(Vector2(18, 54), 18, Color(0.92, 0.78, 0.35))
	_hud.add_child(_key_label)

	_whisper_label = _make_label(Vector2(90, 452), 20, Color(0.86, 0.82, 0.92))
	_whisper_label.size = Vector2(780, 64)
	_whisper_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_whisper_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud.add_child(_whisper_label)

	_hint_label = _make_label(Vector2(230, 416), 18, Color(0.95, 0.85, 0.60))
	_hint_label.size = Vector2(500, 28)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud.add_child(_hint_label)

	# MetSys minimap, top-right.
	_minimap = MinimapScene.instantiate()
	_minimap.set("area", Vector2i(5, 3))
	_minimap.position = Vector2(960 - 176, 12)
	_minimap.size = Vector2(160, 96)
	_hud.add_child(_minimap)

	_overlay = PanelContainer.new()
	_overlay.position = Vector2(180, 92)
	_overlay.size = Vector2(600, 356)
	_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.03, 0.08, 0.94)
	style.border_color = Color(0.55, 0.06, 0.12)
	style.set_border_width_all(2)
	style.set_content_margin_all(28)
	_overlay.add_theme_stylebox_override("panel", style)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	_overlay.add_child(vbox)
	_overlay_title = Label.new()
	_overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_title.add_theme_font_size_override("font_size", 38)
	_overlay_title.add_theme_color_override("font_color", Color(0.94, 0.90, 0.84))
	vbox.add_child(_overlay_title)
	_overlay_body = Label.new()
	_overlay_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_overlay_body.add_theme_font_size_override("font_size", 19)
	_overlay_body.add_theme_color_override("font_color", Color(0.82, 0.80, 0.86))
	vbox.add_child(_overlay_body)
	_hud.add_child(_overlay)

	_map_panel = PanelContainer.new()
	_map_panel.position = Vector2(230, 110)
	_map_panel.size = Vector2(500, 320)
	_map_panel.visible = false
	_map_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	var map_style := StyleBoxFlat.new()
	map_style.bg_color = Color(0.03, 0.03, 0.08, 0.96)
	map_style.border_color = Color(0.40, 0.34, 0.48)
	map_style.set_border_width_all(2)
	map_style.set_content_margin_all(20)
	_map_panel.add_theme_stylebox_override("panel", map_style)
	var map_vbox := VBoxContainer.new()
	_map_panel.add_child(map_vbox)
	var map_title := Label.new()
	map_title.text = "CIRCLE OF LILITH"
	map_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	map_title.add_theme_font_size_override("font_size", 24)
	map_title.add_theme_color_override("font_color", Color(0.92, 0.88, 0.82))
	map_vbox.add_child(map_title)
	var big_map: Control = MinimapScene.instantiate()
	big_map.set("area", Vector2i(7, 3))
	big_map.custom_minimum_size = Vector2(440, 220)
	map_vbox.add_child(big_map)
	var map_hint := Label.new()
	map_hint.text = "M / Esc — close"
	map_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	map_vbox.add_child(map_hint)
	_hud.add_child(_map_panel)


func _make_label(pos: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label
