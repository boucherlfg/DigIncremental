class_name UpgradeShop
extends Node
## Owns upgrade levels and prices.

@export var catalog: UpgradeCatalog

var _levels: Dictionary[StringName, int] = {}


func _ready() -> void:
	Events.upgrade_requested.connect(_on_upgrade_requested)
	Events.payment_accepted.connect(_on_payment_accepted)
	# Deferred so that listeners added after this node still get the initial state.
	_publish_all.call_deferred()


func level_of(upgrade_id: StringName) -> int:
	return _levels.get(upgrade_id, 0)


func _on_upgrade_requested(upgrade_id: StringName) -> void:
	var upgrade := _find(upgrade_id)
	if upgrade != null:
		Events.payment_requested.emit(upgrade_id, upgrade.cost_for(level_of(upgrade_id)))


func _on_payment_accepted(order_id: StringName) -> void:
	var upgrade := _find(order_id)
	if upgrade != null:
		_levels[order_id] = level_of(order_id) + 1
		_publish(upgrade)


func _find(upgrade_id: StringName) -> UpgradeData:
	for upgrade in catalog.upgrades:
		if upgrade.id == upgrade_id:
			return upgrade
	return null


func _publish_all() -> void:
	for upgrade in catalog.upgrades:
		_publish(upgrade)


func _publish(upgrade: UpgradeData) -> void:
	var level := level_of(upgrade.id)
	Events.upgrade_changed.emit(upgrade, level, upgrade.cost_for(level))
