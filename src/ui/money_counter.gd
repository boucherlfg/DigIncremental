class_name MoneyCounter
extends Label
## Shows the money, running smoothly up or down to each new amount.

@export var config: ShopConfig

var _shown: float = 0.0
var _target: int = 0


func _ready() -> void:
	add_theme_font_override("font", config.coin_font)
	text = config.money_format % 0
	Events.money_changed.connect(_on_money_changed)


func _process(delta: float) -> void:
	if _shown == _target:
		return
	_shown = lerpf(_shown, _target, 1.0 - exp(-config.money_speed * delta))
	if absf(_target - _shown) < 0.5:
		_shown = _target
	text = config.money_format % roundi(_shown)


func _on_money_changed(money: int) -> void:
	_target = money
