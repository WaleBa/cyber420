extends Node3D

class_name Sector

@export var tunel_scene : PackedScene
@export var lacznik_scene : PackedScene
@export var zauek_scene : PackedScene

var SPEED = 100
var next_position = Vector3(0,0,0)
var leading = false
var turning_left = false
var turning_right = false
var turning_forward = false
var to_rotate = 90

var sector_forward = null
var sector_left = null
var sector_right = null
enum {
	O_LEFT,
	O_FORWARD,
	O_RIGHT
}
var block : map_block

const LEFT_X = 20.0
const RIGHT_X= -20.0
const CENTER_X = 0.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_lacznik()
	spawn_tunel()
	if(leading ):#odwrocona kolejnocs	
		evolve()
		#spawn_lacznik()
		#spawn_tunel()	
		#position -= (next_position + Vector3(0,0,-100)).rotated(Vector3(0,1,0), deg_to_rad(angle))
	#	rotate(Vector3(0,1,0), deg_to_rad(angle))
		#position += Vector3(0,0,-1).rotated(Vector3(0,1,0), deg_to_rad(90.0)) * 20
	print(global_position)
	#print(str(sector_left) + " .. " + str(sector_right) + " .. " + str(sector_forward))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func evolve():	
	if(block.right):
		spawn_sector(RIGHT_X)
	else:
		spawn_wall(RIGHT_X)
	if(block.left):
		spawn_sector(LEFT_X)
	else:
		spawn_wall(LEFT_X)
	if(block.forward):
		spawn_sector(CENTER_X)#	else:
	else:
		if(block.grid_pos != Vector2(get_tree().root.get_node("Level").get_node("Map").meta_x, 0)):
			spawn_zauek()
	
	print(str(sector_left) + " .. " + str(sector_right) + " .. " + str(sector_forward))
	print(str(block.left) + " .. " + str(block.right) + " .. " + str(block.forward))
		
func _physics_process(delta: float) -> void:
	if(leading):
		global_position.z -= SPEED * delta
	if(turning_right):
		if(to_rotate > 0):
			rotate(Vector3(0,1,0), deg_to_rad(1))
		#rotate(Vector3(1,0,0), deg_to_rad(2))
			to_rotate -= 1
		else:
			#$Sectors.remove_child(sector_right)
			if(sector_right != null):
				if(sector_right is not Sector):
					print("wtf")
				sector_right.pp()
				sector_right.owner = get_parent()
				sector_right.leading = true
				sector_right.reparent(get_parent())
				sector_right.evolve()
				get_tree().root.get_node("Level").get_node("Map").turn_right()
				
			queue_free()
			turning_right = false
	if(turning_left):
		
		if(to_rotate > 0):
			rotate(Vector3(0,1,0), deg_to_rad(-1))
		#rotate(Vector3(1,0,0), deg_to_rad(2))
			to_rotate -= 1
		else:
			#$Sectors.remove_child(sector_right)
			if(sector_left != null):
				sector_left.pp()
				sector_left.owner = get_parent()
				sector_left.leading = true
				sector_left.reparent(get_parent())
				sector_left.evolve()
				get_tree().root.get_node("Level").get_node("Map").turn_left()
			queue_free()
			turning_left = false
	if(turning_forward):
		if(to_rotate > 0):
			to_rotate -= 1
		else:
			#$Sectors.remove_child(sector_right)
			if(sector_forward != null):
				sector_forward.pp()
				sector_forward.owner = get_parent()
				sector_forward.leading = true
				sector_forward.reparent(get_parent())
				sector_forward.evolve()
				get_tree().root.get_node("Level").get_node("Map").turn_forward()
			queue_free()
			turning_forward = false
			
func spawn_wall(side : int):
	match(side):
		-20:
			print("r")
			var tunel = tunel_scene.instantiate()
			tunel.position  = Vector3(-80,0,-150)
			$Pieces.add_child(tunel)
		20:
			print("l")
			var tunel = tunel_scene.instantiate()
			tunel.position  =  Vector3(80,0,-150)
			$Pieces.add_child(tunel)
func spawn_zauek():
	next_position += Vector3(0,0,300 + 300 + 300)
		
	var zauek = zauek_scene.instantiate()
	zauek.position = next_position
	$Pieces.add_child(zauek)
			
func spawn_tunel():
	
	next_position -= Vector3(0,0,300)
		
	var tunel = tunel_scene.instantiate()
	tunel.position = next_position
	tunel.difficulty = 9
	$Pieces.add_child(tunel)
	next_position -= Vector3(0,0,300)
		
	tunel = tunel_scene.instantiate()
	tunel.position = next_position
	tunel.difficulty = 6
	$Pieces.add_child(tunel)
	next_position -= Vector3(0,0,300)
		
	tunel = tunel_scene.instantiate()
	tunel.position = next_position
	tunel.difficulty = 3
	$Pieces.add_child(tunel)
func spawn_lacznik():
	next_position -= Vector3(0,0,100)
	
	var lacznik = lacznik_scene.instantiate()
	lacznik.position = next_position
	lacznik.my_sector = self
	$Pieces.add_child(lacznik)
	#next_position += Vector3(0,0,) <= depends on dir

func spawn_sector(side : int):
	print("side; " + str(side))
	match(side):
		-20:
			var angle = -90
			var sector = (load("res://Level/sector.tscn") as PackedScene).instantiate()
			sector.position -= (next_position + Vector3(0,0,-100)).rotated(Vector3(0,1,0), deg_to_rad(angle))
			sector.rotate(Vector3(0,1,0), deg_to_rad(angle))
			sector.block = get_tree().root.get_node("Level").get_node("Map").get_block(block, O_RIGHT)
			$Sectors.add_child(sector)
			sector_right = sector
		20:
			var angle = 90
			var sector = (load("res://Level/sector.tscn") as PackedScene).instantiate()
			sector.position -= (next_position + Vector3(0,0,-100)).rotated(Vector3(0,1,0), deg_to_rad(angle))
			sector.rotate(Vector3(0,1,0), deg_to_rad(angle))
			sector.block = get_tree().root.get_node("Level").get_node("Map").get_block(block, O_LEFT)
			$Sectors.add_child(sector)
			sector_left = sector
		0:
			var sector = (load("res://Level/sector.tscn") as PackedScene).instantiate()
			sector.position -= next_position + Vector3(0,0,-100)
			sector.block = get_tree().root.get_node("Level").get_node("Map").get_block(block, O_FORWARD)
			print("s; " + str(sector))
			$Sectors.add_child(sector)
			sector_forward = sector
			print("sec_f: " + str(sector_forward)) 
	
func turn():
	var player = get_tree().root.get_node("Level").get_node("Player")
	if(player.target_x == LEFT_X and sector_left != null):
		player.turning_left = true
		turning_left = true
	elif(player.target_x == RIGHT_X and sector_right != null):
		player.turning_right = true
		turning_right = true
	elif(player.target_x == CENTER_X and sector_forward != null):
		turning_forward = true
	
func pp():
		print(str(position) + " pppp")
