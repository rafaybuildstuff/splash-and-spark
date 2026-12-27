extends CharacterBody2D

@export var max_horizontal_gap: float = 95.0
@export var max_speed_diff: float = 130.0
@export var head_offset: Vector2 = Vector2(0.0, -34.0)
@export var slip_grace_time: float = 0.22
@export var game_over_delay: float = 0.55
@export var drop_action: String = "drop_block"   # Set in Input Map (e.g., E key)
@export var pickup_cooldown: float = 0.4         # Brief delay before picking up again
@export var break_pitch_jitter: float = 0.08     # Slight random pitch variation

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var pickup_zone: Area2D = $PickupZone
@onready var break_sfx: AudioStreamPlayer = $BreakSFX

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var p1: CharacterBody2D
var p2: CharacterBody2D
var is_carried: bool = false
var is_broken: bool = false
var slip_timer: float = 0.0
var cooldown_timer: float = 0.0
var placed_safely: bool = false

func _ready() -> void:
	add_to_group("carry_blocks")
	if anim and anim.sprite_frames and anim.sprite_frames.has_animation("idle"):
		anim.play("idle")
	_find_players()

func _find_players() -> void:
	for p in get_tree().get_nodes_in_group("players"):
		if not (p is CharacterBody2D):
			continue
		var elem := str(p.get("element")).to_lower()
		if elem == "fire" or p.name.to_lower().replace(" ", "_") == "player_1":
			p1 = p
		elif elem == "water" or p.name.to_lower().replace(" ", "_") == "player_2":
			p2 = p

func _physics_process(delta: float) -> void:
	if is_broken:
		return

	if cooldown_timer > 0.0:
		cooldown_timer = maxf(cooldown_timer - delta, 0.0)

	if p1 == null or p2 == null:
		_find_players()

	if not is_carried:
		if cooldown_timer <= 0.0:
			_try_pickup()
		_apply_fall(delta)
		return

	if p1.get("is_dead") == true or p2.get("is_dead") == true:
		_drop_and_break()
		return

	if InputMap.has_action(drop_action) and Input.is_action_just_pressed(drop_action):
		_put_down_safely()
		return

	var gap_x := absf(p1.global_position.x - p2.global_position.x)
	var speed_diff := absf(p1.velocity.x - p2.velocity.x)
	var out_of_sync := gap_x > max_horizontal_gap or speed_diff > max_speed_diff

	if out_of_sync:
		slip_timer += delta
		if slip_timer >= slip_grace_time:
			_drop_and_break()
			return
	else:
		slip_timer = maxf(slip_timer - delta * 2.0, 0.0)

	var midpoint := (p1.global_position + p2.global_position) * 0.5 + head_offset
	global_position = global_position.lerp(midpoint, minf(1.0, 18.0 * delta))
	velocity = Vector2.ZERO

func _put_down_safely() -> void:
	is_carried = false
	placed_safely = true
	slip_timer = 0.0
	cooldown_timer = pickup_cooldown
	velocity = Vector2.ZERO
	if collision:
		collision.set_deferred("disabled", false)

func _try_pickup() -> void:
	if p1 == null or p2 == null or pickup_zone == null:
		return

	var bodies := pickup_zone.get_overlapping_bodies()
	if bodies.has(p1) and bodies.has(p2):
		is_carried = true
		placed_safely = false
		slip_timer = 0.0
		if collision:
			collision.set_deferred("disabled", true)

func _apply_fall(delta: float) -> void:
	velocity.y += gravity * delta
	move_and_slide()

	if not is_carried and is_on_floor():
		if placed_safely:
			velocity.y = 0.0
		elif velocity.y > 120.0:
			_drop_and_break()

func _drop_and_break() -> void:
	if is_broken:
		return
	is_carried = false
	is_broken = true
	velocity = Vector2.ZERO

	if collision:
		collision.set_deferred("disabled", true)

	if break_sfx and break_sfx.stream:
		break_sfx.pitch_scale = randf_range(1.0 - break_pitch_jitter, 1.0 + break_pitch_jitter)
		break_sfx.play()

	if anim and anim.sprite_frames and anim.sprite_frames.has_animation("broken"):
		anim.play("broken")

	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "position:y", position.y + 16.0, 0.35).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "modulate:a", 0.0, 0.45).set_delay(0.15)
	await tween.finished

	await get_tree().create_timer(game_over_delay).timeout
	var screen := get_tree().get_first_node_in_group("game_over")
	if screen != null and screen.has_method("show_game_over"):
		screen.call("show_game_over", "block_broken")
	else:
		get_tree().reload_current_scene()
