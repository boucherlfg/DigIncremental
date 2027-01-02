class_name RadialLayout
extends RefCounted
## Places a tree around its root: each depth farther out, and each branch in a
## slice of the circle that grows with its number of tips.


## `parents` maps each id to its parent's id, empty for the root. Returns each
## id's offset from the root. `step` is the distance per depth, across and down.
## A branch's slice goes as its number of tips to the power of `evenness`.
static func offsets(parents: Dictionary, step: Vector2, start_angle: float,
		evenness: float = 1.0) -> Dictionary:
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
	if root != &"":
		_place(root, 0, start_angle, TAU, children, step, evenness, placed)
	return placed


static func _place(id: StringName, depth: int, from: float, width: float,
		children: Dictionary, step: Vector2, evenness: float, placed: Dictionary) -> void:
	placed[id] = Vector2.from_angle(from + width / 2) * step * depth
	var shares := 0.0
	for child: StringName in children.get(id, []):
		shares += pow(_tips(child, children), evenness)
	for child: StringName in children.get(id, []):
		var slice := width * pow(_tips(child, children), evenness) / shares
		_place(child, depth + 1, from, slice, children, step, evenness, placed)
		from += slice


static func _tips(id: StringName, children: Dictionary) -> int:
	if not children.has(id):
		return 1
	var total := 0
	for child: StringName in children[id]:
		total += _tips(child, children)
	return total
