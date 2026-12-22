extends Node2D
## Placeholder MourningStar: split black/red mask, dark coat, white Lilith guitar.
## Replace with Adam's sprite sheet from assets/player/ when it lands.

var facing := 1
var crouching := false
var attacking := false
var moving := false
var airborne := false
var dead := false
var walk_phase := 0.0


func _draw() -> void:
	var f := float(facing)
	if dead:
		draw_line(Vector2(-26, 22), Vector2(26, 22), Color(0.08, 0.08, 0.12), 10.0)
		draw_circle(Vector2(30 * f, 18), 10.0, Color(0.92, 0.90, 0.86))
		return

	var bob := sin(walk_phase) * 2.0 if moving else 0.0
	var hip_y := 2.0 + bob + (14.0 if crouching else 0.0)
	var shoulder_y := -30.0 + bob + (16.0 if crouching else 0.0)
	var head := Vector2(2.0 * f, shoulder_y - 14.0)

	# Coat / legs.
	var leg_swing := sin(walk_phase) * 12.0 if moving else 0.0
	if airborne:
		leg_swing = 8.0
	draw_line(Vector2(0, hip_y), Vector2((-8.0 - leg_swing) * f, 26), Color(0.05, 0.05, 0.09), 8.0)
	draw_line(Vector2(0, hip_y), Vector2((10.0 + leg_swing) * f, 26), Color(0.05, 0.05, 0.09), 8.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-13, shoulder_y), Vector2(13, shoulder_y),
		Vector2(16, hip_y + 14), Vector2(-16, hip_y + 14),
	]), Color(0.07, 0.07, 0.13))
	# Scarlet lining.
	draw_line(Vector2(0, shoulder_y + 4), Vector2(0, hip_y + 12), Color(0.55, 0.05, 0.10), 3.0)

	# Lilith — white guitar, swung like a whip-axe on attack.
	var hand := Vector2(14.0 * f, shoulder_y + 16.0)
	var guitar_angle := -0.5 if attacking else 0.35
	var neck_end := hand + Vector2(cos(guitar_angle) * 46.0 * f, sin(guitar_angle) * 46.0)
	draw_line(hand, neck_end, Color(0.92, 0.90, 0.86), 4.0)
	draw_circle(neck_end, 4.0, Color(0.92, 0.90, 0.86))
	# Double-bout white guitar body.
	draw_circle(hand + Vector2(-2.0 * f, 8), 10.0, Color(0.92, 0.90, 0.86))
	draw_circle(hand + Vector2(5.0 * f, 2), 8.0, Color(0.92, 0.90, 0.86))
	draw_circle(hand + Vector2(1.0 * f, 5), 3.5, Color(0.10, 0.10, 0.14))
	if attacking:
		draw_arc(Vector2(18.0 * f, shoulder_y + 8), 58.0, -1.1 if f > 0 else PI - 0.6,
			0.5 if f > 0 else PI + 1.1, 20, Color(0.85, 0.15, 0.22, 0.75), 4.0)

	# Head + split mask.
	draw_circle(head, 11.0, Color(0.80, 0.68, 0.58))
	draw_arc(head, 11.0, -PI / 2.0, PI / 2.0, 16, Color(0.04, 0.04, 0.06), 7.0)
	draw_arc(head, 11.0, PI / 2.0, PI * 1.5, 16, Color(0.62, 0.06, 0.12), 7.0)
	draw_circle(head + Vector2(4.0 * f, -1), 1.8, Color(0.95, 0.92, 0.85))
