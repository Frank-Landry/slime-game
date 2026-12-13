extends Resource
class_name SlotData

@export var item_data: ItemData
@export var quantity: int = 1: 
	set(value):
		quantity = value
		if quantity > 1 and not item_data.stackable:
			quantity = 1
