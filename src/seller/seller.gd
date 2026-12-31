class_name Seller
extends Sprite2D
## Stands in the middle of the level and trades with a character within reach.

@export var config: SellerConfig
@export var level: LevelConfig
@export var mining: MiningConfig

var _extra_reach: float = 0.0


func _ready() -> void:
	texture = config.sprite
	var floor_rect := level.floor_rect()
	position = Vector2(floor_rect.get_center().x, floor_rect.position.y - texture.get_height() / 2.0)
	Events.ray_probed.connect(_on_ray_probed)
	Events.player_moved.connect(_on_player_moved)
	Events.skill_changed.connect(_on_skill_changed)


func _on_skill_changed(skill: SkillData, level: int) -> void:
	if skill.id == &"reach":
		_extra_reach = skill.per_level * level


## Walking off ends the trade, so that nothing can be sold from afar.
func _on_player_moved(at: Vector2, _on_floor: bool) -> void:
	var area := get_global_transform() * get_rect()
	if at.distance_to(at.clamp(area.position, area.end)) > mining.reach + _extra_reach:
		Events.shop_close_requested.emit()


## Claims a click that is on the seller and whose ray gets to him.
func _on_ray_probed(ray: AimRay) -> void:
	var area := get_global_transform() * get_rect()
	if area.has_point(ray.pointed) and _is_reached_by(ray, area):
		ray.action = Events.shop_open_requested.emit


func _is_reached_by(ray: AimRay, area: Rect2) -> bool:
	var corners := PackedVector2Array([
		area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y),
	])
	return area.has_point(ray.end) or not Geometry2D.intersect_polyline_with_polygon(
		PackedVector2Array([ray.start, ray.end]), corners
	).is_empty()
