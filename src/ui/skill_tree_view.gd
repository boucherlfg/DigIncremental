class_name SkillTreeView
extends Control
## Draws the revealed skills as branches spreading from the root, joined by lines.

@export var config: ShopConfig

var _buttons: Dictionary[StringName, Button] = {}
var _links: Dictionary[StringName, Line2D] = {}
var _skills: Dictionary[StringName, SkillData] = {}
var _levels: Dictionary[StringName, int] = {}
var _money: int = 0
var _dragged: bool = false


func _ready() -> void:
	custom_minimum_size = config.tree_size
	Events.skill_changed.connect(_on_skill_changed)
	Events.money_changed.connect(_on_money_changed)
	Events.tree_pressed.connect(func() -> void: _dragged = false)
	Events.tree_dragged.connect(func() -> void: _dragged = true)


func button_for(id: StringName) -> Button:
	return _buttons.get(id)


func _on_skill_changed(skill: SkillData, level: int) -> void:
	_skills[skill.id] = skill
	_levels[skill.id] = level
	if not _buttons.has(skill.id):
		_add_skill(skill)
		_arrange()
	_refresh()


func _on_money_changed(money: int) -> void:
	_money = money
	_refresh()


func _on_skill_pressed(id: StringName) -> void:
	if not _dragged:
		Events.skill_purchase_requested.emit(id)


func _add_skill(skill: SkillData) -> void:
	var button := Button.new()
	button.size = config.milestone_size if skill.milestone else config.skill_size
	# Without this, Space or Enter would press the button once it had been clicked.
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", config.skill_font_size)
	button.pressed.connect(_on_skill_pressed.bind(skill.id))
	for state in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, _node_box(skill))
	# Graying is left to the tint alone, so that the text stays readable.
	button.add_theme_color_override("font_disabled_color", Color.WHITE)
	_buttons[skill.id] = button
	add_child(button)
	if skill.parent != &"":
		var link := Line2D.new()
		link.width = 2
		link.default_color = config.link_color
		_links[skill.id] = link
		add_child(link)
		# Lines run between centres, so they go underneath the buttons.
		move_child(link, 0)


## Places every known skill, with the whole tree centred in its area.
func _arrange() -> void:
	var parents := {}
	for id: StringName in _skills:
		parents[id] = _skills[id].parent
	var offsets := RadialLayout.offsets(parents, config.tree_step, deg_to_rad(config.tree_start_angle))
	if offsets.is_empty():
		return
	var bounds := Rect2(offsets.values()[0], Vector2.ZERO)
	for offset: Vector2 in offsets.values():
		bounds = bounds.expand(offset)
	var shift := config.tree_size / 2 - bounds.get_center()
	for id: StringName in offsets:
		_buttons[id].position = offsets[id] + shift - _buttons[id].size / 2
		if _links.has(id):
			var from: Vector2 = offsets[_skills[id].parent]
			_links[id].points = PackedVector2Array([from + shift, offsets[id] + shift])


func _node_box(skill: SkillData) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = config.milestone_node if skill.milestone else config.node
	box.set_texture_margin_all(2)
	return box


func _refresh() -> void:
	for id: StringName in _buttons:
		var skill := _skills[id]
		var level := _levels[id]
		var shown: bool = skill.parent == &"" or _levels.get(skill.parent, 0) >= skill.parent_level
		shown = shown and (skill.requires == &"" or _levels.get(skill.requires, 0) > 0)
		_buttons[id].visible = shown
		if _links.has(id):
			_links[id].visible = shown
		var maxed := skill.is_maxed(level)
		var price := config.maxed_text if maxed else config.cost_format % skill.cost_of(level)
		var button := _buttons[id]
		if skill.is_endless():
			button.text = config.endless_skill_format % [skill.display_name, level, price]
		else:
			button.text = config.skill_format % [skill.display_name, level, skill.costs.size(), price]
		button.disabled = maxed or _money < skill.cost_of(level)
		button.modulate = config.locked_tint if button.disabled else Color.WHITE
