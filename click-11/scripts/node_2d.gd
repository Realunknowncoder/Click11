extends Node2D

@export var item_scenes: Array[PackedScene] = []
@export var margin: float = 32.0
@onready var color_rect: ColorRect = $"../ColorRect"

func _ready() -> void:
	if color_rect != null:
		color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _on_timer_timeout() -> void:
	if global.stop or item_scenes.is_empty() or color_rect == null:
		return
	
	var current_max := global.max_items + (10 if global.overdrive else 0)
	if get_tree().get_nodes_in_group("spawned_items").size() >= current_max:
		return

	var random_scene: PackedScene = item_scenes.pick_random()
	if random_scene == null:
		return

	var instance := random_scene.instantiate()
	instance.add_to_group("spawned_items")
	add_child(instance)
	
	var rect := color_rect.get_global_rect()
	instance.global_position = Vector2(
		randf_range(rect.position.x + margin, rect.end.x - margin),
		randf_range(rect.position.y + margin, rect.end.y - margin)
	)
