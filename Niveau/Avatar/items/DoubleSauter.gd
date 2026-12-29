@tool
extends Item

@export var tp_distance = 31
@export var tp_cooldown = 50
var max_actions_per_jump = 1
var activated_for_jump = 0
var recall

# Called when the node enters the scene tree for the first time.
func _init():
	keyboard_key_name = "B"
	keyboard_key_scancode = OS.find_keycode_from_string("b")
	has_cooldown = true
	recall = tp_cooldown
	# noms de variables et leur valeur par défaut au reset
	initial_state = {
		"recall" : recall
	}

func ready():
	cooldown_time = tp_cooldown * 1.0/60.0

func process(delta):
	cooldown_percent = (tp_cooldown - recall) / tp_cooldown * 100
	if activated_for_jump >= max_actions_per_jump:
		cooldown_percent = 100


func physics_process(delta):
	if avatar.is_on_floor():
		activated_for_jump = 0
	if action and recall > tp_cooldown and activated_for_jump < max_actions_per_jump:
		activated_for_jump += 1
		if Input.is_action_pressed("move_up"):
			teleportation(-1)
		elif Input.is_action_pressed("move_bottom"):
			teleportation(1)
		else:
			teleportation(-1)
		recall = 0
	recall+=1

func teleportation(direction):
	avatar.old_pos = avatar.position
	avatar.position.y += direction * tp_distance
	
	if avatar.velocity.y > 0:
		avatar.velocity.y = -1
	
	var anim_scale = tp_distance / avatar.get_node("Color").size.y
	var anim_time = 0.5
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(avatar.get_node("Color"),"offset_transform_scale:y", anim_scale, 0.0)
	tween.tween_property(avatar.get_node("Color"),"offset_transform_position:y", avatar.get_node("Color").size.y/2 * -direction, 0.0)
	tween.tween_property(avatar.get_node("Color"),"offset_transform_scale:y", 1, anim_time)
	tween.parallel().tween_property(avatar.get_node("Color"),"offset_transform_position:y", 0, anim_time)
