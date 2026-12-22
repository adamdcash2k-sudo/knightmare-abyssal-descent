extends Node2D
## Circle of Lilith rooms, built from placeholder shapes.
## Geometry lives in data below so Adam's tiles/backgrounds (assets/tiles,
## assets/backgrounds) can replace the drawing without touching gameplay.
## Canon: the trapped are unnamed rooted silhouettes — never fought, never freed.

const Enemy := preload("res://scripts/enemy.gd")
const Interactable := preload("res://scripts/interactable.gd")

const CELL_W := 960.0
const CELL_H := 540.0
const GROUND_Y := 470.0

@export var variant := 1
@export var width_cells := 2

var _platforms: Array[Rect2] = []


func _ready() -> void:
	_build()


func room_width() -> float:
	return CELL_W * width_cells


func _build() -> void:
	# Ground.
	_add_platform(Rect2(-40, GROUND_Y, room_width() + 80, CELL_H - GROUND_Y + 40),
		Color(0.10, 0.08, 0.10))
	# Ceiling of branches (visual + collision so jumps stay in the tunnel).
	_add_platform(Rect2(-40, -60, room_width() + 80, 60), Color(0.05, 0.04, 0.07))
	# Outer walls only at the ends of the whole area; inner edges are
	# MetSys passages to the neighbouring room.
	if variant == 1:
		_add_platform(Rect2(-40, 0, 40, CELL_H), Color(0.07, 0.05, 0.09))
	if variant == 4:
		_add_platform(Rect2(room_width(), 0, 40, CELL_H), Color(0.07, 0.05, 0.09))

	match variant:
		1:
			_add_platform(Rect2(520, 380, 220, 24), Color(0.13, 0.10, 0.13))
			_add_platform(Rect2(1020, 320, 240, 24), Color(0.13, 0.10, 0.13))
			_add_platform(Rect2(1500, 380, 260, 24), Color(0.13, 0.10, 0.13))
			_spawn_whisper(260, "Walk behind my voice. There is no path here but the one my feet remember.")
			_spawn_whisper(980, "This is the second circle. It is smaller than the one before it, and sadder — for here, even the pain has learned to want.")
			_spawn_interactable("save", Vector2(420, GROUND_Y))
		2:
			_add_platform(Rect2(360, 372, 230, 24), Color(0.13, 0.10, 0.13))
			_add_platform(Rect2(820, 300, 230, 24), Color(0.13, 0.10, 0.13))
			_add_platform(Rect2(1280, 372, 230, 24), Color(0.13, 0.10, 0.13))
			_spawn_interactable("thorn", Vector2(700, GROUND_Y - 18))
			_spawn_interactable("thorn", Vector2(1620, GROUND_Y - 18))
			_spawn_enemy("witch", Vector2(1050, 250), 260.0)
			_spawn_whisper(300, "These trees were bodies once, that reached for one another and would not cease from reaching. Rooted now, they lean together — and shut out heaven.")
			_spawn_whisper(1180, "As starlings in the winter cold are borne along upon their wings, so are the voices borne along these branches. Laughing. Weeping. None at rest.")
		3:
			_add_platform(Rect2(420, 376, 240, 24), Color(0.13, 0.10, 0.13))
			_add_platform(Rect2(920, 306, 260, 24), Color(0.13, 0.10, 0.13))
			_add_platform(Rect2(1420, 376, 240, 24), Color(0.13, 0.10, 0.13))
			_spawn_interactable("thorn", Vector2(760, GROUND_Y - 18))
			_spawn_enemy("demon", Vector2(720, GROUND_Y - 34), 300.0)
			_spawn_interactable("key", Vector2(1050, 262))
			_spawn_interactable("save", Vector2(1620, GROUND_Y))
			_spawn_whisper(300, "They are not hunting you. Hunting ends. This does not.")
			_spawn_whisper(980, "The laughter in the leaves is theirs who made a sacrament of hunger. The growling underneath is hunger itself, given teeth.")
			_spawn_whisper(1560, "In life, they let the storm of wanting drive them, and reason bowed its head, and followed.")
		4:
			_add_platform(Rect2(240, 384, 200, 24), Color(0.13, 0.10, 0.13))
			_spawn_whisper(220, "Beyond the trees there stands a door, and behind it, a chapel that has forgotten its god — or else remembered another.")
			_spawn_interactable("door", Vector2(760, GROUND_Y))
			# Chapel label is drawn by main HUD hint; door itself is in interactable.
			var label := Label.new()
			label.text = "K.I.S.A. Beyond"
			label.position = Vector2(660, GROUND_Y - 252)
			label.add_theme_font_size_override("font_size", 26)
			label.add_theme_color_override("font_color", Color(0.92, 0.86, 0.78))
			add_child(label)


func _add_platform(rect: Rect2, color: Color) -> void:
	_platforms.append(rect)
	var body := StaticBody2D.new()
	body.collision_layer = 1 # world
	body.collision_mask = 0
	body.position = rect.get_center()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	body.add_child(shape)
	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array([
		Vector2(-rect.size.x / 2, -rect.size.y / 2),
		Vector2(rect.size.x / 2, -rect.size.y / 2),
		Vector2(rect.size.x / 2, rect.size.y / 2),
		Vector2(-rect.size.x / 2, rect.size.y / 2),
	])
	poly.color = color
	body.add_child(poly)
	# Pale top edge so platforms read at a glance.
	var edge := Polygon2D.new()
	edge.polygon = PackedVector2Array([
		Vector2(-rect.size.x / 2, -rect.size.y / 2),
		Vector2(rect.size.x / 2, -rect.size.y / 2),
		Vector2(rect.size.x / 2, -rect.size.y / 2 + 4),
		Vector2(-rect.size.x / 2, -rect.size.y / 2 + 4),
	])
	edge.color = Color(0.38, 0.30, 0.34)
	body.add_child(edge)
	add_child(body)


func _spawn_enemy(kind: String, pos: Vector2, patrol_half: float) -> void:
	var enemy := CharacterBody2D.new()
	enemy.set_script(Enemy)
	enemy.position = pos
	enemy.collision_layer = 4 # enemy
	enemy.collision_mask = 1 # world
	add_child(enemy)
	enemy.call("setup", kind, patrol_half)


func _spawn_interactable(kind: String, pos: Vector2) -> void:
	var node := Area2D.new()
	node.set_script(Interactable)
	node.position = pos
	node.call("setup", kind)
	add_child(node)


func _spawn_whisper(x: float, text: String) -> void:
	var node := Area2D.new()
	node.set_script(Interactable)
	node.position = Vector2(x, CELL_H / 2)
	node.call("setup", "whisper", text)
	add_child(node)


func _draw() -> void:
	var w := room_width()
	# Night sky, deep blue-black.
	draw_rect(Rect2(0, 0, w, CELL_H), Color(0.03, 0.03, 0.09))
	# Blood moon.
	var moon := Vector2(w * 0.72, 96)
	draw_circle(moon, 62.0, Color(0.55, 0.06, 0.10, 0.35))
	draw_circle(moon, 46.0, Color(0.72, 0.10, 0.14))
	draw_circle(moon + Vector2(-14, -8), 8.0, Color(0.55, 0.06, 0.10, 0.7))
	draw_circle(moon + Vector2(16, 14), 6.0, Color(0.55, 0.06, 0.10, 0.7))
	# Distant tree line.
	for i in range(int(w / 90.0) + 1):
		var x := i * 90.0 + fmod(float(i * 37 + variant * 53), 40.0)
		_draw_tree(Vector2(x, GROUND_Y), 300.0 + fmod(float(i * 61), 110.0),
			Color(0.05, 0.05, 0.10), 13.0)
	# Rooted trapped silhouettes — background only, unnamed, never fought/freed.
	for i in range(width_cells * 3):
		var x := 180.0 + i * 300.0 + fmod(float(i * 83 + variant * 29), 90.0)
		_draw_rooted(Vector2(x, GROUND_Y))
	# Foreground tunnel branches clawing down.
	for i in range(int(w / 150.0) + 1):
		var x := i * 150.0 + fmod(float(i * 47 + variant * 31), 60.0)
		_draw_tree(Vector2(x, GROUND_Y + 6), 430.0 + fmod(float(i * 71), 70.0),
			Color(0.02, 0.02, 0.04, 0.92), 20.0)
	# Ground litter: pale bone/skin flecks.
	for i in range(int(w / 46.0)):
		var x := i * 46.0 + fmod(float(i * 29), 24.0)
		draw_line(Vector2(x, GROUND_Y + 12 + fmod(float(i * 17), 30.0)),
			Vector2(x + 16, GROUND_Y + 10 + fmod(float(i * 17), 30.0)),
			Color(0.55, 0.48, 0.42, 0.5), 2.0)


func _draw_tree(base: Vector2, height: float, color: Color, thickness: float) -> void:
	var top := base + Vector2(sin(base.x * 0.01) * 26.0, -height)
	draw_line(base, top, color, thickness)
	# Reaching branch arms.
	for s in [-1.0, 1.0]:
		var mid := base.lerp(top, 0.62)
		var end := mid + Vector2(s * (70.0 + fmod(base.x, 50.0)), -46.0)
		draw_line(mid, end, color, thickness * 0.55)
		draw_line(end, end + Vector2(s * 34.0, 22.0), color, thickness * 0.32)
		var mid2 := base.lerp(top, 0.82)
		draw_line(mid2, mid2 + Vector2(s * 56.0, -30.0), color, thickness * 0.4)


func _draw_rooted(base: Vector2) -> void:
	var color := Color(0.09, 0.07, 0.11, 0.95)
	# Trunk-body leaning, arms reaching and rooting.
	draw_line(base, base + Vector2(8, -118), color, 20.0)
	draw_circle(base + Vector2(10, -132), 13.0, color)
	draw_line(base + Vector2(4, -96), base + Vector2(-52, -140), color, 8.0)
	draw_line(base + Vector2(8, -100), base + Vector2(64, -146), color, 8.0)
	draw_line(base + Vector2(-52, -140), base + Vector2(-78, -112), color, 5.0)
	draw_line(base + Vector2(64, -146), base + Vector2(92, -118), color, 5.0)
	for s in [-1.0, 1.0]:
		draw_line(base, base + Vector2(s * 44.0, 4), color, 7.0)
