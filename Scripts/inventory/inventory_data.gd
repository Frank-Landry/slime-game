extends Resource
class_name InventoryData

signal inventory_updated(inventory_data: InventoryData)

@export var slots: Array[SlotData]

func drop_slot_data(grabbed_slot_data: SlotData, index: int) -> SlotData:
	var target_slot_data:= slots[index]
	var return_slot_data: SlotData
	if target_slot_data and target_slot_data.can_fully_merge_with(grabbed_slot_data):
		target_slot_data.fully_merge_with(grabbed_slot_data)
	else:
		slots[index] = grabbed_slot_data
		return_slot_data = target_slot_data
	inventory_updated.emit(self)
	return return_slot_data

func add_item(item_data: ItemData) -> bool:
	# 1. Try to find an existing stack for stackable items
	for slot in slots:
		if slot and slot.item_data == item_data and item_data.stackable:
			slot.quantity += 1
			inventory_updated.emit(self)
			return true
			
	# 2. Try to find an empty slot (where the slot is null)
	for i in range(slots.size()):
		if slots[i] == null:
			var new_slot: SlotData = SlotData.new()
			new_slot.item_data = item_data
			new_slot.quantity = 1
			slots[i] = new_slot
			inventory_updated.emit(self)
			return true
			
	# Inventory is full!
	return false
