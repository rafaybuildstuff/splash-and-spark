extends Area2D

@export var bounce_velocity: float = -650.0 # Negative = UP
@onready var sprite: Sprite2D = $Sprite2D

var base_scale: Vector2

func _ready() -> void:
	base_scale = sprite.scale
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# Only allow player 1 (fire) to bounce
	if body.name == "player_1" or body.name == "player 1" or ("element" in body and body.element == "fire"):
		if "velocity" in body:
			body.velocity.y = bounce_velocity
			play_bounce_effect()

func play_bounce_effect() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2(base_scale.x * 1.25, base_scale.y * 0.75), 0.08)
	tween.tween_property(sprite, "scale", Vector2(base_scale.x * 0.9, base_scale.y * 1.15), 0.1)
	tween.tween_property(sprite, "scale", base_scale, 0.12)
