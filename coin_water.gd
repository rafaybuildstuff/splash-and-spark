extends Area2D

@export var required_element: String = "fire" # "fire" for player 1, "water" for player 2
@export var value: int = 1
@export var bob_height: float = 4.0
@export var bob_speed: float = 3.0

var collected: bool = false
var base_y: float
var time_passed: float = 0.0

func _ready() -> void:
	base_y = position.y
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if collected:
		return
	# Gentle floating bob animation
	time_passed += delta
	position.y = base_y + sin(time_passed * bob_speed) * bob_height

func _on_body_entered(body: Node2D) -> void:
	if collected or body == null:
		return
	if not (body is CharacterBody2D):
		return

	if _matches_player(body):
		collected = true
		var hud = get_tree().get_first_node_in_group("hud")
		if hud:
			hud.add_coin(required_element.to_lower(), value)
		_play_collect_effect()

func _matches_player(body: Node) -> bool:
	if "element" in body:
		return str(body.element).to_lower() == required_element.to_lower()
	var n := body.name.to_lower().replace(" ", "_")
	if required_element.to_lower() == "fire":
		return n == "player_1"
	return n == "player_2"

func _play_collect_effect() -> void:
	set_deferred("monitoring", false)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "position:y", position.y - 16.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.25)
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	await tween.finished
	queue_free()
