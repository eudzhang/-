extends Area2D

var world_rect := Rect2(Vector2.ZERO, Vector2(1280, 720))
var move_vector := Vector2.ZERO
var velocity := Vector2.ZERO
var growth := 0.0
var size_stage := 1
var health := 3

var body_radius := 22.0
var base_speed := 255.0
var dash_cooldown := 0.0
var dash_time := 0.0
var invincible_time := 0.0

@onready var collision: CollisionShape2D = CollisionShape2D.new()

func _ready() -> void:
	add_child(collision)
	collision.shape = CircleShape2D.new()
	_update_size()

func _process(delta: float) -> void:
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	dash_time = maxf(0.0, dash_time - delta)
	invincible_time = maxf(0.0, invincible_time - delta)

	var target_speed := base_speed + float(size_stage - 1) * 12.0
	if dash_time > 0.0:
		target_speed *= 2.15

	var target_velocity := move_vector * target_speed
	velocity = velocity.lerp(target_velocity, 1.0 - pow(0.001, delta))
	global_position += velocity * delta
	global_position = global_position.clamp(world_rect.position + Vector2(body_radius, body_radius), world_rect.end - Vector2(body_radius, body_radius))

	if velocity.length() > 8.0:
		rotation = lerp_angle(rotation, velocity.angle(), 1.0 - pow(0.002, delta))

	queue_redraw()

func set_move_vector(value: Vector2) -> void:
	move_vector = value.limit_length(1.0)

func request_dash() -> void:
	if dash_cooldown > 0.0:
		return
	dash_time = 0.28
	dash_cooldown = 1.15

func add_growth(amount: float) -> void:
	growth += amount
	var new_stage := 1 + int(growth / 25.0)
	size_stage = clampi(new_stage, 1, 5)
	_update_size()

func take_damage() -> bool:
	if invincible_time > 0.0:
		return false
	health -= 1
	invincible_time = 1.45
	velocity *= -0.35
	return true

func can_eat(fish_size: int) -> bool:
	return size_stage >= fish_size

func _update_size() -> void:
	body_radius = 18.0 + float(size_stage) * 7.0
	base_speed = 275.0 - float(size_stage - 1) * 10.0
	if collision != null and collision.shape is CircleShape2D:
		collision.shape.radius = body_radius
	queue_redraw()

func _draw() -> void:
	var flash := invincible_time > 0.0 and int(invincible_time * 12.0) % 2 == 0
	var body_color := Color(0.98, 0.78, 0.22, 0.45 if flash else 1.0)
	var fin_color := Color(0.94, 0.36, 0.2, 0.45 if flash else 1.0)
	var eye_color := Color(0.05, 0.12, 0.18, 0.45 if flash else 1.0)

	draw_colored_polygon(PackedVector2Array([
		Vector2(-body_radius * 1.25, 0),
		Vector2(-body_radius * 2.0, -body_radius * 0.75),
		Vector2(-body_radius * 2.0, body_radius * 0.75)
	]), fin_color)
	draw_ellipse(Vector2(-body_radius, -body_radius * 0.68), Vector2(body_radius * 1.75, body_radius * 1.36), body_color)
	draw_circle(Vector2(body_radius * 0.65, -body_radius * 0.25), maxf(3.0, body_radius * 0.13), eye_color)
	draw_arc(Vector2(body_radius * 0.45, body_radius * 0.12), body_radius * 0.22, 0.1, 1.2, 8, Color(0.25, 0.12, 0.08), 2.0)

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points: PackedVector2Array = []
	for i in 32:
		var angle := TAU * float(i) / 32.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
