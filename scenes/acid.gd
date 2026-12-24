extends Area2D

@export var kill_both: bool = true
@export var kills_element: String = "" # Leave empty to kill everyone; set "fire" or "water" if kill_both is false

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body == null or not body.has_method("die"):
		return

	if kill_both or kills_element.is_empty():
		body.call("die")
		return

	if "element" in body and str(body.element).to_lower() == kills_element.to_lower():
		body.call("die")
