extends Control

const Vocabulary = preload("res://vocabulary.gd")
const GameState = preload("res://game_state.gd")
const Visuals = preload("res://visuals.gd")
const HighScores = preload("res://high_scores.gd")

@onready var content = $Centre/Contingut
@onready var difficulty: OptionButton = content.get_node("Controls/Dificultat")
@onready var restart: Button = content.get_node("Controls/Reinici")
@onready var sound_toggle: Button = content.get_node("Controls/Silenci")
@onready var explanation: Label = content.get_node("Explicació")
@onready var counters: Label = content.get_node("Comptadors")
@onready var feedback: Label = content.get_node("Retorn")
@onready var download: Button = content.get_node("BaixaResultats")
@onready var rankings: Label = content.get_node("Marques")
@onready var buttons: Array[Node] = content.get_node("Respostes").get_children()
@onready var audio = $So
@onready var advance: Timer = $Avanç

var game: GameState
var high_scores := HighScores.new()
var generation := 0
var ready_for_answer := false

func _ready() -> void:
	Visuals.apply(self)
	advance.timeout.connect(_present_question)
	for level in Vocabulary.LEVELS:
		difficulty.add_item(level)
	difficulty.select(0)
	for index in buttons.size():
		buttons[index].pressed.connect(_answer.bind(index))
	difficulty.item_selected.connect(_new_session)
	restart.pressed.connect(func(): _new_session(difficulty.selected))
	sound_toggle.pressed.connect(_toggle_sound)
	download.pressed.connect(_download_results)
	var pools := Vocabulary.load_pools()
	if pools.is_empty():
		feedback.text = "No s’han pogut carregar les preguntes."
		for button in buttons:
			button.disabled = true
		restart.disabled = true
		difficulty.disabled = true
		return
	game = GameState.new(pools)
	if OS.has_feature("web"):
		game.results.session_saved.connect(download.show)
	get_tree().auto_accept_quit = false
	_new_session(0)

func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_CLOSE_REQUEST:
		return
	generation += 1
	ready_for_answer = false
	advance.stop()
	if game == null or _finish_session():
		get_tree().quit()
	else:
		for button in buttons:
			button.disabled = true

func _new_session(level: int) -> void:
	advance.stop()
	if game.total() > 0:
		_finish_session()
	game.start(Vocabulary.LEVELS[level])
	_update_counters()
	_update_rankings()
	_present_question()

func _present_question() -> void:
	generation += 1
	var question_generation := generation
	ready_for_answer = false
	game.next_question()
	explanation.text = ""
	feedback.text = " "
	for index in buttons.size():
		var button: Button = buttons[index]
		button.remove_theme_stylebox_override("disabled")
		button.text = game.answers[index]
		button.disabled = false
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw
	if generation == question_generation:
		game.shown(Time.get_ticks_usec())
		ready_for_answer = true

func _answer(index: int) -> void:
	if not ready_for_answer:
		return
	var selected_us := Time.get_ticks_usec()
	ready_for_answer = false
	var success := game.answer(index, selected_us)
	feedback.text = "Correcte! +10 punts" if success else "Incorrecte. No hi pertany «%s»." % game.current.correct
	explanation.text = game.current.explanation
	for option in buttons.size():
		var button: Button = buttons[option]
		button.disabled = true
		if button.text == game.current.correct:
			button.add_theme_stylebox_override("disabled", Visuals.box("245840", "6abc95"))
		elif option == index:
			button.add_theme_stylebox_override("disabled", Visuals.box("6b363d", "db8b96"))
	if success:
		audio.play_correct()
	else:
		audio.play_wrong()
	_update_counters()
	advance.start()

func _finish_session() -> bool:
	if not game.results.finished:
		if high_scores.record(game.score(), game.difficulty) != OK:
			push_warning("No s’han pogut desar les millors puntuacions.")
	return game.finish(Time.get_ticks_usec())

func _update_counters() -> void:
	counters.text = "Puntuació  %d     ·     Encerts  %d     ·     Errors  %d" % [
		game.score(), game.results.correct, game.results.incorrect
	]

func _update_rankings() -> void:
	var rows := PackedStringArray()
	for entry in high_scores.entries:
		rows.append("%d (%s)" % [entry.score, entry.difficulty])
	rankings.text = "   ·   ".join(rows) if not rows.is_empty() else "—"

func _toggle_sound() -> void:
	audio.set_muted(not audio.muted)
	sound_toggle.text = "So desactivat" if audio.muted else "So activat"

func _download_results() -> void:
	var path: String = game.results.last_path
	JavaScriptBridge.download_buffer(FileAccess.get_file_as_bytes(path), path.get_file(), "application/json")
