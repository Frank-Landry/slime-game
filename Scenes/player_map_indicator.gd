extends MeshInstance3D

@export var player: Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Assign the value here once the game has started (Line 16-ish)
	player = get_tree().get_first_node_in_group('player')
	
	if not player:
		print_debug("PlayerMenu: Could not find a node in group 'player'!")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if player:
		global_position = Vector3(
			player.global_position.x,
			player.global_position.y + 10,
			player.global_position.z
		)
