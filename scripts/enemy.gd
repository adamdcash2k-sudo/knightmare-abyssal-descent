extends CharacterBody2D
## Placeholder enemies. kind = "witch" (hovering hex-caster) or "demon"
## (ground patroller). Replace _draw() with Adam's sprites from assets/enemies/.

const Projectile := preload("res://scripts/projectile.gd")

var kind := "witch"
var max_health := 68
var health := 68
var patrol_min_x := 0.0
var patrol_max_x := 0.0
var home_y := 0.0
var speed := 70.0
var touch_damage := 16

var _direction := 1
var _cast_timer := 1.6
var _flash := 0.0
var _phase := 0.0
var _dead := false


func setup(p_kind: String, patrol_half_width: float) -> void:
	kind = p_kind
	if kind == "demon":
		max_health = 102
		speed = 55.0
		touch_damage = 22
	health = max_health
	patrol_min_x = position.x - patrol_half_width
	patrol_max_x = position.x + patrol_half_width
	home_y = position.y


func _ready() -> void:
	add_to_group("enemy")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36, 64) if kind == "demon" else Vector2(32, 52)
	shape.shape = rect
	add_child(shape)
	var hurt := Area2D.new()
	hurt.name = "HurtArea"
	hurt.collision_layer = 4 # enemy
	hurt.collision_mask = 0
	var hurt_shape := CollisionShape2D.new()
	hurt_shape.shape = rect.duplicate()
	hurt.add_child(hurt_shape)
	add_child(hurt)
	var touch := Area2D.new()
	touch.name = "TouchArea"
	touch.collision_layer = 0
	touch.collision_mask = 2 # player
	var touch_shape := CollisionShape2D.new()
	var touch_rect := RectangleShape2D.new()
	touch_rect.size = rect.size + Vector2(8, 8)
	touch_shape.shape = touch_rect
	touch.add_child(touch_shape)
	add_child(touch)
	touch.body_entered.connect(_on_touch_body)


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_phase += delta * 3.0
	_flash = maxf(_flash - delta, 0.0)

	var player := get_tree().get_first_node_in_group("player") as Node2D
	var player_near := player != null and global_position.distance_to(player.global_position) < 460.0

	if kind == "witch":
		# Hover and drift toward the player, casting hex bolts.
		var target_y := home_y + sin(_phase) * 14.0
		velocity.y = (target_y - position.y) * 3.0
		if player_near:
			_direction = 1 if player.global_position.x > global_position.x else -1
			velocity.x = _direction * speed * 0.55
			_cast_timer -= delta
			if _cast_timer <= 0.0:
				_cast_timer = 2.4
				_cast_hex(player)
		else:
			velocity.x = _direction * speed * 0.4
	else:
		velocity.y += 1400.0 * delta
		if player_near and absf(player.global_position.x - global_position.x) > 52.0:
			_direction = 1 if player.global_position.x > global_position.x else -1
		velocity.x = _direction * speed

	if position.x < patrol_min_x:
		_direction = 1
	elif position.x > patrol_max_x:
		_direction = -1
	move_and_slide()
	queue_redraw()


func _cast_hex(player: Node2D) -> void:
	var bolt := Area2D.new()
	bolt.set_script(Projectile)
	bolt.position = global_position + Vector2(18.0 * _direction, -6)
	get_parent().add_child(bolt)
	bolt.call("launch", (player.global_position + Vector2(0, -10) - bolt.position).normalized() * 260.0)


func _on_touch_body(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(touch_damage, _direction)


func take_damage(amount: int, from_direction: int = 0) -> void:
	if _dead:
		return
	health -= amount
	_flash = 0.15
	velocity.x += 180.0 * from_direction
	queue_redraw()
	if health <= 0:
		_dead = true
		queue_free()


func _draw() -> void:
	var body_color := Color(0.95, 0.9, 0.9) if _flash > 0.0 else (
		Color(0.16, 0.10, 0.28) if kind == "witch" else Color(0.14, 0.08, 0.06))
	if kind == "witch":
		# Dress, hair, hat.
		draw_colored_polygon(PackedVector2Array([
			Vector2(-8, -18), Vector2(8, -18), Vector2(20, 28), Vector2(-20, 28),
		]), body_color)
		draw_circle(Vector2(0, -28), 10.0, Color(0.82, 0.70, 0.60))
		draw_colored_polygon(PackedVector2Array([
			Vector2(-18, -36), Vector2(18, -36), Vector2(4, -62),
		]), Color(0.05, 0.04, 0.10))
		draw_circle(Vector2(16.0 * _direction, -8), 5.0, Color(0.65, 0.25, 0.95, 0.9))
	else:
		# Horned wood-demon: bark body, branch arms, ember eyes.
		draw_colored_polygon(PackedVector2Array([
			Vector2(-18, -26), Vector2(18, -26), Vector2(22, 30), Vector2(-22, 30),
		]), body_color)
		draw_line(Vector2(-14, -12), Vector2(-38, 12 + sin(_phase) * 5.0), body_color, 8.0)
		draw_line(Vector2(14, -12), Vector2(38, 12 - sin(_phase) * 5.0), body_color, 8.0)
		draw_circle(Vector2(0, -38), 13.0, body_color)
		draw_line(Vector2(-8, -48), Vector2(-20, -68), Color(0.30, 0.20, 0.12), 5.0)
		draw_line(Vector2(8, -48), Vector2(20, -68), Color(0.30, 0.20, 0.12), 5.0)
		draw_circle(Vector2(-5, -38), 2.4, Color(0.95, 0.35, 0.10))
		draw_circle(Vector2(5, -38), 2.4, Color(0.95, 0.35, 0.10))
	# Health pips.
	var frac := clampf(float(health) / float(max_health), 0.0, 1.0)
	draw_rect(Rect2(-20, -78 if kind == "demon" else -72, 40, 5), Color(0.1, 0.1, 0.12, 0.8))
	draw_rect(Rect2(-20, -78 if kind == "demon" else -72, 40.0 * frac, 5), Color(0.75, 0.10, 0.16))
