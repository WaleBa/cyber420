extends Node3D

@export var hard_obstacle_scene : PackedScene
@export var light_obstacle_scene : PackedScene
@export var battery_scene : PackedScene

@export var Void : PackedScene
const SPEED = 100
var difficulty = 28
var line_count = 15

var obj_grid = []

func _ready() -> void:
	for l in $obstacles.get_children():
		for m in l.get_children():
			if(m.get_child_count() > 0):
				print("nigger")
	spawn_lines()
	spawn_obstacles_2()
	spawn_obstacles_3()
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
	var p = get_parent()
	WCSpawnPool.despawn(self)
	p.spawn_tunel()
func spawn_lines():
	for i in range(line_count - 1):
		var new_line = $obstacles/line_1.duplicate()
		new_line.position.z -= (i + 1) * 300 / line_count 
		$obstacles.add_child(new_line)
		
func spawn_obstacles_3():
	var left = []
	for l in $obstacles.get_children():
		for m in l.get_children():
			if(m.get_child_count() == 0):
				left.append(m)
	var d = difficulty
	if(difficulty >= left.size()):
		d = left.size()
	for i in range(d):
		var c = randi_range(0, left.size() - 1)
		if(left[c].get_child_count() > 0):
			print("ijijiji")
		else:
			left[c].add_child(await WCSpawnPool.spawn_scene(hard_obstacle_scene))
	
func spawn_obstacles_2():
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
					$obstacles.get_child(curr_l).get_child(curr_m).add_child(await WCSpawnPool.spawn_scene(battery_scene))
					curr_l += 1
				elif(batt_spawned > 0):
					if(last_is_obj == true):
						match(randi_range(0,1)):
							0:
								#sp change void
								last_is_obj = false
								$obstacles.get_child(curr_l).get_child(curr_m).add_child(await WCSpawnPool.spawn_scene(Void))
								if(curr_m == 2 or curr_m == 0):
									curr_m = 1
								else:
									match( randi_range(0,1)):
										0:
											curr_m = 0
										1: 
											curr_m = 2
								$obstacles.get_child(curr_l).get_child(curr_m).add_child(await WCSpawnPool.spawn_scene(Void))
								curr_l += 1
							1:
								#sp void
								last_is_obj = true
								batt_spawned -= 0
								$obstacles.get_child(curr_l).get_child(curr_m).add_child(await WCSpawnPool.spawn_scene(battery_scene))
								curr_l += 1
					else:			
						#sp obs
						batt_spawned -= 1
						last_is_obj = true
						$obstacles.get_child(curr_l).get_child(curr_m).add_child(await WCSpawnPool.spawn_scene(light_obstacle_scene))
						curr_l += 1
			1:
				match( randi_range(0,1)):
					0:
						#sp change void
						$obstacles.get_child(curr_l).get_child(curr_m).add_child(await WCSpawnPool.spawn_scene(Void))
						if(curr_m == 2 or curr_m == 0):
							curr_m = 1
						else:
							match( randi_range(0,1)):
								0:
									curr_m = 0
								1: 
									curr_m = 2
						$obstacles.get_child(curr_l).get_child(curr_m).add_child(await WCSpawnPool.spawn_scene(Void))
						last_is_obj = false
						curr_l += 1
					1:
						#sp void
						$obstacles.get_child(curr_l).get_child(curr_m).add_child(await WCSpawnPool.spawn_scene(Void))
						last_is_obj = false
						curr_l += 1
	
	
	#var distance = randi_range(2, line_count - 1)
	#var l = randi_range(0, line_count - distance - 1)# randi_range(0, line_count - distance) #randi_range(0, line_count - distance)
	#var r = randi_range(0,2)
	
	#$obstacles.get_child(l).get_child(r).add_child(await WCSpawnPool.spawn_scene(battery_scene))
	
	#$obstacles.get_child(l + distance).get_child(r).add_child(await WCSpawnPool.spawn_scene(light_obstacle_scene))
	
	#for i in range(1, distance):
	#	$obstacles.get_child(l + i).get_child(r).add_child(await WCSpawnPool.spawn_scene(Void))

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
