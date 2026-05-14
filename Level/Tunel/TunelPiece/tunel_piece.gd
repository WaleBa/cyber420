extends Node3D

const SPEED = 100
var last = false
var pre_last = false
var deadend = false
var difficulty = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if(difficulty != 0):
		show_obstacles(difficulty)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	return
	position.z -= SPEED * delta * get_parent().GLOBAL_SPEED
	if(position.z < -500):
		WCSpawnPool.despawn(self)
		
func show_obstacles(number_of : int):
	hide_obstacles()
	
	var n = number_of
	while n > 0:
		var child = get_node("obstacles") \
					.get_child(randi_range(0,2)) \
					.get_child(randi_range(0,2)) 
					#.get_child(randi_range(0,1))
		if(child.process_mode == PROCESS_MODE_DISABLED):
			child.process_mode = Node.PROCESS_MODE_ALWAYS
			var obs = child.get_child(randi_range(0,2))
			if(child.get_child(0).process_mode == PROCESS_MODE_DISABLED and child.get_child(1).process_mode == PROCESS_MODE_DISABLED and child.get_child(2).process_mode == PROCESS_MODE_DISABLED ):
				obs.visible = true
				obs.process_mode = Node.PROCESS_MODE_ALWAYS
				n -= 1
	
func hide_obstacles():
	for child in get_node("obstacles").get_children():
		for child2 in child.get_children():
			for child3 in child2.get_children():
				child3.visible = false
				child3.process_mode = Node.PROCESS_MODE_DISABLED
			child2.process_mode = Node.PROCESS_MODE_DISABLED
			if(child2.get_child(0).process_mode == PROCESS_MODE_ALWAYS or child2.get_child(1).process_mode == PROCESS_MODE_ALWAYS or child2.get_child(2).process_mode == PROCESS_MODE_ALWAYS ):
				print("gigiigigigigigigigiigigigigigigigi")
	


func _on_area_3d_area_entered(area: Area3D) -> void:
	return
	get_parent().print_chuj(self)
	if(pre_last == true):
		get_parent().cc()
	elif(last == true):
		get_parent().ccc()
	elif(deadend == true):
		print("DEATH DEATH DEATH DEAHT")
		get_parent().spawning = false
	print("hello") # Replace with function body.
