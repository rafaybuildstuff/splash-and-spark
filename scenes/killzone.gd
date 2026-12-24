extends Area2D

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("players") or not body.has_method("die"):
		return

	# lava kills player_2 (water)
	if name == "lava":
		if body.name == "player_2" or body.name == "player 2" or ("element" in body and body.element == "water"):
			body.die()

	# water kills player_1 (fire)
	elif name == "water":
		if body.name == "player_1" or body.name == "player 1" or ("element" in body and body.element == "fire"):
			body.die()
