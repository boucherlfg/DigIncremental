class_name OreMap
extends RefCounted
## Says which block lies in each cell of the ground.
##
## At any depth the newest block found there lies in small clumps, the one before it
## is the common rock, and older ones turn up here and there.

var _config: LevelConfig


func _init(config: LevelConfig) -> void:
	_config = config


## The index into the level's blocks for this cell.
func index_at(cell: Vector2i) -> int:
	var newest := 0
	for i in _config.blocks.size():
		if cell.y >= _config.blocks[i].depth:
			newest = i
	if newest == 0:
		return 0
	if _in_clump(cell):
		return newest
	var common := newest - 1
	if common > 0 and _roll(cell, 1) < _config.stray_chance:
		return int(_roll(cell, 2) * common)
	return common


## The ground is split into squares, some of which hold a clump of about round
## shape. Its centre is anywhere in the square, so it may reach into the next.
func _in_clump(cell: Vector2i) -> bool:
	var home := cell / _config.clump_spacing
	for x in range(home.x - 1, home.x + 2):
		for y in range(home.y - 1, home.y + 2):
			var square := Vector2i(x, y)
			if _roll(square, 3) >= _config.clump_chance:
				continue
			var centre := (Vector2(square) + Vector2(_roll(square, 4), _roll(square, 5))) * _config.clump_spacing
			var radius := _config.clump_radius * (0.6 + 0.8 * _roll(square, 6))
			if (Vector2(cell) + Vector2(0.5, 0.5)).distance_to(centre) <= radius:
				return true
	return false


## A number from 0 to 1 that is always the same for one place and purpose.
func _roll(at: Vector2i, purpose: int) -> float:
	return float(hash(Vector4i(at.x, at.y, purpose, _config.ore_seed)) % 10000) / 10000.0
