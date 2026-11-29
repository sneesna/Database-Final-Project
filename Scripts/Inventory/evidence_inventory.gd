extends Node

signal changed

const ITEM_FOLDER := "res://Resources/Inventory/"
const DEFAULT_ITEM: EvidenceItem = preload("res://Resources/Inventory/default_item.tres")

var _items: Array[EvidenceItem] = [DEFAULT_ITEM]
var _catalog: Dictionary[int, EvidenceItem] = {}
var _open_record: Node

## The last confirmed answer to prompt_for_evidence(). Both are -1 on cancel.
var presented_id: int = -1
var presented_slot: int = -1


func _ready() -> void:
	var files := ResourceLoader.list_directory(ITEM_FOLDER)
	files.sort()
	for file in files:
		if file.get_extension() not in ["tres", "res"]:
			continue
		var item := load(ITEM_FOLDER + file) as EvidenceItem
		if item == null or item.id <= 0 or item.title.strip_edges().is_empty():
			push_warning("%s needs an evidence ID and title." % file)
			continue
		if _catalog.has(item.id):
			push_warning("Evidence ID %d is used by both %s and %s." % [
				item.id, _catalog[item.id].resource_path, file
			])
			continue
		_catalog[item.id] = item


func begin_case() -> void:
	presented_id = -1
	presented_slot = -1
	_items = [DEFAULT_ITEM]
	changed.emit()


## A Dialogic "do" event waits here until the player presents an exhibit or cancels.
## Branch on presented_id for an exhibit, or presented_slot for a one-based position.
func prompt_for_evidence() -> int:
	if is_instance_valid(_open_record):
		return -1
	presented_id = -1
	presented_slot = -1
	var record := get_tree().get_first_node_in_group(&"court_record")
	if record == null:
		push_warning("A question needs a Court Record scene to present evidence.")
		return -1
	_open_record = record
	presented_id = await record.pick_evidence()
	_open_record = null
	if presented_id > 0:
		presented_slot = record.get_selected_slot()
	return presented_id


## Release the Court Record if the dialogue asking the question closes early.
func cancel_evidence_prompt() -> void:
	if is_instance_valid(_open_record):
		_open_record.close_record()


## In a Dialogic timeline or answer branch, use e.g. do EvidenceInventory.award(5).
func award(id: int) -> bool:
	if not _catalog.has(id):
		push_warning("Unknown evidence ID %d." % id)
		return false
	return add_item(_catalog[id])


## A question or scene can also supply an EvidenceItem resource directly.
func add_item(item: EvidenceItem) -> bool:
	if item == null or item.id <= 0 or item.title.strip_edges().is_empty():
		push_warning("Evidence needs a positive ID and a title.")
		return false
	if has_item(item.id):
		return false
	_items.append(item)
	changed.emit()
	return true


func has_item(id: int) -> bool:
	for item in _items:
		if item.id == id:
			return true
	return false


## Acquisition order is the player's slot order.
func items() -> Array[EvidenceItem]:
	return _items.duplicate()
