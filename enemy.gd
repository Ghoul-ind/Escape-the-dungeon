
extends CharacterBody2D

@export var speed: float = 100.0
@export var player: CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var detection_area: Area2D = $Area2D

func _ready():
	if anim.sprite_frames != null:
		print("Animations: ", anim.sprite_frames.get_animation_names())
		if anim.sprite_frames.has_animation("goblin_walk"):
			anim.play("goblin_walk")
		else:
			print("ERROR: Create an animation named goblin_walk!")

	detection_area.body_entered.connect(_on_body_entered)

func _physics_process(_delta):
	if not is_instance_valid(player):
		velocity.x = 0
		move_and_slide()
		return

	var difference = player.global_position.x - global_position.x

	if abs(difference) > 5:
		velocity.x = sign(difference) * speed
		anim.flip_h = difference < 0
	else:
		velocity.x = 0

	move_and_slide()

func _on_body_entered(body):
	if body == player:
		get_tree().reload_current_scene()
