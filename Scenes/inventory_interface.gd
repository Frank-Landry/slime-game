extends Control

@export var inventory_data: InventoryData

@onready var grid_container: GridContainer = $GridContainer
const SLOT_SCENE = preload("res://scenes/inventory_slot.tscn")

func _ready() -> void:
	if inventory_data:
		inventory_data.inventory_updated.connect(populate_grid)
		populate_grid(inventory_data)
	else:
		print_debug("Inventory UI: No InventoryData resource assigned!")

func populate_grid(data: InventoryData) -> void:
	# Clear existing slots
	for child in grid_container.get_children():
		child.queue_free()
		
	for slot_data in data.slots:
		var slot_ui := SLOT_SCENE.instantiate()
		grid_container.add_child(slot_ui)
		slot_ui.set_slot_data(slot_data) # Clean and encapsulated
		
