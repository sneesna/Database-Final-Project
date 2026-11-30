# Dialogue box

## Put it in a scene

Drag `addons/dialogue_box/dialogue_box.tscn` into your scene. A full-screen Control or a CanvasLayer works. If you use **Add Node** instead, enable **dialogue_box** in **Project Settings > Plugins** first.

For a quick scene, fill in `char_name`, `dialogue_lines`, and optionally `char_image` in the Inspector. If you're writing the lines in a script, turn off **Auto Start** on the box and call it like this.

```gdscript
func _ready() -> void:
	await $DialogueBox.start_dialogue("You", ["Witness, provide your name and occupation."])
	await $DialogueBox.start_dialogue("Waites", ["Paige Waites, I am the record keeper at Data Corp."])
```

Set **Player Portrait** for `You`. For everyone else, put the name you use in the script (like `Waites`) and their picture in **Speaker Portraits**. Pass a texture as the third argument when you want a different pose for one line. A speaker with no picture gets an empty portrait slot. Leave the name blank to hide the nameplate.

If you're using the court sprites, set **Portrait Framing** on both the dialogue box and the question box to `Assets/sprites/court_portrait_framing.tres`. To add another pose drawn at the same scale, add its PNG and the pixel halfway between its eyes to **Eyes** in that resource.

Calls play in order. Use `await` when something needs to happen on a particular line, like giving the player an exhibit after the judge accepts it. A finished call returns `true`. A cancelled one returns `false`.

## Ask a question in your own scene

Drop `addons/dialogue_box/question_box.tscn` under a full-screen Control or CanvasLayer, after your dialogue box. The node is called **QuestionBox** and stays hidden until you call it. A menu can use it too.

```gdscript
var choice: int = await $QuestionBox.ask("Judge", "What next?", ["Press the witness", "Move on"])
```

The first button returns `1`, the second returns `2`, and so on. Your script decides what happens next. The optional fourth argument is a portrait. **You** uses the bear by default. Pass an array like `[2]` as the fifth argument to disable the second answer on a retry. Call `$QuestionBox.cancel()` to close a question. A cancelled question, a second call while one is open, or a list with no usable choice returns `-1`.

For a question from SQLite, load the bank once at the start of your scene and look up the ID when you need it.

```gdscript
const CaseQuestions = preload("res://Scripts/case_questions.gd")
@onready var bank := CaseQuestions.load_for_case(Global.gameMode)

func ask_question(id: int) -> void:
	if not bank.has(id):
		return
	var row: Dictionary = bank[id]
	var choice: int = await $QuestionBox.ask("You", row.Question, CaseQuestions.answer_options(row))
	if choice > 0 and choice == row.CorrAns:
		print("Correct!")
```

The table for each case is set in `Global.CASES`. Leave `Ans3` empty for a two-answer question. The loader skips unfinished rows, so teammates can try the questions they've already entered.

### If you're writing a Dialogic timeline

Put **QuestionBox** under a CanvasLayer set to **50** in your case scene. The box will appear over the timeline, and the Court Record can still open above it. A `.dtl` can ask the same question and read the button number from `Global.last_answer`.

```text
do Global.ask_question("Judge", "What next?", ["Press the witness", "Move on"])
if {Global.last_answer} == 1:
	jump press_witness
elif {Global.last_answer} == 2:
	jump move_on
```

Use your own timeline labels for those jumps. A cancelled or missing question returns `-1`.

## Try our case

The main menu rolls once per game. **1 = SQL Injection**, **2 = Denial of Service**, **3 = Access Control**. In `Scripts/global.gd`, each case has a scene folder, defendant name for the shared endings, and question table.

SQL uses Dayton Attaquer and DoS uses Reed Quest. Access currently plays the SQL testimony, so it defaults to Dayton Attaquer too. When the Access cast is ready, change its `defendant` entry in `Global.CASES`.

`Global.health` is the player's HP. `Global.questionsAns` counts attempts in DoS, including retries. The question box just returns a choice, so each case decides when to count an attempt or take HP. The game start resets HP, attempts, and evidence once. The witness and suspect scenes share that state.

To go straight to DoS, open `Scenes/Denial of Service/witness_game.tscn` and press **F6**. The cast is in `Scripts/DenialOfService/case_portraits.gd`. To swap a special pose, open `service_case.tscn`, select the root node, and drop the picture into **Player poses** or **Defense poses**.

## Clicking through

Click the dialogue, press **Enter**, or use the gamepad accept button. If the text is still typing, that shows the rest of the page. Once it's all there, click again to continue. Long lines carry onto the next page. You can open the Court Record, look through it, and come back to the same spot.

## Ask for evidence

Put `Scenes/Inventory/court_record.tscn` next to your DialogueBox. If you're just giving the player an item, call `EvidenceInventory.award(id)`. To find out which one they pick, use `ask_for_evidence()`.

For a new exhibit, duplicate a `.tres` in `Resources/Inventory/` and give it its own positive ID, title, and description. The Godot icon works until your art is ready. Use that same ID wherever the case awards or checks the item.

```gdscript
var id: int = await $DialogueBox.ask_for_evidence("Judge", "Which exhibit contains the other companies' warnings?")
match id:
	-1:
		return  # they backed out
	6:
		# they picked the Warning Emails
		pass
	_:
		# they picked a different exhibit
		pass
```

Players can look through several items before they press **Present**. That gives you the exhibit ID. If you need the position in the tray instead, read `EvidenceInventory.presented_slot` after they present it. The fourth slot gives `4`.

## Other things you can change

- Change the textbox art, font sizes, and button labels in the Inspector. The nameplate uses the same art as the box.
- Set `characters_per_second` to `0` for instant text. Turn off `bbcode_enabled` if you want to print brackets literally.
- `advance_action` defaults to `ui_accept`. From a script, `next_line()` works like a click and `reveal_current_line()` finishes typing the current page.
- `finish_dialogue()` skips to the next queued speaker. `cancel_dialogue()` clears the queue too.
- To react when something happens, connect `dialogue_started`, `line_started(index, text)`, `line_finished(index, text)`, `dialogue_finished`, or `dialogue_cancelled`. Line indices start at 0. A line that takes two pages still fires each line signal once.
- The box picks up font, volume, and blip settings from `/root/Global`. Call `update_settings()` after changing them mid-line. `settings_path` and `click_sound_path` let you point it at your own settings or click sound.

To use the dialogue and question boxes in another project, copy `addons/dialogue_box`. The SQLite and Court Record examples use this game's database and inventory.
