extends CanvasLayer

@export var element: String = "both" # Optional tag ("fire", "water", or "both")
@export var title_text: String = "GAME OVER"
@export var button_text: String = "Play Again"

var overlay: ColorRect
var title_label: Label
var play_again_btn: Button

func _ready() -> void:
	add_to_group("game_over")
	visible = false
	_build_ui_if_missing()
	_layout_ui()

	if play_again_btn and not play_again_btn.pressed.is_connected(_on_play_again_pressed):
		play_again_btn.pressed.connect(_on_play_again_pressed)

func _build_ui_if_missing() -> void:
	overlay = get_node_or_null("Overlay") as ColorRect
	if overlay == null:
		overlay = ColorRect.new()
		overlay.name = "Overlay"
		add_child(overlay)

	overlay.color = Color(0.0, 0.0, 0.0, 0.65)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	title_label = get_node_or_null("TitleLabel") as Label
	if title_label == null:
		title_label = Label.new()
		title_label.name = "TitleLabel"
		add_child(title_label)

	title_label.text = title_text
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 48)

	play_again_btn = get_node_or_null("PlayAgainButton") as Button
	if play_again_btn == null:
		play_again_btn = Button.new()
		play_again_btn.name = "PlayAgainButton"
		add_child(play_again_btn)

	play_again_btn.text = button_text
	play_again_btn.custom_minimum_size = Vector2(220, 56)
	play_again_btn.add_theme_font_size_override("font_size", 24)

func _layout_ui() -> void:
	var vp_size := get_viewport().get_visible_rect().size
	if vp_size == Vector2.ZERO:
		vp_size = Vector2(1280, 720)

	overlay.position = Vector2.ZERO
	overlay.size = vp_size

	var title_size := Vector2(vp_size.x * 0.8, 70.0)
	title_label.size = title_size
	title_label.position = Vector2(
		(vp_size.x - title_size.x) * 0.5,
		vp_size.y * 0.32
	)

	var btn_size := play_again_btn.custom_minimum_size
	play_again_btn.size = btn_size
	play_again_btn.position = Vector2(
		(vp_size.x - btn_size.x) * 0.5,
		vp_size.y * 0.52
	)

func show_game_over(source_element: String = "") -> void:
	if source_element != "":
		element = source_element
	_layout_ui()
	visible = true

func _on_play_again_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
