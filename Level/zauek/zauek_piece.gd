extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	$zauek_z_wiatrakiem.rotate(Vector3(0,0,1), deg_to_rad(2))


func _on_area_3d_2_area_entered(area: Area3D) -> void:
	print("entererdd")
	if(area is Player):
		get_tree().root.get_node("Level").death()
