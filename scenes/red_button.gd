extends Area2D

@export var platform: Node2D
@export var required_element: String = "fire" # "fire" for red button, "water" for blue button
@export var move_distance: float = 145.0 # Positive = UP in Godot 2D
@export var move_speed: float = 90.0

@export var pressed_anim: String = "pressed"
@export var released_anim: String = "idle"

@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")

var active_bodies: int = 0
var start_pos: Vector2
var top_pos: Vector2
var has_platform: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	if platform != null:
		if platform is AnimatableBody2D:
			(platform as AnimatableBody2D).sync_to_physics = false
		start_pos = platform.global_position
		top_pos = start_pos + Vector2(0.0, -absf(move_distance))
		has_platform = true

	_play_anim(false)

func _physics_process(delta: float) -> void:
	if not has_platform or platform == null:
		return
	var target: Vector2 = top_pos if active_bodies > 0 else start_pos
	platform.global_position = platform.global_position.move_toward(target, move_speed * delta)

func _on_body_entered(body: Node2D) -> void:
	if not _matches_player(body):
		return
	active_bodies += 1
	_play_anim(true)

func _on_body_exited(body: Node2D) -> void:
	if not _matches_player(body):
		return
	active_bodies = max(active_bodies - 1, 0)
	_play_anim(active_bodies > 0)

func _matches_player(body: Node) -> bool:
	if body == null or not (body is CharacterBody2D):
		return false
	if "element" in body:
		return str(body.element).to_lower() == required_element.to_lower()
	return false

func _play_anim(is_pressed: bool) -> void:
	if anim == null or anim.sprite_frames == null:
		return
	var target: String = pressed_anim if is_pressed else released_anim
	if anim.sprite_frames.has_animation(target) and anim.animation != target:
		anim.play(target)
