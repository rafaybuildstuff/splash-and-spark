extends AnimatableBody2D
@export var move_distance: float = 145.0 # Positive = UP in Godot 2D, Negative = DOWN
@export var move_speed: float = 90.0
var start_pos: Vector2
var end_pos: Vector2
var active_buttons: Array[Node] = []
func _ready() -> void:
	sync_to_physics = true
	start_pos = global_position
	end_pos = start_pos + Vector2(0.0, -move_distance)
func _physics_process(delta: float) -> void:
	for i in range(active_buttons.size() - 1, -1, -1):
		if not is_instance_valid(active_buttons[i]):
			active_buttons.remove_at(i)
	var target_pos: Vector2 = end_pos if active_buttons.size() > 0 else start_pos
	global_position = global_position.move_toward(target_pos, move_speed * delta)
func set_button_pressed(button: Node, is_pressed: bool) -> void:
	if is_pressed:
		if not active_buttons.has(button):
			active_buttons.append(button)
	else:
		active_buttons.erase(button)
