class_name Player
extends CharacterBody3D

## Reference to the camera node for adjusting movement direction.
@onready var camera: Node3D = $CameraRig/Camera3D
## Reference to the animation tree node for the player.
@onready var anim_tree: AnimationTree = $AnimationTree
@onready var raycast: RayCast3D = $CameraRig/Camera3D/RayCast3D
@onready var skill_manager: SkillManager = $SkillManager
@export var inventory_data: InventoryData
## Determines how fast the player moves
@export var base_speed := 5.0
@export var max_health : float = 10
@export var current_health : float = 10
@export var dmg_multiplier : float = 10
@export var stamina : float = 10
@export var base_stamina : float = 10
@export var experience : float = 0
@export var next_level_experience_scaler : float = 10
@export var current_level : int = 1

## Jump velocity applied when the player jumps.
const JUMP_VELOCITY = 10

## Speed that the player is considered "running".
const RUN_SPEED = 3.5

## Tracks the last lean value for adding leaning to our running animation.
var last_lean := 0.0

## The current state that our player is in.
var state: BasePlayerState = PlayerStates.IDLE

## The player's movement input for the current physics frame.
var move_input: Vector2 = Vector2.ZERO

## The player's movement input, adjusted for the camera direction.
## This will usually be a normalized vector or zero.
var move_direction: Vector3 = Vector3.ZERO

var current_interaction_target: Object = null
var hold_timer : float = 0.0

## Called when the node is added to the scene. We use this to enter the initial state.
func _ready() -> void:
	state.enter(self)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"): # Usually mapped to 'E'
		if raycast.is_colliding():
			var collider : Object = raycast.get_collider()
			print(collider.to_string())
	#if event.is_action_pressed("interact"): # Usually mapped to 'E'
		#if raycast.is_colliding():
			#var collider: Object = raycast.get_collider()
			#
			## Check if the thing we hit is a pickup
			#if collider.has_method("pick_up"):
				#var item: Object = collider.pick_up()
				#add_to_inventory(item)

func add_to_inventory(incoming_item: ItemData)  -> void:
	if inventory_data:
		var success:bool = inventory_data.add_item(incoming_item)
		if success:
			print("Picked up: ", incoming_item.name)
		else:
			print("Inventory is full!")
	else:
		print_debug("Player has no InventoryData resource assigned!")
## Changes the current player state and runs the correct functions.
func change_state_to(next_state: BasePlayerState) -> void:
	state.exit(self)
	state = next_state
	state.enter(self)


## Called every physics frame. Delegates update logic to the current state.
func _physics_process(delta: float) -> void:
	# Read movement input and store it on the player
	move_input = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")

	# Calculate adjusted movement direction based on camera
	move_direction = (camera.global_basis * Vector3(move_input.x, 0, move_input.y))
	move_direction = Vector3(move_direction.x, 0, move_direction.z).normalized()

	handle_interaction()

	# Delegate to current state
	state.pre_update(self)
	state.update(self, delta)


func handle_interaction() -> void:
	# If the 'interact' button is currently held down
	if Input.is_action_pressed("interact"):
		if raycast.is_colliding():
			var collider: Object = raycast.get_collider()
			
			# If we are looking at an item with hold logic
			if collider.has_method("start_interaction"):
				# If we just started looking at a new item, or switched items
				if current_interaction_target != collider:
					# Stop interacting with the old one if it existed
					if current_interaction_target and current_interaction_target.has_method("stop_interaction"):
						current_interaction_target.stop_interaction()
					
					current_interaction_target = collider
					current_interaction_target.start_interaction()
				return # Exit early so we don't clear the target
	
	# If we released the key, looked away, or the raycast hit nothing
	if current_interaction_target:
		# Assuming your item has the get_progress() function we wrote earlier
		var progress: float = current_interaction_target.get_progress() 
		# Update your UI ProgressBar here!
		if is_instance_valid(current_interaction_target) and current_interaction_target.has_method("stop_interaction"):
			current_interaction_target.stop_interaction()
		current_interaction_target = null
## Rotates the player to face the given direction and smooths the rotation.
func turn_to(direction: Vector3) -> void:
	if direction.length() > 0:
		var yaw := atan2(-direction.x, -direction.z)
		yaw = lerp_angle(rotation.y, yaw, .25)
		rotation.y = yaw


## Returns the player's current speed.
func get_current_speed() -> float:
	return velocity.length()

## Returns the player's maximum move speed after skill modifiers.
func get_move_speed() -> float:
	if skill_manager:
		return skill_manager.get_move_speed(base_speed)
	return base_speed
	
func update_velocity_using_direction(direction: Vector3, speed: float = -1.0) -> void:
	var final_speed: float = get_move_speed() if speed < 0.0 else speed
	if direction:
		velocity.x = direction.x * final_speed
		velocity.z = direction.z * final_speed
		move_and_slide()
	else:
		velocity.x = move_toward(velocity.x, 0, final_speed)
		velocity.z = move_toward(velocity.z, 0, final_speed)
