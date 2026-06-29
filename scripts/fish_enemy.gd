extends Area2D

const KIND_SMALL = "small"
const KIND_DANGER = "danger"
const KIND_GOLD = "gold"

var kind := KIND_SMALL
var fish_size := 1
var score_value := 10
var growth_value := 4.0
var swim_speed := 120.0
var body_radius := 14.0
var velocity := Vector2.LEFT
var world_rect := Rect2(Vector2.ZERO, Vector2(1280, 720))
var wobble := 0.0
var tint := Color.WHITE

@onready var collision: CollisionShape2D = CollisionShape2D.new()

func setup(new_kind: String, rect: Rect2, player_stage: int) -> void:
	kind = new_kind
	world_rect = rect
	match kind:
		KIND_SMALL:
			fish_size = max(1, player_stage - randi_range(0, 1))
			score_value = 10 + fish_size * 5
			growth_value = 5.0 + fish_size
			body_radius = 12.0 + fish_size * 4.0
			swim_speed = randf_range(70.0, 150.0)
			tint = Color(0.42, 0.82, 0.86)
		KIND_DANGER:
			fish_size = clampi(player_stage + randi_range(1, 2), 2, 5)
			score_value = 30 + fish_size * 15
			growth_value = 10.0 + fish_size * 2.0
			body_radius = 18.0 + fish_size * 8.0
			swim_speed = randf_range(90.0, 175.0)
			tint = Color(0.9, 0.22, 0.22)
		KIND_GOLD:
			fish_size = max(1, player_stage)
			score_value = 80
			growth_value = 14.0
			body_radius = 16.0
			swim_speed = randf_range(175.0, 235.0)
			tint = Color(1.0, 0.74, 0.16)

func _ready() -> void:
	add_child(collision)
	collision.shape = CircleShape2D.new()
	collision.shape.radius = body_radius
	wobble = randf_range(0.0, TAU)

func _process(delta: float) -> void:
	wobble += delta * 3.0
	var side_motion := Vector2(-velocity.y, velocity.x) * sin(wobble) * 22.0
	global_position += (velocity * swim_speed + side_motion) * delta
	rotation = velocity.angle()

	if global_position.x < -120.0 or global_position.x > world_rect.size.x + 120.0:
		queue_free()
	elif global_position.y < -120.0 or global_position.y > world_rect.size.y + 120.0:
		queue_free()

	queue_redraw()

func _draw() -> void:
	var outline := Color(0.08, 0.12, 0.15, 0.65)
	var fin := tint.darkened(0.25)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-body_radius * 1.15, 0),
		Vector2(-body_radius * 1.85, -body_radius * 0.65),
		Vector2(-body_radius * 1.85, body_radius * 0.65)
	]), fin)
	_draw_ellipse(Vector2.ZERO, Vector2(body_radius * 1.35, body_radius * 0.82), outline)
	_draw_ellipse(Vector2.ZERO, Vector2(body_radius * 1.2, body_radius * 0.7), tint)
	draw_circle(Vector2(body_radius * 0.55, -body_radius * 0.18), maxf(2.0, body_radius * 0.12), Color(0.04, 0.08, 0.12))
	if kind == KIND_DANGER:
		draw_arc(Vector2(body_radius * 0.2, body_radius * 0.1), body_radius * 0.34, 0.2, 1.2, 8, Color.WHITE, 2.0)
	elif kind == KIND_GOLD:
		draw_circle(Vector2(-body_radius * 0.25, 0.0), body_radius * 0.18, Color(1.0, 0.95, 0.55))

func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points: PackedVector2Array = []
	for i in 28:
		var angle := TAU * float(i) / 28.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
