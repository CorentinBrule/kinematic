@tool
extends CharacterBody2D

# customClass
const ItemClass = preload("res://Niveau/Avatar/Item.gd")

# Color effect
var colors_name = ["Rouge","Vert","Bleu"]
var colors_val = [Color(1,0,0,1),Color(0,1,0,1),Color(0,0,1,1)]
@export_enum("Rouge", "Vert", "Bleu") var _color: int: set = set_color # (int, )
var color:int
var color_bonus:int
var color_malus:int
# Member variables
@export var GRAVITY = 500.0 # pixels/second/second
var gravity = 0.0

# Angle in degrees towards either side that the player can consider "floor"
const FLOOR_ANGLE_TOLERANCE = 40
const WALK_FORCE = 600
const WALK_MIN_SPEED = 10
const WALK_MAX_SPEED = 200
const STOP_FORCE = 1300
const JUMP_SPEED = 200
const JUMP_MAX_AIRBORNE_TIME = 0.2

const SLIDE_STOP_VELOCITY = 1.0 # one pixel/second
const SLIDE_STOP_MIN_TRAVEL = 1.0 # one pixel

#var velocity = Vector2()
var last_velocity = Vector2()

var bouncing = false
var attacking = false
var pushing = false
var safe = false

var touching_bonus = false

var jumping = false
var stop = false
var on_air_time = 100
var colle = false
var eat = false
var physic_direction = 0
var input_direction: = Vector2()
var old_pos := Vector2()

var sequencer = false

@export var start_position = Vector2(344,344) : set = change_start_position
var start_position_ingame

signal color_change
signal item_change

@onready var start_color = color 

func _ready():
	if get_parent().has_node("Sequencer"):
		sequencer = get_parent().get_node("Sequencer")
	init()

func init():
	start_position_ingame = start_position
	position = start_position
	$Color.global_position.x = round(start_position.x) - 8
	$Color.global_position.y = round(start_position.y) - 8
	color = int(color)
	color_bonus  = (color + 1)%3
	color_malus = color - 1
	if color_malus < 0:
		color_malus = 2
	$Color.color = colors_val[color]
	for item in get_items():
		item.init()

func _physics_process(delta):
	if not Engine.is_editor_hint():
		gravity = GRAVITY
		touching_bonus = false
		
		if Input.is_action_just_pressed("autokill"):
			death()
		
		var tileMap = get_parent().get_node("TileMap")
		# if stuck in walls
		var walls = tileMap.get_node("Walls")
		if get_slide_collision_count() > 3:
			print("stuck")
			position = old_pos
			#get_node("AnimationDéplacement").seek(1,true)
		elif tileMap.get_cell_source_id(tileMap.local_to_map(position)) != -1 or walls.get_cell_source_id(tileMap.local_to_map(position)) != -1:
			print("inside")
			position = old_pos
			#get_node("AnimationDéplacement").seek(1,true)
		else:
			old_pos = position
		
		# interaction with blocks
		for c in range(get_slide_collision_count()): 
			var collision = get_slide_collision(c)
			#print(collision.get_collider())
			if collision.get_collider() != null:
				var collider = collision.get_collider()
				#print(collision.collider)
				var collision_color = collider.name

				if collision_color == "TileMap":
					touch_plat(collision)
				#si même couleur
				elif collision_color.find(colors_name[color]) != -1 :
					touch_same(collision)
				#si couleur bonus
				elif collision_color.find(colors_name[color_bonus]) != -1:
					touch_bonus(collision)
				#si couleur malus
				elif collision_color.find(colors_name[color_malus]) != -1:
					touch_malus(collision)
			
#			if collision.get_collider() != null:
#				if collision.get_collider().name == "TileMap":
#					var tileMap_collider = collision.get_collider()
#					var cell = tileMap_collider.local_to_map(collision.get_position() - collision.get_normal())
#					var tile_id = tileMap_collider.get_cell_source_id(0, cell)
#
#					if tile_id == 0:
#						touch_plat(collision)
#					#si même couleur
#					elif tile_id == color:
#						touch_same(collision)
#					#si couleur bonus
#					elif tile_id == color_bonus:
#						touch_bonus(collision)
#					#si couleur malus
#					elif tile_id == color_malus:
#						touch_malus(collision)

		last_velocity = velocity
		
		# Create forces
		var force = Vector2(0, gravity)
		
		var walk_left = Input.is_action_pressed("move_left")
		var walk_right = Input.is_action_pressed("move_right")
		
		stop = true
		
		if walk_left:
			input_direction.x = -1
			if velocity.x <= WALK_MIN_SPEED and velocity.x > -WALK_MAX_SPEED: # and colle == false
				force.x -= WALK_FORCE
				stop = false
		elif walk_right:
			input_direction.x = 1
			if velocity.x >= -WALK_MIN_SPEED and velocity.x < WALK_MAX_SPEED: #  and colle == false
				force.x += WALK_FORCE
				stop = false
		
		if sign(velocity.x) != 0:
			physic_direction = sign(velocity.x)
		
		if stop:
			var vsign = sign(velocity.x)
			var vlen = abs(velocity.x)
			
			vlen -= STOP_FORCE * delta
			if vlen < 0:
				vlen = 0
			
			velocity.x = vlen * vsign
		
		$debug_velocity_x.points[1].x = velocity.x
		$debug_velocity_y.points[1].y = velocity.y
		$debug_velocity.points[1] = velocity
		
		# Integrate forces to velocity
		velocity += force * delta
		# Integrate velocity into motion and move
		set_velocity(velocity)
		set_up_direction(Vector2(0, -1))
		move_and_slide()
		velocity = velocity
		
		# Pixel perfect render
		#position = round(position)
		$Color.global_position.x = round(global_position.x) - 8
		$Color.global_position.y = round(global_position.y) - 8
		#$Color.global_position.x = snapped(global_position.x - 8, 2)
		#$Color.global_position.y = snapped(global_position.y - 8, 2)
		
	else:
		## move on editor
		if start_position != position:
			start_position = position

func touch_plat(collision):
#	if pushing:
#		push(collision)
	pass
	

func touch_same(collision):
	print("same")
	bounce(collision)
	if sequencer:
		var tile = sequencer.tilemap.local_to_map(collision.get_collider().position).y - sequencer.cell_offset
		var note = sequencer.notes[tile]
		#bon faut vraiment mettre en place un vrai synthé avec touche, vélocité...
		sequencer.get_node("Sfx").note_on(note)
		await get_tree().create_timer(0.1).timeout
		sequencer.get_node("Sfx").note_off(note)
	
func touch_bonus(collision):
	#print("bonus")
	touching_bonus = true
	on_air_time = 0
	
	gravity = 0
	
	if is_on_floor():
		velocity.x /= 1.3
		velocity.y /= 1.3
	if is_on_wall():
		if Input.is_action_pressed("move_up"):
			velocity.y = -20
		if Input.is_action_pressed("move_bottom"):
			velocity.y = 20
		else:
			velocity.y /= 1.15      
	if is_on_ceiling() and Input.is_action_pressed("move_bottom"):
		velocity.y = 1
	
	if eat:
		var col = collision.get_collider()
		attack(col)
	#bounce(collision)
	
func touch_malus(collision):
	#print("malus")
	if bouncing:
		bounce(collision)
	elif attacking:
		#print("attack")
		var col = collision.get_collider()
		attack(col)
#	elif safe:
#		if pushing:
#			push(collision)
	else :
		print("collision")
		#print(collision.get_type())
		death(collision)

	
func bounce(collision):
	if collision.get_normal().x == 0:
		if last_velocity.y > 10 or last_velocity.y < -10:
			velocity.y = last_velocity.y * -1
	if collision.get_normal().y == 0:
		velocity.x = last_velocity.x * -1

func death(collision=false):
	get_parent().get_node("Camera2D").shake()
	print("death")
	set_process(false)
	set_physics_process(false)
	set_process_input(false)
	velocity = Vector2(0,0)
	hide()
	#$Color.global_position = global_position
	if collision:
		var death_mark_scene = load("res://Niveau/deathMark.tscn")
		var death_mark = death_mark_scene.instantiate()
		death_mark.position = (position + collision.get_collider().get_position())/2
		get_parent().death_marks.append(death_mark)
		get_parent().add_child(death_mark)
	
	await get_tree().create_timer(1).timeout

	get_parent().restart_level()

func life():
	for item in get_active_items():
		item.reset()
	
	velocity = Vector2(0,0)
	position = start_position_ingame
	old_pos = start_position_ingame
	$Color.global_position.x = round(global_position.x) - 8
	$Color.global_position.y = round(global_position.y) - 8
	change_color(start_color, true)
	set_process(true)
	set_physics_process(true)
	set_process_input(true)
	show()

func attack(collider):
	var tileMap = get_parent().get_node("TileMap")
	var pos = collider.position
	var cell = tileMap.get_node("TileMap_lights").local_to_map(pos)
	tileMap.get_node("TileMap_lights").set_cells_terrain_connect([cell],0,-1)
	#tileMap.get_node("TileMap_lights").erase_cell(cell)
	collider.free()
	# update for music sequencer
	tileMap.update_all_objs(true)

#
#func push(collision):
#	if collision.normal.y == 0:
#		pushing = false
#		#print(collision.collider.position)
#		var tile_position = Vector2((collision.collider.position.x-8)/16,(collision.collider.position.y-8)/16)
#		#print(tile_position)
#		var next_tile = -collision.normal.x
#		print("next_tile:")
#		print(collision.collider.position.x+next_tile*16)
#		#print(get_node("/root/Niveau/TileMap").get_cell(tile_position.x+next_tile+next_tile,tile_position.y))
#		var tile_free = get_node("/root/Niveau/TileMap").get_cell(tile_position.x+next_tile,tile_position.y) == -1
#		var staticBody_free = true
#		for n in get_node("/root/Niveau").get_children():
#			if n.get_class() == "StaticBody2D":
#				if n.position.x == collision.collider.position.x+next_tile*16 and n.position.y == collision.collider.position.y:
#					staticBody_free = false
#
#		if tile_free and staticBody_free: 
#			if(collision.collider.name != "TileMap"):
#				collision.collider.move_local_x(next_tile*16)

func get_items():
	var items = []
	for child in get_children():
		if child is ItemClass:
			items.append(child)
	return items
	
func get_active_items():
	var items = []
	for child in get_children():
		if child is ItemClass and child.visible:
			items.append(child)
	return items

## setter only for editor tool
func set_color(new_color):
	change_color(new_color, true)
	_color = new_color


func change_color(new_color, signa = false):
	color = new_color
	get_node("Color").color = colors_val[color]
	color_bonus  = (color + 1)%3
	color_malus = color - 1
	if color_malus < 0:
		color_malus = 2
	#if Engine.is_editor_hint():
	if signa:
		emit_signal("color_change")

func _on_item_visibility_changed():
	if Engine.is_editor_hint():
		emit_signal("item_change")

func _on_item_input_changed():
	if Engine.is_editor_hint():
		emit_signal("item_change")

func change_start_position(value):
	if typeof(value) == TYPE_STRING:
		value = str_to_var(value)
	start_position = value
	if Engine.is_editor_hint():
		position = start_position

func colorSwap():
	var next_color = (color + 1)%3
	change_color(next_color, true)


func _on_child_entered_tree(node: Node) -> void:
	if node is ItemClass:
		if node.initialized: # just an onready boolean to prevent child_entred_tree first triggerd
			emit_signal("item_change")


func _on_child_exiting_tree(node: Node) -> void:
	if node is ItemClass:
		emit_signal("item_change")


#func _on_child_order_changed() -> void: # crash 
	#emit_signal("item_change")
