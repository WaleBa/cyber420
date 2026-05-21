extends Area3D

class_name hard_obstacle
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
func vanish():
	WCSpawnPool.despawn(self)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
