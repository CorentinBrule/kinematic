@tool
extends Item

#var on_air_time = 100
@export var jump_power =  200
const JUMP_MAX_AIRBORNE_TIME = 0.2

var prev_jump_pressed = false

# Called when the node enters the scene tree for the first time.
func _init():
	keyboard_key_name = "Space"
	keyboard_key_scancode = KEY_SPACE
	# noms de variables et leur valeur par défaut au reset
	initial_state = {
		"prev_jump_pressed" : prev_jump_pressed
	}

func physics_process(delta):
	if avatar.is_on_floor():
		avatar.on_air_time = 0
		avatar.jumping = false

	if avatar.jumping and avatar.velocity.y > 0:
		# If falling, no longer jumping
		avatar.jumping = false
	
	if avatar.on_air_time < JUMP_MAX_AIRBORNE_TIME and action and not prev_jump_pressed and not avatar.jumping:
		# Jump must also be allowed to happen if the character left the floor a little bit ago.
		# Makes controls more snappy.
		avatar.velocity.y -= jump_power
		
		if avatar.colle or (avatar.touching_bonus and avatar.is_on_wall()):
			avatar.colle = false
			avatar.on_air_time = JUMP_MAX_AIRBORNE_TIME # no "coyote time" on climbing to avoid additional jump
			avatar.velocity.x += -avatar.physic_direction*100

		avatar.jumping = true
	
	avatar.on_air_time += delta
	prev_jump_pressed = action
