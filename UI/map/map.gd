extends Control


var map_grid: Array[Array] = []
var width: int = 5
var height: int = 5
const MAP_OFFSET = 426

var FULL_OFFSET = 100
var CENTER_OFFSET = 25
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


func _ready():
	# Initialize the grid
	FULL_OFFSET = 300 / width
	CENTER_OFFSET = FULL_OFFSET / 4
	for y in range(height):
		map_grid.append([])
		for x in range(width):
			var new_obj = map_object.new()
			new_obj.grid_pos = Vector2(y,x)
			map_grid[y].append(new_obj)
			
	# describe first object
	map_grid[int(width / 2)][height - 1].orientation = UP   
	to_set_pool.append(map_grid[int(width / 2)][height - 1])
	
	while(to_set_pool.size() > 0):
		var obj = to_set_pool.get(randi_range(0, to_set_pool.size() - 1))
		touch_objects(obj)
		
	var mm: Array[Array] = []
	for y in range(height):
		mm.append([])
		for x in range(width):
			mm[y].append(map_grid[x][y].orientation)
	
	print(mm)
func _process(delta: float) -> void:
	get_input(delta)
	
func get_input(_delta):
	if Input.is_action_just_released("left"):
		meta_x = null
			# Initialize the grid
		FULL_OFFSET = 300 / width
		CENTER_OFFSET = FULL_OFFSET / 4
		map_grid.clear()
		for y in range(height):
			map_grid.append([])
			for x in range(width):
				var new_obj = map_object.new()
				new_obj.grid_pos = Vector2(y,x)
				map_grid[y].append(new_obj)
			
	# describe first object
		map_grid[int(width / 2)][height - 1].orientation = UP   
		to_set_pool.append(map_grid[int(width / 2)][height - 1])
	
		while(to_set_pool.size() > 0):
			var obj = to_set_pool.get(randi_range(0, to_set_pool.size() - 1))
			touch_objects(obj)
		queue_redraw()

func touch_objects(obj : map_object):
	var o = obj.orientation
	var obj_pos = obj.grid_pos
	var new_o
	
	#left
	if(o == 0): 
		new_o = 3
	else:
		new_o = o - 1
	var new_obj_pos = obj.grid_pos + grid_turns[new_o]
	if(new_obj_pos.x < width and new_obj_pos.x > -1 and new_obj_pos.y < height and new_obj_pos.y > -1):
		var new_obj = map_grid[new_obj_pos.x][new_obj_pos.y]
		if(new_obj.orientation == null):
			new_obj.orientation = new_o
			to_set_pool.append(new_obj)
			obj.left = true
	#right
	if(o == 3):
		new_o = 0
	else:
		new_o = o + 1
	new_obj_pos = obj.grid_pos + grid_turns[new_o]
	if(new_obj_pos.x < width and new_obj_pos.x > -1 and new_obj_pos.y < height and new_obj_pos.y > -1):
		var new_obj = map_grid[new_obj_pos.x][new_obj_pos.y]
		if(new_obj.orientation == null):
			new_obj.orientation = new_o
			to_set_pool.append(new_obj)
			obj.right = true
	#forward
	new_o = o
	new_obj_pos = obj.grid_pos + grid_turns[new_o]
	if(new_obj_pos.x < width and new_obj_pos.x > -1 and new_obj_pos.y < height and new_obj_pos.y > -1):
		var new_obj = map_grid[new_obj_pos.x][new_obj_pos.y]
		if(new_obj.orientation == null):
			new_obj.orientation = new_o
			to_set_pool.append(new_obj)
			obj.forward = true

	if(obj.left == false and obj.right == false and obj.forward == false):
		obj.deadend = true
		
	to_set_pool.pop_at(to_set_pool.find(obj))
	#print(to_set_pool.get(to_set_pool.size() - 1).grid_pos)
	#print(to_set_pool.size())
				


func draw_obj(obj : map_object, dir : int):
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

func draw_all_per_one(obj : map_object):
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
		
func draw_obj_2(obj : map_object):
	#left
	if(obj.left == true):
		var o = obj.orientation
		var new_o
		new_o = o - 1
		var new_obj_pos = obj.grid_pos + grid_turns[new_o]
		var new_obj = map_grid[new_obj_pos.x][new_obj_pos.y]
				
		
		var obj_a_pos = Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100+ 25, CENTER_OFFSET + obj.grid_pos.y * 100+ 25)
		var new_obj_a_pos = Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100+ 25)
		#horizontal
		if(obj_a_pos.x < new_obj_a_pos.x):
			var f = Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100 - 25 + 25, CENTER_OFFSET + obj.grid_pos.y * 100+ 25)
			var t = Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100 + 25 + 25, CENTER_OFFSET + new_obj.grid_pos.y * 100+ 25)	
			draw_line(f, t, Color.ALICE_BLUE, 50)
		elif(obj_a_pos.x > new_obj_a_pos.x):
			var f = Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100 + 25+ 25, CENTER_OFFSET + obj.grid_pos.y * 100 +25)
			var t = Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100 - 25+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100 + 25)
			draw_line(f, t, Color.ALICE_BLUE, 50)
		#vertical
		elif(obj_a_pos.y > new_obj_a_pos.y):
			var f = Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100+ 25, CENTER_OFFSET + obj.grid_pos.y * 100 - 25+ 25)
			var t = Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100 + 25+ 25)	
			draw_line(f, t, Color.ALICE_BLUE, 50)
		
		elif(obj_a_pos.y < new_obj_a_pos.y):
			var f = Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100+ 25, CENTER_OFFSET + obj.grid_pos.y * 100 + 25+ 25)
			var t = Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100 - 25+ 25)
			draw_line(f, t, Color.ALICE_BLUE, 50)
	
	#right
	if(obj.right == true):
		var o = obj.orientation
		var new_o
		if(o == 3):
			new_o = 0
		else:
			new_o = o + 1
		var new_obj_pos = obj.grid_pos + grid_turns[new_o]
		var new_obj = map_grid[new_obj_pos.x][new_obj_pos.y]
				
		
		var obj_a_pos = Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100+ 25, CENTER_OFFSET + obj.grid_pos.y * 100+ 25)
		var new_obj_a_pos = Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100+ 25)
		#horizontal
		if(obj_a_pos.x < new_obj_a_pos.x):
			var f = Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100 - 25+ 25, CENTER_OFFSET + obj.grid_pos.y * 100+ 25)
			var t = Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100 + 25+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100+ 25)	
			draw_line(f, t, Color.ALICE_BLUE, 50)
		elif(obj_a_pos.x > new_obj_a_pos.x):
			var f = Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100 + 25+ 25, CENTER_OFFSET + obj.grid_pos.y * 100+ 25)
			var t = Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100 - 25+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100+ 25)
			draw_line(f, t, Color.ALICE_BLUE, 50)
		#vertical
		elif(obj_a_pos.y > new_obj_a_pos.y):
			var f = Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100+ 25, CENTER_OFFSET + obj.grid_pos.y * 100 - 25+ 25)
			var t =Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100 + 25+ 25)	
			draw_line(f, t, Color.ALICE_BLUE, 50)
		elif(obj_a_pos.y < new_obj_a_pos.y):
			var f =Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100+ 25, CENTER_OFFSET + obj.grid_pos.y * 100 + 25+ 25)
			var t =Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100 - 25+ 25)
			draw_line(f, t, Color.ALICE_BLUE, 50)
	#forward
	if(obj.forward == true):
		var o = obj.orientation
		var new_o
		new_o = o
		var new_obj_pos = obj.grid_pos + grid_turns[new_o]
		var new_obj = map_grid[new_obj_pos.x][new_obj_pos.y]
				
		
		var obj_a_pos = Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100+ 25, CENTER_OFFSET + obj.grid_pos.y * 100+ 25)
		var new_obj_a_pos = Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100+ 25)
		#horizontal
		if(obj_a_pos.x < new_obj_a_pos.x):
			var f = Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100 - 25+ 25, CENTER_OFFSET + obj.grid_pos.y * 100+ 25)
			var t =Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100 + 25+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100+ 25)	
			draw_line(f, t, Color.ALICE_BLUE, 50)
		elif(obj_a_pos.x > new_obj_a_pos.x):
			var f =Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100 + 25+ 25, CENTER_OFFSET + obj.grid_pos.y * 100+ 25)
			var t =Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100 - 25+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100+ 25)
			draw_line(f, t, Color.ALICE_BLUE, 50)
		#vertical
		elif(obj_a_pos.y > new_obj_a_pos.y):
			var f =Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100+ 25, CENTER_OFFSET + obj.grid_pos.y * 100 - 25+ 25)
			var t =Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100 + 25+ 25)	
			draw_line(f, t, Color.ALICE_BLUE, 50)
		elif(obj_a_pos.y < new_obj_a_pos.y):
			var f= Vector2(MAP_OFFSET + CENTER_OFFSET + obj.grid_pos.x * 100+ 25, CENTER_OFFSET + obj.grid_pos.y * 100 + 25+ 25)
			var t =Vector2(MAP_OFFSET + CENTER_OFFSET + new_obj.grid_pos.x * 100+ 25, CENTER_OFFSET + new_obj.grid_pos.y * 100 - 25+ 25)
			draw_line(f, t, Color.ALICE_BLUE, 50)

func choose_and_draw_meta():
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
		print("kk: " + str(kk[0]) + " l_var: " + str(l_var) + " n_var: " + str(n_var))
		z = kk[randi_range(0, kk.size() - 1)]
	if(meta_x == null):
		meta_x = z
	draw_rect(Rect2(426 + CENTER_OFFSET +meta_x * FULL_OFFSET, 0* FULL_OFFSET + CENTER_OFFSET,2*CENTER_OFFSET,2*CENTER_OFFSET),Color.GREEN, true, -1)			

func _draw():
	for y in range(height):
		for x in range(width):
			draw_all_per_one(map_grid[x][y])
			##print(map_grid[x][y].grid_pos)
	choose_and_draw_meta()
			
	draw_rect(Rect2(426 + CENTER_OFFSET + int(width / 2) * FULL_OFFSET, height* FULL_OFFSET - CENTER_OFFSET,2*CENTER_OFFSET,2*CENTER_OFFSET),Color.GREEN, true, -1)				
			
			
			#draw_rect(Rect2(426 + 25 + map_grid[x][y].grid_pos.x * 100,25 + map_grid[x][y].grid_pos.y * 100,50,50),Color.GREEN, true, -1)
	
	
	#draw_rect(Rect2(MAP_OFFSET + CENTER_OFFSET + 1 * 100,CENTER_OFFSET + 1 * 100,50,100), Color.GREEN, true, -1)
	#draw_rect(Rect2(426 + 25 +1 * 100,25 + 2* 100 + 25,50,50),Color.RED, true, -1)
	#draw_rect(Rect2(426 + 25 +1 * 100,0 + 0* 100 ,50,50),Color.RED, true, -1)
	#draw_rect(Rect2(426 + 25 +2 * 100,25 + 2* 100,50,50),Color.RED, true, -1)
	#draw_rect(Rect2(426 + 25 + 2 * 100,25 + 1 * 100,50,100), Color.GREEN, true, -1)
	#draw_line(Vector2(426 + 50,0),Vector2(426 + 50, 100), Color.GREEN, 50)
