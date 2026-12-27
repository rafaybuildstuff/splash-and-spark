extends Node2D

@export_file("*.tscn") var next_scene_path: String = "res://scenes/level_2.tscn"
@export var fade_duration: float = 0.65

var fire_ready: bool = false
var water_ready: bool = false
var level_cleared: bool = false

func _ready() -> void:
	if next_scene_path == "":
		push_warning("Set next_scene_path on level_1.gd")

	for p in get_tree().get_nodes_in_group("portals"):
		if p.has_signal("door_ready") and not p.door_ready.is_connected(_on_door_ready):
			p.door_ready.connect(_on_door_ready)

func _on_door_ready(element: String, is_ready: bool) -> void:
	if level_cleared:
		return

	var elem := element.to_lower()
	if elem == "fire":
		fire_ready = is_ready
	elif elem == "water":
		water_ready = is_ready

	if fire_ready and water_ready:
		level_cleared = true
		_freeze_players()
		await _fade_and_change_scene()

func _freeze_players() -> void:
	for p in get_tree().get_nodes_in_group("players"):
		if p is CharacterBody2D:
			p.velocity = Vector2.ZERO
			p.set_physics_process(false)

func _fade_and_change_scene() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)

	var rect := ColorRect.new()
	rect.color = Color(0.0, 0.0, 0.0, 0.0)
	rect.mouse_filter = Control.MOUSE_FILTER_STOP

	var vp_size := get_viewport().get_visible_rect().size
	if vp_size == Vector2.ZERO:
		vp_size = Vector2(1280, 720)
	rect.position = Vector2.ZERO
	rect.size = vp_size
	layer.add_child(rect)

	var tween := create_tween()
	tween.tween_property(rect, "color:a", 1.0, fade_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished

	if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		get_tree().change_scene_to_file(next_scene_path)
	else:
		push_error("Invalid next_scene_path: " + next_scene_path)
