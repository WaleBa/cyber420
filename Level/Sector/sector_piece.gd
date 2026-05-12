extends Node3D

var deadend_preload = preload("res://Level/Sector/DeadendPiece/deadend_piece.tscn")
var lacznik_preload = preload("res://Level/Sector/LacznikPiece/lacznik_piece.tscn")
var tunel_preload = preload("res://Level/Sector/TunelPiece/TunelPiece.tscn")

const SPEED = 100

var length

enum {
	LEFT,
	FORWARD,
	RIGHT,
}

enum {
	DEADEND,
	LACZNIK,
	TUNEL,
}

var tunel_offset = 300
var lacznik_offset = 200
var deadend_offset = 50

var next_piece_pos = Vector3(0,0,300)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func spawn_deadend_piece():
	var deadend_piece = deadend_preload.instantiate()
	deadend_piece.position = next_piece_pos
	add_child(deadend_piece)
	
	next_piece_pos += Vector3(0,0,50)
	print("deadend: " + str(deadend_piece) + " pos: " + str(next_piece_pos))
func spawn_tunel_piece():
	var tunel_piece = tunel_preload.instantiate()
	tunel_piece.position = next_piece_pos
	add_child(tunel_piece)
	
	next_piece_pos += Vector3(0,0,300)
	print("tunel: " + str(tunel_piece) + " pos: " + str(next_piece_pos))
func spawn_lacznik_piece(block : map_block):		#+ extra 100 per side
	var lacznik_piece = lacznik_preload.instantiate()
	lacznik_piece.position = next_piece_pos
	lacznik_piece.own_map_block = block
	add_child(lacznik_piece)
	
	next_piece_pos += Vector3(0,0,100)
	print("lacznik: " + str(lacznik_piece) + " pos: " + str(next_piece_pos))
	

func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	position.z -= SPEED * delta * get_parent().GLOBAL_SPEED
	
func turn():
	print("turning")


func _on_area_3d_area_entered(area: Area3D) -> void:
	turn()
