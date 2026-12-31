class_name SellerShade
extends Sprite2D
## Darkens the seller while the mouse is on him.

@export var config: SellerConfig


func _ready() -> void:
	texture = config.sprite
	# A see-through dark copy of the seller's shape, drawn over him.
	self_modulate = config.hover_shade
	hide()
	Events.aim_changed.connect(_on_aim_changed)


func _on_aim_changed(at: Vector2) -> void:
	visible = at.is_finite() and get_rect().has_point(to_local(at))
