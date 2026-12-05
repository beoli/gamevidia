class_name UndoStack
extends RefCounted

const MAX_DEPTH := 100
var _stack: Array[Dictionary] = []


# Captures the current grid state. Call this before an action, then commit it on success.
func snapshot() -> Dictionary:
	return GridManager.capture_state()


func commit(state: Dictionary) -> void:
	_stack.append(state)
	if _stack.size() > MAX_DEPTH:
		_stack.pop_front()


# Restores the most recent committed state. Returns that state so the caller can sync visuals,
# or an empty dictionary if there was nothing to undo.
func undo() -> Dictionary:
	if _stack.is_empty():
		return {}
	var state: Dictionary = _stack.pop_back()
	GridManager.restore_state(state)
	return state


func is_empty() -> bool:
	return _stack.is_empty()
