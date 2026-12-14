extends Button


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if Input.is_action_just_pressed("ui_cancel") and $"../Panel".visible:
		$"../Panel".visible=false
		global.stop=false


func _on_pressed():
	if $"../Panel".visible==false:
		$"../Panel".visible=true
		global.stop=true
	elif $"../Panel".visible==true:
		$"../Panel".visible=false
		global.stop=false
