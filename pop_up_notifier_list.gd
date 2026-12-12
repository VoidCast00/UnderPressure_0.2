extends Control
@export var pick_up_notifier_slot: PackedScene
@export var v_box_container: VBoxContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.OrePickedUp.connect(listRefresh)


func listRefresh(oreType):
	# children can also be the empty spacers left by slots that are closing
	for child in v_box_container.get_children():
		if child is PickUpSlot and not child.is_leaving() and child.oreType == oreType:
			child.add_one()
			return

	var oreObj: PickUpSlot = pick_up_notifier_slot.instantiate()
	oreObj.texture = Global.ITEM_ICONS[oreType]
	oreObj.oreType = oreType
	v_box_container.add_child(oreObj)
