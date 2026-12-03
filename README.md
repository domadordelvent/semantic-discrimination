# Discriminació semàntica

An odd-one-out word game built with **Godot 4.7.2** and **GDScript**. Find the one word that does not share the other three words’ meaning, category, or function. Use the game to practise semantic processing, vocabulary, categorization, verbal reasoning, and attention.

## Video Demonstration

[![Watch the Semantic Discrimination video demonstration on YouTube](https://img.youtube.com/vi/giV-ly4fXaY/hqdefault.jpg)](https://youtu.be/giV-ly4fXaY)

## Screenshots

![Four choices shown simultaneously at the Fàcil difficulty level.](screenshots/gameplay-01.png)

*Four choices shown simultaneously at the Fàcil difficulty level.*

![An Avançat question showing the solution and its explanation.](screenshots/gameplay-02.png)

*An Avançat question showing the solution and its explanation.*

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

## Odoo Integration

Install or update the [Cognitive Games module](https://github.com/domadordelvent/odoo-cognitive-games), then open **Cognitive Games > Play** and select **Discriminació semàntica**. The browser build includes all 150 Catalan questions across the three difficulty levels and requires WebGL 2.

Odoo automatically saves sessions with at least one completed round when you restart, change difficulty, or leave the game player. Results are linked to your signed-in account. Use **Results** and **Statistics** to review accuracy, scores, and response times. If an upload is interrupted, reopen the game in the same browser and with the same account to retry.

![Game running inside Cognitive Games Play](screenshots/odoo/catalogue-release/play.png)

*Play shows the original game running inside Odoo 18 Community.*

![Odoo Results showing fictional game sessions](screenshots/odoo/catalogue-release/results.png)

*Results lists fictional sessions and the metrics recorded by the game.*

![Odoo Statistics showing score and average accuracy over time](screenshots/odoo/catalogue-release/statistics.png)

*Statistics shows the native charts for score and average accuracy side by side.*

<details>
<summary>Earlier Odoo screenshots</summary>

![Semantic Discrimination running in Odoo Play](screenshots/odoo/play.png)

*Play shows a Catalan question inside Odoo 18 Community.*

![Odoo Results for eight fictional Semantic Discrimination sessions](screenshots/odoo/results.png)

*Results lists eight fictional sessions with difficulty, score, accuracy, and mean reaction time.*

![Odoo Statistics showing score and accuracy trends side by side](screenshots/odoo/statistics.png)

*Statistics shows Odoo's Score and Accuracy charts side by side for the same fictional sessions.*

</details>

## Results export

**Reiniciar** (Restart), changing difficulty, or closing the desktop window normally ends the session. A session must contain at least one completed round to be exported.

Desktop results are saved as individual UTF-8 JSON files in `user://cognitive-results/semantic_discrimination/`. Set the `COGNITIVE_RESULTS_DIR` environment variable before launch to use a different parent directory. Each file uses the Cognitive Results format, including the game ID `semantic_discrimination`, a session ID, and the UTC timestamp. Both `game_id` and `timestamp_utc` are included.

The export includes question counts, accuracy, score, mean reaction time, population standard deviation, session duration, and difficulty. The timer starts on the first frame with all four choices and stops on selection. Reaction times and session duration are in milliseconds.

In a standalone Web export, use **Baixa l’últim resultat** (Download the latest result) after restarting or changing difficulty. When the game is hosted through Cognitive Games Web, completed sessions appear in **Results**, where the site offers JSON export.

## Catalan language support

The game interface, instructions, vocabulary, and feedback are in Catalan. The bundled DejaVu Sans font and UTF-8 data preserve accented letters, the diaeresis, the cedilla, and the geminated L (`l·l`). The font license is included in `fonts/LICENSE.txt`.

## Clinical disclaimer

This game is intended for cognitive practice. It is not a validated clinical assessment tool and should not be used for diagnosis or clinical decision-making.

## License

The project code is licensed under the [MIT License](LICENSE). The bundled DejaVu Sans font is distributed under its [third-party license](fonts/LICENSE.txt).
