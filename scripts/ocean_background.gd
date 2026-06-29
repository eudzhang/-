extends Node2D

func _draw() -> void:
	var rect := get_viewport_rect()
	draw_rect(rect, Color(0.02, 0.24, 0.36))
	for i in 22:
		var x := fposmod(float(i) * 173.0, rect.size.x)
		var y := 80.0 + fposmod(float(i) * 79.0, rect.size.y - 120.0)
		var radius := 3.0 + float(i % 5) * 2.0
		draw_circle(Vector2(x, y), radius, Color(0.78, 0.95, 1.0, 0.18))
	for i in 12:
		var base_x := float(i) / 11.0 * rect.size.x
		var height := 45.0 + float(i % 4) * 16.0
		draw_line(Vector2(base_x, rect.size.y), Vector2(base_x + sin(float(i)) * 20.0, rect.size.y - height), Color(0.09, 0.48, 0.36), 6.0)

