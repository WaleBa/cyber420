extends Area3D

var projectile = preload("res://Player/projectile/projectile.tscn")
var points = 0
const LEFT_X = 20.0
const RIGHT_X= -20.0
const CENTER_X = 0.0
const SPEED = 3

var input_counter = 0
var pressed = false
var pressed_2 = false
var target_x = CENTER_X
var direction
var bullets = 10
var pos_when

enum {
	RIGHT,
	LEFT
}

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	get_input(delta)
	
func get_input(_delta):
	if Input.is_action_pressed("left"):
		if(input_counter < 14 and pressed == false):
			if(target_x == CENTER_X):
				target_x = LEFT_X
			elif(target_x == RIGHT_X):
				target_x = CENTER_X
			pos_when = position
			
		if(input_counter > 14 and pressed_2 == false):
			if(target_x == CENTER_X):
				target_x = LEFT_X
			elif(target_x == RIGHT_X):
				target_x = CENTER_X
			pressed_2 = true
		direction = LEFT
		input_counter += 1
		pressed = true
		
	if Input.is_action_just_released("left"):
		input_counter = 0
		pressed = false
		pressed_2 = false
		
	if Input.is_action_just_released("right"):
		input_counter = 0
		pressed = false
		pressed_2 = false
		
	if Input.is_action_pressed("right"):
		if(input_counter < 14 and pressed == false):
			if(target_x == CENTER_X):
				target_x = RIGHT_X
			elif(target_x == LEFT_X):
				target_x = CENTER_X
			pos_when = position
		if(input_counter > 14 and pressed_2 == false):	
			if(target_x == CENTER_X):
				target_x = RIGHT_X
			elif(target_x == LEFT_X):
				target_x = CENTER_X
			pressed_2 = true
		direction = RIGHT
		input_counter += 1
		pressed = true
		
	if Input.is_action_pressed("shoot"):
		if(!$Timer.is_stopped()):
			return
		if($Control/ProgressBar.value != 0 or bullets == 0):
			return
		var bullet = projectile.instantiate()
		bullet.position = position
		bullet.target_x = target_x
		get_parent().add_child(bullet)
		$Timer.start()
		bullets -= 1
		$Control/Label.text = str(bullets)
		$Control/ProgressBar.value = 100
		$AudioStreamPlayer3D.stream = preload("res://Assets/sounds/shot.wav")
		$AudioStreamPlayer3D.play()

func _physics_process(delta):
	match(direction):
		LEFT:
			if(position.distance_to(Vector3(target_x,0,0)) < pos_when.distance_to(Vector3(target_x,0,0)) / 5):
				$Striker.rotation.z = lerp($Striker.rotation.z, deg_to_rad(0), SPEED * 3 * delta * get_parent().GLOBAL_SPEED)
			elif(position.distance_to(Vector3(target_x,0,0)) < pos_when.distance_to(Vector3(target_x,0,0)) / 2):
				$Striker.rotation.z = lerp($Striker.rotation.z, deg_to_rad(-20), SPEED * 3 * delta * get_parent().GLOBAL_SPEED)
			elif(position.distance_to(Vector3(target_x,0,0)) > pos_when.distance_to(Vector3(target_x,0,0)) / 2):
				$Striker.rotation.z = lerp($Striker.rotation.z, deg_to_rad(20), SPEED * 3 * delta * get_parent().GLOBAL_SPEED)
		
		RIGHT:
			if(position.distance_to(Vector3(target_x,0,0)) < pos_when.distance_to(Vector3(target_x,0,0)) / 5):
				$Striker.rotation.z = lerp($Striker.rotation.z, deg_to_rad(0), SPEED * 3 * delta * get_parent().GLOBAL_SPEED)
			elif(position.distance_to(Vector3(target_x,0,0)) < pos_when.distance_to(Vector3(target_x,0,0)) / 2):
				$Striker.rotation.z = lerp($Striker.rotation.z, deg_to_rad(20), SPEED * 3 * delta * get_parent().GLOBAL_SPEED)
			elif(position.distance_to(Vector3(target_x,0,0)) > pos_when.distance_to(Vector3(target_x,0,0)) / 2):
				$Striker.rotation.z = lerp($Striker.rotation.z, deg_to_rad(-20), SPEED * 3 * delta * get_parent().GLOBAL_SPEED)
		
	position.x = lerp(position.x, target_x, SPEED * delta  * get_parent().GLOBAL_SPEED)
	
	if($Control/ProgressBar.value != 0):
		$Control/ProgressBar.value -= 3
		
	points += 2
	$Control/points.text = str(points)

func _on_area_entered(area: Area3D) -> void:
	print("nn")
	if(area is light_obstacle):
		pass#get_tree().reload_current_scene()
	elif(area is hard_obstacle):
		pass#get_tree().reload_current_scene()
	elif(area is battery):
		bullets += 1
		$Control/Label.text = str(bullets)
		area.visible = false
		points += 100
		print("bbbbbb")
		
func show_arrows(left = false, right = false, forward = false):
	if(left):
		$Control/Turns/left.visible = true
	if(right):
		$Control/Turns/right.visible = true
	if(forward):
		$Control/Turns/forward.visible = true

func hide_arrows():
	$Control/Turns/left.visible = false
	$Control/Turns/right.visible = false
	$Control/Turns/forward.visible = false	
	
func get_track() -> int:
	print("pos.x: " + str(position.x))
	if(position.distance_to(Vector3(CENTER_X,0,0)) < 13.3333333333):
		return CENTER_X
	if(position.distance_to(Vector3(LEFT_X,0,0)) < 13.3333):
		return LEFT_X
	if(position.distance_to(Vector3(RIGHT_X,0,0)) < 13.3333):
		return RIGHT_X
	return CENTER_X	
