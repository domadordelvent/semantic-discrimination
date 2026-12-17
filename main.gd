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

const Presentation = preload("res://presentation/panel.gd")
var cover := Presentation.new()

const UI = preload("res://play/kit.gd")
var scoreboard: Control
var sequence_bar: Control

func _ready() -> void:
	Visuals.apply(self)
	advance.timeout.connect(_present_question)
	for level in Vocabulary.LEVELS:
		difficulty.add_icon_item(Presentation.LEVEL, level)
	difficulty.select(0)
	Presentation.decorate(difficulty)
	restart.icon = Presentation.ARROW
	download.icon = preload("res://presentation/arrow.svg")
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
	_build_workspace()
	get_tree().auto_accept_quit = false
	cover.setup(self, "Discriminació semàntica", "Troba la paraula que no pertany al grup. Després de respondre, veuràs l’explicació.", ["Llegeix","Agrupa","Tria la diferent"], _begin, Vocabulary.LEVELS, true)
	$Centre.hide()

func _begin():
	difficulty.select(cover.selector.selected)
	$Centre.show()
	_new_session(difficulty.selected)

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
	if game.total() > 0 and not game.results.finished:
		generation += 1
		ready_for_answer = false
		_finish_session()
		cover.selector.select(level)
		$Centre.hide()
		_update_rankings()
		cover.best_scores = rankings.text
		cover.summary(game.results.correct,game.results.incorrect,game.score(),game.mean_ms)
		return
	game.start(Vocabulary.LEVELS[level])
	_update_counters()
	_update_rankings()
	_present_question()

func _present_question() -> void:
	generation += 1
	var question_generation := generation
	ready_for_answer = false
	game.next_question()
	var pool_size: int = game.pools[game.difficulty].size()
	UI.clear_feedback(feedback)
	UI.rail(sequence_bar,pool_size-game.decks[game.difficulty].size(),pool_size,"Preguntes")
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
	UI.feedback(feedback,success)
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
	UI.totals(scoreboard,game.results,game.score(),true)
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

func _build_workspace():
	content.add_theme_constant_override("separation",12)
	var title: Label = content.get_node("Títol")
	title.hide()
	counters.hide()
	content.get_node("Classificació").hide()
	rankings.hide()
	content.move_child(content.get_node("Controls"),-1)
	content.get_node("Controls/Nivell").hide()
	content.get_node("Controls").custom_minimum_size.y = 46
	feedback.custom_minimum_size.y = 40
	feedback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UI.header(content,title.text,"LLENGUATGE  /  CATEGORIES")
	scoreboard = UI.layer(content,62,1)
	sequence_bar = UI.layer(content,30,2)
	for b in buttons: UI.card(b)
	var field: GridContainer = content.get_node("Respostes")
	field.draw.connect(_join_cards.bind(field))
	explanation.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for b in buttons: b.draw.connect(_tabs.bind(b))

func _tabs(b: Button):
	# Identical tabs on every candidate, even when the answer changes.
	var middle := b.size.x/2
	for x in [-9,0,9]:
		b.draw_circle(Vector2(middle+x,19),2,Color("7897aa"))
	b.draw_line(Vector2(middle-24,b.size.y-18),Vector2(middle+24,b.size.y-18),UI.LINE,2)

func _join_cards(field: GridContainer):
	var pos := field.size/2
	field.draw_line(pos-Vector2(0,35),pos+Vector2(0,35),UI.LINE,2)
	field.draw_line(pos-Vector2(35,0),pos+Vector2(35,0),UI.LINE,2)
	field.draw_circle(pos,5,UI.MINT)
