extends SceneTree

const Vocabulary = preload("res://vocabulary.gd")
const State = preload("res://game_state.gd")
const Scene = preload("res://main.tscn")
const FontData = preload("res://fonts/DejaVuSans.ttf")
const SAMPLES := "àèéíïòóúüç l·l ÀÈÉÍÏÒÓÚÜÇ L·L qüestió intel·ligència memòria raïm braç col·laboració"
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		printerr(message)

func run() -> void:
	var pools := Vocabulary.load_pools()
	check(pools.size() == 3, "Invalid vocabulary")
	if pools.size() != 3:
		quit(1)
		return
	for glyph in SAMPLES:
		check(FontData.has_char(glyph.unicode_at(0)), "Missing glyph: " + glyph)
	var questions := FileAccess.get_file_as_string(Vocabulary.PATH)
	for sample in ["aqüicultor", "intel·ligència", "memòria", "col·laboració", "òliba", "esfigmomanòmetre"]:
		check(questions.to_lower().contains(sample), "Missing UTF-8 sample: " + sample)
	check(JSON.parse_string(JSON.stringify({"sample": SAMPLES})).sample == SAMPLES, "UTF-8 round trip")
	var records: Array = JSON.parse_string(questions)
	var categories := {}
	var samples := {}
	for record in records:
		categories[record.category] = true
		if record.correct in ["Cadira", "Trompeta", "Temeritat"]:
			samples[record.correct] = record.words
	check(records.size() == 150 and categories.size() == 8, "Wrong database counts")
	check(samples.get("Cadira") == ["Poma", "Pera", "Plàtan", "Cadira"], "Missing easy example")
	check(samples.get("Trompeta") == ["Violí", "Guitarra", "Arpa", "Trompeta"], "Missing intermediate example")
	check(samples.get("Temeritat") == ["Prudència", "Cautela", "Precaució", "Temeritat"], "Missing advanced example")
	var bad := records.duplicate(true)
	bad[0].words[1] = bad[0].words[0].to_lower()
	check(Vocabulary.validate(bad).is_empty(), "Duplicate option accepted")
	bad = records.duplicate(true)
	bad[0].correct = "Fora del conjunt"
	check(Vocabulary.validate(bad).is_empty(), "Invalid solution accepted")
	bad = records.duplicate(true)
	bad[0].explanation = ""
	check(Vocabulary.validate(bad).is_empty(), "Missing explanation accepted")
	bad = records.duplicate(true)
	bad[1].words = bad[0].words.duplicate()
	bad[1].words.reverse()
	bad[1].correct = bad[0].correct
	check(Vocabulary.validate(bad).is_empty(), "Shuffled duplicate question accepted")
	var game := State.new(pools)
	for level in Vocabulary.LEVELS:
		game.start(level)
		var positions := {}
		var last := ""
		for cycle in 2:
			var seen := {}
			for round_index in 50:
				game.next_question()
				check(game.current.difficulty == level, "Wrong pool")
				check(not seen.has(game.current.id) and game.current.id != last, "Repeated question")
				last = game.current.id
				seen[last] = true
				positions[game.answers.find(game.current.correct)] = true
			check(seen.size() == 50, "Incomplete deck")
		check(positions.size() == 4, "Correct answers did not reach all positions")
	game.start("Avançat")
	game.next_question()
	game.shown(1000000)
	check(game.answer(game.answers.find(game.current.correct), 1300000), "Expected correct answer")
	game.next_question()
	game.shown(2000000)
	check(not game.answer((game.answers.find(game.current.correct) + 1) % 4, 2500000), "Expected mistake")
	check(game.score() == 10 and game.total() == 2 and game.results.incorrect == 1, "Incorrect counters")
	check(game.finish(3000000), "Export failed")
	var first_path := game.results.last_path
	var result: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(first_path))
	check(result.game == "semantic_discrimination" and result.game_id == result.game, "Wrong game ID")
	check(result.datetime == result.timestamp_utc and result.datetime.ends_with("Z"), "Wrong timestamp")
	check(result.metrics == {"total": 2.0, "mean_ms": 400.0, "stddev_ms": 100.0, "duration_ms": 2000.0}, "Wrong metrics")
	check(result.correct == 1 and result.incorrect == 1 and result.accuracy == 50 and result.score == 10, "Wrong summary")
	check(result.settings.difficulty == "Avançat", "Wrong difficulty or export encoding")
	check(game.finish(4000000) and game.results.last_path == first_path, "Duplicate finish")
	game.start("Intermedi")
	check(game.finish(5000000) and game.results.last_path == first_path, "Empty session exported")
	var blocked := State.new(pools)
	blocked.start("Fàcil")
	blocked.next_question()
	blocked.shown(1000000)
	blocked.answer(blocked.answers.find(blocked.current.correct), 1200000)
	var valid_directory := blocked.results.directory
	blocked.results.directory = first_path.path_join("prova")
	check(not blocked.finish(1400000) and blocked.results.pending.size() == 1, "Failed write was not retained")
	var pending_id: String = blocked.results.pending[0].session_id
	blocked.results.directory = valid_directory
	check(blocked.finish(1600000) and blocked.results.pending.is_empty(), "Retry failed")
	check(blocked.results.last_path.get_file() == pending_id + ".json", "Retry changed session ID")
	var view = Scene.instantiate()
	root.add_child(view)
	check(view.cover.visible and not view.ready_for_answer and view.game.visible_us < 0, "Clock started before presentation")
	view.cover.launch.pressed.emit()
	await process_frame
	await process_frame
	var first: String = view.game.current.id
	var correct: int = view.game.answers.find(view.game.current.correct)
	view.buttons[correct].pressed.emit()
	view.buttons[correct].pressed.emit()
	check(view.feedback.text == "Correcte! +10 punts" and view.game.score() == 10 and view.game.total() == 1, "Immediate feedback or input lock failed")
	check(view.audio.player.stream == view.audio.correct_sound, "Correct audio not selected")
	check(view.explanation.text == view.game.current.explanation, "Answer explanation missing")
	await create_timer(3.25).timeout
	check(view.game.current.id != first and view.ready_for_answer, "Auto-advance failed")
	view.difficulty.select(2)
	view.difficulty.item_selected.emit(2)
	check(view.cover.visible and not view.ready_for_answer and view.game.results.finished, "Summary did not stop input")
	view.cover.launch.pressed.emit()
	await process_frame
	await process_frame
	check(view.game.total() == 0 and view.game.difficulty == "Avançat", "Difficulty change failed")
	var wrong: int = (view.game.answers.find(view.game.current.correct) + 1) % 4
	view.buttons[wrong].pressed.emit()
	check(view.feedback.text.begins_with("Incorrecte.") and view.audio.player.stream == view.audio.wrong_sound, "Incorrect feedback failed")
	view.sound_toggle.pressed.emit()
	check(view.audio.muted and not view.audio.player.playing, "Mute failed")
	view.restart.pressed.emit()
	check(view.cover.visible and not view.ready_for_answer and view.game.results.finished, "Summary did not stop input")
	view.cover.launch.pressed.emit()
	await process_frame
	await process_frame
	check(view.game.total() == 0 and view.ready_for_answer and view.rankings.text.contains("10 (Fàcil)"), "Restart or leaderboard failed")
	check(view.HighScores.new().entries[0].score == 10, "Leaderboard did not persist")
	var font: Font = view.buttons[0].get_theme_font("font")
	var margin: float = view.buttons[0].get_theme_stylebox("normal").get_minimum_size().x
	var line := TextParagraph.new()
	line.width = view.buttons[0].size.x - margin
	line.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE

	for pool in pools.values():
		for question in pool:
			for answer in question.words:
				line.clear()
				line.add_string(answer, font, 20)
				check(line.get_line_count() <= 2, "Answer exceeds two lines: " + answer)
	line.width = view.explanation.size.x
	for record in records:
		line.clear()
		line.add_string(record.explanation, font, 17)
		check(line.get_line_count() <= 3, "Explanation exceeds reserved area")
	await create_timer(0.3).timeout
	view.buttons[0].pressed.emit()
	view.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(view.game.results.finished and view.game.results.pending.is_empty(), "Window close did not export")
	print("Comprovacions semàntiques. Errors: ", failures)
	quit(0 if failures == 0 else 1)
