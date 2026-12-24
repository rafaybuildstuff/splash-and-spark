extends Area2D

@export var player_name: String = "player 2"
@export var pressed_anim: String = "pressed"
@export var idle_anim: String = "idle"

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var platform: AnimatableBody2D
var count: int = 0

func _ready() -> void:
	platform = get_tree().get_first_node_in_group("elevator") as AnimatableBody2D
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)
	_set_state(false)

func _on_enter(body: Node) -> void:
	if body.name.to_lower() != player_name.to_lower():
		return
	count += 1
	_set_state(true)

func _on_exit(body: Node) -> void:
	if body.name.to_lower() != player_name.to_lower():
		return
	count = max(count - 1, 0)
	_set_state(count > 0)

func _set_state(is_down: bool) -> void:
	if platform != null:
		platform.pressed = is_down
	if anim != null and anim.sprite_frames != null:
		var target := pressed_anim if is_down else idle_anim
		if anim.sprite_frames.has_animation(target):
			anim.play(target)
