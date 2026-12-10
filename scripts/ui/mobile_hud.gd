
extends CanvasLayer

signal interaction_requested
signal camera_toggle_requested

var player
var held_directions: Dictionary = {}

var mission_label: Label
var dialogue_label: Label
var subtitle_label: Label

func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)

    var title := Label.new()
    title.text = "MY EMPIRE (DREAM)"
    title.position = Vector2(20, 15)
    title.add_theme_font_size_override("font_size", 22)
    root.add_child(title)

    mission_label = Label.new()
    mission_label.position = Vector2(20, 55)
    mission_label.add_theme_font_size_override("font_size", 18)
    root.add_child(mission_label)

    dialogue_label = Label.new()
    dialogue_label.position = Vector2(20, 100)
    dialogue_label.size = Vector2(650, 55)
    dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD
    root.add_child(dialogue_label)

    subtitle_label = Label.new()
    subtitle_label.position = Vector2(20, 155)
    subtitle_label.size = Vector2(650, 40)
    subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD
    subtitle_label.add_theme_color_override("font_color", Color.YELLOW)
    root.add_child(subtitle_label)

    _add_movement_button(root, "↑", Vector2(100, -190), Vector2(0, -1))
    _add_movement_button(root, "↓", Vector2(100, -85), Vector2(0, 1))
    _add_movement_button(root, "←", Vector2(45, -135), Vector2(-1, 0))
    _add_movement_button(root, "→", Vector2(155, -135), Vector2(1, 0))

    _add_action_button(root, "RUN", Vector2(-220, -190), Vector2(0.5, 1.0), _toggle_sprint)
    _add_action_button(root, "ACTION", Vector2(-220, -105), Vector2(1.0, 1.0), _request_interaction)
    _add_action_button(root, "CAMERA", Vector2(-120, -190), Vector2(1.0, 1.0), _toggle_camera)
    _add_action_button(root, "SAVE", Vector2(-220, 15), Vector2(1.0, 0.0), _save_game)
    _add_action_button(root, "LOAD", Vector2(-120, 15), Vector2(1.0, 0.0), _load_game)

    StoryManager.dialogue_changed.connect(_on_dialogue_changed)
    StoryManager.subtitle_changed.connect(_on_subtitle_changed)
    StoryManager.mission_changed.connect(_on_mission_changed)

func setup(player_ref) -> void:
    player = player_ref

func _add_movement_button(root: Control, caption: String, offset: Vector2, direction: Vector2) -> void:
    var button := Button.new()
    button.text = caption
    button.position = offset
    button.size = Vector2(55, 55)
    button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    button.button_down.connect(_hold_direction.bind(direction))
    button.button_up.connect(_release_direction.bind(direction))
    root.add_child(button)

func _add_action_button(root: Control, caption: String, offset: Vector2, anchor: Vector2, action: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.size = Vector2(90, 55)
    button.position = offset
    button.anchor_left = anchor.x
    button.anchor_right = anchor.x
    button.anchor_top = anchor.y
    button.anchor_bottom = anchor.y
    button.pressed.connect(action)
    root.add_child(button)

func _hold_direction(direction: Vector2) -> void:
    held_directions[direction] = true
    _update_movement()

func _release_direction(direction: Vector2) -> void:
    held_directions.erase(direction)
    _update_movement()

func _update_movement() -> void:
    if player == null:
        return

    var movement := Vector2.ZERO
    for direction in held_directions:
        movement += direction

    player.set_move_input(movement.limit_length(1.0))

func _toggle_sprint() -> void:
    if player != null:
        player.sprinting = not player.sprinting

func _request_interaction() -> void:
    interaction_requested.emit()

func _toggle_camera() -> void:
    camera_toggle_requested.emit()

func _on_dialogue_changed(speaker: String, dialogue: String) -> void:
    dialogue_label.text = speaker + ": " + dialogue

func _on_subtitle_changed(subtitle: String) -> void:
    subtitle_label.text = subtitle

func _on_mission_changed(mission_title: String) -> void:
    mission_label.text = "কাজ: " + mission_title
func _save_game() -> void:
    if player == null:
        return

    var data := {
        "position": [
            player.position.x,
            player.position.y,
            player.position.z
        ]
    }

    if SaveManager.save_game(data):
        dialogue_label.text = "গেম সেভ হয়েছে!"


func _load_game() -> void:
    var data: Dictionary = SaveManager.load_game()

    if data.has("player") and data["player"].has("position"):
        var pos = data["player"]["position"]
        player.position = Vector3(pos[0], pos[1], pos[2])
        dialogue_label.text = "সেভ করা গেম লোড হয়েছে!"
    else:
        dialogue_label.text = "কোনো সেভ পাওয়া যায়নি।"
