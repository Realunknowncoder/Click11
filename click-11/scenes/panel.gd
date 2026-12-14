extends Panel

@onready var spawn_rate: Button = $spawn_rate
@onready var spawn_speed: Button = $spawn_speed
@onready var income: Button = $income
@onready var robot: Button = $robot

@onready var spawn_rate_2: Label = $spawn_rate2
@onready var robot_2: Label = $robot2
@onready var spawn_speed_2: Label = $spawn_speed2
@onready var income_2: Label = $income2

const ROBAO = preload("uid://c5ftt1x2hg7qn")
@onready var robot_spawn_point: Marker2D = $"../Marker2D"
@onready var spawner_timer: Timer = $"../Node2D/Timer"

var rate_cost: int = 10
var speed_cost: int = 10
var income_cost: int = 10
var robot_cost: int = 50

func _ready() -> void:
	_update_labels()

func _process(_delta: float) -> void:
	spawn_rate.disabled = global.money < rate_cost
	spawn_speed.disabled = global.money < speed_cost
	income.disabled = global.money < income_cost
	robot.disabled = global.money < robot_cost
	$robot4.disabled = global.money < 4999


func _update_labels() -> void:
	spawn_rate_2.text = "$" + str(rate_cost)
	spawn_speed_2.text = "$" + str(speed_cost)
	income_2.text = "$" + str(income_cost)
	robot_2.text = "$" + str(robot_cost)

func _bounce_button(btn: Button) -> void:
	btn.pivot_offset = btn.size / 2.0
	var t := btn.create_tween()
	t.tween_property(btn, "scale", Vector2(1.12, 0.9), 0.06)
	t.tween_property(btn, "scale", Vector2.ONE, 0.08)

func _on_spawn_rate_pressed() -> void:
	if global.money >= rate_cost:
		global.money -= rate_cost
		rate_cost = int(rate_cost * 1.5)
		global.max_items += 2
		_bounce_button(spawn_rate)
		_update_labels()

func _on_spawn_speed_pressed() -> void:
	if global.money >= speed_cost:
		global.money -= speed_cost
		speed_cost = int(speed_cost * 1.5)
		if spawner_timer != null:
			spawner_timer.wait_time = max(0.15, spawner_timer.wait_time * 0.85)
		_bounce_button(spawn_speed)
		_update_labels()

func _on_income_pressed() -> void:
	if global.money >= income_cost:
		global.money -= income_cost
		income_cost = int(income_cost * 1.5)
		global.income += 2
		_bounce_button(income)
		_update_labels()

func _on_robot_pressed() -> void:
	if global.money >= robot_cost:
		global.money -= robot_cost
		robot_cost = int(robot_cost * 1.5)
		
		var new_robot := ROBAO.instantiate()
		get_tree().current_scene.add_child(new_robot)
		var random_offset := Vector2(randf_range(-40.0, 40.0), randf_range(-40.0, 40.0))
		new_robot.global_position = robot_spawn_point.global_position + random_offset
		_bounce_button(robot)
		_update_labels()


func _on_robot_4_pressed():
	if global.money >= 4999:
		global.money-=5000
