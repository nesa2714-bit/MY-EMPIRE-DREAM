extends CanvasLayer

var player

func _ready():
    var info = Label.new()
    info.text = "MY EMPIRE (DREAM)"
    info.position = Vector2(20, 20)
    info.add_theme_font_size_override("font_size", 24)
    add_child(info)

    var hint = Label.new()
    hint.text = "জিওল গ্রাম | STORY MODE"
    hint.position = Vector2(20, 60)
    add_child(hint)
