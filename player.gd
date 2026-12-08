
extends CharacterBody2D

@export var speed: float = 200.0
@export var gravity: float = 900.0
@export var jump_velocity: float = -350.0

@onready var anim = $AnimatedSprite2D

func _physics_process(delta):
	var direction = Vector2.ZERO

	direction.x = Input.get_axis("ui_left", "ui_right")
	direction.y = Input.get_axis("ui_up", "ui_down")

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# Horizontal movement
	velocity.x = direction.x * speed

	move_and_slide()

	# Walking animation
	if direction.x != 0:
		anim.play("walk")
	else:
		anim.stop()
		anim.frame = 0
