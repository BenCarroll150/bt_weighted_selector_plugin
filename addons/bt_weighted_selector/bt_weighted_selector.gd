@tool
extends EditorPlugin

var bt_weight_inspector: EditorInspectorPlugin


func _enable_plugin() -> void:
	var composites_dir: String = "res://ai/tasks/composites"
	
	if not DirAccess.dir_exists_absolute(composites_dir):
		DirAccess.make_dir_recursive_absolute(composites_dir)
	
	var bt_weighted_selector_path: String = "res://addons/bt_weighted_selector/src/bt_weighted_selector.gd"
	var bt_weighted_selector_destination_path: String = "res://ai/tasks/composites/bt_weighted_selector.gd"
	
	if FileAccess.file_exists(bt_weighted_selector_destination_path):
		print("File already exists: %s" % bt_weighted_selector_destination_path)
		return
	
	if not FileAccess.file_exists(bt_weighted_selector_path):
		push_error("BTWeightedSelector file not found at %s" % bt_weighted_selector_path)
	
	var error: Error = DirAccess.rename_absolute(bt_weighted_selector_path, bt_weighted_selector_destination_path)
	if error == OK:
		print("BTWeightedSelector moved to %s" % bt_weighted_selector_destination_path)
		if is_inside_tree():
			EditorInterface.get_resource_filesystem().scan()
	else:
		push_error("Failed to move BTWeightedSelector. Error code: %s" % error)


func _enter_tree() -> void:
	bt_weight_inspector = preload("uid://6eg601n6mk81").new()
	add_inspector_plugin(bt_weight_inspector)


func _exit_tree() -> void:
	if bt_weight_inspector:
		remove_inspector_plugin(bt_weight_inspector)
