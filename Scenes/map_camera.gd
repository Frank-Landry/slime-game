extends Camera3D

@export var player: Node3D
@export var height: float = 50.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if player:
		global_position = Vector3(
			player.global_position.x, 
			player.global_position.y + height,
			player.global_position.z
		)
