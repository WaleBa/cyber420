extends Control

var current_map_grid
var map_grid: Array[Array] = []
var width: int = 3
var height: int = 3
var MAP_OFFSET = 426
var seen = true
var FULL_OFFSET
var CENTER_OFFSET

var meta_x = null
var to_set_pool: Array = []

enum {
	LEFT,
	UP,
	RIGHT,
	DOWN,
}

var grid_turns: Array[Vector2] = [
	Vector2(-1,0),#left
	Vector2(0,-1),#up
	Vector2(1,0),#right
	Vector2(0,1),#down
]

enum {
	O_LEFT,
	O_FORWARD,
	O_RIGHT
}

func generate_map():
	map_grid.clear()
	for x in range(width):
		map_grid.append([])
		for y in range(height):
			var new_obj = map_block.new()
			new_obj.grid_pos = Vector2(x,y)
			map_grid[x].append(new_obj)
				
	var first_tunel = map_grid[int(width / 2)][height - 1]
	first_tunel.orientation = UP   
	to_set_pool.append(first_tunel)
	current_map_grid = first_tunel
	
	while(to_set_pool.size() > 0):
		var obj = to_set_pool.get(randi_range(0, to_set_pool.size() - 1))
		spread_block(obj)
		
func set_offsets():
	var z
	var n_off
	if(width > height):
		z = width
		n_off = width - height
	else:
		z = height
		n_off = height - width
	FULL_OFFSET = 300 / z
	CENTER_OFFSET = FULL_OFFSET / 4
 
	if(width < height):
		MAP_OFFSET = 426 + (height - width) * CENTER_OFFSET*2# + CENTER_OFFSET * n_off + CENTER_OFFSET * 3
func _ready():
	pass#generate_map()
	#draw_map()

func _process(delta: float) -> void:
	if(current_map_grid.grid_pos.x == meta_x and current_map_grid.grid_pos.y == 0):
		print("WIN WIN WIN WIN WIN")
		if(height - width == 2):
			width += 2
		else:
			height += 1
		generate_map()
		draw_map()
		get_parent().spawn_sector_2()
		$Timer.start()
	get_input(delta)
	
func turn_left():
	if(current_map_grid.left == true):
			var new_o
			if(current_map_grid.orientation == 0): 
				new_o = 3
			else:
				new_o = current_map_grid.orientation - 1
			var p = current_map_grid.grid_pos + grid_turns[new_o]
			current_map_grid = map_grid[p.x][p.y]
			queue_redraw()
func turn_right():
	if(current_map_grid.right == true):
			var new_o
			if(current_map_grid.orientation == 3):
				new_o = 0
			else:
				new_o = current_map_grid.orientation + 1
			var p = current_map_grid.grid_pos + grid_turns[new_o]
			current_map_grid = map_grid[p.x][p.y]
			queue_redraw()
func turn_forward():
	if(current_map_grid.forward == true):
			var new_o
			new_o = current_map_grid.orientation
			var p = current_map_grid.grid_pos + grid_turns[new_o]
			current_map_grid = map_grid[p.x][p.y]
			queue_redraw()

func get_input(_delta):
	if Input.is_action_just_released("map_left"):
		seen = true
		queue_redraw()
	if Input.is_action_just_released("map_right"):
		if(current_map_grid.right == true):
			var new_o
			if(current_map_grid.orientation == 3):
				new_o = 0
			else:
				new_o = current_map_grid.orientation + 1
			var p = current_map_grid.grid_pos + grid_turns[new_o]
			current_map_grid = map_grid[p.x][p.y]
			queue_redraw()
	if Input.is_action_just_released("map_forward"):
		if(current_map_grid.forward == true):
			var new_o
			new_o = current_map_grid.orientation
			var p = current_map_grid.grid_pos + grid_turns[new_o]
			current_map_grid = map_grid[p.x][p.y]
			queue_redraw()
	if Input.is_action_just_released("left"):
		meta_x = null
		generate_map()
		queue_redraw()

 
func get_block(obj : map_block, direction : int) -> map_block:
	var new_o
	match(direction):
		O_LEFT:
			if(obj.orientation == 0): 
				new_o = 3
			else:
				new_o = obj.orientation - 1
		O_RIGHT:
			if(obj.orientation == 3):
				new_o = 0
			else:
				new_o = obj.orientation + 1
		O_FORWARD:
			new_o = obj.orientation

	var obj_pos = obj.grid_pos
	var new_obj_pos = obj.grid_pos + grid_turns[new_o]
	if(new_obj_pos.x < width and new_obj_pos.x > -1 and new_obj_pos.y < height and new_obj_pos.y > -1):
		return map_grid[new_obj_pos.x][new_obj_pos.y]
	return null

func spread_block(obj : map_block):
	var l = get_block(obj, O_LEFT)
	if(l != null):
		if(l.orientation == null):
			var new_o
			if(obj.orientation == 0): 
				new_o = 3
			else:
				new_o = obj.orientation - 1
			l.orientation = new_o
			to_set_pool.append(l)
			obj.left = true	
	var r = get_block(obj, O_RIGHT)
	if(r != null):
		if(r.orientation == null):
			var new_o
			if(obj.orientation == 3):
				new_o = 0
			else:
				new_o = obj.orientation + 1
			r.orientation =new_o
			to_set_pool.append(r)
			obj.right = true	
	var f = get_block(obj, O_FORWARD)
	if(f != null):
		if(f.orientation == null):
			var new_o
			new_o = obj.orientation
			f.orientation =new_o
		#	f.orientation = obj.orientation
			to_set_pool.append(f)
			obj.forward = true	
	
	if(obj.left == false and obj.right == false and obj.forward == false):
		obj.deadend = true
		
	to_set_pool.pop_at(to_set_pool.find(obj))

func draw_obj(obj : map_block, dir : int):
	var obj_pos_a = Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * FULL_OFFSET+ CENTER_OFFSET, CENTER_OFFSET + obj.grid_pos.y * FULL_OFFSET+ CENTER_OFFSET)
	var target_pos_a = obj_pos_a + grid_turns[dir] * FULL_OFFSET
	
	var offset = Vector2(CENTER_OFFSET, 0)
	if(dir == LEFT or dir == RIGHT):
		if(obj_pos_a.x < target_pos_a.x):
			obj_pos_a -= Vector2(CENTER_OFFSET, 0)
			target_pos_a += Vector2(CENTER_OFFSET,0)
		elif(obj_pos_a.x > target_pos_a.x):
			obj_pos_a += Vector2(CENTER_OFFSET, 0)
			target_pos_a -= Vector2(CENTER_OFFSET,0)
	elif(dir == UP or dir == DOWN):
		if(obj_pos_a.y < target_pos_a.y):
			obj_pos_a -= Vector2(0, CENTER_OFFSET)
			target_pos_a += Vector2(0, CENTER_OFFSET)
		elif(obj_pos_a.y > target_pos_a.y):
			obj_pos_a += Vector2(0, CENTER_OFFSET)
			target_pos_a -= Vector2(0, CENTER_OFFSET)
				
	draw_line(obj_pos_a, target_pos_a, Color.RED, 2*CENTER_OFFSET)

func draw_all_per_one(obj : map_block):
	if(obj.left == true):
		if(obj.orientation == 0):
			draw_obj(obj, 3)
		else:
			draw_obj(obj, obj.orientation - 1)
	if(obj.right == true):
		if(obj.orientation == 3):
			draw_obj(obj, 0)
		else:
			draw_obj(obj, obj.orientation + 1)
	if(obj.forward == true):
		draw_obj(obj, obj.orientation)

func choose_and_draw_meta():
	if(meta_x != null):
		draw_rect(Rect2(MAP_OFFSET + CENTER_OFFSET +meta_x * FULL_OFFSET, 0* FULL_OFFSET + CENTER_OFFSET,2*CENTER_OFFSET,2*CENTER_OFFSET),Color.GREEN, true, -1)			
		return
	var zz = []
	var kk = [0]
	var z
	var l_var = 0
	for i in width:
		var n_var = 0
		zz.append(map_grid[i][0])
		if(map_grid[i][0].left == true):
			n_var += 1
		if(map_grid[i][0].right == true):
			n_var += 1
		if(map_grid[i][0].forward == true):
			n_var += 1
		if(n_var < l_var):
			l_var = n_var
			kk.clear()
			kk.append(i)
		elif(n_var == l_var):
			kk.append(i)
		z = kk[randi_range(0, kk.size() - 1)]
	if(meta_x == null):
		meta_x = z
	draw_rect(Rect2(MAP_OFFSET + CENTER_OFFSET +meta_x * FULL_OFFSET, 0* FULL_OFFSET + CENTER_OFFSET,2*CENTER_OFFSET,2*CENTER_OFFSET),Color.GREEN, true, -1)			

func _draw():
<<<<<<< HEAD
	if(seen == true):
		return
	draw_map()
	for y in range(height):
		for x in range(width):
=======

	if(seen == true):
		return
	set_offsets()
	#draw_map()
	print("draw")
	for x in range(width):
		for y in range(height):
>>>>>>> turns
			draw_all_per_one(map_grid[x][y])
			##print(map_grid[x][y].grid_pos)
	choose_and_draw_meta()
			
<<<<<<< HEAD
	draw_rect(Rect2(426 + CENTER_OFFSET + int(width / 2) * FULL_OFFSET, height* FULL_OFFSET - CENTER_OFFSET,2*CENTER_OFFSET,2*CENTER_OFFSET),Color.GREEN, true, -1)				
	draw_rect(Rect2(426 + CENTER_OFFSET +current_map_grid.grid_pos.x * FULL_OFFSET, current_map_grid.grid_pos.y * FULL_OFFSET + CENTER_OFFSET,2*CENTER_OFFSET,2*CENTER_OFFSET),Color.YELLOW, true, -1)					
=======
	draw_rect(Rect2(MAP_OFFSET + CENTER_OFFSET + int(width / 2) * FULL_OFFSET, height* FULL_OFFSET - CENTER_OFFSET,2*CENTER_OFFSET,2*CENTER_OFFSET),Color.GREEN, true, -1)				
	draw_rect(Rect2(MAP_OFFSET + CENTER_OFFSET +current_map_grid.grid_pos.x * FULL_OFFSET, current_map_grid.grid_pos.y * FULL_OFFSET + CENTER_OFFSET,2*CENTER_OFFSET,2*CENTER_OFFSET),Color.YELLOW, true, -1)					
	print("current_map_grid_pos: " + str(current_map_grid.grid_pos))
>>>>>>> turns

func rd():
	queue_redraw()


func _on_timer_timeout() -> void:
	#seen = true
	$Control/Panel.visible = false
	queue_redraw()

func draw_map():
	seen = false
	queue_redraw()
	$Control/Panel.visible = true
	
func _on_timer_timeout() -> void:
	seen = true
	queue_redraw()
	$Control/Panel.visible = false
