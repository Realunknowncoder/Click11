extends Control


@onready var instructions_panel = $instructions2
@onready var credits_panel = $credits2
@onready var counter: Label = $Label

var clicks: int = 0
var launching: bool = false

func _ready() -> void:
	instructions_panel.visible = false
	credits_panel.visible = false
	counter.text = "0 / 11"

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if instructions_panel.visible or credits_panel.visible:
			instructions_panel.visible = false
			credits_panel.visible = false
			get_viewport().set_input_as_handled()

func _on_play_pressed() -> void:
	if launching:
		return
	
	clicks = min(clicks + 1, 11)
	counter.text = str(clicks) + " / 11"
	
	if clicks == 11:
		launching = true
		counter.modulate = Color(1.0, 0.85, 0.2)
		await get_tree().create_timer(0.3).timeout
		global.money = 0
		global.income = 1
		global.max_items = 11
		global.combo = 0
		global.overdrive = false
		global.stop = false
		get_tree().change_scene_to_file("res://scenes/play.tscn")

func _on_instructions_pressed() -> void:
	if instructions_panel.visible==false:
		credits_panel.visible = false
		instructions_panel.visible = true
	elif instructions_panel.visible==true:
		credits_panel.visible = false
		instructions_panel.visible = false


func _on_credits_pressed() -> void:
	if credits_panel.visible==false:
		credits_panel.visible = true
		instructions_panel.visible =false
	elif credits_panel.visible==true:
		credits_panel.visible = false
		instructions_panel.visible = false
