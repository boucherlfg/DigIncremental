extends TestCase

var _config: ShopConfig = load("res://resources/shop_config.tres")
var _catalog: SkillCatalog = load("res://resources/skill_catalog.tres")


func test_money_is_written_with_a_coin_the_font_can_draw() -> void:
	assert_eq(_config.coin_font.has_char(0xE000), true)
	assert_eq(_config.money_format % 7, "\uE0007")
	assert_eq(_config.cost_format % 7, "\uE0007")
	for skill in _catalog.skills:
		assert_eq(skill.display_name.contains("$"), false, str(skill.id))


func test_money_and_prices_use_that_font() -> void:
	var money := MoneyCounter.new()
	money.config = _config
	add(money)
	assert_eq(money.get_theme_font("font"), _config.coin_font)
	var view := SkillTreeView.new()
	view.config = _config
	add(view)
	Events.skill_changed.emit(_catalog.skills[0], false)
	assert_eq(view.button_for(_catalog.skills[0].id).get_theme_font("font"), _config.coin_font)
