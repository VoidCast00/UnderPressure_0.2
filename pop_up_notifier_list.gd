extends Control
@export var pick_up_notifier_slot: PackedScene
@export var v_box_container: VBoxContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.OrePickedUp.connect(listRefresh)


func listRefresh(oreType):
	for ore: PickUpSlot in v_box_container.get_children():
		print(ore)
		if oreType == ore.oreType:
			ore.Amount += 1
			ore.timer = 2.0
			print("item updated")
			return
		

	var oreObj: PickUpSlot = pick_up_notifier_slot.instantiate()
	oreObj.texture = Global.ITEM_ICONS[oreType]
	oreObj.Amount = 1
	oreObj.timer = 2.0
	oreObj.oreType = oreType
	v_box_container.add_child(oreObj)
	print("item added")
	
	
