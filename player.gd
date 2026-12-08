extends CharacterBody2D

@export var speed: float = 500.0
var target_position: Vector2 = Vector2.ZERO

func _physics_process(delta: float) -> void:
	if target_position == Vector2.ZERO:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	var direction = (target_position - global_position).normalized()
	velocity = direction * speed
	move_and_slide()
	
	if global_position.distance_to(target_position) < 10.0:
		target_position = Vector2.ZERO
		velocity = Vector2.ZERO

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			target_position = event.position
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			target_position = event.position