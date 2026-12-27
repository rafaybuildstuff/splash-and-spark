extends Area2D

@export var required_element: String = "fire" # "fire" for door fire, "water" for door water
@export var required_coins: int = 2 # 2 coins per player in level 1 (set to 0 to disable lock)
@export var step_time: float = 0.12

signal player_state_changed(element: String, inside: bool)
signal door_ready(element: String, is_ready: bool)

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var player_inside: bool = false
var door_open: bool = false
var is_fully_open: bool = false
var anim_version: int = 0

func _ready() -> void:
	add_to_group("portals")
	_set_anim_loop("idle", false)
	_set_anim_loop("open 1", false)
	_set_anim_loop("open 2", false)
	_set_anim_loop("opened", true)
	anim.play("idle")

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
	if not player_inside:
		return

	var unlocked := _has_required_coins()
	if unlocked and not door_open:
		_open_door()
	elif not unlocked and door_open:
		_close_door()

func _on_body_entered(body: Node2D) -> void:
	if not _matches_player(body) or player_inside:
		return

	player_inside = true
	player_state_changed.emit(required_element.to_lower(), true)

	if _has_required_coins():
		_open_door()

func _on_body_exited(body: Node2D) -> void:
	if not _matches_player(body) or not player_inside:
		return

	player_inside = false
	player_state_changed.emit(required_element.to_lower(), false)

	if door_open:
		_close_door()

func _open_door() -> void:
	door_open = true
	is_fully_open = false
	door_ready.emit(required_element.to_lower(), false)

	anim_version += 1
	var my_version := anim_version
	await _play_sequence(["open 1", "open 2", "opened"], my_version)

	if my_version == anim_version and player_inside and door_open:
		is_fully_open = true
		door_ready.emit(required_element.to_lower(), true)

func _close_door() -> void:
	door_open = false
	is_fully_open = false
	door_ready.emit(required_element.to_lower(), false)

	anim_version += 1
	var my_version := anim_version
	await _play_sequence(["open 2", "open 1", "idle"], my_version)

func _has_required_coins() -> bool:
	if required_coins <= 0:
		return true

	var hud := get_tree().get_first_node_in_group("coin_hud")
	if hud == null:
		return false

	var elem := required_element.to_lower()
	var count := 0

	if elem == "fire":
		count = _read_int_prop(hud, ["fire_coins", "fire_count", "fire_collected"])
	else:
		count = _read_int_prop(hud, ["water_coins", "water_count", "water_collected"])

	return count >= required_coins

func _read_int_prop(node: Object, names: Array[String]) -> int:
	for prop_name in names:
		var val = node.get(prop_name)
		if val != null:
			return int(val)
	return 0

func _play_sequence(steps: Array[String], my_version: int) -> void:
	for step_name in steps:
		if my_version != anim_version:
			return
		if anim.sprite_frames == null or not anim.sprite_frames.has_animation(step_name):
			continue

		anim.play(step_name)
		var frames := anim.sprite_frames.get_frame_count(step_name)
		var fps := maxf(anim.sprite_frames.get_animation_speed(step_name), 1.0)
		var wait_time := maxf(step_time, float(frames) / fps) if not anim.sprite_frames.get_animation_loop(step_name) else step_time

		await get_tree().create_timer(wait_time).timeout
		if my_version != anim_version:
			return

func _set_anim_loop(anim_name: String, should_loop: bool) -> void:
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation(anim_name):
		anim.sprite_frames.set_animation_loop(anim_name, should_loop)

func _matches_player(body: Node) -> bool:
	if body == null or not (body is CharacterBody2D):
		return false
	if "element" in body:
		return str(body.element).to_lower() == required_element.to_lower()
	var n := body.name.to_lower().replace(" ", "_")
	if required_element.to_lower() == "fire":
		return n == "player_1"
	return n == "player_2"
