extends Node
class_name InventorySystem

signal inventory_changed
signal selection_changed(index: int)


const SLOT_COUNT := 8


const ITEM_DEFS := {
	"pistol": {
		"name": "手枪",
		"type": "weapon",
		"stack_max": 1
	},

	"smg": {
		"name": "冲锋枪",
		"type": "weapon",
		"stack_max": 1
	},

	"rifle": {
		"name": "步枪",
		"type": "weapon",
		"stack_max": 1
	},

	"pistol_ammo": {
		"name": "手枪弹药",
		"type": "ammo",
		"stack_max": 100
	},

	"smg_ammo": {
		"name": "冲锋枪弹药",
		"type": "ammo",
		"stack_max": 200
	},

	"rifle_ammo": {
		"name": "步枪弹药",
		"type": "ammo",
		"stack_max": 50
	}
}


var slots: Array[Dictionary] = []

var selected_index: int = 0


func _ready() -> void:
	for i in range(SLOT_COUNT):
		slots.append(
			_empty_slot()
		)


func _empty_slot() -> Dictionary:
	return {
		"item_id": "",
		"amount": 0
	}


func get_slot(index: int) -> Dictionary:
	if index < 0 or index >= SLOT_COUNT:
		return _empty_slot()

	return slots[index].duplicate(true)


func get_item_display_name(
	item_id: String
) -> String:

	if not ITEM_DEFS.has(item_id):
		return ""

	return str(
		ITEM_DEFS[item_id]["name"]
	)


func get_item_type(
	item_id: String
) -> String:

	if not ITEM_DEFS.has(item_id):
		return ""

	return str(
		ITEM_DEFS[item_id]["type"]
	)


func select_slot(index: int) -> void:
	if index < 0 or index >= SLOT_COUNT:
		return

	selected_index = index

	selection_changed.emit(
		selected_index
	)


func add_item(
	item_id: String,
	amount: int
) -> int:

	if not ITEM_DEFS.has(item_id):
		return amount

	if amount <= 0:
		return 0


	var remaining := amount

	var stack_max := int(
		ITEM_DEFS[item_id]["stack_max"]
	)


	# --------------------------------------
	# 先填已有的同类堆叠
	# --------------------------------------

	if stack_max > 1:

		for i in range(SLOT_COUNT):

			if slots[i]["item_id"] != item_id:
				continue

			var current := int(
				slots[i]["amount"]
			)

			if current >= stack_max:
				continue


			var space := stack_max - current

			var moved := mini(
				remaining,
				space
			)


			slots[i]["amount"] = (
				current + moved
			)

			remaining -= moved


			if remaining <= 0:
				break


	# --------------------------------------
	# 剩余物品放进空格
	# --------------------------------------

	while remaining > 0:

		var empty_index := _find_empty_slot()

		if empty_index == -1:
			break


		var moved := mini(
			remaining,
			stack_max
		)


		slots[empty_index] = {
			"item_id": item_id,
			"amount": moved
		}


		remaining -= moved


	if remaining != amount:
		inventory_changed.emit()


	# 返回没能放进去的数量
	return remaining


func remove_item(
	item_id: String,
	amount: int
) -> int:

	var remaining := amount


	# 从后面的堆叠优先扣
	for i in range(
		SLOT_COUNT - 1,
		-1,
		-1
	):

		if slots[i]["item_id"] != item_id:
			continue


		var current := int(
			slots[i]["amount"]
		)


		var removed := mini(
			current,
			remaining
		)


		slots[i]["amount"] = (
			current - removed
		)

		remaining -= removed


		if int(slots[i]["amount"]) <= 0:
			slots[i] = _empty_slot()


		if remaining <= 0:
			break


	var actual_removed := (
		amount - remaining
	)


	if actual_removed > 0:
		inventory_changed.emit()


	return actual_removed


func get_total_count(
	item_id: String
) -> int:

	var total := 0

	for slot in slots:

		if slot["item_id"] == item_id:
			total += int(
				slot["amount"]
			)


	return total


func _find_empty_slot() -> int:

	for i in range(SLOT_COUNT):

		if slots[i]["item_id"] == "":
			return i


	return -1
