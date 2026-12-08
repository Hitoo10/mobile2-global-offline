extends Node2D

@export var enemy_spawn_interval: float = 1.2
@export var enemy_speed: float = 350.0

var score: int = 0
var health: int = 3
var game_over: bool = false
var enemies: Array = []

@onready var score_label: Label = $UI/MarginContainer/VBoxContainer/ScoreLabel
@onready var health_label: Label = $UI/MarginContainer/VBoxContainer/HealthLabel
@onready var restart_button: Button = $UI/MarginContainer/VBoxContainer/RestartButton
@onready var player: CharacterBody2D = $Player

func _ready() -> void:
	randomize()
	_update_ui()
	restart_button.visible = false
	restart_button.pressed.connect(_restart_game)
	_spawn_enemy()

func _process(delta: float) -> void:
	if game_over:
		return
	
	var screen_size := get_viewport_rect().size
	player.global_position.x = clamp(player.global_position.x, 40, screen_size.x - 40)
	player.global_position.y = clamp(player.global_position.y, 40, screen_size.y - 120)
	
	var i := enemies.size() - 1
	while i >= 0:
		var enemy := enemies[i]
		if not is_instance_valid(enemy):
			enemies.remove_at(i)
			i -= 1
			continue
		if player.global_position.distance_to(enemy.global_position) < 35:
			_on_player_hit(enemy)
		i -= 1

func _spawn_enemy() -> void:
	if game_over:
		return
	
	var enemy := CharacterBody2D.new()
	enemy.name = "Enemy"
	
	var sprite := Sprite2D.new()
	sprite.color = Color(1, 0.2, 0.2)
	enemy.add_child(sprite)
	
	var col := CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = Vector2(40, 40)
	enemy.add_child(col)
	
	add_child(enemy)
	enemies.append(enemy)
	
	var screen_size := get_viewport_rect().size
	enemy.global_position = Vector2(randf_range(40, screen_size.x - 40), -40)
	
	var tween := get_tree().create_tween()
	tween.tween_property(enemy, "global_position:y", screen_size.y + 100, (screen_size.y + 140) / enemy_speed)
	tween.tween_callback(callable_(_on_enemy_reached_bottom).bind(enemy))
	tween.play()

func _on_enemy_reached_bottom(enemy: Node2D) -> void:
	if not is_instance_valid(enemy):
		return
	enemies.erase(enemy)
	score += 10
	enemy.queue_free()
	_update_ui()
	_spawn_enemy()

func _on_player_hit(enemy: Node2D) -> void:
	health -= 1
	enemy.queue_free()
	enemies.erase(enemy)
	_update_ui()
	if health <= 0:
		_game_over()
	else:
		_spawn_enemy()

func _update_ui() -> void:
	score_label.text = "Score: %d" % [score]
	health_label.text = "Health: %d" % [health]

func _game_over() -> void:
	game_over = true
	restart_button.visible = true
	player.queue_free()

func _restart_game() -> void:
	get_tree().reload_current_scene()