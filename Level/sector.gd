extends Node3D

class_name Sector

@export var tunel_scene : PackedScene
@export var lacznik_scene : PackedScene

var SPEED = 100
var next_position = Vector3(0,0,0)
var leading = 0
var angle = -90
# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	if(leading ):#odwrocona kolejnocs
		spawn_lacznik()
		#spawn_tunel()	
		
		next_position = Vector3(0,0,0)
		spawn_sector()
	else:
		spawn_lacznik()
		spawn_tunel()	
		position -= (next_position + Vector3(0,0,-100)).rotated(Vector3(0,1,0), deg_to_rad(angle))
		rotate(Vector3(0,1,0), deg_to_rad(angle))
		#position += Vector3(0,0,-1).rotated(Vector3(0,1,0), deg_to_rad(90.0)) * 20
	print(global_position)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _physics_process(delta: float) -> void:
	if(leading):
		position.z -= SPEED * delta

func spawn_tunel():
	next_position -= Vector3(0,0,300)
		
	var tunel = tunel_scene.instantiate()
	tunel.position = next_position
	$Pieces.add_child(tunel)
	
func spawn_lacznik():
	next_position -= Vector3(0,0,100)
	
	var lacznik = lacznik_scene.instantiate()
	lacznik.position = next_position
	$Pieces.add_child(lacznik)
	#next_position += Vector3(0,0,) <= depends on dir

func spawn_sector():
	var sector = (load("res://Level/sector.tscn") as PackedScene).instantiate()
	$Sectors.add_child(sector)
	
