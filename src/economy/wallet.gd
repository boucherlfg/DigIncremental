class_name Wallet
extends Node
## The money earned from selling blocks and spent on skills.

var money: int = 0

var _bonus := SkillBonus.new()


func _ready() -> void:
	Events.blocks_sold.connect(_on_blocks_sold)
	Events.payment_requested.connect(_on_payment_requested)
	Events.money_granted.connect(_on_money_granted)
	Events.skill_changed.connect(_on_skill_changed)
	_publish.call_deferred()


func _on_blocks_sold(sold: Dictionary) -> void:
	for block: BlockType in sold:
		# Each price upgrade, for this block or for all, adds the starting price once more.
		var times := 1.0 + _bonus.of(&"price") + _bonus.of(StringName("price_%s" % block.id))
		money += roundi(block.price * times) * sold[block]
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


func _on_skill_changed(skill: SkillData, owned: bool) -> void:
	_bonus.take(skill, owned)


func _publish() -> void:
	Events.money_changed.emit(money)
