@tool
extends Item

@export var tp_distance = 32
@export var tp_cooldown = 50
var recall
var tileMap

# Called when the node enters the scene tree for the first time.
func _init():
	keyboard_key_name = "T"
	keyboard_key_scancode = OS.find_keycode_from_string("t")
	has_cooldown = true
	recall = tp_cooldown
	# noms de variables et leur valeur par défaut au reset
	initial_state = {
		"recall" : recall
	}

func ready():
	cooldown_time = tp_cooldown * 1.0/60.0
	tileMap = avatar.get_parent().get_node("TileMap")
	
func process(delta):
	cooldown_percent = (tp_cooldown - recall) / tp_cooldown * 100

func physics_process(delta):
	if action and recall > tp_cooldown:
		if Input.is_action_pressed("move_left"):
			#avatar.get_node("AnimationDéplacement").play("téléportation_gauche",-1,2,false)
			teleportation(-1)
		elif Input.is_action_pressed("move_right"):
			#avatar.get_node("AnimationDéplacement").play("téléportation_droit",-1,2,false)
			teleportation(1)
		elif avatar.input_direction.x == 1:
			#avatar.get_node("AnimationDéplacement").play("téléportation_droit",-1,2,false)
			teleportation(avatar.input_direction.x)
		elif avatar.input_direction.x == -1:
			#avatar.get_node("AnimationDéplacement").play("téléportation_gauche",-1,2,false)
			teleportation(avatar.input_direction.x)
		recall = 0
	recall+=1

func teleportation(direction):
	avatar.old_pos = avatar.position
	avatar.position.x += direction * tp_distance
	
	var anim_scale = tp_distance / avatar.get_node("Color").size.x 
	var anim_time = 0.5
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(avatar.get_node("Color"),"offset_transform_scale:x", anim_scale, 0.0)
	tween.tween_property(avatar.get_node("Color"),"offset_transform_position:x", avatar.get_node("Color").size.x/2 * -direction, 0.0)
	tween.tween_property(avatar.get_node("Color"),"offset_transform_scale:x", 1, anim_time)
	tween.parallel().tween_property(avatar.get_node("Color"),"offset_transform_position:x", 0, anim_time)
	#if avatar.get_slide_collision_count() > 3:
		#tween.kill()
	#elif tileMap.get_cell_source_id(tileMap.local_to_map(position)) != -1 or tileMap.get_node("Walls").get_cell_source_id(tileMap.local_to_map(position)) != -1:
		#tween.kill()
