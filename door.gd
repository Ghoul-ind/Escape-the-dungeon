
extends Area2D

@export var next_scene: PackedScene

@onready var door_sprite: Sprite2D = $Sprite2D

var is_opening = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if is_opening:
		return

	if body is CharacterBody2D:
		is_opening = true

		# Show the opened door picture
		door_sprite.texture = load("res://addons/door_open_nowall.png")

		# Wait for the door to open
		await get_tree().create_timer(0.5).timeout

		# Change to the next scene
		if next_scene:
			get_tree().change_scene_to_packed(next_scene)
