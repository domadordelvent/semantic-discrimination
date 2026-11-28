extends RefCounted

const LEVELS := ["Fàcil", "Intermedi", "Avançat"]
const CATEGORIES := ["animals i plantes", "objectes i eines", "professions", "aliments",
	"accions", "sinònims i antònims", "conceptes abstractes", "relacions funcionals"]
const PATH := "res://vocabulari.json"

static func load_pools() -> Dictionary:
	return validate(JSON.parse_string(FileAccess.get_file_as_string(PATH)))

static func validate(parsed: Variant) -> Dictionary:
	if not parsed is Array:
		return {}
	var pools := {}
	for level in LEVELS:
		pools[level] = []
	var ids := {}
	var sets := {}
	var groups := {}
	for row in parsed:
		if not row is Dictionary:
			return {}
		var id: Variant = row.get("id")
		var words: Variant = row.get("words")
		var level: Variant = row.get("difficulty")
		var correct: Variant = row.get("correct")
		if not _text(id) or ids.has(id) or level not in LEVELS or row.get("category") not in CATEGORIES:
			return {}
		if not _text(row.get("explanation")) or not words is Array or words.size() != 4 or not _text(correct) or correct not in words:
			return {}
		var sorted := PackedStringArray()
		for word in words:
			if not _text(word) or word.to_lower() in sorted:
				return {}
			sorted.append(word.to_lower())
		sorted.sort()
		var key := JSON.stringify(sorted)
		sorted.remove_at(sorted.find(correct.to_lower()))
		var group := JSON.stringify(sorted)
		if sets.has(key) or groups.has(group):
			return {}
		ids[id] = true
		sets[key] = true
		groups[group] = true
		pools[level].append(row)
	for level in LEVELS:
		if pools[level].size() < 50:
			return {}
	return pools

static func _text(value: Variant) -> bool:
	return value is String and not value.is_empty() and value == value.strip_edges() and not value.contains("\n")
