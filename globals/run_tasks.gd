extends Node
signal all_tasks_finished

var remaining : int
func run_all(tasks : Array[Callable]) -> void:
	remaining = tasks.size()
	
	if (remaining == 0):
		return
	
	for task in tasks:
		_run_and_track_task(task, func():
			remaining -= 1
			if (remaining == 0):
				all_tasks_finished.emit()
		)
	
	await all_tasks_finished
	return

func _run_and_track_task(task: Callable, on_complete: Callable) -> void:
	await task.call()
	on_complete.call()
