extends Area3D

# This allows you to drag any ItemData resource (Sword, Potion) into the inspector
@export var item_data: ItemData
@export var hold_time: float = 1.5
@onready var mesh_instance: MeshInstance3D = $MeshInstance3D
var current_hold_time: float = 0.0
var is_being_held: bool = false

func _ready() -> void:
	_update_visuals()
func _process(delta: float) -> void:
	if is_being_held:
		current_hold_time += delta
		if current_hold_time >= hold_time:
			# Successfully picked up!
			complete_pickup()
	else:
		# Gradually reset the timer if the player lets go or looks away
		current_hold_time = move_toward(current_hold_time, 0.0, delta * 2.0)
	
func start_interaction() -> void:
	is_being_held = true

func stop_interaction() -> void:
	is_being_held = false

func complete_pickup() -> void:
	# Find the player to send the data
	var player: Player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("add_to_inventory"):
		player.add_to_inventory(item_data)
		queue_free()

# This is useful for UI progress bars later
func get_progress() -> float:
	return clamp(current_hold_time / hold_time, 0.0, 1.0)
	
func _update_visuals() -> void:
	if item_data and item_data.mesh:
		mesh_instance.mesh = item_data.mesh
	else:
		# Fallback if you forgot to assign a mesh to the ItemData
		print_debug("No mesh found for: ", item_data.name if item_data else "Unknown")

# This is the function your Player or World script will call
func pick_up() -> ItemData:
	# Here you'd eventually play a sound or particle effect
	queue_free() # Remove from the 3D world
	return item_data
