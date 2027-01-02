class_name OreMap
extends RefCounted
## Says which block lies in each cell of the ground.
##
## The first block is the ground itself. Each other one lies in small clumps, which
## are most common at its peak depth and thin out above and below it in a bell curve.

var _config: LevelConfig


func _init(config: LevelConfig) -> void:
	_config = config


## The index into the level's blocks for this cell. Where clumps overlap, the
## deeper ore wins.
func index_at(cell: Vector2i) -> int:
	for i in range(_config.blocks.size() - 1, 0, -1):
		if _in_clump(cell, i):
			return i
	return 0


## How common the ore's clumps are at this row, from 0 to its abundance.
func chance_at(index: int, row: float) -> float:
	var block := _config.blocks[index]
	var width := block.peak_depth * _config.ore_spread
	var away := (row - block.peak_depth) / width
	if absf(away) > _config.ore_reach:
		return 0.0
	return block.abundance * exp(-0.5 * away * away)


## For each ore the ground is split into squares, some of which hold a clump of about
## round shape. Its centre is anywhere in the square, so it may reach into the next.
func _in_clump(cell: Vector2i, index: int) -> bool:
	# Nowhere near its depths: not worth looking.
	if chance_at(index, cell.y) == 0.0:
		return false
	var home := cell / _config.clump_spacing
	# Each ore rolls its own clumps.
	var purpose := index * 10
	for x in range(home.x - 1, home.x + 2):
		for y in range(home.y - 1, home.y + 2):
			var square := Vector2i(x, y)
			var centre := (Vector2(square) + Vector2(_roll(square, purpose + 1), _roll(square, purpose + 2))) * _config.clump_spacing
			if _roll(square, purpose) >= chance_at(index, centre.y):
				continue
			var radius := _config.clump_radius * (0.6 + 0.8 * _roll(square, purpose + 3))
			if (Vector2(cell) + Vector2(0.5, 0.5)).distance_to(centre) <= radius:
				return true
	return false


## A number from 0 to 1 that is always the same for one place and purpose.
func _roll(at: Vector2i, purpose: int) -> float:
	return float(hash(Vector4i(at.x, at.y, purpose, _config.ore_seed)) % 10000) / 10000.0
