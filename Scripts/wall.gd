extends Node3D

const SPEED = 100

func _physics_process(delta: float) -> void:
	position.z -= SPEED * delta
	if(position.z < -500):
		queue_free()
			
	
