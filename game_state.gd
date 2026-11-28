extends RefCounted

const Results = preload("res://session_results.gd")
const GAME_ID := "semantic_discrimination"

var results := Results.new(GAME_ID)
var pools: Dictionary
var decks := {}
var last_ids := {}
var difficulty: String
var current: Dictionary
var answers: Array
var started_us := -1
var visible_us := -1
var mean_ms := 0.0
var squared_differences := 0.0

func _init(question_pools: Dictionary) -> void:
	pools = question_pools

func start(level: String) -> void:
	results.reset()
	difficulty = level
	started_us = -1
	visible_us = -1
	mean_ms = 0.0
	squared_differences = 0.0

func next_question() -> void:
	if not decks.has(difficulty) or decks[difficulty].is_empty():
		var deck: Array = pools[difficulty].duplicate()
		deck.shuffle()
		if deck.back().id == last_ids.get(difficulty):
			deck.push_front(deck.pop_back())
		decks[difficulty] = deck
	current = decks[difficulty].pop_back()
	last_ids[difficulty] = current.id
	answers = current.words.duplicate()
	answers.shuffle()
	visible_us = -1

func shown(now_us: int) -> void:
	visible_us = now_us
	if started_us < 0:
		started_us = now_us

func answer(index: int, now_us: int) -> bool:
	var success: bool = answers[index] == current.correct
	var reaction_ms := maxf(0.0, (now_us - visible_us) / 1000.0)
	visible_us = -1
	results.round_finished(success)
	var difference := reaction_ms - mean_ms
	mean_ms += difference / total()
	squared_differences += difference * (reaction_ms - mean_ms)
	return success

func total() -> int:
	return results.correct + results.incorrect

func score() -> int:
	return results.correct * 10

func finish(now_us: int) -> bool:
	var count := total()
	return results.finish_session(score(), {
		"total": count,
		"mean_ms": mean_ms,
		"stddev_ms": sqrt(maxf(0.0, squared_differences / maxi(1, count))),
		"duration_ms": maxf(0.0, (now_us - started_us) / 1000.0)
	}, {"difficulty": difficulty})
