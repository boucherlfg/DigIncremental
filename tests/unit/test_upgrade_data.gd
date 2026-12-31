extends TestCase


func test_first_level_costs_base_cost() -> void:
	var upgrade := UpgradeData.new()
	upgrade.base_cost = 10
	assert_eq(upgrade.cost_for(0), 10)


func test_cost_grows_per_level() -> void:
	var upgrade := UpgradeData.new()
	upgrade.base_cost = 10
	upgrade.cost_growth = 2.0
	assert_eq(upgrade.cost_for(3), 80)


func test_shipped_upgrades_are_valid() -> void:
	var catalog: UpgradeCatalog = load("res://resources/upgrade_catalog.tres")
	var ids: Array[StringName] = []
	for upgrade in catalog.upgrades:
		assert_eq(upgrade.id != &"", true, "empty id")
		assert_eq(upgrade.id in ids, false, "duplicate id %s" % upgrade.id)
		assert_eq(upgrade.base_cost > 0, true, str(upgrade.id))
		assert_eq(upgrade.cost_growth >= 1.0, true, str(upgrade.id))
		ids.append(upgrade.id)
