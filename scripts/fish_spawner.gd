extends Node

signal fish_eaten(score: int, growth: float)
signal player_hurt

const FishEnemy = preload("res://scripts/fish_enemy.gd")

var world_rect := Rect2(Vector2.ZERO, Vector2(1280, 720))
var player
var spawn_timer := 0.0
var gold_timer := 0.0
var elapsed := 0.0
var max_fish_count := 30

func _process(delta: float) -> void:
	elapsed += delta
	spawn_timer -= delta
	gold_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = randf_range(0.55, 0.95)
		if _fish_count() < max_fish_count:
			var danger_chance: float = 0.0 if elapsed < 8.0 else clampf(0.10 + float(player.size_stage) * 0.03 + elapsed * 0.001, 0.10, 0.28)
			spawn_fish(FishEnemy.KIND_DANGER if randf() < danger_chance else FishEnemy.KIND_SMALL)
	if gold_timer <= 0.0:
		gold_timer = randf_range(9.0, 14.0)
		spawn_fish(FishEnemy.KIND_GOLD)

	for child in get_children():
		if child is Area2D:
			var distance: float = child.global_position.distance_to(player.global_position)
			if distance <= child.body_radius + player.body_radius:
				_resolve_contact(child)

func spawn_fish(kind: String) -> void:
	var fish := FishEnemy.new()
	fish.setup(kind, world_rect, player.size_stage)
	var from_left := randf() < 0.5
	var y := randf_range(70.0, world_rect.size.y - 70.0)
	fish.global_position = Vector2(-70.0 if from_left else world_rect.size.x + 70.0, y)
	var direction := Vector2.RIGHT if from_left else Vector2.LEFT
	direction = direction.rotated(randf_range(-0.28, 0.28)).normalized()
	fish.velocity = direction
	add_child(fish)

func _resolve_contact(fish: Area2D) -> void:
	if not is_instance_valid(fish):
		return
	if player.can_eat(fish.fish_size):
		fish_eaten.emit(fish.score_value, fish.growth_value)
		fish.queue_free()
	elif player.invincible_time <= 0.0:
		player_hurt.emit()
		var push: Vector2 = (player.global_position - fish.global_position).normalized()
		player.global_position += push * 36.0

func _fish_count() -> int:
	var count := 0
	for child in get_children():
		if child is Area2D:
			count += 1
	return count
