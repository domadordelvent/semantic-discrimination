# Discriminació semàntica

**v1.0.0 · Godot 4.7.2 · GDScript · MIT**

Find the word that does not belong in a set of four Catalan words. The exercise presents equally sized cards and explains the answer after selection.

| Start screen | Exercise |
| --- | --- |
| ![Discriminació semàntica start screen](screenshots/cover.png) | ![Discriminació semàntica exercise](screenshots/exercise.png) |

This exercise is part of a modular cognitive training platform. It runs independently and integrates with [Cognitive Games for Odoo 18](https://github.com/domadordelvent/odoo-cognitive-games). It is not a clinical diagnostic instrument. No claim of clinical efficacy is made.

## Quick start

Import `project.godot` in Godot 4.7.2 and press **F5**. For a fresh checkout from a terminal, run the following commands in the repository root.

```sh
godot --headless --editor --import
godot --path .
```

## Odoo integration

Open **Cognitive Games → Play** in [18.0.8.0.0](https://github.com/domadordelvent/odoo-cognitive-games/releases/tag/18.0.8.0.0). The bundled Web export queues completed sessions for the signed-in user. **Results** retains the original JSON and **Statistics** supports longitudinal review. Retries reuse the session ID to prevent duplicates.

![Discriminació semàntica running in Odoo](screenshots/odoo.png)

## How to play

1. Choose **Fàcil**, **Intermedi**, or **Avançat**. The first question appears automatically.
2. Read all four words and select the one that does not belong.
3. Read the solution and its explanation. The next question appears automatically.

Each round earns **10 points** for a correct answer. Play for as many rounds as you like. Use **So activat / So desactivat** to toggle sound. The game keeps the top three positive session scores locally.

## Difficulty

- **Fàcil (Easy)** — familiar groups such as foods, animals, and tools.
- **Intermedi (Intermediate)** — more specific categories, such as instrument families or functions.
- **Avançat (Advanced)** — abstract vocabulary and finer semantic distinctions.

The UTF-8 vocabulary contains **150 questions** across eight categories, with 50 questions per difficulty. The choices are shuffled, and each difficulty cycles through its own pool before repeating questions.

## Requirements

- **Godot 4.7.2 Standard** with GDScript support.
- A graphics driver that supports Godot’s GL Compatibility renderer.
- Git to clone the project, or download the ZIP from GitHub.

The game runs locally without add-ons. The Linux and Web export presets require matching Godot export templates.

## Installation and running

```sh
git clone https://github.com/domadordelvent/semantic-discrimination.git
cd semantic-discrimination
```

Import `project.godot` in the Godot Project Manager, then press **F5**. To run from a terminal with Godot on your PATH:

```sh
godot --path .
```

## Results export

**Reiniciar** (Restart), changing difficulty, or closing the desktop window normally ends the session. A session must contain at least one completed round to be exported.

Desktop results are saved as individual UTF-8 JSON files in `user://cognitive-results/semantic_discrimination/`. Set the `COGNITIVE_RESULTS_DIR` environment variable before launch to use a different parent directory. Each file uses the Cognitive Results format, including the game ID `semantic_discrimination`, a session ID, and the UTC timestamp. Both `game_id` and `timestamp_utc` are included.

The export includes question counts, accuracy, score, mean reaction time, population standard deviation, session duration, and difficulty. The timer starts on the first frame with all four choices and stops on selection. Reaction times and session duration are in milliseconds.

In a standalone Web export, use **Baixa l’últim resultat** (Download the latest result) after restarting or changing difficulty.

## Catalan language support

The game interface, instructions, vocabulary, and feedback are in Catalan. The bundled DejaVu Sans font and UTF-8 data preserve accented letters, the diaeresis, the cedilla, and the geminated L (`l·l`). The font license is included in `fonts/LICENSE.txt`.

## License

The game is released under the [MIT License](LICENSE). DejaVu Sans retains its [font license](fonts/LICENSE.txt). See the [Godot license and third-party notices](https://godotengine.org/license/).
