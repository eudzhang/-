extends Node2D

signal return_to_menu_requested
signal restart_requested

const PlayerFish = preload("res://scripts/player_fish.gd")
const FishEnemy = preload("res://scripts/fish_enemy.gd")
const FishSpawner = preload("res://scripts/fish_spawner.gd")
const Hud = preload("res://scripts/hud.gd")
const ResultPanel = preload("res://scripts/result_panel.gd")

const TARGET_GROWTH = 100.0
const TIME_LIMIT = 120.0

var player
var spawner: Node
var hud: CanvasLayer
var elapsed := 0.0
var score := 0
var combo := 0
var game_over := false
var world_size := Vector2(1280, 720)

func _ready() -> void:
	randomize()
	world_size = get_viewport_rect().size
	_create_ocean()
	_create_player()
	_create_spawner()
	_create_hud()
	hud.show_message("吃掉小鱼，长到阶段 5", "避开红色大鱼，金色鱼奖励更多")

func _process(delta: float) -> void:
	if game_over:
		return

	elapsed += delta
	var remaining := maxf(0.0, TIME_LIMIT - elapsed)
	var input_vector: Vector2 = hud.get_move_vector()
	var keyboard_vector: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if keyboard_vector.length() > input_vector.length():
		input_vector = keyboard_vector

	player.set_move_vector(input_vector)
	if hud.consume_dash_request() or Input.is_action_just_pressed("dash"):
		player.request_dash()

	hud.set_stats(score, player.growth, TARGET_GROWTH, player.size_stage, remaining, combo, player.health)

	if remaining <= 0.0:
		_finish(false, "时间耗尽")
	elif player.growth >= TARGET_GROWTH:
		_finish(true, "成长为海底霸主")

func add_score(amount: int, growth_amount: float) -> void:
	score += amount
	combo += 1
	var old_stage: int = player.size_stage
	player.add_growth(growth_amount)
	hud.show_float_text("+" + str(amount), player.global_position)
	if player.size_stage > old_stage:
		hud.show_message("阶段 " + str(player.size_stage), "现在可以吃掉更多鱼")

func damage_player() -> void:
	if not player.take_damage():
		return
	combo = 0
	hud.shake()
	hud.show_message("小心大鱼", "还剩 " + str(player.health) + " 次机会")
	if player.health <= 0:
		_finish(false, "被大鱼撞晕了")

func _finish(win: bool, reason: String) -> void:
	game_over = true
	spawner.set_process(false)
	var result := ResultPanel.new()
	result.setup(win, reason, score, combo)
	result.restart_pressed.connect(func(): restart_requested.emit())
	result.menu_pressed.connect(func(): return_to_menu_requested.emit())
	add_child(result)

func _create_ocean() -> void:
	var background := Node2D.new()
	background.name = "OceanBackground"
	background.set_script(preload("res://scripts/ocean_background.gd"))
	add_child(background)

func _create_player() -> void:
	player = PlayerFish.new()
	player.global_position = world_size * 0.5
	player.world_rect = Rect2(Vector2.ZERO, world_size)
	add_child(player)

func _create_spawner() -> void:
	spawner = FishSpawner.new()
	spawner.world_rect = Rect2(Vector2.ZERO, world_size)
	spawner.player = player
	spawner.fish_eaten.connect(add_score)
	spawner.player_hurt.connect(damage_player)
	add_child(spawner)

	for i in 16:
		spawner.spawn_fish(FishEnemy.KIND_SMALL)
	spawner.spawn_fish(FishEnemy.KIND_GOLD)

func _create_hud() -> void:
	hud = Hud.new()
	add_child(hud)
