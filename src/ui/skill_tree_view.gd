class_name SkillTreeView
extends Control
## Draws the revealed skills as a tree of buttons joined by lines.

@export var config: ShopConfig

var _buttons: Dictionary[StringName, Button] = {}
var _links: Dictionary[StringName, Line2D] = {}
var _skills: Dictionary[StringName, SkillData] = {}
var _levels: Dictionary[StringName, int] = {}


func _ready() -> void:
	Events.skill_changed.connect(_on_skill_changed)


func button_for(id: StringName) -> Button:
	return _buttons.get(id)


func _on_skill_changed(skill: SkillData, level: int) -> void:
	_skills[skill.id] = skill
	_levels[skill.id] = level
	if not _buttons.has(skill.id):
		_add_skill(skill)
	_refresh()


func _add_skill(skill: SkillData) -> void:
	var step := config.skill_size + config.skill_gap
	var button := Button.new()
	button.position = Vector2(skill.cell) * step
	button.size = config.skill_size
	# Without this, Space or Enter would press the button once it had been clicked.
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", config.skill_font_size)
	button.pressed.connect(Events.skill_purchase_requested.emit.bind(skill.id))
	_buttons[skill.id] = button
	custom_minimum_size = custom_minimum_size.max(button.position + button.size)
	if _skills.has(skill.parent):
		var from: Vector2 = Vector2(_skills[skill.parent].cell) * step
		var link := Line2D.new()
		link.width = 2
		link.default_color = config.link_color
		link.points = PackedVector2Array([
			from + Vector2(config.skill_size.x, config.skill_size.y / 2),
			button.position + Vector2(0, config.skill_size.y / 2),
		])
		_links[skill.id] = link
		add_child(link)
	add_child(button)


func _refresh() -> void:
	for id: StringName in _buttons:
		var skill := _skills[id]
		var level := _levels[id]
		var shown: bool = skill.parent == &"" or _levels.get(skill.parent, 0) >= skill.parent_level
		_buttons[id].visible = shown
		if _links.has(id):
			_links[id].visible = shown
		var price := config.maxed_text
		if level < skill.costs.size():
			price = config.cost_format % skill.costs[level]
		var title := config.skill_format % [skill.display_name, level, skill.costs.size()]
		_buttons[id].text = title + "\n" + price
