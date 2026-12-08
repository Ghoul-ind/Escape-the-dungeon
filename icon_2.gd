extends CharacterBody2D

const SPEED = 200.0
const RUN_SPEED = 320.0
const JUMP_VELOCITY = -400.0
const GRAVITY = 980.0
const MAX_JUMPS = 2

# Run limits
const RUN_DURATION = 5.0   # seconds you can run
const RUN_COOLDOWN = 8.0   # seconds run stays disabled afterwards

# Animation names (must match SpriteFrames exactly)
const ANIM_WALK_RIGHT = "default"
const ANIM_WALK_LEFT = "default2"
const ANIM_IDLE = "default stop"
const ANIM_JUMP_RIGHT = "jump_right"
const ANIM_JUMP_LEFT = "jump_left"
const ANIM_RUN_RIGHT = "run_right"
const ANIM_RUN_LEFT = "run_left"

@onready var anim = $AnimatedSprite2D
@onready var jump_sound = $JumpSound
@onready var walk_sound = $WalkSound

var facing = "right"
var jumps_left = MAX_JUMPS
var a_was_pressed = false

# Run state
var l3_was_pressed = false
var controller_run = false
var run_time_used = 0.0
var run_cooldown = 0.0


func _ready():
	print("Animations found: ", anim.sprite_frames.get_animation_names())


func _physics_process(delta):
	# Gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		jumps_left = MAX_JUMPS

	# Jump with A button or Space (A only counts on the moment it is pressed)
	var a_pressed = Input.is_joy_button_pressed(0, JOY_BUTTON_A)
	var a_just_pressed = a_pressed and not a_was_pressed
	a_was_pressed = a_pressed

	var jump_pressed = Input.is_action_just_pressed("ui_accept") or a_just_pressed

	if jump_pressed and jumps_left > 0:
		velocity.y = JUMP_VELOCITY
		jumps_left -= 1
		jump_sound.play()

	# Move left/right with joystick, D-pad or arrow keys
	var direction = Input.get_axis("ui_left", "ui_right")

	if abs(direction) < 0.2:
		direction = 0

	# Run: hold Shift (keyboard) or press the left joystick (controller)
	var l3_pressed = Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_STICK)
	var l3_just_pressed = l3_pressed and not l3_was_pressed
	l3_was_pressed = l3_pressed

	var shift_held = Input.is_key_pressed(KEY_SHIFT)
	var is_running = update_run(delta, direction, shift_held, l3_just_pressed)

	var current_speed = RUN_SPEED if is_running else SPEED
	velocity.x = direction * current_speed

	# Remember facing direction
	if direction > 0:
		facing = "right"
	elif direction < 0:
		facing = "left"

	move_and_slide()

	update_animation(direction, is_running)
	update_walk_sound(direction)


func update_run(delta, direction, shift_held, l3_just_pressed):
	# Run is disabled while the cooldown is counting down
	if run_cooldown > 0.0:
		run_cooldown -= delta
		controller_run = false
		return false

	# Pressing the left joystick starts a 5 second run
	if l3_just_pressed:
		controller_run = true

	var wants_run = controller_run or (shift_held and direction != 0)

	if wants_run:
		run_time_used += delta
		if run_time_used >= RUN_DURATION:
			# Out of run time: disable run for 8 seconds
			run_time_used = 0.0
			controller_run = false
			run_cooldown = RUN_COOLDOWN
			return false
	else:
		run_time_used = 0.0

	return wants_run and direction != 0


func update_animation(direction, is_running):
	if not is_on_floor():
		if facing == "right":
			play_anim(ANIM_JUMP_RIGHT)
		else:
			play_anim(ANIM_JUMP_LEFT)
	elif direction > 0:
		if is_running and anim.sprite_frames.has_animation(ANIM_RUN_RIGHT):
			play_anim(ANIM_RUN_RIGHT)
		else:
			play_anim(ANIM_WALK_RIGHT)
	elif direction < 0:
		if is_running and anim.sprite_frames.has_animation(ANIM_RUN_LEFT):
			play_anim(ANIM_RUN_LEFT)
		else:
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
