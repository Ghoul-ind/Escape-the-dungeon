extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -400.0
const GRAVITY = 980.0

# Animation names (must match SpriteFrames exactly)
const ANIM_WALK_RIGHT = "default"
const ANIM_WALK_LEFT = "default2"
const ANIM_IDLE = "default stop"
const ANIM_JUMP_RIGHT = "jump_right"
const ANIM_JUMP_LEFT = "jump_left"

@onready var anim = $AnimatedSprite2D
@onready var jump_sound = $JumpSound
@onready var walk_sound = $WalkSound

# Remember the direction the player last faced
var facing = "right"


func _ready():
	print("Animations found: ", anim.sprite_frames.get_animation_names())


func _physics_process(delta):
	# Gravity
	velocity.y += GRAVITY * delta

	# Jump with A button or Space
	var jump_pressed = Input.is_action_just_pressed("ui_accept") or Input.is_joy_button_pressed(0, JOY_BUTTON_A)

	if jump_pressed and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jump_sound.play()

	# Left/right movement
	var direction = Input.get_axis("ui_left", "ui_right")

	if abs(direction) < 0.2:
		direction = 0

	velocity.x = direction * SPEED

	# Remember facing direction
	if direction > 0:
		facing = "right"
	elif direction < 0:
		facing = "left"

	move_and_slide()

	update_animation(direction)
	update_walk_sound(direction)


func update_animation(direction):
	if not is_on_floor():
		if facing == "right":
			play_anim(ANIM_JUMP_RIGHT)
		else:
			play_anim(ANIM_JUMP_LEFT)

	elif direction > 0:
		play_anim(ANIM_WALK_RIGHT)

	elif direction < 0:
		play_anim(ANIM_WALK_LEFT)

	else:
		if anim.sprite_frames.has_animation(ANIM_IDLE):
			play_anim(ANIM_IDLE)
		else:
			anim.stop()
			anim.frame = 0


func update_walk_sound(direction):
	# Play footsteps only while walking on the ground
	if is_on_floor() and abs(direction) > 0.2:
		if not walk_sound.playing:
			walk_sound.play()
	else:
		walk_sound.stop()


func play_anim(anim_name):
	if anim.sprite_frames.has_animation(anim_name):
		if anim.animation != anim_name or not anim.is_playing():
			anim.play(anim_name)
	else:
		print("Missing animation: ", anim_name)
