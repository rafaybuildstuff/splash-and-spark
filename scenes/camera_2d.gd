extends Camera2D

@export var player1: Node2D
@export var player2: Node2D

@export var min_zoom: float = 0.7   # Zoomed out (when players are far apart)
@export var max_zoom: float = 1.5   # Zoomed in (when players are close)
@export var margin: Vector2 = Vector2(200, 150) # Extra breathing room around players
@export var smooth_speed: float = 5.0

func _process(delta: float) -> void:
	if not player1 or not player2:
		return

	# 1. Move camera smoothly to the midpoint between both players
	var midpoint: Vector2 = (player1.global_position + player2.global_position) * 0.5
	global_position = global_position.lerp(midpoint, smooth_speed * delta)

	# 2. Calculate distance between players to adjust zoom
	var screen_size: Vector2 = get_viewport_rect().size
	var diff: Vector2 = (player1.global_position - player2.global_position).abs() + margin * 2.0

	var zoom_x: float = screen_size.x / diff.x
	var zoom_y: float = screen_size.y / diff.y
	var target_zoom_val: float = clamp(min(zoom_x, zoom_y), min_zoom, max_zoom)

	var target_zoom: Vector2 = Vector2(target_zoom_val, target_zoom_val)
	zoom = zoom.lerp(target_zoom, smooth_speed * delta)
