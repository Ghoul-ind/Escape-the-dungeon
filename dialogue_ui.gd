
extends CanvasLayer

const DIALOGUE_DELAY = 3.0
const DIALOGUE_DURATION = 4.0

@onready var dialogue_box = get_node_or_null("DialogueBox")
@onready var dialogue_label = get_node_or_null("DialogueBox/DialogueLabel")


func _ready():
	if dialogue_box == null or dialogue_label == null:
		push_error("Check your node names and DialogueUI scene tree!")
		return

	hide()

	await get_tree().create_timer(DIALOGUE_DELAY).timeout

	dialogue_label.text = "You finally woke up... This dungeon is not what it seems."
	show()

	await get_tree().create_timer(DIALOGUE_DURATION).timeout

	hide()
