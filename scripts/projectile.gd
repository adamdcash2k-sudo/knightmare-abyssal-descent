extends Area2D
## Witch hex bolt.

var velocity := Vector2.ZERO
var damage := 14
var _life := 4.0


func _ready() -> void:
	collision_layer = 16 # hazard
	collision_mask = 1 | 2 # world + player
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 8.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)


func launch(p_velocity: Vector2) -> void:
	velocity = p_velocity


func _physics_process(delta: float) -> void:
	position += velocity * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage") and body.is_in_group("player"):
		body.take_damage(damage, 1 if velocity.x > 0.0 else -1)
	queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0, Color(0.65, 0.25, 0.95, 0.85))
	draw_circle(Vector2.ZERO, 3.5, Color(0.95, 0.85, 1.0))
