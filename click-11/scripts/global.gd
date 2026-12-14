extends Node

var money: int = 5000
var income: int = 1
var max_items: int = 11
var combo: int = 0
var stop: bool = false
var overdrive: bool = false

var _overdrive_tween: Tween
var _tint_tween: Tween
var _gold_tint: CanvasModulate

@onready var overdrive_timer: Timer = get_node_or_null("../overdrive_timer")

func start_overdrive() -> void:
	if overdrive:
		return
	var root := get_tree().current_scene
	if root == null:
		return

	var timer: Timer = overdrive_timer
	if timer == null:
		timer = root.find_child("overdrive_timer", true, false)
	if timer == null:
		timer = root.find_child("OverdriveTimer", true, false)
	if timer == null:
		return

	overdrive = true
	if not timer.timeout.is_connected(_on_overdrive_timer_timeout):
		timer.timeout.connect(_on_overdrive_timer_timeout)
	timer.start()

	_ensure_gold_tint(root)
	if _tint_tween != null:
		_tint_tween.kill()
	_tint_tween = create_tween()
	_tint_tween.tween_property(_gold_tint, "color", Color(1.0, 0.85, 0.4, 1.0), 0.25)

	if _overdrive_tween != null:
		_overdrive_tween.kill()

	var tilemap2 := root.find_child("TileMapLayer2", true, false)
	var cam := get_viewport().get_camera_2d()

	if tilemap2 != null:
		tilemap2.visible = true

	_overdrive_tween = create_tween()
	if cam != null:
		_overdrive_tween.tween_property(cam, "zoom", Vector2(1.08, 1.08), 0.2).set_trans(Tween.TRANS_SINE)
		_overdrive_tween.tween_interval(0.6)
		_overdrive_tween.tween_property(cam, "zoom", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_SINE)
	else:
		_overdrive_tween.tween_interval(1.0)

	_overdrive_tween.tween_callback(func():
		if tilemap2 != null and is_instance_valid(tilemap2):
			tilemap2.visible = false
	)

func stop_overdrive() -> void:
	if not overdrive:
		return
	overdrive = false

	if _overdrive_tween != null:
		_overdrive_tween.kill()
		_overdrive_tween = null

	var root := get_tree().current_scene
	if root != null:
		var tilemap2 := root.find_child("TileMapLayer2", true, false)
		if tilemap2 != null:
			tilemap2.visible = false

	if _gold_tint != null and is_instance_valid(_gold_tint):
		if _tint_tween != null:
			_tint_tween.kill()
		_tint_tween = create_tween()
		_tint_tween.tween_property(_gold_tint, "color", Color.WHITE, 0.25)

	var cam := get_viewport().get_camera_2d()
	if cam != null:
		create_tween().tween_property(cam, "zoom", Vector2(1.0, 1.0), 0.2)

func _ensure_gold_tint(root: Node) -> void:
	if _gold_tint != null and is_instance_valid(_gold_tint):
		return
	_gold_tint = root.find_child("OverdriveTint", true, false)
	if _gold_tint == null:
		_gold_tint = CanvasModulate.new()
		_gold_tint.name = "OverdriveTint"
		_gold_tint.color = Color.WHITE
		root.add_child(_gold_tint)

func _on_overdrive_timer_timeout() -> void:
	stop_overdrive()
