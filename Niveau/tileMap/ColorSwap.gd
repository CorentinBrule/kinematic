extends Area2D

var active = false

func _ready():
	pass

func _on_Trigger_body_entered(body):
	if body.name == "Avatar":
		action(body)

func action(body):
	body.colorSwap()
