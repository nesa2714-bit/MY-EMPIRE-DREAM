
extends Node

signal dialogue_changed(speaker: String, dialogue: String)
signal subtitle_changed(subtitle: String)
signal mission_changed(mission_title: String)

var current_chapter: int = 1
var current_mission: int = 0
var target_index: int = 0

var targets: Array[String] = [
    "bag",
    "mother",
    "friend",
    "school"
]

var missions: Array[Dictionary] = [
    {
        "title": "স্কুলে যাওয়ার প্রস্তুতি",
        "speaker": "জোবায়ের",
        "dialogue": "আমার স্কুলব্যাগটা নিতে হবে।",
        "subtitle": "I need to pick up my school bag."
    },
    {
        "title": "মায়ের কাছ থেকে বিদায়",
        "speaker": "মা",
        "dialogue": "সাবধানে যেও বাবা। স্কুল থেকে ফিরে এসো।",
        "subtitle": "Be careful, son. Come home after school."
    },
    {
        "title": "নতুন বন্ধুর সঙ্গে পরিচয়",
        "speaker": "রাফি",
        "dialogue": "তুমি নতুন? আমার নাম রাফি।",
        "subtitle": "Are you new here? My name is Rafi."
    },
    {
        "title": "প্রথম স্কুলের দিন",
        "speaker": "শিক্ষক",
        "dialogue": "স্বাগতম। নতুন ক্লাসে তোমাকে স্বাগতম।",
        "subtitle": "Welcome to your new class."
    }
]

func say(speaker: String, dialogue: String, subtitle: String = "") -> void:
    dialogue_changed.emit(speaker, dialogue)
    subtitle_changed.emit(subtitle)

func current_target() -> String:
    if target_index >= targets.size():
        return ""
    return targets[target_index]

func complete_target(target: String = "") -> void:
    if target_index >= targets.size():
        return

    if target != "" and target != targets[target_index]:
        return

    target_index += 1

    if target_index < missions.size():
        mission_changed.emit(missions[target_index]["title"])
    else:
        mission_changed.emit("প্রথম দিনের কাজ শেষ")

func start_story() -> void:
    current_mission = 0
    target_index = 0
    show_current_mission()

func show_current_mission() -> void:
    if current_mission >= missions.size():
        say("গল্প", "এই অধ্যায়ের কাজ শেষ।")
        return

    var mission: Dictionary = missions[current_mission]
    mission_changed.emit(mission["title"])
    say(
        mission["speaker"],
        mission["dialogue"],
        mission["subtitle"]
    )

func complete_mission() -> void:
    current_mission += 1
    show_current_mission()

func get_english_subtitle() -> String:
    if current_mission >= missions.size():
        return ""
    return missions[current_mission]["subtitle"]

        dialogue_changed.emit("গল্প", "এই অধ্যায়ের কাজ শেষ।")
        return

    var mission: Dictionary = missions[current_mission]
    mission_changed.emit(mission["title"])
    dialogue_changed.emit(mission["speaker"], mission["dialogue"])

func complete_mission() -> void:
    current_mission += 1
    show_current_mission()

func get_english_subtitle() -> String:
    if current_mission >= missions.size():
        return ""
    return missions[current_mission]["subtitle"]
