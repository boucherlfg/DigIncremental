class_name TileField
extends TileMapLayer
## The ground's tiles and the damage each one has taken.

@export var config: LevelConfig

var _hits: Dictionary[Vector2i, float] = {}
## Time until each damaged tile next recovers a hit.
var _heal_left: Dictionary[Vector2i, float] = {}
var _patch_size: Vector2i
var _ores: OreMap
## Skills that let blocks be mined, once bought.
var _unlocked: Dictionary[StringName, bool] = {}
## Rows laid so far, from the top. A row is laid only once, so dug holes stay.
var _rows_laid: int = 0
## Blocks one swing may damage beyond the first, from the skill tree.
var _bonus := SkillBonus.new()
var _extra_blocks: int = 0
## Blocks the character can still carry, or -1 while that is not known.
var _room: int = -1


func _ready() -> void:
	position = config.floor_position
	tile_set = _make_tile_set()
	_ores = OreMap.new(config)
	_lay_rows(config.rows_ahead)
	# Build the collision now so that nothing falls through on the first frame.
	update_internals()
	Events.ray_obstructed.connect(_on_ray_obstructed)
	Events.hit_requested.connect(_on_hit_requested)
	Events.target_requested.connect(_on_target_requested)
	Events.mine_refused.connect(_on_mine_refused)
	Events.player_moved.connect(_on_player_moved)
	Events.skill_changed.connect(_on_skill_changed)
	Events.bomb_exploded.connect(_on_bomb_exploded)
	Events.inventory_changed.connect(_on_inventory_changed)


func _physics_process(delta: float) -> void:
	for cell: Vector2i in _heal_left.keys():
		_heal_left[cell] -= delta
		if _heal_left[cell] <= 0.0:
			_heal(cell)


func has_tile(cell: Vector2i) -> bool:
	return get_cell_source_id(cell) != -1


## Lays every row above this one that is not there yet.
func _lay_rows(end: int) -> void:
	for y in range(_rows_laid, mini(end, config.rows)):
		for x in config.columns:
			set_cell(Vector2i(x, y), _ores.index_at(Vector2i(x, y)), Vector2i(x % _patch_size.x, y % _patch_size.y))
		_rows_laid = y + 1


func _on_player_moved(at: Vector2, _on_floor: bool) -> void:
	_lay_rows(_cell_at(at).y + config.rows_ahead)


func block_at(cell: Vector2i) -> BlockType:
	return config.blocks[get_cell_source_id(cell)] if has_tile(cell) else null


func can_mine(cell: Vector2i) -> bool:
	var block := block_at(cell)
	return block != null and (block.unlock == &"" or _unlocked.has(block.unlock))


## The first tile met going from one global point to another, as
## [cell, point where the ray enters it], or an empty array if there is none.
func first_tile_on_ray(from: Vector2, to: Vector2) -> Array:
	var start := to_local(from)
	var ray := to_local(to) - start
	if ray.is_zero_approx():
		return []
	var cell := local_to_map(start)
	var step := Vector2i(ray.sign())
	# Distances along the ray, as fractions of it, to the next edge on each axis and between edges.
	var next := Vector2(INF, INF)
	var between := Vector2(INF, INF)
	for axis in 2:
		if step[axis] != 0:
			var edge := (cell[axis] + maxi(step[axis], 0)) * config.tile_size
			next[axis] = (edge - start[axis]) / ray[axis]
			between[axis] = config.tile_size / absf(ray[axis])
	var travelled := 0.0
	while travelled <= 1.0:
		if has_tile(cell):
			return [cell, to_global(start + ray * travelled)]
		var axis := 0 if next.x <= next.y else 1
		travelled = next[axis]
		next[axis] += between[axis]
		cell[axis] += step[axis]
	return []


## Ends the ray where it first meets a tile.
func _on_ray_obstructed(ray: AimRay) -> void:
	var found := first_tile_on_ray(ray.start, ray.end)
	if not found.is_empty():
		ray.end = found[1]


## The tiles a swing damages: the ones closest to the point, as many as one swing
## may mine and the character can still carry. Blocks not unlocked yet are left
## alone, and pointing straight at one targets nothing.
func cells_for(at: Vector2) -> Array[Vector2i]:
	if _is_locked_at(at):
		return []
	var count := 1 + _extra_blocks
	if _room >= 0:
		count = mini(count, _room)
	return _closest(at, count, can_mine)


func _is_locked_at(at: Vector2) -> bool:
	if not at.is_finite():
		return false
	var under := _cell_at(at)
	return has_tile(under) and not can_mine(under)


func _closest(at: Vector2, count: int, wanted: Callable) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if not at.is_finite():
		return cells
	var local := to_local(at)
	var under := _cell_at(at)
	# Far enough around the point to hold that many, but no farther.
	var span := ceili(sqrt(count))
	for x in range(under.x - span, under.x + span + 1):
		for y in range(under.y - span, under.y + span + 1):
			if wanted.call(Vector2i(x, y)):
				cells.append(Vector2i(x, y))
	cells.sort_custom(_is_closer.bind(local))
	return cells.slice(0, count)


## By distance to the tile, so that the one under the point wins, then to its centre.
func _is_closer(a: Vector2i, b: Vector2i, point: Vector2) -> bool:
	var gap_a := _gap(a, point)
	var gap_b := _gap(b, point)
	if gap_a != gap_b:
		return gap_a < gap_b
	return map_to_local(a).distance_squared_to(point) < map_to_local(b).distance_squared_to(point)


## Distance from the point to the nearest edge of the tile, 0 inside it.
func _gap(cell: Vector2i, point: Vector2) -> float:
	return point.distance_to(_nearest_point(cell, point))


## The point of the tile closest to this one.
func _nearest_point(cell: Vector2i, point: Vector2) -> Vector2:
	var corner := Vector2(cell * config.tile_size)
	return point.clamp(corner, corner + Vector2(tile_set.tile_size))


func _on_skill_changed(skill: SkillData, owned: bool) -> void:
	if owned:
		_unlocked[skill.id] = true
	_bonus.take(skill, owned)
	_extra_blocks = roundi(_bonus.of(&"multi"))


func _on_hit_requested(at: Vector2, damage: float) -> void:
	var cells := cells_for(at)
	for cell in cells:
		_damage(cell, damage)
		if has_tile(cell):
			Events.tile_chipped.emit(to_global(_nearest_point(cell, to_local(at))), block_at(cell))
	if not cells.is_empty():
		Events.hit_landed.emit(at)
	elif _is_locked_at(at):
		Events.cells_refused.emit([_cell_at(at)] as Array[Vector2i])


func _on_target_requested(at: Vector2) -> void:
	Events.cells_targeted.emit(cells_for(at))


## A full bag refuses the closest tile. Empty air has nothing to refuse.
func _on_mine_refused(at: Vector2) -> void:
	var cells := _closest(at, 1, has_tile)
	if not cells.is_empty():
		Events.cells_refused.emit(cells)


func _on_inventory_changed(_counts: Dictionary, used: int, capacity: int) -> void:
	_room = maxi(capacity - used, 0)


func _cell_at(at: Vector2) -> Vector2i:
	return local_to_map(to_local(at))


func _damage(cell: Vector2i, damage: float) -> void:
	var block := block_at(cell)
	var hits: float = _hits.get(cell, 0.0) + damage
	# A hair of slack, because fractions of damage do not add up exactly.
	if hits >= block.hits - 0.001:
		erase_cell(cell)
		_hits.erase(cell)
		_heal_left.erase(cell)
		# Read before the block is taken in, which uses the room up.
		if _room != 0:
			Events.block_collected.emit(to_global(map_to_local(cell)), block)
		Events.block_mined.emit(block)
		Events.tile_broken.emit(to_global(map_to_local(cell)), block)
		Events.tile_damaged.emit(cell, 1.0)
	else:
		_hits[cell] = hits
		_heal_left[cell] = config.heal_seconds
		Events.tile_damaged.emit(cell, hits / block.hits)


## A blast harms every tile whose middle it reaches, but not what is still locked.
## What breaks with no room left for it is lost.
func _on_bomb_exploded(at: Vector2, radius: float, damage: float) -> void:
	var centre := to_local(at)
	var low := local_to_map(centre - Vector2.ONE * radius)
	var high := local_to_map(centre + Vector2.ONE * radius)
	for x in range(low.x, high.x + 1):
		for y in range(low.y, high.y + 1):
			var cell := Vector2i(x, y)
			if can_mine(cell) and map_to_local(cell).distance_to(centre) <= radius:
				_damage(cell, damage)


func _heal(cell: Vector2i) -> void:
	var hits := maxf(_hits[cell] - 1.0, 0.0)
	if hits < 0.001:
		_hits.erase(cell)
		_heal_left.erase(cell)
		Events.tile_damaged.emit(cell, 0.0)
	else:
		_hits[cell] = hits
		_heal_left[cell] += config.heal_seconds
		Events.tile_damaged.emit(cell, hits / block_at(cell).hits)


## One source per block, numbered as in the level's blocks.
func _make_tile_set() -> TileSet:
	var size := Vector2i(config.tile_size, config.tile_size)
	var tiles := TileSet.new()
	tiles.tile_size = size
	tiles.add_physics_layer()
	var half := config.tile_size / 2.0
	var square := PackedVector2Array([
		Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half),
	])
	for i in config.blocks.size():
		var source := TileSetAtlasSource.new()
		source.texture = config.blocks[i].tile_texture
		source.texture_region_size = size
		tiles.add_source(source, i)
		_patch_size = Vector2i(source.texture.get_size()) / config.tile_size
		for x in _patch_size.x:
			for y in _patch_size.y:
				source.create_tile(Vector2i(x, y))
				var data := source.get_tile_data(Vector2i(x, y), 0)
				data.add_collision_polygon(0)
				data.set_collision_polygon_points(0, 0, square)
	return tiles
