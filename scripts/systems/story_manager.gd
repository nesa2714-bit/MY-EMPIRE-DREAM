
extends Node

signal dialogue_changed(speaker: String, dialogue: String)
signal mission_changed(mission_title: String)

var current_chapter: int = 1
var current_mission: int = 0

var missions: Array[Dictionary] = [
    {
        "title": "নতুন জীবনের শুরু",
        "speaker": "বাবা",
        "dialogue": "শাকিল, আমাদের জীবনটা সহজ নয়। কিন্তু সৎ পথে চেষ্টা করলে একদিন ভালো কিছু হবে।",
        "subtitle": "Our life is not easy, but honest effort can change everything."
    },
    {
        "title": "জিওল গ্রামের সকাল",
        "speaker": "মা",
        "dialogue": "বাবা, স্কুলে যাওয়ার আগে নাশতা করে যেও।",
        "subtitle": "Have your breakfast before going to school."
    },
    {
        "title": "জোবায়েরের স্বপ্ন",
        "speaker": "জোবায়ের",
        "dialogue": "আব্বু, আমি বড় হয়ে তোমার মতো পরিশ্রমী হতে চাই।",
        "subtitle": "Father, I want to work hard like you."
    }
]

func start_story() -> void:
    current_mission = 0
    show_current_mission()

func show_current_mission() -> void:
    if current_mission >= missions.size():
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
