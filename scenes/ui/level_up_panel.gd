class_name LevelUpPanel
extends PanelContainer
## Pick 1 of 3 (spec §3.2). Keeps running while the tree is paused.

signal chosen(item: UpgradeData)

var _items: Array[UpgradeData] = []

@onready var _choices: VBoxContainer = $VBox/Choices


func show_choices(items: Array[UpgradeData], loadout: Loadout) -> void:
	_items = items
	for child in _choices.get_children():
		_choices.remove_child(child)
		child.queue_free()
	for i in items.size():
		var button := Button.new()
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		button.text = describe(items[i], loadout.level_of(items[i]))
		button.pressed.connect(choose.bind(i))
		_choices.add_child(button)
	show()
	(_choices.get_child(0) as Button).grab_focus()


func choose(index: int) -> void:
	hide()
	chosen.emit(_items[index])


func describe(item: UpgradeData, current_level: int) -> String:
	var tag := tr("LEVEL_UP_NEW") if current_level == 0 else tr("LEVEL_UP_LEVEL") % (current_level + 1)
	return "%s (%s)\n%s" % [tr(item.name_key), tag, tr(item.description_key)]
