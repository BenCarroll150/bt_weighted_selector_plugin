extends EditorInspectorPlugin


const WeightMappingEditor = preload("uid://b2ntxk24wo86g")


func _can_handle(object: Object) -> bool:
	return object is BTWeightedSelector


#func _parse_begin(object: Object) -> void:
	#if object is BTWeightedSelector:
		#add_custom_control(WeightMappingEditor.new(object))

func _parse_property(object: Object, type: Variant.Type, name: String, hint_type: PropertyHint, hint_string: String, usage_flags: int, wide: bool) -> bool:
	if object is BTWeightedSelector and name == "weight_mapping":
		add_custom_control(WeightMappingEditor.new(object))
		return true
	return false
