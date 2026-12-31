class_name Seller
extends Sprite2D
## Stands in the middle of the level and buys everything when clicked within reach.

@export var config: SellerConfig
@export var level: LevelConfig


func _ready() -> void:
	texture = config.sprite
	var floor_rect := level.floor_rect()
	position = Vector2(floor_rect.get_center().x, floor_rect.position.y - texture.get_height() / 2.0)
	Events.ray_probed.connect(_on_ray_probed)


func _on_ray_probed(ray: AimRay) -> void:
	if _is_crossed_by(ray):
		ray.action = Events.sell_requested.emit


func _is_crossed_by(ray: AimRay) -> bool:
	var area := get_global_transform() * get_rect()
	var corners := PackedVector2Array([
		area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y),
	])
	return area.has_point(ray.end) or not Geometry2D.intersect_polyline_with_polygon(
		PackedVector2Array([ray.start, ray.end]), corners
	).is_empty()
