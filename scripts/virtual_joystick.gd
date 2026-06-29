extends Control

var active := false
var pointer_id := -1
var knob := Vector2.ZERO
var vector := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	knob = size * 0.5

func get_vector() -> Vector2:
	return vector

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not active:
			active = true
			pointer_id = event.index
			_update_knob(event.position)
		elif not event.pressed and event.index == pointer_id:
			_reset()
	elif event is InputEventScreenDrag and active and event.index == pointer_id:
		_update_knob(event.position)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				active = true
				pointer_id = -1
				_update_knob(event.position)
			else:
				_reset()
	elif event is InputEventMouseMotion and active and pointer_id == -1:
		_update_knob(event.position)

func _update_knob(local_position: Vector2) -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.42
	var offset := (local_position - center).limit_length(radius)
	knob = center + offset
	vector = offset / radius
	queue_redraw()

func _reset() -> void:
	active = false
	pointer_id = -1
	vector = Vector2.ZERO
	knob = size * 0.5
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.42
	draw_circle(center, radius, Color(0.95, 1.0, 1.0, 0.18))
	draw_arc(center, radius, 0, TAU, 48, Color(1.0, 1.0, 1.0, 0.38), 3.0)
	draw_circle(knob, radius * 0.42, Color(1.0, 1.0, 1.0, 0.42))

