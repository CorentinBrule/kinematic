extends Area2D

var active = false
@onready var avatar = get_parent().get_parent().get_node("Avatar")

func _ready():
	pass

func _on_Trigger_body_entered(body):
	if body.name == "Avatar":
		if not active:
			for node in get_parent().get_children():
				if "Checkpoint" in node.name:
					node.deactive()
		action()
		activate(body)

func action():
	var new_pos = Vector2(position.x , position.y)
	avatar.start_position_ingame = new_pos 
	avatar.start_color = avatar.color

func activate(body):
	active = true
	modulate = body.colors_val[body.color]

func deactive():
	active = false
	modulate = Color(1,1,1)
