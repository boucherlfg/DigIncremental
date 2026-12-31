class_name UpgradeList
extends VBoxContainer
## Shows one buy button per published upgrade.

@export var ui_text: UiText

var _buttons: Dictionary[StringName, Button] = {}


func _ready() -> void:
	Events.upgrade_changed.connect(_on_upgrade_changed)


func button_for(upgrade_id: StringName) -> Button:
	return _buttons.get(upgrade_id)


func _on_upgrade_changed(upgrade: UpgradeData, level: int, cost: int) -> void:
	if not _buttons.has(upgrade.id):
		var button := Button.new()
		button.pressed.connect(Events.upgrade_requested.emit.bind(upgrade.id))
		add_child(button)
		_buttons[upgrade.id] = button
	_buttons[upgrade.id].text = ui_text.upgrade_format % [upgrade.display_name, level, cost]
