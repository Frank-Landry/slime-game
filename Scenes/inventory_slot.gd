extends Panel

@onready var icon_rect: TextureRect = $Icon
@onready var quantity_label: Label = $Quantity

func set_slot_data(slot_data: SlotData) -> void:
	if slot_data and slot_data.item_data:
		icon_rect.texture = slot_data.item_data.icon
		icon_rect.show()
		if slot_data.quantity > 1:
			quantity_label.text = str(slot_data.quantity)
		else:
			quantity_label.text = ""
	else:
		icon_rect.hide()
		quantity_label.text = ""
