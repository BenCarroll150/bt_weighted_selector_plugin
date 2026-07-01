@tool
extends VBoxContainer
class_name BTWeightedSelectorEditor

var bt_weighted_selector: BTWeightedSelector
var grid: GridContainer
var last_child_count: int = -1


func _init(p_object: BTWeightedSelector) -> void:
	bt_weighted_selector = p_object
	
	var header_margin := MarginContainer.new()
	header_margin.add_theme_constant_override("margin_top", 6)
	header_margin.add_theme_constant_override("margin_bottom", 0)
	
	var header := Label.new()
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.text = "Weight Mapping"
	header_margin.add_child(header)
	add_child(header_margin)
	
	grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12) # Gap between label and input
	grid.add_theme_constant_override("v_separation", 4)  # Gap between rows
	add_child(grid)
	
	bt_weighted_selector.changed.connect(_update_ui)
	
	_update_ui()


func _update_ui() -> void:
	var current_count = bt_weighted_selector.get_child_count()
	
	if current_count != last_child_count:
		last_child_count = current_count
		_rebuild_grid()
	else:
		_refresh_values()


func _rebuild_grid() -> void:
	for child in grid.get_children():
		child.queue_free()
	
	for i in bt_weighted_selector.get_child_count():
		var child: BTTask = bt_weighted_selector.get_child(i)
		if not child: 
			continue
		
		var label := Label.new()
		label.text = child.get_task_name()
		label.custom_minimum_size.x = 132
		label.clip_text = true
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		grid.add_child(label)
		
		var line_edit := LineEdit.new()
		line_edit.placeholder_text = "Stat property (e.g., 'aggro_weight')"
		line_edit.text = child.get_meta("weight_member", "")
		line_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		# Cache reference to the target child on the UI element for easy value-syncing
		line_edit.set_meta("target_child", child)
		
		line_edit.text_submitted.connect(_on_meta_submitted.bind(child, line_edit))
		line_edit.focus_exited.connect(func(): _on_meta_submitted(line_edit.text, child, line_edit))
		grid.add_child(line_edit)


func _refresh_values() -> void:
	for idx in range(1, grid.get_child_count(), 2):
		var line_edit = grid.get_child(idx) as LineEdit
		if line_edit and not line_edit.has_focus():
			var child = line_edit.get_meta("target_child") as BTTask
			if child:
				line_edit.text = child.get_meta("weight_member", "")


func _on_meta_submitted(new_text: String, child: BTTask, line_edit: LineEdit) -> void:
	var old_text: String = child.get_meta("weight_member", "")
	if new_text == old_text:
		return
		
	var ur := EditorInterface.get_editor_undo_redo()
	ur.create_action("Set Child Task Weight Key", UndoRedo.MERGE_DISABLE, bt_weighted_selector)
	ur.add_do_method(child, "set_meta", "weight_member", new_text)
	ur.add_undo_method(child, "set_meta", "weight_member", old_text)
	ur.add_do_method(bt_weighted_selector, "emit_changed")
	ur.add_undo_method(bt_weighted_selector, "emit_changed")
	ur.commit_action()
