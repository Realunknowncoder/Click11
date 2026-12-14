extends Node2D

@export var move_speed: float = 250
@export var pop_distance: float = 20.0
@export var max_detect_range: float = 360
@export var separation_radius: float = 28.0
@export var refund_amount: int = 40

@onready var sprite: Sprite2D = $Sprite2D

var target: Node2D = null
var manual_target_pos: Vector2 = Vector2.ZERO
var has_manual_target: bool = false
var is_selected: bool = false
var is_idling: bool = false

func _ready() -> void:
	add_to_group("robots")
	var target_scale := scale
	scale = Vector2.ZERO
	create_tween().tween_property(self, "scale", target_scale, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _input(event: InputEvent) -> void:
	if global.stop:
		return
	
	if event is InputEventMouseButton and event.pressed:
		var mouse_pos := get_global_mouse_position()
		
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if global_position.distance_to(mouse_pos) <= 24.0:
				get_viewport().set_input_as_handled()
				if is_idling:
					_release_target()
					global.money += refund_amount
					queue_free()
				else:
					_release_target()
					is_idling = true
					has_manual_target = false
					is_selected = false
					_play_wave_tween()
				return
		
		if event.button_index == MOUSE_BUTTON_LEFT:
			if is_selected:
				is_selected = false
				is_idling = false
				if sprite != null:
					sprite.modulate = Color.WHITE
				
				var clicked_coin := _get_coin_at_position(mouse_pos)
				if clicked_coin != null:
					_release_target()
					_claim_target(clicked_coin)
					has_manual_target = false
				else:
					_release_target()
					manual_target_pos = mouse_pos
					has_manual_target = true
				
				get_viewport().set_input_as_handled()
				return
			
			if global_position.distance_to(mouse_pos) <= 24.0:
				_release_target()
				is_selected = true
				is_idling = true
				has_manual_target = false
				_play_wave_tween()
				get_viewport().set_input_as_handled()

func _get_coin_at_position(pos: Vector2) -> Node2D:
	var space_state := get_world_2d().direct_space_state
	var query := PhysicsPointQueryParameters2D.new()
	query.position = pos
	query.collide_with_areas = true
	
	for hit in space_state.intersect_point(query):
		if hit.collider.is_in_group("spawned_items"):
			return hit.collider
	return null

func _claim_target(item: Node2D) -> void:
	target = item
	if is_instance_valid(target):
		target.add_to_group("claimed_items")

func _release_target() -> void:
	if is_instance_valid(target):
		target.remove_from_group("claimed_items")
	target = null

func _play_wave_tween() -> void:
	if sprite == null:
		return
	
	if is_selected:
		sprite.modulate = Color(1.3, 1.3, 0.7)
	elif is_idling:
		sprite.modulate = Color(1.2, 0.6, 0.6)
	else:
		sprite.modulate = Color.WHITE
		
	var base_scale := sprite.scale
	var tween := create_tween()
	tween.tween_property(sprite, "scale", base_scale * Vector2(1.25, 0.8), 0.08)
	tween.tween_property(sprite, "rotation_degrees", 15.0, 0.07)
	tween.tween_property(sprite, "rotation_degrees", -15.0, 0.07)
	tween.tween_property(sprite, "rotation_degrees", 0.0, 0.07)
	tween.tween_property(sprite, "scale", base_scale, 0.08)

func _get_separation_vector() -> Vector2:
	var push := Vector2.ZERO
	for other: Node2D in get_tree().get_nodes_in_group("robots"):
		if other != self and is_instance_valid(other):
			var diff: Vector2 = global_position - other.global_position
			var dist := diff.length()
			if dist < separation_radius:
				if dist == 0.0:
					diff = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
					dist = 1.0
				push += diff.normalized() * ((separation_radius - dist) / separation_radius)
	return push

func _process(delta: float) -> void:
	queue_redraw()
	
	
	if global.stop:
		return
	
	var current_speed := move_speed * (2.2 if global.overdrive else 1.0)
	if sprite != null and not is_selected and not is_idling:
		sprite.modulate = Color(1.6, 1.3, 0.3) if global.overdrive else Color.WHITE
	
	var separation := _get_separation_vector() * (current_speed * 0.8) * delta
	global_position += separation
	
	if is_idling:
		return
	
	if has_manual_target:
		var dir := (manual_target_pos - global_position).normalized()
		global_position += dir * current_speed * delta
		_animate_walk(dir.x)
		
		if global_position.distance_to(manual_target_pos) <= 12.0:
			has_manual_target = false
			if sprite != null:
				sprite.rotation_degrees = 0.0
		return
	
	if not is_instance_valid(target) or not target.is_in_group("spawned_items"):
		target = null
		var nearby := _find_closest_unclaimed_target()
		if nearby != null:
			_claim_target(nearby)
		else:
			if sprite != null:
				sprite.rotation_degrees = 0.0
			return
	
	var direction := (target.global_position - global_position).normalized()
	global_position += direction * current_speed * delta
	_animate_walk(direction.x)
	
	if global_position.distance_to(target.global_position) <= pop_distance:
		if target.has_method("pop"):
			target.pop()
		_release_target()

func _animate_walk(dir_x: float) -> void:
	if sprite == null:
		return
	if dir_x != 0:
		sprite.flip_h = dir_x < 0
	sprite.rotation_degrees = sin(Time.get_ticks_msec() * 0.02) * 8.0

func _find_closest_unclaimed_target() -> Node2D:
	var targets := get_tree().get_nodes_in_group("spawned_items")
	var closest: Node2D = null
	var current_range := max_detect_range * (1.8 if global.overdrive else 1.0)
	var min_dist_sq := current_range * current_range
	
	for item in targets:
		if is_instance_valid(item) and not item.is_in_group("claimed_items"):
			var dist_sq := global_position.distance_squared_to(item.global_position)
			if dist_sq <= min_dist_sq:
				min_dist_sq = dist_sq
				closest = item
				
	return closest

func _draw() -> void:
	if is_selected:
		draw_dashed_line(Vector2.ZERO, to_local(get_global_mouse_position()), Color(1.0, 0.9, 0.3, 0.7), 2.0, 8.0)
	elif has_manual_target:
		draw_dashed_line(Vector2.ZERO, to_local(manual_target_pos), Color(0.4, 0.9, 1.0, 0.5), 2.0, 8.0)

func _on_area_2d_area_entered(area: Area2D) -> void:
	if global.stop:
		return
	if area.has_method("pop"):
		area.pop()
		if area == target:
			_release_target()

func _exit_tree() -> void:
	_release_target()
