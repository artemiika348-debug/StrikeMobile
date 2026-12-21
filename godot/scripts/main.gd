extends Node3D

const BOT_COUNT := 4
var player: CharacterBody3D
var camera: Camera3D
var bots: Array[Node3D] = []
var hp := 100
var ammo := 30
var reserve := 90
var started := false
var fire_timer := 0.0
var bot_attack_timer := 0.0
var look_touch := -1
var move_touch := -1
var move_origin := Vector2.ZERO
var move_vec := Vector2.ZERO
var look_last := Vector2.ZERO
var pitch := 0.0
var hud: Label
var menu_layer: Control
var fire_btn: Button
var reload_btn: Button
var jump_btn: Button
var joystick: Control

func _ready() -> void:
    _build_world()
    _build_player()
    _build_ui()
    _show_menu()

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.62, 0.69, 0.78)
    e.ambient_light_energy = 0.75
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    e.tonemap_exposure = 1.05
    e.tonemap_white = 5.0
    e.ssr_enabled = true
    e.ssr_max_steps = 32
    e.ssao_enabled = true
    e.ssao_radius = 1.5
    e.ssao_intensity = 1.3
    e.ssil_enabled = true
    e.ssil_radius = 3.0
    e.ssil_intensity = 0.55
    e.glow_enabled = true
    e.glow_intensity = 0.25
    e.fog_enabled = true
    e.fog_light_color = Color(0.54,0.62,0.72)
    e.fog_density = 0.006
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -30, 0)
    sun.light_energy = 1.65
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 55.0
    add_child(sun)
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.12,0.22,0.38)
    sky_mat.sky_horizon_color = Color(0.58,0.66,0.72)
    sky_mat.ground_bottom_color = Color(0.12,0.15,0.18)
    sky_mat.ground_horizon_color = Color(0.48,0.52,0.55)
    sky_mat.sun_angle_max = 18.0
    sky_mat.sun_curve = 0.12
    sky.material = sky_mat
    e.sky = sky
    _box(Vector3(0, -0.5, 0), Vector3(44, 1, 44), Color(0.19, 0.21, 0.22), 0.95)
    _floor_markings()
    _industrial_details()
    for x in [-22.0, 22.0]:
        _box(Vector3(x, 3, 0), Vector3(1, 6, 44), Color(0.29, 0.32, 0.34), 0.8)
        for z in range(-18,19,6):
            _box(Vector3(x * 0.94, 3.1, z), Vector3(0.15, 5.5, 0.12), Color(0.17,0.2,0.22),0.7)
    for z in [-22.0, 22.0]:
        _box(Vector3(0, 3, z), Vector3(44, 6, 1), Color(0.29, 0.32, 0.34), 0.8)
        for x in range(-18,19,6):
            _box(Vector3(x, 3.1, z * 0.94), Vector3(0.12, 5.5, 0.15), Color(0.17,0.2,0.22),0.7)
    # Industrial cover blocks and marked bomb sites.
    for p in [Vector3(-7,1,-5), Vector3(6,1,4), Vector3(0,1,10), Vector3(11,1,-9), Vector3(-12,1,9)]:
        _box(p, Vector3(3,2,3), Color(0.38,0.4,0.39), 0.78)
        _box(p + Vector3(0,1.08,0), Vector3(3.08,0.12,3.08), Color(0.22,0.25,0.27),0.55)
    _box(Vector3(-14,0.02,-14), Vector3(7,0.04,7), Color(0.12,0.28,0.2))
    _box(Vector3(14,0.02,14), Vector3(7,0.04,7), Color(0.28,0.2,0.12))
    _label_world("SITE A", Vector3(-14,0.1,-14), Color(0.25,1,0.55))
    _label_world("SITE B", Vector3(14,0.1,14), Color(1,0.7,0.25))

func _box(pos: Vector3, size: Vector3, color: Color, rough: float = 0.82) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = rough
    mat.metallic = 0.12
    mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    mesh.material_override = mat
    body.add_child(mesh)
    var col := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    col.shape = shape
    body.add_child(col)
    add_child(body)

func _floor_markings() -> void:
    for i in range(-18,19,3):
        _box(Vector3(i,0.012,0),Vector3(0.035,0.025,42),Color(0.25,0.27,0.28),0.95)
    for z in [-8.0,8.0]:
        _box(Vector3(0,0.025,z),Vector3(42,0.04,0.07),Color(0.78,0.63,0.25),0.9)
    for x in [-14.0,14.0]:
        _box(Vector3(x,0.04,0),Vector3(0.12,0.08,42),Color(0.75,0.62,0.27),0.85)

func _industrial_details() -> void:
    for z in [-15.0,-5.0,5.0,15.0]:
        _box(Vector3(-20,5.4,z),Vector3(0.5,0.25,5),Color(0.12,0.15,0.18),0.45)
        _box(Vector3(20,5.4,z),Vector3(0.5,0.25,5),Color(0.12,0.15,0.18),0.45)
    for p in [Vector3(-18,0.9,-12),Vector3(18,0.9,-12),Vector3(-18,0.9,12),Vector3(18,0.9,12)]:
        _box(p,Vector3(1.2,1.8,1.2),Color(0.26,0.3,0.31),0.65)
        _box(p+Vector3(0,0.96,0),Vector3(1.3,0.12,1.3),Color(0.72,0.54,0.22),0.45)

func _floor_markings() -> void:
    for i in range(-18,19,3):
        _box(Vector3(i,0.012,0),Vector3(0.035,0.025,42),Color(0.25,0.27,0.28),0.95)
    for z in [-8.0,8.0]:
        _box(Vector3(0,0.025,z),Vector3(42,0.04,0.07),Color(0.78,0.63,0.25),0.9)
    for x in [-14.0,14.0]:
        _box(Vector3(x,0.04,0),Vector3(0.12,0.08,42),Color(0.75,0.62,0.27),0.85
)

func _industrial_details() -> void:
    for z in [-15.0,-5.0,5.0,15.0]:
        _box(Vector3(-20,5.4,z),Vector3(0.5,0.25,5),Color(0.12,0.15,0.18),0.45)
        _box(Vector3(20,5.4,z),Vector3(0.5,0.25,5),Color(0.12,0.15,0.18),0.45)
    for p in [Vector3(-18,0.9,-12),Vector3(18,0.9,-12),Vector3(-18,0.9,12),Vector3(18,0.9,12)]:
        _box(p,Vector3(1.2,1.8,1.2),Color(0.26,0.3,0.31),0.65)
        _box(p+Vector3(0,0.96,0),Vector3(1.3,0.12,1.3),Color(0.72,0.54,0.22),0.45)

func _label_world(text_value: String, pos: Vector3, color: Color) -> void:
    var label := Label3D.new()
    label.text = text_value
    label.position = pos + Vector3(0,0.5,0)
    label.font_size = 42
    label.modulate = color
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.position = Vector3(0, 1.1, 15)
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.8
    collision.shape = capsule
    player.add_child(collision)
    camera = Camera3D.new()
    camera.position = Vector3(0, 0.55, 0)
    camera.current = true
    player.add_child(camera)
    add_child(player)

func _build_bots() -> void:
    for old in bots:
        old.queue_free()
    bots.clear()
    for i in BOT_COUNT:
        var bot := CharacterBody3D.new()
        bot.position = Vector3(-12 + i * 8, 1, -12 - (i % 2) * 5)
        var col := CollisionShape3D.new()
        var cap := CapsuleShape3D.new()
        cap.radius = 0.42
        cap.height = 1.8
        col.shape = cap
        bot.add_child(col)
        var mesh := MeshInstance3D.new()
        var torso := MeshInstance3D.new()
        var torso_mesh := BoxMesh.new()
        torso_mesh.size = Vector3(0.62,0.72,0.38)
        torso.mesh = torso_mesh
        torso.position.y = 0.05
        var armor := StandardMaterial3D.new()
        armor.albedo_color = Color(0.19,0.24,0.28)
        armor.roughness = 0.68
        torso.material_override = armor
        bot.add_child(torso)
        mesh.mesh = SphereMesh.new()
        mesh.scale = Vector3(0.28,0.28,0.28)
        mesh.position.y = 0.62
        var headmat := StandardMaterial3D.new()
        headmat.albedo_color = Color(0.68,0.48,0.35)
        headmat.roughness = 0.72
        mesh.material_override = headmat
        bot.add_child(mesh)
        var legs := MeshInstance3D.new()
        var legmesh := BoxMesh.new()
        legmesh.size = Vector3(0.5,0.7,0.3)
        legs.mesh = legmesh
        legs.position.y = -0.52
        var legmat := StandardMaterial3D.new()
        legmat.albedo_color = Color(0.11,0.14,0.17)
        legmat.roughness = 0.85
        legs.material_override = legmat
        bot.add_child(legs)
        var marker := Label3D.new()
        marker.text = "BOT"
        marker.position.y = 1.25
        marker.font_size = 24
        marker.modulate = Color(1,0.55,0.45)
        bot.add_child(marker)
        add_child(bot)
        bots.append(bot)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 5
    add_child(layer)
    menu_layer = Control.new()
    menu_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(menu_layer)
    var bg := ColorRect.new()
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.color = Color(0.025,0.035,0.05,0.96)
    menu_layer.add_child(bg)
    var title := Label.new()
    title.text = "STRIKE  /  MOBILE"
    title.position = Vector2(70,80)
    title.add_theme_font_size_override("font_size",54)
    title.add_theme_color_override("font_color",Color(0.4,0.85,1))
    menu_layer.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "TACTICAL FPS  •  ANDROID PROTOTYPE"
    subtitle.position = Vector2(75,150)
    subtitle.add_theme_font_size_override("font_size",20)
    subtitle.add_theme_color_override("font_color",Color(0.7,0.76,0.84))
    menu_layer.add_child(subtitle)
    var play := Button.new()
    play.text = "PLAY  /  START MATCH"
    play.position = Vector2(75,245)
    play.size = Vector2(310,75)
    play.add_theme_font_size_override("font_size",24)
    play.pressed.connect(_start_game)
    menu_layer.add_child(play)
    var info := Label.new()
    info.text = "WASD + mouse on PC\nTouch joystick + swipe + FIRE on mobile\nEliminate all bots to win the round."
    info.position = Vector2(75,350)
    info.add_theme_font_size_override("font_size",18)
    menu_layer.add_child(info)
    hud = Label.new()
    hud.position = Vector2(28,22)
    hud.add_theme_font_size_override("font_size",24)
    hud.add_theme_color_override("font_color",Color(0.85,0.95,1))
    layer.add_child(hud)
    joystick = Control.new()
    joystick.position = Vector2(30,420)
    joystick.size = Vector2(190,190)
    layer.add_child(joystick)
    joystick.draw.connect(_draw_joystick)
    fire_btn = _button(layer, "FIRE", Vector2(1080,520), Vector2(145,125))
    reload_btn = _button(layer, "RELOAD", Vector2(930,610), Vector2(120,65))
    jump_btn = _button(layer, "JUMP", Vector2(1080,665), Vector2(115,65))
    fire_btn.button_down.connect(_fire_start)
    fire_btn.button_up.connect(_fire_stop)
    reload_btn.pressed.connect(_reload)
    jump_btn.pressed.connect(_jump)
    for b in [fire_btn,reload_btn,jump_btn]:
        b.visible = false
    joystick.visible = false
    hud.visible = false

func _button(layer: CanvasLayer, text_value: String, pos: Vector2, sz: Vector2) -> Button:
    var b := Button.new()
    b.text = text_value
    b.position = pos
    b.size = sz
    b.add_theme_font_size_override("font_size",22)
    layer.add_child(b)
    return b

func _show_menu() -> void:
    menu_layer.visible = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _start_game() -> void:
    started = true
    hp = 100
    ammo = 30
    reserve = 90
    _build_bots()
    menu_layer.visible = false
    hud.visible = true
    joystick.visible = true
    fire_btn.visible = true
    reload_btn.visible = true
    jump_btn.visible = true
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _update_hud()

func _process(delta: float) -> void:
    if not started:
        return
    fire_timer -= delta
    bot_attack_timer -= delta
    _update_hud()
    if bots.is_empty():
        started = false
        _show_result("ROUND WON  •  ALL TARGETS ELIMINATED")
    if hp <= 0:
        started = false
        _show_result("ROUND LOST  •  PLAYER DOWN")
    for bot in bots:
        if not is_instance_valid(bot):
            continue
        var d := player.global_position - bot.global_position
        d.y = 0
        if d.length() > 2.2:
            bot.velocity = d.normalized() * 1.6
            bot.move_and_slide()
        elif bot_attack_timer <= 0.0:
            hp = max(0, hp - 10)
            bot_attack_timer = 0.8
        bot.look_at(Vector3(player.global_position.x,bot.global_position.y,player.global_position.z),Vector3.UP)

func _physics_process(delta: float) -> void:
    if not started:
        return
    var input_dir := Vector2.ZERO
    input_dir.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
    input_dir.y = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    input_dir += move_vec
    input_dir = input_dir.limit_length(1.0)
    var dir := (player.transform.basis * Vector3(input_dir.x,0,input_dir.y)).normalized()
    player.velocity.x = dir.x * 5.2
    player.velocity.z = dir.z * 5.2
    if not player.is_on_floor():
        player.velocity.y -= 20.0 * delta
    elif Input.is_action_just_pressed("jump"):
        player.velocity.y = 6.5
    player.move_and_slide()
    if Input.is_action_pressed("shoot") and fire_timer <= 0:
        _shoot()

func _unhandled_input(event: InputEvent) -> void:
    if not started:
        return
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative)
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < get_viewport().size.x * 0.42:
                move_touch = event.index
                move_origin = event.position
                move_vec = Vector2.ZERO
            else:
                look_touch = event.index
                look_last = event.position
        else:
            if event.index == move_touch:
                move_touch = -1
                move_vec = Vector2.ZERO
            if event.index == look_touch:
                look_touch = -1
    if event is InputEventScreenDrag:
        if event.index == move_touch:
            move_vec = ((event.position - move_origin) / 75.0).limit_length(1.0)
            joystick.queue_redraw()
        elif event.index == look_touch:
            _look(event.relative)

func _look(delta_pos: Vector2) -> void:
    player.rotate_y(-delta_pos.x * 0.003)
    pitch = clamp(pitch - delta_pos.y * 0.003, -1.25, 1.25)
    camera.rotation.x = pitch

func _fire_start() -> void:
    _shoot()
    fire_timer = 0.12

func _fire_stop() -> void:
    fire_timer = 0.0

func _shoot() -> void:
    if ammo <= 0:
        return
    ammo -= 1
    fire_timer = 0.12
    var from := camera.global_position
    var to := from + -camera.global_transform.basis.z * 80.0
    var query := PhysicsRayQueryParameters3D.create(from,to)
    query.exclude = [player.get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit:
        for bot in bots:
            if is_instance_valid(bot) and hit.collider == bot:
                bot.queue_free()
                bots.erase(bot)
                break

func _reload() -> void:
    var n := min(30 - ammo,reserve)
    ammo += n
    reserve -= n

func _jump() -> void:
    if player.is_on_floor():
        player.velocity.y = 6.5

func _update_hud() -> void:
    hud.text = "HP  %d     AMMO  %d / %d     ENEMIES  %d" % [hp,ammo,reserve,bots.size()]

func _show_result(message: String) -> void:
    menu_layer.visible = true
    var labels := menu_layer.find_children("*","Label",true,false)
    if labels.size() > 0:
        labels[0].text = "STRIKE MOBILE\n" + message
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _draw_joystick() -> void:
    joystick.draw_circle(Vector2(95,95),86,Color(0.15,0.2,0.26,0.45))
    joystick.draw_circle(Vector2(95,95) + move_vec * 50,38,Color(0.45,0.75,0.95,0.6))
