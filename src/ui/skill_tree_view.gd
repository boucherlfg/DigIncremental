class_name SkillTreeView
extends Control
## Draws the revealed skills as branches spreading from the root, joined by lines.

@export var config: ShopConfig

var _buttons: Dictionary[StringName, Button] = {}
var _links: Dictionary[StringName, Line2D] = {}
var _skills: Dictionary[StringName, SkillData] = {}
var _levels: Dictionary[StringName, int] = {}
var _money: int = 0


func _ready() -> void:
	custom_minimum_size = config.tree_size
	Events.skill_changed.connect(_on_skill_changed)
	Events.money_changed.connect(_on_money_changed)


func button_for(id: StringName) -> Button:
	return _buttons.get(id)


func _on_skill_changed(skill: SkillData, level: int) -> void:
	_skills[skill.id] = skill
	_levels[skill.id] = level
	if not _buttons.has(skill.id):
		_add_skill(skill)
	_refresh()


func _on_money_changed(money: int) -> void:
	_money = money
	_refresh()


func _add_skill(skill: SkillData) -> void:
	var middle := config.tree_center + skill.offset
	var button := Button.new()
	button.position = middle - config.skill_size / 2
	button.size = config.skill_size
	# Without this, Space or Enter would press the button once it had been clicked.
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", config.skill_font_size)
	button.pressed.connect(Events.skill_purchase_requested.emit.bind(skill.id))
	for state in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, _node_box())
	# Graying is left to the tint alone, so that the text stays readable.
	button.add_theme_color_override("font_disabled_color", Color.WHITE)
	_buttons[skill.id] = button
	add_child(button)
	if _skills.has(skill.parent):
		var link := Line2D.new()
		link.width = 2
		link.default_color = config.link_color
		link.points = PackedVector2Array([config.tree_center + _skills[skill.parent].offset, middle])
		_links[skill.id] = link
		add_child(link)
		# Lines run between centres, so they go underneath the buttons.
		move_child(link, 0)


func _node_box() -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = config.panel
	box.set_texture_margin_all(2)
	box.modulate_color = config.node_tint
	return box


func _refresh() -> void:
	for id: StringName in _buttons:
		var skill := _skills[id]
		var level := _levels[id]
		var shown: bool = skill.parent == &"" or _levels.get(skill.parent, 0) >= skill.parent_level
		_buttons[id].visible = shown
		if _links.has(id):
			_links[id].visible = shown
		var maxed := level >= skill.costs.size()
		var price := config.maxed_text if maxed else config.cost_format % skill.costs[level]
		var button := _buttons[id]
		button.text = config.skill_format % [skill.display_name, level, skill.costs.size(), price]
		button.disabled = maxed or _money < skill.costs[level]
		button.modulate = config.locked_tint if button.disabled else Color.WHITE
