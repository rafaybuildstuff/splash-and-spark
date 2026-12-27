extends Node2D

@export var fade_duration: float = 0.8
@export var text_fade_duration: float = 0.7

var fire_ready: bool = false
var water_ready: bool = false
var level_cleared: bool = false

var story_lines: Array[String] = [
	"THEY MADE IT!",
	"After slippery seesaws and way too many\n\"STOP MOVING SO FAST!\" moments,\nSpark and Splash carried the stone to the top.",
	"Turns out it was just a really heavy doorstop—\nbut hey, they didn't drop it.\nOpposites really can beat anything…\nif they walk at the same speed.",
	"THE END\n(Now go thank your co-op partner.)"
]

func _ready() -> void:
	_connect_portals()
	await get_tree().process_frame
	_connect_portals()

func _connect_portals() -> void:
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
		await _fade_and_show_story()

func _freeze_players() -> void:
	for p in get_tree().get_nodes_in_group("players"):
		if p is CharacterBody2D:
			p.velocity = Vector2.ZERO
			p.set_physics_process(false)

func _fade_and_show_story() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)

	var vp_size := get_viewport().get_visible_rect().size
	if vp_size == Vector2.ZERO:
		vp_size = Vector2(1280, 720)

	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.0)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	bg.position = Vector2.ZERO
	bg.size = vp_size
	layer.add_child(bg)

	var bg_tween := create_tween()
	bg_tween.tween_property(bg, "color:a", 1.0, fade_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await bg_tween.finished

	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.position = Vector2(vp_size.x * 0.1, vp_size.y * 0.15)
	label.size = Vector2(vp_size.x * 0.8, vp_size.y * 0.65)
	label.add_theme_font_size_override("font_size", 28)
	label.modulate.a = 0.0
	layer.add_child(label)

	var hint := Label.new()
	hint.text = "Press Enter to continue..."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.position = Vector2(vp_size.x * 0.1, vp_size.y * 0.84)
	hint.size = Vector2(vp_size.x * 0.8, 40)
	hint.add_theme_font_size_override("font_size", 18)
	hint.modulate = Color(0.75, 0.75, 0.75, 0.0)
	layer.add_child(hint)

	for i in range(story_lines.size()):
		var is_last := i == story_lines.size() - 1
		label.text = story_lines[i]
		hint.visible = not is_last
		hint.modulate.a = 0.0

		var fade_in := create_tween()
		fade_in.tween_property(label, "modulate:a", 1.0, text_fade_duration)
		await fade_in.finished

		if not is_last:
			var hint_tween := create_tween()
			hint_tween.tween_property(hint, "modulate:a", 0.85, 0.35)
			await _wait_for_enter()

			var fade_out := create_tween().set_parallel(true)
			fade_out.tween_property(label, "modulate:a", 0.0, 0.35)
			fade_out.tween_property(hint, "modulate:a", 0.0, 0.25)
			await fade_out.finished

func _wait_for_enter() -> void:
	# Small buffer so an Enter press right as the slide fades in doesn't skip it accidentally
	await get_tree().create_timer(0.25).timeout
	while true:
		await get_tree().process_frame
		if Input.is_key_pressed(KEY_ENTER) or Input.is_key_pressed(KEY_KP_ENTER):
			while Input.is_key_pressed(KEY_ENTER) or Input.is_key_pressed(KEY_KP_ENTER):
				await get_tree().process_frame
			return
