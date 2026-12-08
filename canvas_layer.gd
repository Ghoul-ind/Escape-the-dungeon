extends CanvasLayer

@onready var message: Label = $Label

func _ready():
	message.modulate.a = 1.0

	# Wait 5 seconds
	await get_tree().create_timer(5.0).timeout

	# Fade out slowly over 2 seconds
	var tween = create_tween()
	tween.tween_property(message, "modulate:a", 0.0, 2.0)
