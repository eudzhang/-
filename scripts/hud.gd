extends CanvasLayer

const VirtualJoystick = preload("res://scripts/virtual_joystick.gd")

var score_label: Label
var stage_label: Label
var time_label: Label
var combo_label: Label
var health_label: Label
var target_label: Label
var message_title: Label
var message_body: Label
var growth_bar: ProgressBar
var joystick: Control
var dash_button: Button
var dash_requested := false
var message_tween: Tween

func _ready() -> void:
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	score_label = _make_label("分数 0", 26, Vector2(34, 24), root)
	stage_label = _make_label("阶段 1", 22, Vector2(34, 62), root)
	health_label = _make_label("生命 3", 22, Vector2(34, 96), root)
	time_label = _make_label("120s", 28, Vector2(0, 22), root)
	time_label.anchor_left = 0.5
	time_label.anchor_right = 0.5
	time_label.offset_left = -70
	time_label.offset_right = 70
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	combo_label = _make_label("", 24, Vector2(34, 130), root)

	target_label = _make_label("目标：成长到阶段 5", 22, Vector2(0, 22), root)
	target_label.anchor_left = 0.5
	target_label.anchor_right = 0.5
	target_label.offset_left = -250
	target_label.offset_right = 250
	target_label.offset_top = 96
	target_label.offset_bottom = 126
	target_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	growth_bar = ProgressBar.new()
	growth_bar.min_value = 0.0
	growth_bar.max_value = 100.0
	growth_bar.value = 0.0
	growth_bar.show_percentage = false
	growth_bar.anchor_left = 0.5
	growth_bar.anchor_right = 0.5
	growth_bar.offset_left = -260
	growth_bar.offset_right = 260
	growth_bar.offset_top = 62
	growth_bar.offset_bottom = 90
	root.add_child(growth_bar)

	joystick = VirtualJoystick.new()
	joystick.anchor_left = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 44
	joystick.offset_top = -236
	joystick.offset_right = 236
	joystick.offset_bottom = -44
	root.add_child(joystick)

	dash_button = Button.new()
	dash_button.text = "冲刺"
	dash_button.custom_minimum_size = Vector2(132, 132)
	dash_button.anchor_left = 1.0
	dash_button.anchor_right = 1.0
	dash_button.anchor_top = 1.0
	dash_button.anchor_bottom = 1.0
	dash_button.offset_left = -198
	dash_button.offset_right = -66
	dash_button.offset_top = -186
	dash_button.offset_bottom = -54
	dash_button.add_theme_font_size_override("font_size", 24)
	dash_button.pressed.connect(func(): dash_requested = true)
	root.add_child(dash_button)

	var message_box := PanelContainer.new()
	message_box.name = "MessageBox"
	message_box.modulate.a = 0.0
	message_box.anchor_left = 0.5
	message_box.anchor_right = 0.5
	message_box.anchor_top = 0.22
	message_box.anchor_bottom = 0.22
	message_box.offset_left = -230
	message_box.offset_right = 230
	message_box.offset_top = -38
	message_box.offset_bottom = 46
	root.add_child(message_box)

	var message_stack := VBoxContainer.new()
	message_stack.alignment = BoxContainer.ALIGNMENT_CENTER
	message_stack.add_theme_constant_override("separation", 4)
	message_box.add_child(message_stack)

	message_title = Label.new()
	message_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_title.add_theme_font_size_override("font_size", 28)
	message_stack.add_child(message_title)

	message_body = Label.new()
	message_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_body.add_theme_font_size_override("font_size", 18)
	message_stack.add_child(message_body)

func get_move_vector() -> Vector2:
	return joystick.get_vector()

func consume_dash_request() -> bool:
	var was_requested := dash_requested
	dash_requested = false
	return was_requested

func set_stats(score: int, growth: float, target_growth: float, stage: int, remaining: float, combo: int, health: int) -> void:
	score_label.text = "分数 " + str(score)
	stage_label.text = "阶段 " + str(stage)
	health_label.text = "生命 " + str(health)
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

func show_message(title: String, body: String) -> void:
	var message_box := get_child(0).get_node("MessageBox") as Control
	message_title.text = title
	message_body.text = body
	if message_tween != null and message_tween.is_valid():
		message_tween.kill()
	message_box.modulate.a = 0.0
	message_box.scale = Vector2(0.96, 0.96)
	message_tween = create_tween()
	message_tween.tween_property(message_box, "modulate:a", 1.0, 0.16)
	message_tween.parallel().tween_property(message_box, "scale", Vector2.ONE, 0.16)
	message_tween.tween_interval(1.25)
	message_tween.tween_property(message_box, "modulate:a", 0.0, 0.24)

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
