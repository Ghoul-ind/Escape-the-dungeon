extends AnimatableBody2D

@export var move_offset: Vector2 = Vector2(200, 0)  # how far it moves (x, y)
@export var duration: float = 0.2                  # seconds for one way
@export var wait_time: float = 0.2                   # pause at each end

func _ready() -> void:
	var start := global_position
	var end := start + move_offset

	var tween := create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)

	tween.tween_property(self, "global_position", end, duration)
	tween.tween_interval(wait_time)
	tween.tween_property(self, "global_position", start, duration)
	tween.tween_interval(wait_time)
