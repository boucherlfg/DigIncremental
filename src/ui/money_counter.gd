class_name MoneyCounter
extends Label
## Shows the money, running smoothly up or down to each new amount.

@export var config: ShopConfig

var _shown: float = 0.0
var _target: int = 0


func _ready() -> void:
	text = config.money_format % 0
	Events.money_changed.connect(_on_money_changed)
	# Labels ignore the pointer unless told otherwise. A touch arrives as a click too.
	mouse_filter = Control.MOUSE_FILTER_STOP
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	custom_minimum_size = config.button_size


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Events.money_tapped.emit()


func _process(delta: float) -> void:
	if _shown == _target:
		return
	_shown = lerpf(_shown, _target, 1.0 - exp(-config.money_speed * delta))
	if absf(_target - _shown) < 0.5:
		_shown = _target
	text = config.money_format % roundi(_shown)


func _on_money_changed(money: int) -> void:
	_target = money
