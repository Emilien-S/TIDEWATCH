extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var status: Label = $HUD/Status

var traffic: Array[Dictionary] = []
var pedestrians: Array[Dictionary] = []
var mission_items: Array[Dictionary] = []
var parcels_collected := 0
var elapsed := 0.0
var inside_shop := false
var shop_entry := Vector3(-6.8, 0.0, -1.7)
var facade_materials: Array[StandardMaterial3D] = []
var _v_was_down := false
var _f_was_down := false
var _e_was_down := false

func _ready() -> void:
    _load_materials()
    _build_environment()
    _build_city()
    _build_shop_interior()
    _build_traffic()
    _build_pedestrians()
    _build_mission_items()
    _build_touch_hud()
    _update_status()

func _process(delta: float) -> void:
    elapsed += delta
    if Input.is_physical_key_pressed(KEY_V) and not _v_was_down:
        player.toggle_camera()
    _v_was_down = Input.is_physical_key_pressed(KEY_V)
    _animate_traffic(delta)
    _animate_pedestrians(delta)
    if Input.is_physical_key_pressed(KEY_F) and not _f_was_down:
        _interact_shop()
    _f_was_down = Input.is_physical_key_pressed(KEY_F)
    if Input.is_physical_key_pressed(KEY_E) and not _e_was_down:
        _collect_nearby_parcel()
    _e_was_down = Input.is_physical_key_pressed(KEY_E)

func _load_materials() -> void:
    for path in ["res://textures/facade_sable.svg", "res://textures/facade_terracotta.svg", "res://textures/facade_ivoire.svg"]:
        var tex := load(path) as Texture2D
        var mat := StandardMaterial3D.new()
        mat.albedo_texture = tex
        mat.roughness = 0.9
        mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
        facade_materials.append(mat)

func _build_environment() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.74, 0.81, 0.88)
    env.ambient_light_energy = 0.9
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-42, -28, 0)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    add_child(sun)

func _build_city() -> void:
    _textured_box("Terrain", Vector3(0, -0.35, 0), Vector3(48, 0.5, 100), Color("#74876a"), null, true)
    _textured_box("Road", Vector3(0, -0.02, 0), Vector3(9, 0.08, 100), Color.WHITE, load("res://textures/asphalt.svg"), false)
    _textured_box("SidewalkLeft", Vector3(-5.4, 0.08, 0), Vector3(1.8, 0.22, 100), Color.WHITE, load("res://textures/sidewalk_stone.svg"), false)
    _textured_box("SidewalkRight", Vector3(5.4, 0.08, 0), Vector3(1.8, 0.22, 100), Color.WHITE, load("res://textures/sidewalk_stone.svg"), false)
    for z in range(-46, 47, 7):
        _box("CentreMark", Vector3(0, 0.035, z), Vector3(0.13, 0.025, 3.0), Color("#e8dfc7"), false)
    var palette: Array[Color] = [Color("#d8ad83"), Color("#c88e70"), Color("#e0c49a"), Color("#bd8064"), Color("#d6a078"), Color("#d9b78e")]
    for i in range(9):
        var z := -38.0 + float(i) * 10.0
        _building(Vector3(-10.5, 0, z), palette[i % palette.size()], i, i % 2 == 0)
        _building(Vector3(10.5, 0, z - 3.0), palette[(i + 2) % palette.size()], i + 1, (i + 1) % 2 == 0)
    _box("CrossStreet", Vector3(11.0, -0.01, 14.0), Vector3(23.0, 0.08, 7.0), Color("#39434b"), false)
    for i in range(6):
        _box("Crosswalk", Vector3(-3.1 + i * 1.25, 0.045, 4.4), Vector3(0.68, 0.025, 1.2), Color("#eee8d7"), false)
    for z in range(-34, 39, 12):
        _lamp(Vector3(-5.5, 0, z))
        _lamp(Vector3(5.5, 0, z))
        _tree(Vector3(-7.0, 0, z + 4))
        _tree(Vector3(7.0, 0, z + 4))

func _building(pos: Vector3, color: Color, index: int, shop: bool) -> void:
    var width := 5.2 + float(index % 3) * 0.7
    var height := 5.8 + float(index % 2) * 1.1
    var depth := 7.4
    var mat := facade_materials[index % facade_materials.size()]
    _textured_box("Facade", pos + Vector3(0, height * 0.5, 0), Vector3(width, height, depth), Color.WHITE, null, true, mat)
    _box("RoofRim", pos + Vector3(0, height + 0.12, 0), Vector3(width + 0.3, 0.22, depth + 0.3), Color("#ead4b4"), false)
    _box("Plinth", pos + Vector3(0, 0.28, -depth * 0.5 - 0.08), Vector3(width, 0.48, 0.16), Color("#9b7259"), false)
    for floor in range(2):
        for col in range(2):
            var wx := -width * 0.25 + float(col) * width * 0.5
            var wy := 1.65 + float(floor) * 2.05
            _window(pos + Vector3(wx, wy, -depth * 0.5 - 0.08))
            if floor == 1:
                _balcony(pos + Vector3(wx, wy - 0.72, -depth * 0.5 - 0.35))
    if shop:
        _storefront(pos, width, depth, index)
    _box("ParapetFront", pos + Vector3(0, height + 0.38, -depth * 0.5), Vector3(width, 0.42, 0.18), Color("#d9c09d"), false)
    _box("RooftopVent", pos + Vector3(width * 0.25, height + 0.48, 0), Vector3(0.9, 0.7, 0.9), Color("#9d9788"), false)
    _box("ACUnit", pos + Vector3(-width * 0.32, 2.8, -depth * 0.5 - 0.24), Vector3(0.7, 0.5, 0.24), Color("#d8d8cf"), false)

func _window(pos: Vector3) -> void:
    _box("WindowFrame", pos, Vector3(1.08, 1.18, 0.14), Color("#e8d2ad"), false)
    _box("WindowGlass", pos + Vector3(0, 0, -0.085), Vector3(0.82, 0.9, 0.055), Color("#426b7c"), false)
    _box("WindowMullionV", pos + Vector3(0, 0, -0.125), Vector3(0.07, 0.9, 0.04), Color("#d7c09d"), false)
    _box("WindowSill", pos + Vector3(0, -0.66, -0.13), Vector3(1.2, 0.14, 0.3), Color("#ae795a"), false)
    _box("ShutterLeft", pos + Vector3(-0.56, 0, -0.11), Vector3(0.12, 1.15, 0.12), Color("#687d78"), false)
    _box("ShutterRight", pos + Vector3(0.56, 0, -0.11), Vector3(0.12, 1.15, 0.12), Color("#687d78"), false)

func _balcony(pos: Vector3) -> void:
    _box("BalconySlab", pos + Vector3(0, -0.48, -0.4), Vector3(1.75, 0.14, 1.0), Color("#d8c5a6"), false)
    _box("BalconyRailTop", pos + Vector3(0, -0.05, -0.88), Vector3(1.75, 0.07, 0.07), Color("#303b43"), false)
    for i in range(5):
        _box("BalconyBar", pos + Vector3(-0.7 + i * 0.35, -0.28, -0.88), Vector3(0.045, 0.38, 0.045), Color("#303b43"), false)

func _storefront(pos: Vector3, width: float, depth: float, index: int) -> void:
    var sign_colors := [Color("#284756"), Color("#8d3f35"), Color("#3d604d"), Color("#4c4a6b")]
    _box("ShopGlass", pos + Vector3(0, 1.08, -depth * 0.5 - 0.1), Vector3(width * 0.68, 1.72, 0.12), Color("#31515d"), false)
    _box("Awning", pos + Vector3(0, 2.12, -depth * 0.5 - 0.42), Vector3(width * 0.82, 0.22, 0.72), Color("#a94e3d"), false)
    _box("SignBoard", pos + Vector3(0, 2.55, -depth * 0.5 - 0.12), Vector3(width * 0.76, 0.42, 0.14), sign_colors[index % sign_colors.size()], false)
    _box("ShopDoor", pos + Vector3(width * 0.37, 0.98, -depth * 0.5 - 0.13), Vector3(0.68, 1.9, 0.14), Color("#59483d"), false)

func _lamp(pos: Vector3) -> void:
    _box("LampPole", pos + Vector3(0, 1.55, 0), Vector3(0.12, 3.1, 0.12), Color("#303940"), false)
    _box("LampArm", pos + Vector3(-0.34, 3.0, 0), Vector3(0.76, 0.1, 0.1), Color("#303940"), false)
    _box("LampHead", pos + Vector3(-0.7, 2.92, 0), Vector3(0.38, 0.16, 0.3), Color("#f2d89d"), false)

func _tree(pos: Vector3) -> void:
    _cylinder("TreeTrunk", pos + Vector3(0, 1.0, 0), 0.18, 2.0, Color("#6c4a35"))
    _sphere("TreeCanopy", pos + Vector3(0, 2.8, 0), 1.15, Color("#477b58"))

func _build_shop_interior() -> void:
    var origin := Vector3(30, 0, 30)
    _box("InteriorFloor", origin + Vector3(0, -0.12, 0), Vector3(12, 0.2, 12), Color("#b9a98c"), true)
    _box("InteriorBackWall", origin + Vector3(0, 2.0, -6), Vector3(12, 4, 0.25), Color("#d9c09c"), true)
    _box("InteriorLeftWall", origin + Vector3(-6, 2.0, 0), Vector3(0.25, 4, 12), Color("#d5b894"), true)
    _box("InteriorRightWall", origin + Vector3(6, 2.0, 0), Vector3(0.25, 4, 12), Color("#d5b894"), true)
    _box("InteriorCeiling", origin + Vector3(0, 4.1, 0), Vector3(12, 0.2, 12), Color("#eee3d1"), false)
    _box("Counter", origin + Vector3(0, 0.65, -2.0), Vector3(4.2, 1.1, 1.0), Color("#80563d"), true)
    _box("CounterTop", origin + Vector3(0, 1.25, -2.0), Vector3(4.4, 0.12, 1.1), Color("#d4b68c"), false)
    _box("ShelfA", origin + Vector3(-4.2, 1.4, -4.7), Vector3(2.4, 2.8, 0.45), Color("#80563d"), true)
    _box("ShelfB", origin + Vector3(4.2, 1.4, -4.7), Vector3(2.4, 2.8, 0.45), Color("#80563d"), true)
    for i in range(4):
        _box("ShelfProduct", origin + Vector3(-4.2, 0.55 + i * 0.52, -4.42), Vector3(1.7, 0.25, 0.16), [Color("#c65b45"), Color("#d6b34f"), Color("#6f9c82"), Color("#587d9e")][i], false)
    var light := OmniLight3D.new()
    light.position = origin + Vector3(0, 3.5, 0)
    light.light_energy = 1.2
    light.omni_range = 14
    add_child(light)
    var sign_label := Label3D.new()
    sign_label.text = "ÉPICERIE — PORT AZUR"
    sign_label.position = origin + Vector3(0, 2.7, -5.75)
    sign_label.font_size = 48
    sign_label.modulate = Color("#283b45")
    add_child(sign_label)
    var exit_label := Label3D.new()
    exit_label.text = "SORTIE  [F]"
    exit_label.position = origin + Vector3(0, 2.2, 5.65)
    exit_label.font_size = 36
    exit_label.modulate = Color("#263b49")
    add_child(exit_label)

func _interact_shop() -> void:
    if inside_shop:
        player.global_position = shop_entry + Vector3(0, 1.1, 2.5)
        inside_shop = false
        status.text = "PORT AZUR • EXTÉRIEUR • F : entrer dans l'épicerie"
    elif player.global_position.distance_to(shop_entry) < 5.0:
        player.global_position = Vector3(30, 1.1, 33.5)
        player.velocity = Vector3.ZERO
        inside_shop = true
        status.text = "ÉPICERIE • INTÉRIEUR • F : sortir"

func _build_mission_items() -> void:
    var positions := [Vector3(-5.4, 0.0, -12.0), Vector3(5.4, 0.0, 0.0), Vector3(-5.4, 0.0, 30.0)]
    var colors := [Color("#d9a441"), Color("#5e91a4"), Color("#a65d4c")]
    for i in range(positions.size()):
        var root := Node3D.new()
        root.name = "Parcel_%d" % (i + 1)
        root.position = positions[i]
        add_child(root)
        _box_child(root, "ParcelBox", Vector3(0, 0.42, 0), Vector3(0.72, 0.72, 0.72), colors[i])
        _box_child(root, "ParcelBand", Vector3(0, 0.42, -0.37), Vector3(0.13, 0.74, 0.025), Color("#f0e5c9"))
        var marker := Label3D.new()
        marker.text = "COLIS %d" % (i + 1)
        marker.position = Vector3(0, 1.15, 0)
        marker.font_size = 28
        marker.modulate = Color("#fff1c8")
        root.add_child(marker)
        mission_items.append({"node": root, "collected": false})

func _collect_nearby_parcel() -> void:
    if inside_shop:
        return
    for item in mission_items:
        if bool(item["collected"]):
            continue
        var parcel: Node3D = item["node"]
        if player.global_position.distance_to(parcel.global_position + Vector3(0, 0.5, 0)) <= 2.4:
            item["collected"] = true
            parcel.visible = false
            parcels_collected += 1
            _update_status()
            return
    _update_status("Approche-toi d'un colis pour le récupérer.")

func _update_status(message: String = "") -> void:
    if message != "":
        status.text = message
    elif parcels_collected == 3:
        status.text = "MISSION TERMINÉE • 3/3 COLIS • PORT AZUR"
    else:
        status.text = "MISSION : récupérer les colis • %d/3 | F : commerce | E : ramasser" % parcels_collected

func _build_traffic() -> void:
    _car(Vector3(-2.2, 0.0, -18), Color("#b94d3c"), 1)
    _car(Vector3(2.2, 0.0, 8), Color("#d8d0b9"), -1)

func _car(pos: Vector3, color: Color, direction: int) -> void:
    var root := Node3D.new()
    root.name = "TrafficCar"
    root.position = pos
    add_child(root)
    _box_child(root, "CarBody", Vector3(0, 0.62, 0), Vector3(1.75, 0.72, 3.2), color)
    _box_child(root, "Cabin", Vector3(0, 1.18, -0.12), Vector3(1.42, 0.72, 1.65), color.darkened(0.08))
    _box_child(root, "Windshield", Vector3(0, 1.2, -0.97), Vector3(1.18, 0.48, 0.04), Color("#547b89"))
    _box_child(root, "RearGlass", Vector3(0, 1.2, 0.72), Vector3(1.18, 0.48, 0.04), Color("#547b89"))
    for side in [-1.0, 1.0]:
        for z in [-1.05, 1.05]:
            _cylinder_child(root, "Wheel", Vector3(side * 0.91, 0.38, z), 0.34, 0.2, Color("#20252a"), Vector3(0, 0, 90))
    traffic.append({"node": root, "direction": direction})

func _build_pedestrians() -> void:
    var shirts := [Color("#d1a05f"), Color("#6f9a91"), Color("#b56d65"), Color("#627fa6")]
    for i in range(4):
        var root := Node3D.new()
        root.name = "Pedestrian"
        root.position = Vector3(-5.4 if i % 2 == 0 else 5.4, 0.0, -20.0 + i * 12.0)
        add_child(root)
        _capsule_child(root, "Body", Vector3(0, 0.92, 0), 0.24, 1.0, shirts[i])
        _sphere_child(root, "Head", Vector3(0, 1.72, 0), 0.18, Color("#c99872"))
        _box_child(root, "LegLeft", Vector3(-0.11, 0.32, 0), Vector3(0.13, 0.55, 0.16), Color("#303b4b"))
        _box_child(root, "LegRight", Vector3(0.11, 0.32, 0), Vector3(0.13, 0.55, 0.16), Color("#303b4b"))
        pedestrians.append({"node": root, "side": -1.0 if i % 2 == 0 else 1.0})

func _animate_traffic(delta: float) -> void:
    for item in traffic:
        var car: Node3D = item["node"]
        car.position.z += float(item["direction"]) * 3.0 * delta
        if car.position.z > 48:
            car.position.z = -48
        elif car.position.z < -48:
            car.position.z = 48

func _animate_pedestrians(delta: float) -> void:
    for item in pedestrians:
        var person: Node3D = item["node"]
        var side: float = item["side"]
        person.position.z += delta * (0.65 if side < 0 else -0.55)
        if person.position.z > 40:
            person.position.z = -40
        if person.position.z < -40:
            person.position.z = 40

func _textured_box(label: String, pos: Vector3, size: Vector3, tint: Color, texture: Texture2D, collision: bool, material_override: StandardMaterial3D = null) -> MeshInstance3D:
    var m := MeshInstance3D.new()
    m.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    m.mesh = mesh
    m.position = pos
    var mat := material_override
    if mat == null:
        mat = StandardMaterial3D.new()
        mat.albedo_color = tint
        mat.albedo_texture = texture
        mat.roughness = 0.9
    m.material_override = mat
    add_child(m)
    if collision:
        var body := StaticBody3D.new()
        body.name = label + "Collision"
        body.position = pos
        var shape_node := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        shape_node.shape = shape
        body.add_child(shape_node)
        add_child(body)
    return m

func _box(label: String, pos: Vector3, size: Vector3, color: Color, collision: bool) -> MeshInstance3D:
    return _textured_box(label, pos, size, color, null, collision)

func _box_child(parent: Node3D, label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var m := MeshInstance3D.new()
    m.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    m.mesh = mesh
    m.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.72
    m.material_override = mat
    parent.add_child(m)
    return m

func _cylinder(label: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
    var m := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    m.mesh = mesh
    m.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    m.material_override = mat
    add_child(m)

func _sphere(label: String, pos: Vector3, radius: float, color: Color) -> void:
    var m := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    m.mesh = mesh
    m.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    m.material_override = mat
    add_child(m)

func _cylinder_child(parent: Node3D, label: String, pos: Vector3, radius: float, height: float, color: Color, rotation_deg: Vector3) -> void:
    var m := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    m.mesh = mesh
    m.position = pos
    m.rotation_degrees = rotation_deg
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    m.material_override = mat
    parent.add_child(m)

func _sphere_child(parent: Node3D, label: String, pos: Vector3, radius: float, color: Color) -> void:
    var m := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    m.mesh = mesh
    m.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    m.material_override = mat
    parent.add_child(m)

func _capsule_child(parent: Node3D, label: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
    var m := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh.radial_segments = 12
    mesh.rings = 4
    m.mesh = mesh
    m.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    m.material_override = mat
    parent.add_child(m)

func _build_touch_hud() -> void:
    var controls := HBoxContainer.new()
    controls.anchor_left = 0.02
    controls.anchor_top = 0.78
    controls.anchor_right = 0.98
    controls.anchor_bottom = 0.98
    controls.alignment = BoxContainer.ALIGNMENT_CENTER
    controls.add_theme_constant_override("separation", 8)
    $HUD.add_child(controls)
    var left := _button("◀")
    var up := _button("▲")
    var down := _button("▼")
    var right := _button("▶")
    var turn_left := _button("L")
    var turn_right := _button("R")
    var view := _button("V")
    var interact := _button("F")
    var collect := _button("E")
    for button in [left, up, down, right, turn_left, turn_right, view, interact, collect]:
        controls.add_child(button)
    left.button_down.connect(func(): player.set_move_axis(Vector2(-1, 0)))
    left.button_up.connect(func(): player.set_move_axis(Vector2.ZERO))
    right.button_down.connect(func(): player.set_move_axis(Vector2(1, 0)))
    right.button_up.connect(func(): player.set_move_axis(Vector2.ZERO))
    up.button_down.connect(func(): player.set_move_axis(Vector2(0, -1)))
    up.button_up.connect(func(): player.set_move_axis(Vector2.ZERO))
    down.button_down.connect(func(): player.set_move_axis(Vector2(0, 1)))
    down.button_up.connect(func(): player.set_move_axis(Vector2.ZERO))
    turn_left.pressed.connect(func(): player.rotate_camera(-0.45))
    turn_right.pressed.connect(func(): player.rotate_camera(0.45))
    view.pressed.connect(player.toggle_camera)
    interact.pressed.connect(_interact_shop)
    collect.pressed.connect(_collect_nearby_parcel)

func _button(label: String) -> Button:
    var button := Button.new()
    button.text = label
    button.custom_minimum_size = Vector2(58, 54)
    button.add_theme_font_size_override("font_size", 22)
    return button
