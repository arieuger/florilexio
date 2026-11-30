extends Node

enum Level {IMPORTANT, SECONDARY}
enum Category {FLORILEXIO, INVENTORY, QUEST, OBJECTIVE}

signal notification_requested(level: Level, text: String)
signal pending_updates_changed()

var pending_updates := {
	Category.FLORILEXIO: {},
	Category.INVENTORY: {},
	Category.QUEST: {},
	Category.OBJECTIVE: {}
}


func notify_item_aqcuired(item_id: StringName, amount: int) -> void:
	_mark_pending(Category.INVENTORY, item_id, Level.SECONDARY)
	notification_requested.emit(Level.SECONDARY, "Novo obxeto: %s x%d" % [item_id, amount])


func notify_knowledge_unlocked(plant_id: StringName, collection_unlocked: bool) -> void:
	var level := Level.IMPORTANT if collection_unlocked else Level.SECONDARY
	_mark_pending(Category.FLORILEXIO, plant_id, level)
	if collection_unlocked:
		notification_requested.emit(Level.IMPORTANT, "Novo coñecemento: %s" % plant_id)
	else:
		notification_requested.emit(Level.SECONDARY, "Novo fragmento: %s" % plant_id)


func notify_quest_started(mission_id: StringName) -> void:
	_mark_pending(Category.QUEST, mission_id, Level.IMPORTANT)
	notification_requested.emit(Level.IMPORTANT, "Nova misión: %s" % mission_id)


func notify_quest_completed(mission_id: StringName) -> void:
	_mark_pending(Category.QUEST, mission_id, Level.SECONDARY)
	notification_requested.emit(Level.SECONDARY, "Misión completada: %s" % mission_id)


func has_pending(category: Category) -> bool:
	return pending_updates[category].size() > 0


func has_any_pending() -> bool:
	for category in Category.values():
		if has_pending(category):
			return true
	return false


func has_important_pending() -> bool:
	for updates in pending_updates.values():
		if Level.IMPORTANT in updates.values():
			return true
	return false


func mark_as_read(category: Category, id: StringName) -> void:
	if not pending_updates.has(category):
		return

	pending_updates[category].erase(id)
	pending_updates_changed.emit()


func mark_category_as_read(category: Category) -> void:
	if not pending_updates.has(category):
		return

	pending_updates[category].clear()
	pending_updates_changed.emit()


func _mark_pending(category: Category, id: StringName, level: Level) -> void:
	pending_updates[category][id] = mini(pending_updates[category].get(id, level), level)
	pending_updates_changed.emit()
