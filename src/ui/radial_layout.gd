class_name RadialLayout
extends RefCounted
## Places a tree around its root: each branch in a slice of the circle that grows
## with its number of tips, and each child as near as it fits beyond its parent.
##
## Nothing it places overlaps, whatever the tree.

## How much farther out to try when a node does not fit.
const STEP := 4.0


## `parents` maps each id to its parent's id, empty for the root. Returns each id's
## offset from the root. A child is at least `link` farther out than its parent,
## and goes farther still until its size, from `sizes`, is `gap` clear of every node
## placed before it. `stretch` widens the circle into an ellipse, and a branch's
## slice goes as its number of tips to the power of `evenness`. Each child of its
## own that a node has takes it `hub` farther out, away from its parent's others.
static func offsets(parents: Dictionary, link: float, start_angle: float,
		evenness: float = 1.0, sizes: Dictionary = {}, gap: float = 0.0,
		stretch: float = 1.0, hub: float = 0.0) -> Dictionary:
	var children := {}
	var root: StringName = &""
	for id: StringName in parents:
		var parent: StringName = parents[id]
		if parent == &"":
			root = id
		if not children.has(parent):
			children[parent] = []
		children[parent].append(id)
	var placed := {}
	if root == &"":
		return placed
	var taken: Array[Rect2] = []
	# Nearest the root first, so that a crowded branch reaches outward. Each entry
	# is an id, where its slice starts, how wide it is, and its nearest distance.
	var queue: Array = [[root, start_angle, TAU, 0.0]]
	var next := 0
	while next < queue.size():
		var id: StringName = queue[next][0]
		var from: float = queue[next][1]
		var width: float = queue[next][2]
		var distance: float = queue[next][3]
		next += 1
		var direction := Vector2.from_angle(from + width / 2) * Vector2(stretch, 1)
		var size: Vector2 = sizes.get(id, Vector2.ZERO)
		var box := Rect2(direction * distance - size / 2, size).grow(gap / 2)
		while size != Vector2.ZERO and _overlaps(box, taken):
			distance += STEP
			box.position = direction * distance - box.size / 2
		taken.append(box)
		placed[id] = direction * distance
		var shares := 0.0
		for child: StringName in children.get(id, []):
			shares += pow(_tips(child, children), evenness)
		for child: StringName in children.get(id, []):
			var slice := width * pow(_tips(child, children), evenness) / shares
			queue.append([child, from, slice, distance + link + hub * children.get(child, []).size()])
			from += slice
	return placed


## Of `turns` starting angles around the circle, the placement whose links cross
## least, and among those the one whose links are shortest. The rest as `offsets`.
static func best_offsets(parents: Dictionary, link: float, evenness: float,
		sizes: Dictionary, gap: float, stretch: float, hub: float, turns: int) -> Dictionary:
	var best := {}
	var fewest := 0
	var shortest := 0.0
	for turn in turns:
		var placed := offsets(parents, link, TAU * turn / turns, evenness, sizes, gap, stretch, hub)
		var crossed := crossings(parents, placed)
		var length := 0.0
		for id: StringName in placed:
			if parents[id] != &"":
				length += placed[id].distance_to(placed[parents[id]])
		if best.is_empty() or crossed < fewest or (crossed == fewest and length < shortest):
			best = placed
			fewest = crossed
			shortest = length
	return best


## How many pairs of links cross each other. Links that share an end do not count.
static func crossings(parents: Dictionary, placed: Dictionary) -> int:
	var ends: Array[Array] = []
	for id: StringName in placed:
		if parents[id] != &"":
			ends.append([parents[id], id])
	var count := 0
	for i in ends.size():
		for j in i:
			var a: Array = ends[i]
			var b: Array = ends[j]
			if a[0] in b or a[1] in b:
				continue
			if Geometry2D.segment_intersects_segment(
					placed[a[0]], placed[a[1]], placed[b[0]], placed[b[1]]) != null:
				count += 1
	return count


static func _overlaps(box: Rect2, taken: Array[Rect2]) -> bool:
	for other in taken:
		if box.intersects(other):
			return true
	return false


static func _tips(id: StringName, children: Dictionary) -> int:
	if not children.has(id):
		return 1
	var total := 0
	for child: StringName in children[id]:
		total += _tips(child, children)
	return total
