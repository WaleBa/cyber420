extends Node3D

var sector_preload = preload("res://Level/Sector/sector_piece.tscn")

var spawning = true
const LEFT_X = 20.0
const RIGHT_X= -20.0
const CENTER_X = 0.0
var deadend = false
var grid_turns: Array[Vector2] = [
	Vector2(1,0),#left
	Vector2(0,-1),#up
	Vector2(-1,0),#right
	Vector2(0,1),#down
]

enum {
	LEFT,
	UP,
	RIGHT,
	DOWN,
}
@export var tunel_scene : PackedScene
var left_pieces = 33
var difficulty = 4
var GLOBAL_SPEED = 1.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_sector()#pass#WCSpawnPool.refill(tunel_scene, 99)


func _on_timer_timeout() -> void:
	return
	if(spawning == false):
		return
	if(left_pieces == 0):
		return
	if(deadend == true):
		var tunel := await WCSpawnPool.spawn_scene(tunel_scene)
		tunel.deadend = true
		left_pieces -= 1
		tunel.position.z = 400
		add_child(tunel)
		GLOBAL_SPEED += 0.01
		if($Timer.wait_time > 0.02):
			$Timer.wait_time -= 0.02
		left_pieces = 0
		return
	var tunel := await WCSpawnPool.spawn_scene(tunel_scene)
	if(left_pieces == 2):
		tunel.pre_last = true
	if(left_pieces ==1):
		tunel.last = true
	tunel.position.z = 1200
	#tunel.get_node("tunel_Textura").get_node("AnimationPlayer").play("PlaneAction_002")
	#tunel.show_obstacles(difficulty)
	add_child(tunel)
	GLOBAL_SPEED += 0.01
	if($Timer.wait_time > 0.02):
		$Timer.wait_time -= 0.02
	left_pieces -= 1

func ccc():
	return
	if(spawning == false):
		return
	if($Map.current_map_grid.forward == true and $Map.current_map_grid.left == false and $Map.current_map_grid.right == false):
		print("ccc f")
		$Map.turn_forward()
		$Map.rd()
		left_pieces = 3
		return
		
	var track = $Player.get_track()
	match(track):
		-20:
			$Map.turn_right()
		20:
			$Map.turn_left()
		0:
			$Map.turn_forward()
	
	if($Map.current_map_grid.deadend == true):
		left_pieces = 1
		deadend = true
	else:
		left_pieces = 33
	
	$Map.rd()
	$Player.hide_arrows()
	
func print_chuj(z): 
	return
	print("red_block: " + str($Map.current_map_grid.grid_pos)+ "  ...  " + str(z))
func cc():
	if($Map.current_map_grid.forward == true and $Map.current_map_grid.left == false and $Map.current_map_grid.right == false):
		print("cc f")
		return	
	$Player.show_arrows($Map.current_map_grid.left, $Map.current_map_grid.right, $Map.current_map_grid.forward)


func spawn_sector():
	var sector_piece = sector_preload.instantiate()
	var map_block = $Map.current_map_grid
	var building = true
	while(building):
		if(map_block.deadend == true):
			sector_piece.spawn_deadend_piece()
			building = false
		elif(map_block.forward == true and map_block.left == false and map_block.right == false):
			sector_piece.spawn_tunel_piece()
			var m_pos = map_block.grid_pos + grid_turns[map_block.orientation]
			map_block = $Map.map_grid[m_pos.x][m_pos.y]
		else:
			sector_piece.spawn_tunel_piece()
			sector_piece.spawn_lacznik_piece(map_block)
			building = false
			


func spawn_sector_2():
	var sector_piece = sector_preload.instantiate()
	var map_block = $Map.current_map_grid
	sector_piece.build_orientation = map_block.orientation
	var building = true
	while(building):
		if(map_block.deadend == true):
			sector_piece.spawn_deadend_piece()
			building = false
		elif(map_block.forward == true and map_block.left == false and map_block.right == false):
			sector_piece.spawn_tunel_piece()
			var m_pos = map_block.grid_pos + grid_turns[map_block.orientation]
			map_block = $Map.map_grid[m_pos.x][m_pos.y]
