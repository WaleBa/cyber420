extends Node3D
var GLOBAL_SPEED = 100

@export var hard_obstacle_scene : PackedScene
@export var light_obstacle_scene : PackedScene
@export var battery_scene : PackedScene
@export var tunel_scene : PackedScene
@export var void_scene : PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	WCSpawnPool.refill(hard_obstacle_scene, 45)
	WCSpawnPool.refill(light_obstacle_scene, 45)
	WCSpawnPool.refill(battery_scene, 45)
	WCSpawnPool.refill(tunel_scene, 3)
	WCSpawnPool.refill(void_scene, 45)
	spawn_tunel()
	
func spawn_tunel():
	print(WCSpawnPool.available(light_obstacle_scene))
	var z = await WCSpawnPool.spawn_scene(tunel_scene)
	z.position.z = 300
	z.request_ready()
	add_child(z)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
