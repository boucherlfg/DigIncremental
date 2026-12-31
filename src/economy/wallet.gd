class_name Wallet
extends Node
## Owns the coin balance.

var coins: int = 0


func _ready() -> void:
	Events.dug.connect(_on_dug)
	Events.payment_requested.connect(_on_payment_requested)
	# Deferred so that listeners added after this node still get the initial value.
	_publish.call_deferred()


func _on_dug(amount: int) -> void:
	coins += amount
	_publish()


func _on_payment_requested(order_id: StringName, cost: int) -> void:
	if cost > coins:
		return
	coins -= cost
	_publish()
	Events.payment_accepted.emit(order_id)


func _publish() -> void:
	Events.coins_changed.emit(coins)
