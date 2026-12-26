extends Area2D

@export var kill_both: bool = true
@export var kills_element: String = "" # Only used if kill_both is false ("fire" or "water")
@export var safe_when_short: bool = true
@export var step_time: float = 0.25 # Seconds between each spike height

# Animation names exactly as they appear in your SpriteFrames dock
@export var short_anim: String = "short spike"
@export var medium_anim: String = "medium spike"
@export var tall_anim: String = "tall spike"

# Hitbox height for [short, medium, tall]
@export var short_height: float = 14.0
@export var medium_height: float = 28.0
@export var tall_height: float = 44.0
@export var hitbox_width: float = 12.0
@export var floor_y: float = 18.0 # Y position of the bottom of the spike

@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var collision: CollisionShape2D = get_node_or_null("CollisionShape2D")

var cycle_anims: Array[String] = []
var cycle_heights: Array[float] = []
var step_index: int = 0
var timer: float = 0.0

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	if collision and collision.shape == null:
		collision.shape = RectangleShape2D.new()

	# Goes: short -> medium -> tall -> medium -> repeat
	cycle_anims = [short_anim, medium_anim, tall_anim, medium_anim]
	cycle_heights = [short_height, medium_height, tall_height, medium_height]
	_apply_step(0)

func _physics_process(delta: float) -> void:
	timer += delta
	if timer >= step_time:
		timer = 0.0
		step_index = (step_index + 1) % cycle_anims.size()
		_apply_step(step_index)

func _apply_step(idx: int) -> void:
	var target_anim := cycle_anims[idx]
	var h := cycle_heights[idx]

	if anim and anim.sprite_frames and anim.sprite_frames.has_animation(target_anim):
		anim.play(target_anim)

	if collision == null:
		return

	if safe_when_short and idx == 0:
		collision.disabled = true
		return

	collision.disabled = false
	if collision.shape is RectangleShape2D:
		var rect := collision.shape as RectangleShape2D
		rect.size = Vector2(hitbox_width, h)
		collision.position.y = floor_y - (h * 0.5)

func _on_body_entered(body: Node2D) -> void:
	if body == null or collision == null or collision.disabled:
		return
	if not body.has_method("die"):
		return

	if kill_both or kills_element.is_empty():
		body.call("die")
		return

	if "element" in body and str(body.element).to_lower() == kills_element.to_lower():
		body.call("die")
