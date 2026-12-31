class_name CoinLabel
extends Label
## Displays the coin balance.

@export var ui_text: UiText


func _ready() -> void:
	Events.coins_changed.connect(_on_coins_changed)


func _on_coins_changed(total: int) -> void:
	text = ui_text.coins_format % total
