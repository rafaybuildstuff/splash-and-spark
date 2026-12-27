extends CanvasLayer

@export var fire_goal: int = 2
@export var water_goal: int = 2

@onready var fire_label: Label = $FireLabel
@onready var water_label: Label = $WaterLabel

var fire_count: int = 0
var water_count: int = 0

func _ready() -> void:
	add_to_group("hud")
	add_to_group("coin_hud")
	fire_label.text = "0/" + str(fire_goal)
	water_label.text = "0/" + str(water_goal)

func add_coin(element: String, amount: int = 1) -> void:
	if element == "fire":
		fire_count += amount
		fire_label.text = str(fire_count) + "/" + str(fire_goal)
	elif element == "water":
		water_count += amount
		water_label.text = str(water_count) + "/" + str(water_goal)
