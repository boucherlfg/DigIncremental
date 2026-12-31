class_name MoneyCheat
extends Node
## Gives money when the money is tapped several times in quick succession.

@export var config: CheatConfig

var _taps: int = 0
var _last_tap_msec: int = 0


func _ready() -> void:
	Events.money_tapped.connect(_on_money_tapped)


func _on_money_tapped() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_tap_msec > config.max_gap_seconds * 1000.0:
		_taps = 0
	_last_tap_msec = now
	_taps += 1
	if _taps == config.taps:
		_taps = 0
		Events.money_granted.emit(config.money)
