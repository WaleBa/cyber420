extends Node3D

@export var hard_obstacle_scene : PackedScene
@export var light_obstacle_scene : PackedScene
@export var battery_scene : PackedScene
var generating = false
@export var Void : PackedScene
const SPEED = 100
var difficulty = 45
var line_count = 15
var grid = []
var obj_grid = []
# 0 -> void
#1 -> batt
#2 -> light
#3 -> hard
func _ready() -> void:
	spawn_lines()
	generate_track()
	spawn_track()
	#spawn_obstacles_2()
	#spawn_obstacles_3()
	#spawn_obstacles()
	
func _physics_process(delta: float) -> void:
	position.z -= 50 * delta
	if(position.z < -300):
		vanish()
		
func vanish():
	for l in $obstacles.get_children():
		for m in l.get_children():
			if(m.get_child_count() != 0):
				for o in m.get_children():
					o.vanish()
	grid.clear()
	var p = get_parent()
	WCSpawnPool.despawn(self)
	p.spawn_tunel()
	
func spawn_lines():
	for i in range(line_count - 1):
		var new_line = $obstacles/line_1.duplicate()
		new_line.position.z -= (i + 1) * 300 / line_count 
		$obstacles.add_child(new_line)
		
func spawn_track():
	for l in range(line_count):
		for m in range(3):
			match(grid[l][m]):
				2:	
					$obstacles.get_child(l).get_child(m).add_child(await WCSpawnPool.spawn_scene(light_obstacle_scene))
				1:
					$obstacles.get_child(l).get_child(m).add_child(await WCSpawnPool.spawn_scene(battery_scene))
				0:
					$obstacles.get_child(l).get_child(m).add_child(await WCSpawnPool.spawn_scene(Void))
				3:
					$obstacles.get_child(l).get_child(m).add_child(await WCSpawnPool.spawn_scene(hard_obstacle_scene))
func generate_track():
	if(generating):
		return
	generating = true
	print("start: " + str(grid))
	grid = []
	for l in range(line_count):
		grid.append([])
		grid[l].resize(3)
	print("pre: " + str(grid))
	print("line_coutn: " + str(line_count))
	var curr_l = 0
	var curr_m = randi_range(0,2)#if multiple light objetcs -. next_to_spawn
	var batt_spawned = 0
	var last_is_obj = null
	while(curr_l < line_count):
		match(randi_range(0,1)):
			0:	
				if(batt_spawned == 0):#
					#sp battery
					batt_spawned += 1
					last_is_obj = true
					grid[curr_l][curr_m] = 1
					curr_l += 1
				elif(batt_spawned > 0):
					if(last_is_obj == true):
						match(randi_range(0,1)):
							0:
								#sp change void
								last_is_obj = false
								grid[curr_l][curr_m] = 0
								if(curr_m == 2 or curr_m == 0):
									curr_m = 1
								else:
									match( randi_range(0,1)):
										0:
											curr_m = 0
										1: 
											curr_m = 2
								grid[curr_l][curr_m] = 0
								curr_l += 1
							1:
								#sp void
								last_is_obj = true
								batt_spawned -= 0
								grid[curr_l][curr_m] = 1
							
								curr_l += 1
					else:			
						#sp obs
						batt_spawned -= 1
						last_is_obj = true
						grid[curr_l][curr_m] = 2
						curr_l += 1
			1:
				match( randi_range(0,1)):
					0:
						#sp change void
						grid[curr_l][curr_m] = 0
						if(curr_m == 2 or curr_m == 0):
							curr_m = 1
						else:
							match( randi_range(0,1)):
								0:
									curr_m = 0
								1: 
									curr_m = 2
						grid[curr_l][curr_m] = 0
						last_is_obj = false
						curr_l += 1
					1:
						#sp void
						grid[curr_l][curr_m] = 0
						last_is_obj = false
						curr_l += 1
			
	#var distance = randi_range(2, line_count - 1)
	#var l = randi_range(0, line_count - distance - 1)# randi_range(0, line_count - distance) #randi_range(0, line_count - distance)
	#var r = randi_range(0,2)
	
	#$obstacles.get_child(l).get_child(r).add_child(await WCSpawnPool.spawn_scene(battery_scene))
	
	#$obstacles.get_child(l + distance).get_child(r).add_child(await WCSpawnPool.spawn_scene(light_obstacle_scene))
	
	#for i in range(1, distance):
	#	$obstacles.get_child(l + i).get_child(r).add_child(await WCSpawnPool.spawn_scene(Void))
	var iter = 0
	var ts = []
	print("post: " + str(grid))
	for l in range(line_count):
		for m in range(3):
			if(grid[l][m] == null):
				iter += 1
				ts.append(Vector2(l,m))
				#grid[l][m] = 3
	var d = min(difficulty, iter)
	while(d > 0): 
		var i = randi_range(0, ts.size() - 1)
		grid[ts[i].x][ts[i].y] = 3
		ts.remove_at(i)
		d -= 1
	
	print("final: " + str(grid))
	generating = false
func spawn_obstacles():
	var i = difficulty
	
	while(i > 0):
		var m = $obstacles.get_child(randi_range(0,line_count - 1)) \
							.get_child(randi_range(0,2))
		if(m.get_child_count() == 0):
			var o
	
			match(randi_range(0,2)):
				0:
					o = await WCSpawnPool.spawn_scene(light_obstacle_scene)
				1:
					o = await WCSpawnPool.spawn_scene(hard_obstacle_scene)
				2:
					o = await WCSpawnPool.spawn_scene(battery_scene)
			
			m.add_child(o)
			i -= 1
