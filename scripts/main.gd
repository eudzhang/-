extends Node

const LevelScene = preload("res://scripts/level.gd")

var current_screen: Node

func _ready() -> void:
	_register_desktop_input()
	show_main_menu()

func show_main_menu() -> void:
	_clear_screen()
	var menu := Control.new()
	menu.name = "MainMenu"
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	current_screen = menu

	var background := ColorRect.new()
	background.color = Color(0.03, 0.33, 0.43)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(background)

	var title := Label.new()
	title.text = "大鱼吃小鱼"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	title.anchor_left = 0.0
	title.anchor_right = 1.0
	title.anchor_top = 0.12
	title.anchor_bottom = 0.24
	menu.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "吃掉更小的鱼，躲开更大的鱼，成长为海底霸主"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 24)
	subtitle.anchor_left = 0.0
	subtitle.anchor_right = 1.0
	subtitle.anchor_top = 0.26
	subtitle.anchor_bottom = 0.34
	menu.add_child(subtitle)

	var start_button := Button.new()
	start_button.text = "开始原型关卡"
	start_button.custom_minimum_size = Vector2(320, 86)
	start_button.anchor_left = 0.5
	start_button.anchor_right = 0.5
	start_button.anchor_top = 0.55
	start_button.anchor_bottom = 0.55
	start_button.offset_left = -160
	start_button.offset_right = 160
	start_button.offset_top = -43
	start_button.offset_bottom = 43
	start_button.add_theme_font_size_override("font_size", 26)
	start_button.pressed.connect(start_game)
	menu.add_child(start_button)

	var tip := Label.new()
	tip.text = "移动端：左下摇杆 + 右下冲刺。电脑测试：WASD + 空格。"
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.add_theme_font_size_override("font_size", 18)
	tip.anchor_left = 0.0
	tip.anchor_right = 1.0
	tip.anchor_top = 0.76
	tip.anchor_bottom = 0.84
	menu.add_child(tip)

func start_game() -> void:
	_clear_screen()
	var level := LevelScene.new()
	level.name = "Level"
	level.return_to_menu_requested.connect(show_main_menu)
	level.restart_requested.connect(start_game)
	add_child(level)
	current_screen = level

func _clear_screen() -> void:
	if current_screen != null:
		current_screen.queue_free()
		current_screen = null

func _register_desktop_input() -> void:
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_up", KEY_W)
	_add_key_action("move_down", KEY_S)
	_add_key_action("dash", KEY_SPACE)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)

	for event in InputMap.action_get_events(action_name):
		if event is InputEventKey and event.keycode == keycode:
			return

	var key_event := InputEventKey.new()
	key_event.keycode = keycode
	InputMap.action_add_event(action_name, key_event)
