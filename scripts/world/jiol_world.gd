extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const HUD_SCRIPT := preload("res://scripts/ui/mobile_hud.gd")

var player: PlayerController
var hud: CanvasLayer
var actors: Dictionary = {}
var props: Dictionary = {}

func _ready() -> void:
    _make_lighting()
    _make_terrain()
    _make_village()
    _spawn_player()
    _spawn_hud()

    var saved_data: Dictionary = SaveManager.load_game()

    if saved_data.has("player"):
        var player_data: Dictionary = saved_data["player"]
        if player_data.has("position"):
            player.position = Vector3(
                player_data["position"][0],
                player_data["position"][1],
                player_data["position"][2]
            )
    StoryManager.start_story()

func _make_lighting() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.78, 0.72)
    env.ambient_light_energy = 0.8
    world_env.environment = env
    add_child(world_env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.1
    sun.shadow_enabled = true
    add_child(sun)

func _make_terrain() -> void:
    _box("Village earth", Vector3(0,-0.4,0), Vector3(220,0.8,160), Color("#789052"))
    _box("Jiol dirt road", Vector3(0,0.02,4), Vector3(190,0.08,7), Color("#a78a61"))
    _box("Road edge", Vector3(0,0.03,0.2), Vector3(190,0.06,0.3), Color("#c2a57a"))
    for i in range(12):
        var x := -82.0 + i * 15.0
        _box("Rice paddy %02d" % i, Vector3(x,-0.02,-25), Vector3(12,0.12,28), Color("#79a94e"))
        _tree(Vector3(x-5,0,-8))
        _tree(Vector3(x+4,0,-10))
    _box("Pond", Vector3(-34,0.02,25), Vector3(18,0.12,10), Color("#4c9ca5"))

func _make_village() -> void:
    _house(Vector3(-12,0,4), "Family home", Color("#c5a77b"))
    _mosque(Vector3(8,0,-13))
    _school(Vector3(57,0,4))
    actors["mother"] = _npc("মা", Vector3(-14,0,1), Color("#874c70"))
    actors["father"] = _npc("বাবা", Vector3(-5,0,5), Color("#9c8057"))
    actors["friend"] = _npc("ইয়ামিন", Vector3(61,0,7), Color("#b66c36"))
    actors["mother"].set_meta("patrol_points", [
        Vector3(-16, 0, 1),
        Vector3(-12, 0, 1)
    ])

    actors["father"].set_meta("patrol_points", [
        Vector3(-7, 0, 5),
        Vector3(-3, 0, 5)
    ])

    actors["friend"].set_meta("patrol_points", [
        Vector3(58, 0, 7),
        Vector3(64, 0, 7)
    ])
    actors["mother"].set_meta("activity", "housework")
    actors["father"].set_meta("activity", "rest")
    actors["friend"].set_meta("activity", "play")
    props["bag"] = _box("School bag", Vector3(-4,0.45,10), Vector3(0.6,0.8,0.4), Color("#543b2b"))
    actors["school"] = null

func _spawn_player() -> void:
    player = PLAYER_SCENE.instantiate()
    player.position = Vector3(-21,0.1,9)
    add_child(player)

func _spawn_hud() -> void:
    hud = HUD_SCRIPT.new()
    add_child(hud)
    hud.setup(player)
    hud.interaction_requested.connect(_interact)
    hud.camera_toggle_requested.connect(player.toggle_camera_mode)


func _interact() -> void:
    var target := StoryManager.current_target()

    if target == "school":
        if player.global_position.distance_to(Vector3(57,0,4)) < 13:
            StoryManager.say("শিক্ষক", "স্বাগতম। নতুন ক্লাসে তোমাকে স্বাগতম।", "Teacher: Welcome to your new class.")
            StoryManager.complete_target("school")
        else:
            StoryManager.say("জোবায়ের", "স্কুলটা ওই রাস্তার শেষ দিকে।", "Zobayer: The school is at the end of the road.")
        return

    if target == "bag":
        if player.global_position.distance_to(Vector3(-4,0,10)) < 4:
            StoryManager.say("বাবা", "মন দিয়ে পড়াশোনা করো বাবা।", "Father: Study hard, son.")
            props.bag.visible = false
            StoryManager.complete_target("bag")
        else:
            StoryManager.say("জোবায়ের", "আমার স্কুলব্যাগটা নিতে হবে।", "Zobayer: I need to pick up my school bag.")
        return

    if target == "mother":
        if player.global_position.distance_to(Vector3(-14,0,1)) < 4:
            _face_player("mother")
            StoryManager.say("মা", "সাবধানে যেও বাবা। স্কুল থেকে ফিরে এসো।", "Mother: Be careful, son. Come home after school.")
            StoryManager.complete_target("mother")
        else:
            StoryManager.say("জোবায়ের", "মায়ের সঙ্গে কথা বলা দরকার।", "Zobayer: I should talk to my mother.")
        return

    if target == "friend":
        if player.global_position.distance_to(Vector3(61,0,7)) < 4:
            _face_player("friend")
            StoryManager.say("ইয়ামিন", "তুমি নতুন? আমার নাম ইয়ামিন।", "Yeamin: Are you new here? My name is Yeamin.")
            StoryManager.complete_target("friend")
        else:
            StoryManager.say("জোবায়ের", "ইয়ামিনের সঙ্গে পরিচিত হতে হবে।", "Zobayer: I should meet Yeamin.")
    if target == "":
        var nearest_name: String = ""
        var nearest_distance: float = 999.0

        for actor_name in ["mother", "father", "friend"]:
            var actor = actors[actor_name]
            var distance: float = player.global_position.distance_to(actor.global_position)

            if distance < nearest_distance:
                nearest_distance = distance
                nearest_name = actor_name

        if nearest_distance > 4.0:
            StoryManager.say("জোবায়ের", "এখানে কথা বলার মতো কেউ কাছে নেই।")
            return

        _face_player(nearest_name)

        if nearest_name == "mother":
            StoryManager.say("মা", "বাবা, আজ তোমার দিন কেমন কাটল?", "Mother: How was your day?")
        elif nearest_name == "father":
            StoryManager.say("বাবা", "বাবা, নিজের স্বপ্ন পূরণ করতে হলে পরিশ্রম করতে হবে।", "Father: Work hard to achieve your dreams.")
        elif nearest_name == "friend":
            StoryManager.say("ইয়ামিন", "চলো বন্ধু, আজ গ্রামে একটু ঘুরে আসি।", "Yeamin: Come on friend, let's explore the village.")

func _face_player(actor_name: String) -> void:
    if not actors.has(actor_name):
        return

    var actor: Node3D = actors[actor_name]
    var direction := player.global_position - actor.global_position
    direction.y = 0

    if direction.length() > 0.1:
        actor.look_at(
            actor.global_position + direction,
            Vector3.UP
        )

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    node.material_override = _material(color)
    add_child(node)
    var body := StaticBody3D.new()
    body.position = pos
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)
    return node

func _material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    return mat

func _house(pos: Vector3, label: String, color: Color) -> void:
    _box(label, pos+Vector3(0,1.3,0), Vector3(8,2.6,6), color)
    _box(label+" roof", pos+Vector3(0,2.9,0), Vector3(9,0.45,7), Color("#744c38"))

func _mosque(pos: Vector3) -> void:
    _box("Village mosque", pos+Vector3(0,1.8,0), Vector3(9,3.6,8), Color("#e2dfd2"))
    _cylinder("Mosque dome", pos+Vector3(0,3.9,0), 2.0, 1.3, Color("#4e9a83"))
    _cylinder("Minaret", pos+Vector3(4,3.1,-3), 0.55, 6.2, Color("#e9e4d8"))

func _school(pos: Vector3) -> void:
    _box("Jiol village school", pos+Vector3(0,1.5,0), Vector3(15,3,8), Color("#d6c9a6"))
    for i in range(4):
        _box("School window %d" % i, pos+Vector3(-5+i*3.3,1.8,4.08), Vector3(1.2,1.2,0.12), Color("#5e8991"))



func _npc(label: String, pos: Vector3, color: Color) -> Node3D:
    var root := Node3D.new()
    root.name = label
    root.position = pos
    add_child(root)

    var skin := _material(Color("#b98260"))
    var hair_mat := _material(Color("#211b18"))
    var shirt_mat := _material(color)
    var trouser_mat := _material(Color("#303b4b"))
    var shoe_mat := _material(Color("#242424"))
    var eye_mat := _material(Color("#ffffff"))
    var pupil_mat := _material(Color("#211b18"))

    # Body and shirt
    var torso := MeshInstance3D.new()
    torso.name = "Torso"
    var torso_mesh := CapsuleMesh.new()
    torso_mesh.radius = 0.27
    torso_mesh.height = 0.9
    torso.mesh = torso_mesh
    torso.position = Vector3(0, 1.02, 0)
    torso.material_override = shirt_mat
    root.add_child(torso)

    # Neck
    var neck := MeshInstance3D.new()
    var neck_mesh := CylinderMesh.new()
    neck_mesh.top_radius = 0.09
    neck_mesh.bottom_radius = 0.09
    neck_mesh.height = 0.18
    neck.mesh = neck_mesh
    neck.position = Vector3(0, 1.53, 0)
    neck.material_override = skin
    root.add_child(neck)

    # Head
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.22
    head_mesh.height = 0.48
    head.mesh = head_mesh
    head.position = Vector3(0, 1.76, 0)
    head.material_override = skin
    root.add_child(head)

    # Hair
    var hair := MeshInstance3D.new()
    var hair_mesh := SphereMesh.new()
    hair_mesh.radius = 0.225
    hair_mesh.height = 0.20
    hair.mesh = hair_mesh
    hair.position = Vector3(0, 1.94, 0.015)
    hair.material_override = hair_mat
    root.add_child(hair)

    # Eyes and pupils
    for side in [-1.0, 1.0]:
        var eye := MeshInstance3D.new()
        var eye_mesh := SphereMesh.new()
        eye_mesh.radius = 0.035
        eye_mesh.height = 0.045
        eye.mesh = eye_mesh
        eye.position = Vector3(side * 0.075, 1.79, -0.195)
        eye.material_override = eye_mat
        root.add_child(eye)

        var pupil := MeshInstance3D.new()
        var pupil_mesh := SphereMesh.new()
        pupil_mesh.radius = 0.018
        pupil_mesh.height = 0.025
        pupil.mesh = pupil_mesh
        pupil.position = Vector3(side * 0.075, 1.79, -0.225)
        pupil.material_override = pupil_mat
        root.add_child(pupil)

        # Ears
        var ear := MeshInstance3D.new()
        var ear_mesh := SphereMesh.new()
        ear_mesh.radius = 0.055
        ear_mesh.height = 0.09
        ear.mesh = ear_mesh
        ear.position = Vector3(side * 0.215, 1.74, 0)
        ear.material_override = skin
        root.add_child(ear)

    # Nose
    var nose := MeshInstance3D.new()
    var nose_mesh := SphereMesh.new()
    nose_mesh.radius = 0.045
    nose_mesh.height = 0.075
    nose.mesh = nose_mesh
    nose.position = Vector3(0, 1.72, -0.22)
    nose.material_override = skin
    root.add_child(nose)

    # Arms
    for side in [-1.0, 1.0]:
        var arm := MeshInstance3D.new()
        arm.name = "ArmLeft" if side < 0 else "ArmRight"
        var arm_mesh := CapsuleMesh.new()
        arm_mesh.radius = 0.085
        arm_mesh.height = 0.62
        arm.mesh = arm_mesh
        arm.position = Vector3(side * 0.32, 1.02, 0)
        arm.rotation.z = side * -0.10
        arm.material_override = shirt_mat
        root.add_child(arm)

        var hand := MeshInstance3D.new()
        var hand_mesh := SphereMesh.new()
        hand_mesh.radius = 0.09
        hand_mesh.height = 0.12
        hand.mesh = hand_mesh
        hand.position = Vector3(side * 0.34, 0.67, 0)
        hand.material_override = skin
        root.add_child(hand)

    # Legs and shoes
    for side in [-1.0, 1.0]:
        var leg := MeshInstance3D.new()
        leg.name = "LegLeft" if side < 0 else "LegRight"
        var leg_mesh := CapsuleMesh.new()
        leg_mesh.radius = 0.11
        leg_mesh.height = 0.70
        leg.mesh = leg_mesh
        leg.position = Vector3(side * 0.14, 0.34, 0)
        leg.material_override = trouser_mat
        root.add_child(leg)

        var shoe := MeshInstance3D.new()
        var shoe_mesh := BoxMesh.new()
        shoe_mesh.size = Vector3(0.20, 0.12, 0.32)
        shoe.mesh = shoe_mesh
        shoe.position = Vector3(side * 0.14, 0.07, -0.07)
        shoe.material_override = shoe_mat
        root.add_child(shoe)

    return root



func _cylinder(label: String, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    node.mesh = mesh
    node.position = pos
    node.material_override = _material(color)
    add_child(node)
    return node

func _sphere(label: String, pos: Vector3, radius: float, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    node.mesh = mesh
    node.position = pos
    node.material_override = _material(color)
    add_child(node)
    return node

func _tree(pos: Vector3) -> void:
    _cylinder("Tree trunk", pos+Vector3(0,1.2,0), 0.25, 2.4, Color("#725039"))
    _sphere("Tree canopy", pos+Vector3(0,3,0), 1.5, Color("#3e713d"))

var animation_clock: float = 0.0

func _process(delta: float) -> void:
    animation_clock += delta

    for actor in actors.values():
        if not is_instance_valid(actor):
            continue

        var distance_to_player: float = actor.global_position.distance_to(player.global_position)
        var is_walking: bool = false
        var patrol_points: Array = actor.get_meta("patrol_points", [])

        if distance_to_player < 3.0:
            var face_direction: Vector3 = player.global_position - actor.global_position
            face_direction.y = 0.0

            if face_direction.length() > 0.1:
                actor.look_at(actor.global_position + face_direction, Vector3.UP)

        elif patrol_points.size() >= 2:
            var wait_time: float = float(actor.get_meta("patrol_wait", 0.0))
            wait_time = maxf(0.0, wait_time - delta)
            actor.set_meta("patrol_wait", wait_time)

            if wait_time <= 0.0:
                var patrol_index: int = int(actor.get_meta("patrol_index", 0))
                var target: Vector3 = patrol_points[patrol_index]
                var direction: Vector3 = target - actor.global_position
                direction.y = 0.0

                if direction.length() > 0.25:
                    direction = direction.normalized()
                    actor.global_position += direction * 1.2 * delta
                    actor.look_at(actor.global_position + direction, Vector3.UP)
                    is_walking = true
                else:
                    patrol_index = 1 - patrol_index
                    actor.set_meta("patrol_index", patrol_index)
                    actor.set_meta("patrol_wait", 2.0)

        var phase: float = float(actor.get_instance_id() % 100) * 0.01
        var arm_left: Node3D = actor.get_node_or_null("ArmLeft") as Node3D
        var arm_right: Node3D = actor.get_node_or_null("ArmRight") as Node3D
        var leg_left: Node3D = actor.get_node_or_null("LegLeft") as Node3D
        var leg_right: Node3D = actor.get_node_or_null("LegRight") as Node3D
        var torso: Node3D = actor.get_node_or_null("Torso") as Node3D

        if is_walking:
            var swing: float = sin(animation_clock * 5.0 + phase)

            if arm_left:
                arm_left.rotation.z = swing * 0.35
            if arm_right:
                arm_right.rotation.z = -swing * 0.35
            if leg_left:
                leg_left.rotation.z = -swing * 0.30
            if leg_right:
                leg_right.rotation.z = swing * 0.30
        else:
            if arm_left:
                arm_left.rotation.z = -0.10
            if arm_right:
                arm_right.rotation.z = 0.10
            if leg_left:
                leg_left.rotation.z = 0.0
            if leg_right:
                leg_right.rotation.z = 0.0
        var activity: String = str(actor.get_meta("activity", ""))

        if not is_walking:
            if activity == "housework":
                if arm_left:
                    arm_left.rotation.z = sin(animation_clock * 2.5) * 0.30
                if arm_right:
                    arm_right.rotation.z = sin(animation_clock * 2.5 + 1.5) * 0.30

            elif activity == "rest":
                if arm_left:
                    arm_left.rotation.z = -0.18
                if arm_right:
                    arm_right.rotation.z = 0.18

            elif activity == "play":
                var play_motion: float = sin(animation_clock * 3.5)
                if arm_left:
                    arm_left.rotation.z = play_motion * 0.45
                if arm_right:
                    arm_right.rotation.z = -play_motion * 0.45

        if torso:
            var breathing: float = sin(animation_clock * 1.5 + phase) * 0.008
            torso.position.y = 1.02 + breathing
