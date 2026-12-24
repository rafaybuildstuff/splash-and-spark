extends Area2D
@export var target: Node2D
@export var required_element: String = "fire" # "fire" for red button, "water" for blue button
@export var pressed_anim: String = "pressed"
@export var released_anim: String = "idle"
@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
var bodies_on_button: Array[Node2D] = []
func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)
	_set_pressed(false)
func _on_body_entered(body: Node2D) -> void:
	if not _matches_player(body):
		return
	if not bodies_on_button.has(body):
		bodies_on_button.append(body)
	_set_pressed(true)
func _on_body_exited(body: Node2D) -> void:
	if not _matches_player(body):
		return
	bodies_on_button.erase(body)
	_set_pressed(bodies_on_button.size() > 0)
func _matches_player(body: Node) -> bool:
	if body == null or not (body is CharacterBody2D):
		return false
	if "element" in body:
		return str(body.element).to_lower() == required_element.to_lower()
	return false
func _set_pressed(is_pressed: bool) -> void:
	if target != null and target.has_method("set_button_pressed"):
		target.set_button_pressed(self, is_pressed)
	_play_anim(is_pressed)
func _play_anim(is_pressed: bool) -> void:
	if anim == null or anim.sprite_frames == null:
		return
	var anim_name: String = pressed_anim if is_pressed else released_anim
	if anim.sprite_frames.has_animation(anim_name) and anim.animation != anim_name:
		anim.play(anim_name)
