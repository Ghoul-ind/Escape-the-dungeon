extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -400.0

# Uses the project's default gravity (Project Settings > Physics > 2D)
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")


func _physics_process(delta):
	# Gravity: pull down while in the air
	if not is_on_floor():
		velocity.y += gravity * delta

	# Jump: A button on the gamepad (or Space on keyboard)
	if Input.is_action_just_pressed("ui_jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Left/right: left joystick, D-pad, or arrow keys
	var direction = Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * SPEED

	move_and_slide()
