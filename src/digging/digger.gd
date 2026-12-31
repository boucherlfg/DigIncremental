class_name Digger
extends Node
## Turns dig requests into coins, according to the owned upgrades.

@export var config: DigConfig

var _bonus_by_upgrade: Dictionary[StringName, int] = {}


func _ready() -> void:
	Events.dig_requested.connect(_on_dig_requested)
	Events.upgrade_changed.connect(_on_upgrade_changed)


func coins_per_dig() -> int:
	var total := config.base_coins_per_dig
	for bonus: int in _bonus_by_upgrade.values():
		total += bonus
	return total


func _on_dig_requested() -> void:
	Events.dug.emit(coins_per_dig())


func _on_upgrade_changed(upgrade: UpgradeData, level: int, _cost: int) -> void:
	_bonus_by_upgrade[upgrade.id] = upgrade.coins_per_dig_bonus * level
