@tool
@icon("uid://bik4jxj4k5yvv")
## Selects the child task to run at random according to the set weightings
extends BTComposite
class_name BTWeightedSelector

# May need to create the ai/tasks/composite folder and put this there

@export var custom_name_: String = "":
	set(value):
		custom_name_ = value
		custom_name = value

## If true, the selector stops execution and returns FAILURE when a child task fails.
## If false, it will pick another random child task until one succeeds or all fail.
@export var abort_on_failure: bool = false

## Member of `agent` which contains the weightings. Retrieved with agent.get(weighting_var)
@export var weighting_var: StringName

@export var weight_mapping: Variant



func _generate_name() -> String:
	if custom_name:
		return custom_name
	return "WeightedSelector"


var selected_task: BTTask = null
var failed_tasks: Array[BTTask] = []


func _enter() -> void:
	failed_tasks.clear()
	_select_task()


func _exit() -> void:
	failed_tasks.clear()
	selected_task = null


func _tick(delta: float) -> Status:
	while selected_task != null:
		var child_status: Status = selected_task.execute(delta)
		
		if child_status == FAILURE:
			if abort_on_failure:
				return FAILURE
			
			failed_tasks.append(selected_task)
			_select_task()
		else: 
			return child_status

	return FAILURE


func _select_task() -> void:
	selected_task = null

	var remaining_tasks_weight: float = 0.0
	
	# Calculate total weight of all enabled, non-failed tasks
	for i in get_child_count():
		var task: BTTask = get_child(i)
		if not task.is_enabled() or failed_tasks.has(task):
			continue
		remaining_tasks_weight += _get_task_weight(task)

	if remaining_tasks_weight <= 0.0:
		return

	# Roll a random value across the total weight spectrum
	var roll: float = randf_range(0.0, remaining_tasks_weight)
	
	# Find which child interval the roll falls into
	for i in get_child_count():
		var task: BTTask = get_child(i)
		if not task.is_enabled() or failed_tasks.has(task):
			continue
			
		var weight: float = _get_task_weight(task)
		if weight <= 0.0:
			continue
			
		if roll > weight:
			roll -= weight
			continue
			
		selected_task = task
		break


# Helper to safely parse the live weight from the agent resource
func _get_task_weight(task: BTTask) -> float:
	if not agent:
		return 0.0
		
	var weighting: Variant = agent.get(weighting_var)
	if not weighting:
		return 0.0
		
	var weight_member: String = task.get_meta("weight_member", "")
	if weight_member.is_empty():
		return 0.0
		
	var weight: Variant = weighting.get(weight_member)
	return float(weight) if weight != null else 0.0
