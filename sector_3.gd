extends Node3D

var half = false
var SPEED = 1
var M_SPEED = 100
var y_rot 
var deadend = false
var own_map_block : map_block

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func _physics_process(delta: float) -> void:
	position.z -= M_SPEED * delta * get_parent().GLOBAL_SPEED
	if(position.z > 50):
		return
	if(half == false):
		rotation.z = lerp(rotation.z, deg_to_rad(-90), SPEED  * delta * get_parent().GLOBAL_SPEED)
		rotation.x = lerp(rotation.x, deg_to_rad(-90), SPEED  * delta * get_parent().GLOBAL_SPEED)
		rotation.y = lerp(y_rot, deg_to_rad(-90), SPEED * delta * get_parent().GLOBAL_SPEED)
		position.x =  lerp(position.x, 0.0, SPEED *delta * get_parent().GLOBAL_SPEED)
		position.z =  lerp(position.z, 0.0, SPEED* delta * get_parent().GLOBAL_SPEED)
		position.y =  lerp(position.y, 90.0, SPEED * delta * get_parent().GLOBAL_SPEED)
	else: 
		pass
		#rotation.z = lerp(rotation.z, deg_to_rad(0), SPEED * delta * get_parent().GLOBAL_SPEED)
		#rotation.x = lerp(rotation.x, deg_to_rad(0), SPEED * delta * get_parent().GLOBAL_SPEED)
		#rotation.y = lerp(y_rot, deg_to_rad(0), SPEED* delta * get_parent().GLOBAL_SPEED)
		#position.x =  lerp(position.x, 0.0, SPEED* delta * get_parent().GLOBAL_SPEED)
		#position.z =  lerp(position.z, 0.0, SPEED  * delta * get_parent().GLOBAL_SPEED)
		#position.y =  lerp(position.y, 0.0, SPEED * delta * get_parent().GLOBAL_SPEED)
	if(deg_to_rad(90) + rotation.z < deg_to_rad(5)):
		half = true
	print(str(rotation.z) + " ... " + str(half))
	if(deg_to_rad(0) - rotation.z < deg_to_rad(5)):
		half = false
