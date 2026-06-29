extends CanvasLayer

const VirtualJoystick = preload("res://scripts/virtual_joystick.gd")

var score_label: Label
var stage_label: Label
var time_label: Label
var combo_label: Label
var growth_bar: ProgressBar
var joystick: Control
var dash_button: Button
var dash_requested := false

func _ready() -> void:
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	score_label = _make_label("分数 0", 24, Vector2(24, 18), root)
	stage_label = _make_label("阶段 1", 20, Vector2(24, 52), root)
	time_label = _make_label("120s", 24, Vector2(0, 18), root)
	time_label.anchor_left = 0.5
	time_label.anchor_right = 0.5
	time_label.offset_left = -60
	time_label.offset_right = 60
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	combo_label = _make_label("", 22, Vector2(24, 86), root)

	growth_bar = ProgressBar.new()
	growth_bar.min_value = 0.0
	growth_bar.max_value = 100.0
	growth_bar.value = 0.0
	growth_bar.show_percentage = false
	growth_bar.anchor_left = 0.5
	growth_bar.anchor_right = 0.5
	growth_bar.offset_left = -220
	growth_bar.offset_right = 220
	growth_bar.offset_top = 60
	growth_bar.offset_bottom = 86
	root.add_child(growth_bar)

	joystick = VirtualJoystick.new()
	joystick.anchor_left = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 36
	joystick.offset_top = -196
	joystick.offset_right = 196
	joystick.offset_bottom = -36
	root.add_child(joystick)

	dash_button = Button.new()
	dash_button.text = "冲刺"
	dash_button.custom_minimum_size = Vector2(112, 112)
	dash_button.anchor_left = 1.0
	dash_button.anchor_right = 1.0
	dash_button.anchor_top = 1.0
	dash_button.anchor_bottom = 1.0
	dash_button.offset_left = -172
	dash_button.offset_right = -60
	dash_button.offset_top = -160
	dash_button.offset_bottom = -48
	dash_button.pressed.connect(func(): dash_requested = true)
	root.add_child(dash_button)

func get_move_vector() -> Vector2:
	return joystick.get_vector()

func consume_dash_request() -> bool:
	var was_requested := dash_requested
	dash_requested = false
	return was_requested

func set_stats(score: int, growth: float, target_growth: float, stage: int, remaining: float, combo: int) -> void:
	score_label.text = "分数 " + str(score)
	stage_label.text = "阶段 " + str(stage)
	time_label.text = str(int(ceil(remaining))) + "s"
	combo_label.text = ("连击 x" + str(combo)) if combo >= 2 else ""
	growth_bar.max_value = target_growth
	growth_bar.value = growth

func show_float_text(text: String, world_position: Vector2) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 24)
	label.position = world_position - Vector2(20, 50)
	add_child(label)
	var tween := create_tween()
	tween.tween_property(label, "position", label.position + Vector2(0, -38), 0.5)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(label.queue_free)

func shake() -> void:
	var root := get_child(0)
	var tween := create_tween()
	tween.tween_property(root, "position", Vector2(8, 0), 0.04)
	tween.tween_property(root, "position", Vector2(-8, 0), 0.04)
	tween.tween_property(root, "position", Vector2.ZERO, 0.04)

func _make_label(text: String, font_size: int, pos: Vector2, parent: Control) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label
