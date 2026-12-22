extends CharacterBody2D
## MourningStar — placeholder-drawn player.
## Drop Adam's sprite sheet into assets/player/ and replace _draw() in
## scripts/player_visual.gd (or swap Visual for AnimatedSprite2D) piece by piece.

signal health_changed(current: int, maximum: int)
signal died

const SPEED := 260.0
const JUMP_VELOCITY := -560.0
const GRAVITY := 1400.0
const COYOTE_TIME := 0.10
const JUMP_BUFFER := 0.12
const ATTACK_TIME := 0.28
const ATTACK_COOLDOWN := 0.38
const INVULN_TIME := 0.9

var max_health := 100
var health := 100
var facing := 1
var crouching := false
var dead := false
var controls_enabled := false

var _coyote := 0.0
var _jump_buffer := 0.0
var _attack_timer := 0.0
var _attack_cooldown := 0.0
var _invuln := 0.0
var _walk_phase := 0.0

@onready var visual: Node2D = $Visual
@onready var attack_area: Area2D = $AttackArea
@onready var attack_shape: CollisionShape2D = $AttackArea/CollisionShape2D
@onready var body_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	add_to_group("player")
	attack_shape.disabled = true
	health_changed.emit(health, max_health)


func _physics_process(delta: float) -> void:
	if dead:
		velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)
		velocity.y += GRAVITY * delta
		move_and_slide()
		return

	_coyote = COYOTE_TIME if is_on_floor() else maxf(_coyote - delta, 0.0)
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	_attack_cooldown = maxf(_attack_cooldown - delta, 0.0)
	_invuln = maxf(_invuln - delta, 0.0)

	if _attack_timer > 0.0:
		_attack_timer -= delta
		if _attack_timer <= 0.0:
			attack_shape.disabled = true

	var direction := 0.0
	if controls_enabled:
		direction = Input.get_axis("move_left", "move_right")
		if Input.is_action_just_pressed("jump"):
			_jump_buffer = JUMP_BUFFER
		if Input.is_action_just_pressed("attack"):
			_try_attack()

	crouching = controls_enabled and Input.is_action_pressed("crouch") and is_on_floor()

	if direction != 0.0 and not crouching:
		facing = 1 if direction > 0.0 else -1
		velocity.x = direction * SPEED
		_walk_phase += delta * 10.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)

	if _jump_buffer > 0.0 and _coyote > 0.0 and not crouching:
		velocity.y = JUMP_VELOCITY
		_jump_buffer = 0.0
		_coyote = 0.0

	# Variable jump height.
	if controls_enabled and Input.is_action_just_released("jump") and velocity.y < -220.0:
		velocity.y = -220.0

	velocity.y += GRAVITY * delta
	velocity.y = minf(velocity.y, 900.0)
	move_and_slide()

	# Keep the attack box on the facing side; crouch lowers it.
	attack_area.position = Vector2(46.0 * facing, 6.0 if crouching else -8.0)
	visual.set("facing", facing)
	visual.set("crouching", crouching)
	visual.set("attacking", _attack_timer > 0.0)
	visual.set("walk_phase", _walk_phase)
	visual.set("moving", absf(velocity.x) > 20.0 and is_on_floor())
	visual.set("airborne", not is_on_floor())
	visual.modulate.a = 0.45 if _invuln > 0.0 and int(_invuln * 14.0) % 2 == 0 else 1.0
	visual.queue_redraw()


func _try_attack() -> void:
	if _attack_cooldown > 0.0:
		return
	_attack_cooldown = ATTACK_COOLDOWN
	_attack_timer = ATTACK_TIME
	attack_shape.disabled = false
	# Hit anything already overlapping on the first frame too.
	for area in attack_area.get_overlapping_areas():
		_hit_area(area)
	for body in attack_area.get_overlapping_bodies():
		_hit_body(body)


func _on_attack_area_area_entered(area: Area2D) -> void:
	if _attack_timer > 0.0:
		_hit_area(area)


func _on_attack_area_body_entered(body: Node2D) -> void:
	if _attack_timer > 0.0:
		_hit_body(body)


func _hit_area(area: Area2D) -> void:
	var target := area.get_parent()
	if target and target.has_method("take_damage") and target.is_in_group("enemy"):
		target.take_damage(34, facing)


func _hit_body(body: Node2D) -> void:
	if body.has_method("take_damage") and body.is_in_group("enemy"):
		body.take_damage(34, facing)


func take_damage(amount: int, from_direction: int = 0) -> void:
	if dead or _invuln > 0.0 or not controls_enabled:
		return
	health = maxi(health - amount, 0)
	_invuln = INVULN_TIME
	velocity.x = 240.0 * (from_direction if from_direction != 0 else -facing)
	velocity.y = -260.0
	health_changed.emit(health, max_health)
	if health <= 0:
		dead = true
		visual.set("dead", true)
		visual.queue_redraw()
		died.emit()


func heal_full() -> void:
	health = max_health
	dead = false
	visual.set("dead", false)
	health_changed.emit(health, max_health)
