extends CanvasLayer

signal restart_pressed
signal menu_pressed

func setup(win: bool, reason: String, score: int, combo: int) -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -270
	panel.offset_right = 270
	panel.offset_top = -175
	panel.offset_bottom = 175
	root.add_child(panel)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)

	var title := Label.new()
	title.text = "胜利" if win else "失败"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	box.add_child(title)

	var detail := Label.new()
	detail.text = reason + "\n分数：" + str(score) + "\n最大连击：" + str(combo)
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.add_theme_font_size_override("font_size", 22)
	box.add_child(detail)

	var restart := Button.new()
	restart.text = "再来一局"
	restart.custom_minimum_size = Vector2(260, 62)
	restart.add_theme_font_size_override("font_size", 23)
	restart.pressed.connect(func(): restart_pressed.emit())
	box.add_child(restart)

	var menu := Button.new()
	menu.text = "返回主界面"
	menu.custom_minimum_size = Vector2(260, 62)
	menu.add_theme_font_size_override("font_size", 23)
	menu.pressed.connect(func(): menu_pressed.emit())
	box.add_child(menu)
