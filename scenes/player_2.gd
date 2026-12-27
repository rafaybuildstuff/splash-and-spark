extends CharacterBody2D

@export var speed: float = 240.0
@export var jump_velocity: float = -420.0
@export var element: String = "water"
@export var respawn_grace_time: float = 0.5

@export var move_left: String = "p2_left"
@export var move_right: String = "p2_right"
@export var jump_action: String = "p2_jump"

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var last_dir: int = 0
var is_dead: bool = false
var start_pos: Vector2
var base_anim_pos: Vector2
var death_tween: Tween
var respawn_timer: float = 0.0

func _ready() -> void:
	add_to_group("players")
	start_pos = global_position
	base_anim_pos = anim.position

func _physics_process(delta: float) -> void:
	if respawn_timer > 0.0:
		respawn_timer = maxf(respawn_timer - delta, 0.0)

	if is_dead:
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed(jump_action) and is_on_floor():
		velocity.y = jump_velocity

	var direction: float = Input.get_axis(move_left, move_right)
	if direction != 0.0:
		velocity.x = direction * speed
		last_dir = -1 if direction < 0.0 else 1
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)

	move_and_slide()
	update_animation(direction)

func update_animation(direction: float) -> void:
	if not is_on_floor():
		anim.play("jump")
	elif direction < 0.0:
		anim.play("walking left")
	elif direction > 0.0:
		anim.play("walking right")
	else:
		if last_dir < 0:
			anim.play("left idle")
		elif last_dir > 0:
			anim.play("right idle")
		else:
			anim.play("idle")

func die(triggered_by_other: bool = false) -> void:
	if is_dead or respawn_timer > 0.0:
		return

	is_dead = true
	velocity = Vector2.ZERO
	collision.set_deferred("disabled", true)

	if not triggered_by_other:
		for p in get_tree().get_nodes_in_group("players"):
			if p != self and p.has_method("die"):
				p.call("die", true)

	if death_tween and death_tween.is_valid():
		death_tween.kill()

	anim.stop()
	anim.play("dying")

	death_tween = create_tween().set_parallel(true)
	death_tween.tween_property(anim, "scale", Vector2(1.3, 1.3), 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	death_tween.tween_property(anim, "position:y", base_anim_pos.y - 12.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	death_tween.tween_property(anim, "modulate:a", 0.0, 0.45).set_ease(Tween.EASE_IN)

	await death_tween.finished

	if not triggered_by_other:
		var screen = get_tree().get_first_node_in_group("game_over")
		if screen and screen.has_method("show_game_over"):
			screen.call("show_game_over", element)

func respawn() -> void:
	if death_tween and death_tween.is_valid():
		death_tween.kill()

	global_position = start_pos
	velocity = Vector2.ZERO
	last_dir = 0

	anim.stop()
	anim.position = base_anim_pos
	anim.scale = Vector2.ONE
	anim.modulate = Color(1.0, 1.0, 1.0, 1.0)
	anim.play("idle")

	respawn_timer = respawn_grace_time
	collision.set_deferred("disabled", false)
	is_dead = false
