extends Node
## Runs every `test_*.gd` under res://tests and exits non-zero on failure.

const ROOT := "res://tests"


func _ready() -> void:
	var total := 0
	var failed := 0
	for path in _find_tests(ROOT):
		var script: GDScript = load(path)
		if script == null or not script.can_instantiate():
			printerr("FAIL %s: does not load" % path)
			total += 1
			failed += 1
			continue
		for method in script.get_script_method_list():
			var test_name: String = method.name
			if not test_name.begins_with("test_"):
				continue
			var test: TestCase = script.new()
			add_child(test)
			await test.call(test_name)
			total += 1
			if test.assertions == 0:
				test.failures.append("made no assertions")
			if not test.failures.is_empty():
				failed += 1
				printerr("FAIL %s::%s: %s" % [path, test_name, "; ".join(test.failures)])
			test.free()
	print("%d tests, %d failed" % [total, failed])
	get_tree().quit(1 if failed > 0 or total == 0 else 0)


func _find_tests(dir: String) -> PackedStringArray:
	var found := PackedStringArray()
	for file in DirAccess.get_files_at(dir):
		if file.begins_with("test_") and file.ends_with(".gd") and file not in ["test_case.gd", "test_runner.gd"]:
			found.append(dir.path_join(file))
	for sub in DirAccess.get_directories_at(dir):
		found.append_array(_find_tests(dir.path_join(sub)))
	return found
