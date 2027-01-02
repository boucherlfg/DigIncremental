class_name SkillTreeView
extends Control
## Draws the revealed skills as branches spreading from the root, joined by lines.
## Where each one goes is worked out from the skills it is given.

@export var config: ShopConfig

var _buttons: Dictionary[StringName, Button] = {}
var _links: Dictionary[StringName, Line2D] = {}
var _skills: Dictionary[StringName, SkillData] = {}
var _owned: Dictionary[StringName, bool] = {}
var _money: int = 0
var _dragged: bool = false
## Whether skills have been added since they were last placed.
var _unplaced: bool = false


func _ready() -> void:
	Events.skill_changed.connect(_on_skill_changed)
	Events.money_changed.connect(_on_money_changed)
	Events.tree_pressed.connect(func() -> void: _dragged = false)
	Events.tree_dragged.connect(func() -> void: _dragged = true)


func button_for(id: StringName) -> Button:
	return _buttons.get(id)


func _on_skill_changed(skill: SkillData, owned: bool) -> void:
	_skills[skill.id] = skill
	_owned[skill.id] = owned
	if not _buttons.has(skill.id):
		_add_skill(skill)
		# Once for all the skills that arrive together.
		if not _unplaced:
			_unplaced = true
			_arrange.call_deferred()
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
	button.add_theme_font_override("font", config.coin_font)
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


## Places every known skill, with the root in the middle of the area, where the
## view opens. The area is just large enough for all of them.
func _arrange() -> void:
	_unplaced = false
	var parents := {}
	var sizes := {}
	for id: StringName in _skills:
		parents[id] = _skills[id].parent
		sizes[id] = _buttons[id].size
	var offsets := RadialLayout.best_offsets(parents, config.tree_link, config.tree_evenness,
			sizes, config.tree_gap, config.tree_stretch, config.tree_hub, config.tree_turns)
	var reach := Vector2.ZERO
	for id: StringName in offsets:
		reach = reach.max(offsets[id].abs() + _buttons[id].size / 2)
	var shift := reach + Vector2.ONE * config.tree_gap
	custom_minimum_size = shift * 2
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
		var owned := _owned[id]
		var shown: bool = skill.parent == &"" or _owned.get(skill.parent, false)
		_buttons[id].visible = shown
		if _links.has(id):
			_links[id].visible = shown
		var price := config.owned_text if owned else config.cost_format % skill.price
		var button := _buttons[id]
		button.text = config.skill_format % [skill.display_name, price]
		button.disabled = owned or _money < skill.price
		button.modulate = config.locked_tint if button.disabled else Color.WHITE
