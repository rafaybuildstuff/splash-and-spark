extends Node2D

@export var deadzone_px: float = 10.0
@export var full_tilt_offset_px: float = 85.0
@export var max_tilt_angle_deg: float = 20.0
@export var tilt_speed: float = 7.0
@export var return_speed: float = 3.5

# Left side down = negative angle, Right side down = positive angle.
# Toggle to true ONLY if your sprite frames are mirrored.
@export var flip_visual_frames: bool = false

# Stronger slope sliding tuning
@export var slide_accel: float = 1800.0
@export var max_slide_speed: float = 360.0
@export var min_slide_angle_deg: float = 2.0
@export var floor_grace_time: float = 0.12

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var plank_collider: AnimatableBody2D = $PlankCollider
@onready var detection_area: Area2D = $DetectionArea

var players_on_board: Array[CharacterBody2D] = []
var floor_timers: Dictionary = {}
var current_angle_deg: float = 0.0
var current_anim_name: String = ""

func _ready() -> void:
	if anim:
		anim.stop()
	if plank_collider:
		plank_collider.sync_to_physics = true
	if detection_area:
		if not detection_area.body_entered.is_connected(_on_body_entered):
			detection_area.body_entered.connect(_on_body_entered)
		if not detection_area.body_exited.is_connected(_on_body_exited):
			detection_area.body_exited.connect(_on_body_exited)
	_apply_state(0.0)

func _physics_process(delta: float) -> void:
	_prune_invalid_players()

	var target_deg: float = 0.0
	if not players_on_board.is_empty():
		var avg_offset: float = 0.0
		for p in players_on_board:
			avg_offset += (p.global_position.x - global_position.x)
		avg_offset /= float(players_on_board.size())

		if absf(avg_offset) > deadzone_px:
			var effective_offset := avg_offset - signf(avg_offset) * deadzone_px
			var ratio := clampf(effective_offset / maxf(full_tilt_offset_px, 1.0), -1.0, 1.0)
			target_deg = ratio * max_tilt_angle_deg

	var lerp_rate := tilt_speed if not players_on_board.is_empty() else return_speed
	current_angle_deg = lerpf(current_angle_deg, target_deg, minf(1.0, lerp_rate * delta))

	_apply_state(current_angle_deg)
	_slide_players(delta)

func _apply_state(angle_deg: float) -> void:
	if plank_collider:
		plank_collider.rotation = deg_to_rad(angle_deg)

	var visual_deg := -angle_deg if flip_visual_frames else angle_deg
	var next_anim := _pick_anim_for_angle(visual_deg)

	if anim and anim.sprite_frames and anim.sprite_frames.has_animation(next_anim):
		if current_anim_name != next_anim:
			current_anim_name = next_anim
			anim.animation = next_anim
			anim.frame = 0
			anim.stop()

func _pick_anim_for_angle(angle_deg: float) -> String:
	if angle_deg <= -13.0:
		return "tilt_left_high"
	if angle_deg <= -4.5:
		return "tilt_left_low"
	if angle_deg >= 13.0:
		return "tilt_right_high"
	if angle_deg >= 4.5:
		return "tilt_right_low"
	return "flat"

func _slide_players(delta: float) -> void:
	if absf(current_angle_deg) < min_slide_angle_deg:
		return

	var dir := signf(current_angle_deg) # -1 = slide left, +1 = slide right
	var strength := clampf(absf(current_angle_deg) / max_tilt_angle_deg, 0.25, 1.0)

	for p in players_on_board:
		if not is_instance_valid(p):
			continue

		var id := p.get_instance_id()
		if p.is_on_floor():
			floor_timers[id] = floor_grace_time
		else:
			floor_timers[id] = maxf(float(floor_timers.get(id, 0.0)) - delta, 0.0)

		if float(floor_timers.get(id, 0.0)) > 0.0:
			var target_vel_x := dir * max_slide_speed * strength
			p.velocity.x = move_toward(p.velocity.x, target_vel_x, slide_accel * strength * delta)

func _prune_invalid_players() -> void:
	for i in range(players_on_board.size() - 1, -1, -1):
		var p := players_on_board[i]
		if not is_instance_valid(p) or not p.is_inside_tree():
			floor_timers.erase(p.get_instance_id() if p else -1)
			players_on_board.remove_at(i)

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.is_in_group("players"):
		if not players_on_board.has(body):
			players_on_board.append(body)
			floor_timers[body.get_instance_id()] = floor_grace_time

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		floor_timers.erase(body.get_instance_id())
		if players_on_board.has(body):
			players_on_board.erase(body)
