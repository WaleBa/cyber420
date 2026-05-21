extends Node3D

@export var hard_obstacle_scene : PackedScene
@export var light_obstacle_scene : PackedScene
@export var battery_scene : PackedScene

const SPEED = 100
var difficulty = 28
var line_count = 15

func _ready() -> void:
	spawn_lines()
	spawn_obstacles()
	
func _physics_process(delta: float) -> void:
	position.z -= 100 * delta
	if(position.z < -200):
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
