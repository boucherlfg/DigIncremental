class_name Wallet
extends Node
## The money earned from selling blocks and spent on skills.

var money: int = 0

var _price_bonus: int = 0


func _ready() -> void:
	Events.blocks_sold.connect(_on_blocks_sold)
	Events.payment_requested.connect(_on_payment_requested)
	Events.money_granted.connect(_on_money_granted)
	Events.skill_changed.connect(_on_skill_changed)
	_publish.call_deferred()


func _on_blocks_sold(sold: Dictionary) -> void:
	for block: BlockType in sold:
		money += (block.price + _price_bonus) * sold[block]
	_publish()


func _on_money_granted(amount: int) -> void:
	money += amount
	_publish()


func _on_payment_requested(order_id: StringName, cost: int) -> void:
	if cost > money:
		return
	money -= cost
	_publish()
	Events.payment_accepted.emit(order_id)


func _on_skill_changed(skill: SkillData, level: int) -> void:
	if skill.id == &"price":
		_price_bonus = roundi(skill.per_level * level)


func _publish() -> void:
	Events.money_changed.emit(money)
