## Global event bus (autoload "Events"). Declares signals only: no state, no logic.
extends Node

## The player asked to dig once.
signal dig_requested
## A dig produced coins.
signal dug(amount: int)
## The wallet balance changed.
signal coins_changed(total: int)
## The player asked to buy one level of an upgrade.
signal upgrade_requested(upgrade_id: StringName)
## The shop published an upgrade's current level and next cost.
signal upgrade_changed(upgrade: UpgradeData, level: int, cost: int)
## Someone wants to spend coins.
signal payment_requested(order_id: StringName, cost: int)
## The wallet took the coins for an order.
signal payment_accepted(order_id: StringName)
