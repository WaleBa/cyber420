extends Node3D

var tunel_scene = preload("res://Scenes/TunelPiece.tscn")
var left_pieces = 10
var difficulty = 4
var GLOBAL_SPEED = 1.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	WCSpawnPool.refill(tunel_scene, 99)


func _on_timer_timeout() -> void:
	if(left_pieces == 0):
		return
	var tunel := await WCSpawnPool.spawn_scene(tunel_scene)
	left_pieces -= 1
	tunel.position.z = 1200
	#tunel.get_node("tunel_Textura").get_node("AnimationPlayer").play("PlaneAction_002")
	tunel.show_obstacles(difficulty)
	add_child(tunel)
	GLOBAL_SPEED += 0.01
	if($Timer.wait_time > 0.02):
		$Timer.wait_time -= 0.02
	if(left_pieces == 0):
		print("vcchhc")
