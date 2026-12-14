extends Area2D

@onready var cam: Camera2D = get_viewport().get_camera_2d()
@onready var float_label: Label = $"float-label"
@onready var despawn_timer: Timer = $despawntimer

var is_popped: bool = false
var base_scale: Vector2 = Vector2.ONE
var blink_tween: Tween

func _ready() -> void:
	base_scale = scale
	scale = Vector2.ZERO
	create_tween().tween_property(self, "scale", base_scale, 0.2)
	float_label.visible = false
	get_tree().create_timer(3)

func _process(_delta: float) -> void:
	if is_instance_valid(despawn_timer):
		despawn_timer.paused = global.freeze or global.stop
	if is_instance_valid(blink_tween):
		if  global.stop:
			blink_tween.pause()
		else:
			blink_tween.play()

func _input(event: InputEvent) -> void:
	if global.stop  or is_popped:
		return
	
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var space_state := get_world_2d().direct_space_state
		var query := PhysicsPointQueryParameters2D.new()
		query.position = get_global_mouse_position()
		query.collide_with_areas = true
		
		for hit in space_state.intersect_point(query):
			if hit.collider == self:
				get_viewport().set_input_as_handled()
				pop()
				break

func pop() -> void:
	if is_popped:
		return
	is_popped = true
	if is_instance_valid(blink_tween):
		blink_tween.kill()
	remove_from_group("spawned_items")
	remove_from_group("claimed_items")
	
	global.combo = min(global.combo + 1, 11)
	var is_eleven := (global.combo == 11)
	var earned: int = global.income * (2 if (is_eleven or global.overdrive) else 1)
	
	global.money += earned
	
	$Sprite2D.visible = false
	set_process_input(false)
	
	float_label.text = "+$" + str(earned)
	float_label.visible = true
	create_tween().tween_property(float_label, "position:y", float_label.position.y - 30.0, 0.4)
	
	shake_camera(5.0, 0.12)
	$Click1.pitch_scale = 0.9 + (global.combo * 0.04)
	$Click1.play()
	
	if is_eleven:
		global.combo = 0
		global.start_overdrive()
		
	await $Click1.finished
	queue_free()

func shake_camera(intensity: float = 5.0, duration: float = 0.12) -> void:
	if cam == null:
		return
	var tween := cam.create_tween()
	tween.tween_property(cam, "offset", Vector2(intensity, -intensity), duration / 3.0)
	tween.tween_property(cam, "offset", Vector2(-intensity, intensity), duration / 3.0)
	tween.tween_property(cam, "offset", Vector2.ZERO, duration / 3.0)

func _on_despawntimer_timeout() -> void:
	if not is_popped:
		blink_tween = create_tween().set_loops(6)
		blink_tween.tween_property(self, "modulate:a", 0.25, 0.1)
		blink_tween.tween_property(self, "modulate:a", 1.0, 0.1)
		await blink_tween.finished
	if not is_popped:
		global.combo = 0
		remove_from_group("spawned_items")
		remove_from_group("claimed_items")
		queue_free()
