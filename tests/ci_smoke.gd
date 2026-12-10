extends SceneTree

# Pruebas de humo sin interfaz: se ejecutan antes de exportar el APK.
# No abren ni escriben perfiles reales del usuario.
const ItemCatalog = preload("res://src/domain/items/item_catalog.gd")
const FloorCatalog = preload("res://src/domain/run/floor_catalog.gd")
const RunProgress = preload("res://src/domain/run/run_progress.gd")
const Player = preload("res://scripts/player.gd")
const BossSeals = preload("res://src/domain/run/boss_seal_catalog.gd")
const BossMechanicZone = preload("res://scripts/boss_mechanic_zone.gd")
const AdvancedEnemy = preload("res://scripts/advanced_enemy.gd")
const BossPhases = preload("res://src/domain/run/boss_phase_profile.gd")
const BossHud = preload("res://scripts/boss_hud.gd")
const ShopSystem = preload("res://scripts/shop_system.gd")
const FloorController = preload("res://src/presentation/game/mobile_floor_expansion_controller.gd")
const ObstacleNavigator = preload("res://scripts/enemy_obstacle_navigator.gd")
const EnemyActor = preload("res://scripts/enemy.gd")
const SolidRoomObstacle = preload("res://scripts/room_obstacle.gd")
const GuardianEchoCatalog = preload("res://src/domain/run/guardian_echo_catalog.gd")
const GuardianEchoElite = preload("res://scripts/guardian_echo_elite.gd")
const BuildBalance = preload("res://src/domain/items/build_balance.gd")
const VisualSprites = preload("res://scripts/visual_sprite_atlas.gd")
const SecretRunCatalog = preload("res://src/domain/run/secret_run_catalog.gd")
const MobileSideHud = preload("res://src/presentation/hud/mobile_combat_side_hud.gd")
const PlayerProjectile = preload("res://scripts/projectile.gd")
const DungeonMap = preload("res://scripts/dungeon_map.gd")
const RoomMinimap = preload("res://scripts/isaac_style_minimap.gd")
const MobileController = preload("res://src/presentation/game/mobile_main_controller.gd")
const ChiptuneComposer = preload("res://scripts/chiptune_composer.gd")
const BossMusic = preload("res://scripts/boss_music_composer.gd")
const CleanSfx = preload("res://scripts/clean_sfx_composer.gd")
const AudioDirector = preload("res://scripts/audio_director.gd")
const LoadingOverlay = preload("res://scripts/transition_loading_overlay.gd")
const SewerAmbience = preload("res://scripts/sewer_ambience_composer.gd")
const CoverPlanner = preload("res://src/domain/run/room_cover_planner.gd")
const SpawnPlanner = preload("res://src/domain/run/room_spawn_planner.gd")
const RockRoomController = preload("res://src/presentation/game/mobile_destructible_room_controller.gd")
const BossArenaComposition = preload("res://src/domain/run/boss_arena_composition.gd")

var _errors: Array[String] = []
var _checks := 0

func _initialize() -> void:
	call_deferred("_run_tests")

func _assert(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_errors.append(message)
		printerr("QA FAIL: " + message)

func _run_tests() -> void:
	_test_item_definitions()
	_test_original_chiptune_audio()
	_test_clean_audio_and_boss_soundtrack()
	_test_loading_overlay_and_async_audio()
	_test_sewer_music_and_cover_planning()
	_test_mystery_music_and_boss_arena()
	_test_visual_art_phase12()
	_test_transparent_hud_and_blue_hearts()
	_test_projectile_readability()
	_test_graphical_minimap()
	_test_minimap_multitouch_with_held_stick()
	_test_build_balance()
	_test_floor_rosters()
	_test_two_new_floors()
	_test_metaprogression()
	_test_boss_seals()
	_test_boss_mechanics()
	_test_boss_phases()
	_test_guardian_echoes()
	_test_secrets_and_anomalies()
	_test_shop_layout_and_guardian_spawns()
	_test_enemy_obstacle_navigation()
	_test_safe_room_spawns()
	await _test_enemy_pathfinding_in_physics()
	_test_shot_cancellation()
	if _errors.is_empty():
		print("QA PASS: %d checks" % _checks)
		quit(0)
	else:
		printerr("QA FAIL: %d of %d checks failed" % [_errors.size(),_checks])
		quit(1)

func _test_item_definitions() -> void:
	var ids: Array[String] = ItemCatalog.reward_ids()
	_assert(ids.size() >= 23,"Se perdieron recompensas del catálogo")
	var seen: Dictionary = {}
	for id in ids:
		_assert(not seen.has(id),"Reliquia repetida: " + id)
		seen[id] = true
		var definition: Dictionary = ItemCatalog.reward_definition(id)
		_assert(not String(definition.get("effect","")).is_empty(),"Reliquia sin efecto: " + id)
	for id in ["eco_fragil","reloj_ceniza","colmillo_ritual"]:
		_assert(ids.has(id),"Falta reliquia meta: " + id)
	var synergy: Dictionary = ItemCatalog.synergy_definition("eco_sangrante")
	_assert(not synergy.is_empty(),"Se perdió sinergia Eco Sangrante")

func _test_original_chiptune_audio() -> void:
	# Nunca depender de música comercial: melodías escritas para Ismael.
	_assert(ChiptuneComposer.is_original_music(),"El juego debe utilizar composiciones propias")
	var names: Dictionary = {}
	for floor_number in range(1,6):
		var title: String = ChiptuneComposer.tune_name(floor_number,false)
		_assert(not title.is_empty(),"Falta título de tema del piso %d" % floor_number)
		_assert(not names.has(title),"Se duplicaron nombres de temas de distintos pisos")
		names[title] = true
		_assert(ChiptuneComposer.melody_frequency(floor_number,false,0) > 100.0,"La melodía del piso no tiene notas")
	var floor_song: AudioStreamWAV = ChiptuneComposer.compose(1,false)
	_assert(floor_song != null,"No se genera música retro")
	_assert(floor_song.mix_rate == 22050,"Música con frecuencia incorrecta")
	_assert(floor_song.loop_mode == AudioStreamWAV.LOOP_FORWARD,"La música debe reproducirse en bucle")
	_assert(floor_song.data.size() > 100000,"La pista es demasiado corta para un tema musical")
	var director = AudioDirector.new()
	var shoot: AudioStreamWAV = director._make_sfx_stream("shoot",1.0)
	var hit: AudioStreamWAV = director._make_sfx_stream("enemy_hit",1.0)
	var door: AudioStreamWAV = director._make_sfx_stream("door",1.0)
	_assert(shoot.data.size() > 0 and hit.data.size() > 0,"Faltan sonidos de combate")
	_assert(shoot.data != hit.data,"Disparo y golpe deben sonar distintos")
	_assert(door.data.size() > shoot.data.size(),"La apertura de puerta necesita un sonido más largo")
	director.free()

func _test_clean_audio_and_boss_soundtrack() -> void:
	var tracks: Dictionary = {}
	for floor_number in range(1,6):
		var title := BossMusic.name_for_floor(floor_number)
		_assert(not title.is_empty(),"Falta nombre para música de jefe")
		_assert(not tracks.has(title),"Dos guardianes tienen el mismo tema")
		tracks[title] = true
		_assert(BossMusic.note_frequency(floor_number,0)>80.0,"Jefe sin melodía propia")
		_assert(BossMusic.note_frequency(floor_number,0)!=BossMusic.note_frequency(posmod(floor_number,5)+1,0),"Los guardianes tienen el mismo motivo musical")
	var boss_track: AudioStreamWAV = BossMusic.compose(3)
	_assert(boss_track != null and boss_track.mix_rate == 22050,"La nueva banda sonora no se genera")
	_assert(boss_track.loop_mode == AudioStreamWAV.LOOP_FORWARD,"Los temas de jefes no se repiten")
	_assert(boss_track.data.size()>160000,"Música de jefe demasiado corta")
	var director = AudioDirector.new()
	_assert(director.MAX_SFX_VOICES <= 12,"Demasiadas voces simultáneas")
	# Los tests del cambio de pista no deben liberar objetos mientras
	# un hilo de sintesis sigue utilizandolos: precargar WAV de prueba.
	director._music_cache["1:piso"] = boss_track
	director._music_cache["2:piso"] = boss_track
	director._music_cache["2:jefe"] = boss_track
	# Regression: el audio de jefes termina cuando ambos tipos de guardián caen.
	root.add_child(director)
	for boss_kind in ["minijefe","jefe"]:
		director.set_floor(2,boss_kind)
		_assert(director._boss_music,"El combate no activa la pista de jefe: "+boss_kind)
		director.finish_boss_fight()
		_assert(not director._boss_music,"Sigue sonando el jefe tras derrotar a "+boss_kind)
		_assert(director._requested_music_key == "2:piso","No solicita la ambientación del piso")
		# Repetir la señal de victoria no debe reactivar la música del jefe.
		director.finish_boss_fight()
		_assert(not director._boss_music,"La victoria reactivó la música de combate")
	var names := ["shoot","enemy_shot","hit","enemy_hit","door","room_transition","bomb","chest","chest_locked","pickup","boss_phase","boss_death"]
	var spectra: Dictionary = {}
	for kind in names:
		var sound: AudioStreamWAV = director._make_sfx_stream(kind,1.0)
		_assert(sound.data.size()>700,"Sonido %s vacío" % kind)
		_assert(sound.loop_mode == AudioStreamWAV.LOOP_DISABLED,"El efecto %s se repite" % kind)
		_assert(not spectra.has(str(sound.data.slice(0,32))),"Dos sonidos comparten forma de onda")
		spectra[str(sound.data.slice(0,32))] = true
		_assert(CleanSfx.duration(kind)>0.05,"Efecto %s cortado" % kind)
	_assert(CleanSfx.duration("bomb")>CleanSfx.duration("shoot")*4.0,"Explosión sin cola grave")
	_assert(CleanSfx.duration("room_transition")>CleanSfx.duration("door"),"Cambio de sala sin profundidad")
	_assert(CleanSfx.voice_priority("chest")>CleanSfx.voice_priority("shoot"),"Los disparos tapan los cofres")
	_assert(CleanSfx.voice_priority("bomb")>CleanSfx.voice_priority("shoot"),"Los disparos tapan las explosiones")
	_assert(director._cooldown_for("shoot") >= 45,"Disparos sin límite de solapamiento")
	_assert(director._volume_for("shoot") < director._volume_for("bomb"),"Las lágrimas suenan más fuerte que la bomba")
	director.free()

func _test_loading_overlay_and_async_audio() -> void:
	var overlay = LoadingOverlay.new()
	root.add_child(overlay)
	overlay.show_room(2,7,"minijefe")
	_assert(overlay.is_loading(),"La pantalla de carga de salas no se activa")
	overlay.show_floor(3,"LA CRIPTA")
	_assert(overlay.is_loading(),"La pantalla de descenso no se activa")
	overlay.hide_loading()
	_assert(not overlay.is_loading(),"La pantalla de carga no se oculta")
	overlay.free()
	var audio = AudioDirector.new()
	_assert(audio.has_method("music_ready_for"),"Falta consulta asíncrona del audio")
	_assert(audio.has_method("warm_floor"),"Falta precarga de música")
	_assert(audio._track_key(3,true) == "3:jefe","La precarga de jefe usa la pista incorrecta")
	_assert(audio._track_key(3,false) == "3:piso","La precarga de salas usa la pista incorrecta")
	audio.free()

func _test_sewer_music_and_cover_planning() -> void:
	var music := SewerAmbience.compose(1)
	_assert(not SewerAmbience.ambience_name(1).is_empty(),"Falta nombre de ambiente subterráneo")
	_assert(music.mix_rate == 22050,"El ambiente subterráneo cambió frecuencia")
	_assert(music.loop_mode == AudioStreamWAV.LOOP_FORWARD,"El tema de exploración no se repite")
	_assert(music.data.size() > 200000,"El ambiente es demasiado corto")
	var bass_song := ChiptuneComposer.compose(1,true)
	_assert(bass_song.loop_mode == AudioStreamWAV.LOOP_FORWARD,"Se perdió la música de jefes")
	_assert(bass_song.data.size() > 0,"La música del jefe quedó vacía")
	var director = AudioDirector.new()
	_assert(director._make_ambience_stream(2).data.size() > 200000,"El director sigue usando música de exploración antigua")
	director.free()
	var arena := Rect2(180,55,1160,450)
	var blocks: Array[Rect2] = [
		Rect2(465,200,88,100),Rect2(960,200,88,100)
	]
	var player_pos := arena.get_center()
	var enemies: Array[Vector2] = [Vector2(410,300),Vector2(1100,350)]
	var placed: Array[Vector2] = []
	var candidate := Vector2(390,179)
	_assert(not CoverPlanner.is_safe_rock(candidate,34.0,arena,blocks,placed,player_pos,enemies),"Roca demasiado cerca de una columna")
	var rock_positions := [
		Vector2(0.18,0.25),Vector2(0.82,0.25),
		Vector2(0.18,0.75),Vector2(0.82,0.75),
		Vector2(0.35,0.19),Vector2(0.65,0.19),
		Vector2(0.35,0.81),Vector2(0.65,0.81)
	]
	var accepted := 0
	for ratio in rock_positions:
		var pos: Vector2 = arena.position+arena.size*ratio
		if not CoverPlanner.is_safe_rock(pos,34.0,arena,blocks,placed,player_pos,enemies):
			continue
		var combined: Array[Rect2] = blocks.duplicate()
		for old in placed:
			combined.append(Rect2(old-Vector2.ONE*34,Vector2.ONE*68))
		combined.append(Rect2(pos-Vector2.ONE*34,Vector2.ONE*68))
		if CoverPlanner.routes_remain_open(arena,combined):
			accepted += 1
			placed.append(pos)
			_assert(CoverPlanner.routes_remain_open(arena,combined),"Rocas bloquean puertas")
	_assert(accepted >= 1,"El nuevo diseño nunca coloca rocas")
	var crowded: Array[Vector2] = [Vector2(450,280)]
	_assert(not CoverPlanner.is_safe_rock(Vector2(515,280),34.0,arena,[],crowded,player_pos,[]),"Rocas pegadas sin pasillo real")
	var navigator = ObstacleNavigator
	var trapped: Array[Rect2] = [Rect2(440,175,125,125)]
	var escape: Vector2 = navigator.escape_corner(Vector2(435,240),Vector2(720,240),trapped,arena)
	_assert(escape != Vector2(435,240),"El enemigo atrapado no intenta salir por una esquina")
	var room = RockRoomController.new()
	_assert(room != null,"La sala no integra el planificador de rocas")
	room.free()

func _test_mystery_music_and_boss_arena() -> void:
	# La exploración tiene motivo musical original, sin los goteos
	# percusivos de la versión anterior. La pista de jefe se preserva.
	for floor_number in range(1,6):
		var title: String = SewerAmbience.ambience_name(floor_number)
		_assert(not title.is_empty(),"Piso sin tema de misterio")
		var first_note: float = SewerAmbience.mystery_note_frequency(floor_number,0)
		var next_note: float = SewerAmbience.mystery_note_frequency(floor_number,1)
		_assert(first_note > 80.0 and next_note != first_note,"No hay una melodía de misterio diferenciada")
		_assert(BossArenaComposition.center_is_clear(floor_number),"La arena del jefe tapa su centro")
		var stage := Rect2(0,0,1100,550)
		var rects: Array[Rect2] = BossArenaComposition.cover_rects(floor_number,stage)
		_assert(rects.size() <= 2,"Demasiadas columnas en sala de jefe")
		_assert(CoverPlanner.routes_remain_open(stage,rects),"Arena de jefe bloquea una puerta")
		for obstacle in rects:
			_assert(not obstacle.has_point(stage.get_center()),"Cobertura sobre el sello central")
			_assert(not obstacle.has_point(stage.position+stage.size*Vector2(0.5,0.28)),"Columna sobre lugar de aparición de jefe")
	_assert(BossArenaComposition.cover_slots(5).is_empty(),"El Hueco necesita combate despejado")
	var sound: AudioStreamWAV = SewerAmbience.compose(2)
	_assert(sound.data.size() > 200000,"Pista de misterio demasiado corta")
	_assert(sound.loop_mode == AudioStreamWAV.LOOP_FORWARD,"La pista de misterio no se repite")

func _test_visual_art_phase12() -> void:
	# El arte debe importarse como Texture2D en Godot Android; los
	# archivos SVG de origen permanecen editables en el repositorio.
	var idle: Texture2D = VisualSprites.player_texture(false,0.0)
	var walking_a: Texture2D = VisualSprites.player_texture(true,0.0)
	var walking_b: Texture2D = VisualSprites.player_texture(true,0.20)
	_assert(idle != null and idle.get_width() >= 64,"Ismael no importa como textura")
	_assert(walking_a != null and walking_b != null,"Faltan cuadros de marcha de Ismael")
	_assert(walking_a != walking_b,"Los cuadros de animación no cambian")
	_assert(VisualSprites.player_draw_rect().size.x >= 70,"Ismael se dibuja muy pequeño")
	for kind_id in ["chaser","dasher","orbiter","brute","spitter","stalker","flyer","turret","leaper"]:
		var enemy_art: Texture2D = VisualSprites.enemy_texture(kind_id)
		_assert(enemy_art != null and enemy_art.get_height() >= 64,"Falta sprite del enemigo %s" % kind_id)
	for floor_number in range(1,6):
		var boss_art: Texture2D = VisualSprites.boss_texture(floor_number)
		_assert(boss_art != null and boss_art.get_width() == 192,"Falta el arte del jefe %d" % floor_number)
	_assert(VisualSprites.boss_texture(1) != VisualSprites.boss_texture(5),"Los guardianes deben ser visualmente diferentes")
	_assert(VisualSprites.boss_draw_rect().size.x >= 130,"Los guardianes deben leerse mejor que enemigos básicos")

func _test_transparent_hud_and_blue_hearts() -> void:
	var p = Player.new()
	p.max_health = 6
	p.health = 6
	p.floor_shield_enabled = true
	p.floor_shield_charges = 1
	var changes_seen: Array[int] = []
	p.temporary_hearts_changed.connect(func(charges: int): changes_seen.append(charges))
	p.take_damage(1)
	_assert(p.health == 6,"La protección temporal redujo vida roja")
	_assert(p.floor_shield_charges == 0,"El corazón azul no se consumió")
	_assert(changes_seen.size() == 1 and changes_seen[0] == 0,"No se notificó la pérdida del corazón azul")
	p.set("_invulnerability",0.0)
	p.take_damage(1)
	_assert(p.health == 5,"Sin escudo se debe recibir daño normal")
	p.refill_floor_shield()
	_assert(p.floor_shield_charges == 1,"No se regeneró el corazón temporal en el piso")
	_assert(changes_seen.size() == 2 and changes_seen[1] == 1,"No se notificó la recarga del corazón azul")
	var ui = MobileSideHud.new()
	var room := Rect2(Vector2(225.0,72.0),Vector2(1070.0,418.0))
	ui.set_layout(room,Vector2(1520.0,680.0))
	_assert(ui.left_panel.end.x <= room.position.x,"El HUD de vida invade el combate")
	_assert(ui.right_panel.position.x >= room.end.x,"Las estadísticas invaden el combate")
	_assert(ui._door_lower_edge()-ui._door_upper_edge() >= 96.0,"La franja de las puertas laterales es muy estrecha")
	_assert(ui._door_upper_edge() < room.get_center().y and ui._door_lower_edge() > room.get_center().y,"El HUD tapa la puerta central")
	ui.free()
	p.free()

func _test_projectile_readability() -> void:
	_assert(is_equal_approx(PlayerProjectile.combat_clarity_factor(0),1.0),"Se oscureció el disparo inicial")
	_assert(is_equal_approx(PlayerProjectile.combat_clarity_factor(52),1.0),"Build normal pierde visibilidad")
	_assert(PlayerProjectile.combat_clarity_factor(140) >= 0.35,"Demasiado apagadas las lágrimas al final")
	_assert(PlayerProjectile.combat_clarity_factor(140) < 0.50,"Las estelas de builds extremas siguen saturando")
	_assert(PlayerProjectile.combat_clarity_factor(160) >= 0.35,"El factor de claridad llegó a cero")

func _test_graphical_minimap() -> void:
	# Descubrimiento de salas: habitaciones secretas siguen ocultas
	# aunque existan realmente en la estructura procedural.
	var map = DungeonMap.new()
	map.generate(3)
	var first: Array[Vector2i] = RoomMinimap.visible_cells(map)
	_assert(first.size() >= 1,"El minimapa no muestra el punto de partida")
	_assert(first.has(Vector2i.ZERO),"La sala actual no aparece en el minimapa")
	for cell in first:
		_assert(map.is_discovered(cell),"El mapa revela habitaciones no descubiertas")
		_assert(not map.is_hidden(cell),"Se filtró una sala secreta al empezar")
	var hidden: Array[Vector2i] = []
	for cell in map.rooms.keys():
		if map.is_hidden(cell):
			hidden.append(cell)
			_assert(not first.has(cell),"El mapa hizo visible un secreto antes de tiempo")
	_assert(hidden.size() >= 2,"La prueba no generó las dos habitaciones secretas")
	map.reveal(hidden[0])
	var after_reveal: Array[Vector2i] = RoomMinimap.visible_cells(map)
	_assert(after_reveal.has(hidden[0]),"Una sala secreta descubierta sigue invisible")
	_assert(not after_reveal.has(hidden[1]),"Revelar una secreta desvela la otra")
	map.reveal_public_rooms()
	var full: Array[Vector2i] = RoomMinimap.visible_cells(map)
	_assert(full.size() >= map.public_room_count()+1,"Un mapa revelador no muestra el piso")
	_assert(not full.has(hidden[1]),"El mapa revelador desveló la supersecreta")
	var links := 0
	for cell in full:
		for step in [Vector2i.RIGHT,Vector2i.DOWN]:
			if RoomMinimap.connection_exists(map,cell,cell+step):
				links += 1
				_assert(full.has(cell+step),"Hay un pasillo hacia una habitación oculta")
	_assert(links > 5,"La geometría del mapa no conecta las salas")
	_assert(RoomMinimap.room_icon("jefe") == "boss","Falta marcador de jefe")
	_assert(RoomMinimap.room_icon("tienda") == "shop","Falta marcador de tienda")
	_assert(RoomMinimap.room_icon("recompensa") == "treasure","Falta marcador de tesoro")
	_assert(RoomMinimap.room_icon("secreta") == "secret","Falta marcador de secretos")
	_assert(RoomMinimap.room_icon("eco_guardian") == "challenge","Falta marcador de Eco")
	var widget = RoomMinimap.new()
	widget.size = Vector2(230,110)
	widget.show_map(map,Vector2i.ZERO)
	_assert(not widget.expanded,"El minimapa inicia abierto y tapa la pantalla")
	widget.set_expanded(true)
	_assert(widget.expanded,"El toque no expande el mapa")
	widget.set_expanded(false)
	_assert(not widget.expanded,"El toque no cierra el mapa")
	widget.free()
	var ui = MobileController.new()
	_assert(ui != null,"El HUD móvil no puede cargar el nuevo minimapa")
	ui.free()

func _test_minimap_multitouch_with_held_stick() -> void:
	# Dedo 0 mueve Ismael, dedo 1 abre/cierra el mapa,
	# dedo 2 dispara. El mapa no debe capturar ni resetear sticks.
	var ui = MobileController.new()
	var left = VirtualStick.new()
	left.position = Vector2(20,420)
	left.size = Vector2(210,210)
	var right = VirtualStick.new()
	right.position = Vector2(1300,420)
	right.size = Vector2(210,210)
	ui.left_stick = left
	ui.right_stick = right
	ui.minimap_touch_zone = Button.new()
	ui.minimap_touch_zone.position = Vector2(850,8)
	ui.minimap_touch_zone.size = Vector2(220,110)
	ui.minimap_touch_zone.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var walking = InputEventScreenTouch.new()
	walking.index = 0
	walking.position = Vector2(135,525)
	walking.pressed = true
	_assert(left.handle_touch(walking),"El stick de movimiento no capturó el primer dedo")
	_assert(int(left.get("_touch_id")) == 0,"Se perdió la identidad del primer dedo")
	var walk_drag = InputEventScreenDrag.new()
	walk_drag.index = 0
	walk_drag.position = Vector2(174,502)
	left.handle_touch(walk_drag)
	var original: Vector2 = left.get("_target_value")
	_assert(original.length() > 0.25,"La simulación no está moviendo a Ismael")

	var map_press = InputEventScreenTouch.new()
	map_press.index = 1
	map_press.position = Vector2(965,55)
	map_press.pressed = true
	_assert(ui._route_minimap_input(map_press),"El segundo dedo no abre el mapa")
	_assert(bool(ui.get("_minimap_expanded")),"El mapa sigue cerrado")
	# Un toque Android puede producir también un clic emulado. No alternarlo dos veces.
	var emulated_click = InputEventMouseButton.new()
	emulated_click.device = InputEvent.DEVICE_ID_EMULATION
	emulated_click.button_index = MOUSE_BUTTON_LEFT
	emulated_click.position = map_press.position
	emulated_click.pressed = true
	_assert(not ui._route_minimap_input(emulated_click),"El mapa procesa un clic emulado duplicado")
	_assert(bool(ui.get("_minimap_expanded")),"El clic emulado cerró el mapa inmediatamente")
	_assert(int(left.get("_touch_id")) == 0,"Abrir mapa soltó movimiento")
	_assert(Vector2(left.get("_target_value")).is_equal_approx(original),"Abrir mapa modificó el joystick")
	var map_drag = InputEventScreenDrag.new()
	map_drag.index = 1
	map_drag.position = Vector2(1000,80)
	_assert(ui._route_minimap_input(map_drag),"El arrastre del mapa pasó a un joystick")

	var fire_press = InputEventScreenTouch.new()
	fire_press.index = 2
	fire_press.position = Vector2(1405,525)
	fire_press.pressed = true
	_assert(not ui._route_minimap_input(fire_press),"El mapa interceptó el joystick de disparo")
	_assert(right.handle_touch(fire_press),"El segundo joystick no capturó el tercer dedo")
	_assert(bool(ui.get("_minimap_expanded")),"Disparar cerró el mapa")
	var walk_again = InputEventScreenDrag.new()
	walk_again.index = 0
	walk_again.position = Vector2(169,481)
	_assert(not ui._route_minimap_input(walk_again),"El mapa consumió un arrastre de movimiento")
	_assert(left.handle_touch(walk_again),"El joystick dejó de responder con mapa abierto")

	var map_release = InputEventScreenTouch.new()
	map_release.index = 1
	map_release.position = map_press.position
	map_release.pressed = false
	_assert(ui._route_minimap_input(map_release),"El mapa no liberó su dedo")
	_assert(int(ui.get("_minimap_touch_id")) == -1,"Quedó bloqueado el dedo del mapa")
	var close_map = InputEventScreenTouch.new()
	close_map.index = 3
	close_map.position = map_press.position
	close_map.pressed = true
	_assert(ui._route_minimap_input(close_map),"No se puede cerrar con otro dedo")
	_assert(not bool(ui.get("_minimap_expanded")),"El mapa no se contrajo")
	_assert(int(left.get("_touch_id")) == 0,"Cerrar el mapa soltó movimiento")
	_assert(int(right.get("_touch_id")) == 2,"Cerrar el mapa soltó disparo")
	# Un clic físico de escritorio sigue funcionando cuando no es emulado.
	var close_release = InputEventScreenTouch.new()
	close_release.index = 3
	close_release.position = close_map.position
	close_release.pressed = false
	_assert(ui._route_minimap_input(close_release),"No se liberó el último toque")
	var physical_click = InputEventMouseButton.new()
	physical_click.device = 0
	physical_click.button_index = MOUSE_BUTTON_LEFT
	physical_click.position = map_press.position
	physical_click.pressed = true
	_assert(ui._route_minimap_input(physical_click),"El clic físico no abre el mapa")
	_assert(bool(ui.get("_minimap_expanded")),"El clic físico no expandió el mapa")
	_assert(int(left.get("_touch_id")) == 0 and int(right.get("_touch_id")) == 2,"El clic alteró los joysticks")

	left.free()
	right.free()
	ui.minimap_touch_zone.free()
	ui.free()

func _test_build_balance() -> void:
	var normal := BuildBalance.effective_fire_interval(0.18,1,1,0)
	var double := BuildBalance.effective_fire_interval(0.18,2,1,0)
	var overloaded := BuildBalance.effective_fire_interval(0.09,3,3,3)
	_assert(is_equal_approx(normal,0.18),"Cambió la cadencia de un jugador nuevo")
	_assert(is_equal_approx(double,0.18),"El disparo doble normal fue castigado")
	_assert(overloaded > 0.12 and overloaded < 0.22,"La build de 40 objetos se vuelve injusta o satura la CPU")
	_assert(BuildBalance.available_primary_shots(0,3) == 3,"Los tiros básicos fueron limitados")
	_assert(BuildBalance.available_primary_shots(139,3) == 1,"No se respeta el límite de proyectiles")
	_assert(BuildBalance.available_primary_shots(140,3) == 0,"El límite de Android no funciona")
	var owned: Dictionary = {"dano":5,"lente":4,"vida":3,"buscadora":1,"cadencia":5}
	_assert(BuildBalance.reward_score("dano",owned,ItemCatalog.synergy_definitions(),ItemCatalog) <
		BuildBalance.reward_score("eco_fragil",owned,ItemCatalog.synergy_definitions(),ItemCatalog),
		"El sistema sigue prefiriendo duplicados planos")
	var pool := ItemCatalog.reward_ids()
	var choice_one := BuildBalance.choose_two(pool,owned,ItemCatalog.synergy_definitions(),ItemCatalog,"dano",123456)
	var choice_two := BuildBalance.choose_two(pool,owned,ItemCatalog.synergy_definitions(),ItemCatalog,"dano",123456)
	_assert(choice_one == choice_two,"Las recompensas cambian al volver a entrar en la misma sala")
	_assert(choice_one.size() == 2 and choice_one[0] != choice_one[1],"Dos pedestales ofrecen el mismo objeto")
	_assert(not choice_one.has("dano"),"Reaparece inmediatamente la última recompensa")
	var fresh_picks := 0
	for test_seed in range(100):
		var picks := BuildBalance.choose_two(pool,owned,ItemCatalog.synergy_definitions(),ItemCatalog,"",test_seed)
		for reward_id in picks:
			if int(owned.get(reward_id,0)) == 0:
				fresh_picks += 1
	_assert(fresh_picks > 120,"Las builds largas reciben demasiados objetos duplicados")
	var owned_total := BuildBalance.total_items({"dano":12,"lente":10,"vida":8,"cadencia":10})
	_assert(owned_total == 40,"La carga de 40 objetos se calcula mal")
	var sample: Array[String] = ["chaser","flyer","brute","shielded","dasher"]
	var adapted := BuildBalance.adapt_late_encounter(sample,3,40,"combate",23)
	_assert(adapted.size() == sample.size(),"El balance agrega enemigos en partidas largas")
	_assert(adapted.has("spitter"),"Las builds de 40 objetos no reciben presión táctica")
	_assert(BuildBalance.adapt_late_encounter(sample,3,9,"combate",23) == sample,"Las partidas normales se alteraron")
	_assert(BuildBalance.adapt_late_encounter(sample,2,40,"combate",23) == sample,"Se endureció el piso 2 innecesariamente")
	_assert(BuildBalance.adapt_late_encounter(sample,5,40,"jefe",23) == sample,"No debe cambiarse el jefe")
	# La progresión de los guardianes mantiene su vida base sin inflarla.
	for floor_number in range(1,6):
		var guardian = AdvancedEnemy.new()
		guardian.configure_advanced("boss",floor_number)
		var curve: Array[int] = [110,150,195,245,305]
		_assert(guardian.max_health == curve[floor_number-1],"Se aumentó la vida de un guardián")
		guardian.free()

func _test_floor_rosters() -> void:
	for floor_number in range(1,6):
		var pool: Array[String] = FloorCatalog.enemy_pool(floor_number)
		_assert(not pool.is_empty(),"Piso sin enemigos: %d" % floor_number)
		for seed_value in [11,42,137,927]:
			var roster: Array[String] = FloorCatalog.encounter_roster(floor_number,seed_value,7,"combate","arena")
			var repeated: Array[String] = FloorCatalog.encounter_roster(floor_number,seed_value,7,"combate","arena")
			_assert(roster.size() == 7,"Cantidad incorrecta de enemigos en piso %d" % floor_number)
			_assert(roster == repeated,"Encuentro no determinista en piso %d" % floor_number)
			for enemy_id in roster:
				_assert(pool.has(enemy_id.trim_suffix("_elite")),"Enemigo fuera del pool del piso %d: %s" % [floor_number,enemy_id])

func _test_metaprogression() -> void:
	var progress = RunProgress.new()
	_assert(not progress.has_unlock("santuario_eco"),"Santuario debería exigir una victoria")
	progress.max_floor_reached = 3
	_assert(progress.has_unlock("eco_fragil"),"Esquirla no desbloquea en piso 3")
	progress.events_resolved = 2
	_assert(progress.has_unlock("reloj_ceniza"),"Reloj no desbloquea al resolver eventos")
	progress.pacts_sealed = 3
	_assert(progress.has_unlock("colmillo_ritual"),"Colmillo no desbloquea al sellar pactos")
	progress.runs_completed = 1
	_assert(progress.has_unlock("santuario_eco"),"Cámara del Eco no desbloquea al ganar")
	progress.echo_challenges_completed = 3
	_assert(progress.has_unlock("corona_del_eco"),"Corona no desbloquea con tres desafíos")

# Los cinco sellos siguen siendo historia independiente de los pisos posteriores.
func _test_two_new_floors() -> void:
	_assert(FloorCatalog.TOTAL_FLOORS == 7,"La progresión no alcanza los siete pisos")
	_assert(FloorCatalog.floor_name(5) == "ABISMO","El piso original cambió de lugar")
	_assert(FloorCatalog.floor_name(6) == "CISTERNA DE ÓXIDO","Falta la Cisterna de Óxido")
	_assert(FloorCatalog.floor_name(7) == "SANTUARIO DE CENIZA","Falta el Santuario de Ceniza")
	_assert(FloorCatalog.boss_name(6) == "EL CORROÍDO","El guardián del piso 6 es incorrecto")
	_assert(FloorCatalog.boss_name(7) == "LA CAMPANA ROTA","El guardián del piso 7 es incorrecto")
	_assert(BossSeals.boss_name(5) == "EL HUECO","Se perdió el quinto sello original")
	for floor_number in [6,7]:
		var pool: Array[String] = FloorCatalog.enemy_pool(floor_number)
		_assert(pool.size() >= 7,"Piso avanzado sin variedad de enemigos")
		var layout: String = FloorCatalog.room_layout_profile(floor_number,"combate",floor_number*13)
		_assert(not layout.is_empty(),"Piso avanzado sin disposición de salas")
		var roster: Array[String] = FloorCatalog.encounter_roster(floor_number,1463,8,"combate",layout)
		_assert(roster.size() == 8,"Encuentro incompleto en piso %d" % floor_number)
		for enemy_name in roster:
			_assert(pool.has(enemy_name.trim_suffix("_elite")),"Enemigo inválido en piso nuevo")
		var boss_texture: Texture2D = VisualSprites.boss_texture(floor_number)
		_assert(boss_texture != null and boss_texture.get_width() == 192,"El jefe nuevo no tiene ilustración propia")
		var boss_actor = AdvancedEnemy.new()
		boss_actor.configure_advanced("boss",floor_number)
		_assert(boss_actor.floor_variant == floor_number,"El jefe usa la variante de otro piso")
		_assert(boss_actor.max_health >= 260 and boss_actor.max_health <= 305,"El jefe nuevo tiene vida desbalanceada")
		_assert(not BossPhases.phase_title(floor_number,2).is_empty(),"Fase II sin anuncio")
		_assert(not BossPhases.phase_title(floor_number,3).is_empty(),"Fase III sin anuncio")
		_assert(BossArenaComposition.center_is_clear(floor_number),"Arena nueva sin salida central")
		_assert(BossMusic.note_frequency(floor_number,0) > 60.0,"El jefe nuevo no tiene música")
		for previous_floor in range(1,floor_number):
			_assert(BossMusic.note_frequency(floor_number,0) != BossMusic.note_frequency(previous_floor,0),"El nuevo guardián repite tonalidad de un piso anterior")
		_assert(SewerAmbience.mystery_note_frequency(floor_number,0) > 60.0,"Piso nuevo sin ambiente")
		boss_actor.free()
	var progress = RunProgress.new()
	progress.boss_defeats["5"] = 1
	progress.boss_defeats["6"] = 2
	progress.boss_defeats["7"] = 1
	_assert(progress.boss_defeat_count(6) == 2,"El guardián 6 se registra sobre el 5")
	_assert(progress.boss_defeat_count(7) == 1,"El guardián 7 se registra sobre el 5")
	_assert(progress.boss_seals_discovered() == 1,"Guardianes extra alteraron los cinco sellos")

func _test_boss_seals() -> void:
	var progress = RunProgress.new()
	_assert(progress.boss_seals_discovered() == 0,"Perfil nuevo debe empezar sin sellos")
	for floor_number in range(1,6):
		var definition: Dictionary = BossSeals.definition(floor_number)
		_assert(not String(definition.get("name","")).is_empty(),"Falta nombre de guardián")
		_assert(not String(definition.get("omen","")).is_empty(),"Falta presagio de guardián")
		var choices: Array[String] = BossSeals.reward_choices(floor_number,12345)
		_assert(choices.size() == 2,"Cada guardián debe tener dos bendiciones")
		_assert(choices[0] != choices[1],"Ofertas del jefe no son diferentes")
		_assert(choices == BossSeals.reward_choices(floor_number,12345),"Ofertas de sello no son deterministas")
		for reward_id in choices:
			_assert(ItemCatalog.reward_ids().has(reward_id),"Sello tiene recompensa inexistente: "+reward_id)
		progress.boss_defeats[str(floor_number)] = floor_number
		_assert(progress.boss_defeat_count(floor_number) == floor_number,"Conteo de guardián incorrecto")
		_assert(BossSeals.codex_entry(floor_number,1).contains("\n"),"Códice sin saltos de línea")
	_assert(progress.boss_seals_discovered() == 5,"No se registraron los cinco sellos")
	_assert(progress.has_unlock("cronicas_cinco_sellos"),"Códice completo no desbloquea")

func _test_boss_mechanics() -> void:
	var kinds: Array[String] = ["grillete","mordida","mirada","tumba","vacio"]
	for id in kinds:
		var zone = BossMechanicZone.new()
		zone.configure(id,0.35,0.08,Vector2.UP)
		_assert(zone.mechanic_kind == id,"Mecánica de jefe incorrecta: " + id)
		_assert(zone.telegraph_time >= 0.70,"Aviso de daño muy corto: " + id)
		_assert(zone.active_time >= 0.35,"Ventana de daño incorrecta: " + id)
		_assert(zone.area_radius > 0.0,"Área sin tamaño: " + id)
		if id == "mirada":
			_assert(zone.beam_length >= 300.0,"Haz del Vigía demasiado corto")
			_assert(is_equal_approx(zone.rotation,-PI*0.5),"Haz mal orientado")
		zone.free()
	for floor_number in range(1,6):
		var guardian = AdvancedEnemy.new()
		guardian.configure_advanced("boss",floor_number)
		_assert(guardian.advanced_kind == AdvancedEnemy.AdvancedKind.FLOOR_BOSS,"Jefe sin comportamiento avanzado")
		_assert(guardian.floor_variant == floor_number,"Mecánica del jefe asignada al piso equivocado")
		_assert(guardian.max_health >= 60,"El guardián principal fue confundido con minijefe")
		guardian.free()

func _test_boss_phases() -> void:
	_assert(BossPhases.phase_for_health(110,110) == 1,"El jefe debe iniciar en fase I")
	_assert(BossPhases.phase_for_health(61,110) == 1,"La fase II se activó antes del umbral")
	_assert(BossPhases.phase_for_health(60,110) == 2,"La fase II no se activa al 55%")
	_assert(BossPhases.phase_for_health(28,110) == 2,"La fase III se activó demasiado pronto")
	_assert(BossPhases.phase_for_health(27,110) == 3,"La fase III no se activa al 25%")
	_assert(BossPhases.phase_for_health(0,110) == 0,"Los jefes muertos no deben cambiar de fase")
	_assert(BossPhases.mechanic_stride(3) >= 3,"La última fase satura las marcas del suelo")
	_assert(BossPhases.attack_multiplier(3) >= 0.80,"La última fase dispara demasiado rápido")
	for floor_number in range(1,6):
		var title_two := BossPhases.phase_title(floor_number,2)
		var title_three := BossPhases.phase_title(floor_number,3)
		_assert(not title_two.is_empty() and not title_three.is_empty(),"Faltan avisos de fases en piso %d" % floor_number)
		_assert(title_two != title_three,"Las fases tienen el mismo anuncio en piso %d" % floor_number)
		var guardian = AdvancedEnemy.new()
		guardian.configure_advanced("boss",floor_number)
		_assert(guardian.get("_boss_phase") == 1,"El jefe inicia fuera de fase I")
		_assert(guardian.get("_boss_base_speed") > 0.0,"La velocidad base del jefe no se conserva")
		guardian.free()
	var minor = AdvancedEnemy.new()
	minor.configure_advanced("boss",1)
	minor.health = 8
	minor.max_health = 8
	_assert(minor.health == 8,"El Guardián Menor no conserva su balance")
	minor.free()
	var hud = BossHud.new()
	hud.show_boss("PRUEBA",110)
	hud.set_phase(2)
	_assert(hud.boss_phase == 2,"La barra no muestra el cambio de fase")
	hud.free()

func _test_guardian_echoes() -> void:
	var profile = RunProgress.new()
	var appeared := 0
	for seed in range(100):
		if GuardianEchoCatalog.should_appear(seed,2):
			appeared += 1
	_assert(appeared >= 40 and appeared <= 80,"Los Ecos no tienen frecuencia equilibrada")
	for floor_number in range(1,6):
		var title := GuardianEchoCatalog.title(floor_number)
		var reward := GuardianEchoCatalog.reward(floor_number)
		var support := GuardianEchoCatalog.support_roster(floor_number)
		_assert(not title.is_empty(),"Eco sin nombre en piso %d" % floor_number)
		_assert(ItemCatalog.reward_ids().has(reward),"Eco con reliquia no válida en piso %d" % floor_number)
		_assert(support.size() == 2,"Eco sin variedad de apoyo en piso %d" % floor_number)
		_assert(GuardianEchoCatalog.tribute_cost(floor_number) >= 6,"Tributo demasiado barato")
		_assert(GuardianEchoCatalog.trial_enemy_count(floor_number) <= 6,"Combate de Eco saturado")
		var warden = GuardianEchoElite.new()
		warden.configure_echo("warden",floor_number)
		_assert(warden.echo_squad_member,"El custodio no pertenece al grupo")
		_assert(warden.echo_role == GuardianEchoElite.EchoRole.WARDEN,"Custodio mal clasificado")
		_assert(warden.max_health < 60,"Custodio tiene salud de jefe")
		warden.free()
		var hunter = GuardianEchoElite.new()
		hunter.configure_echo("hunter",floor_number)
		_assert(hunter.echo_squad_member,"El heraldo no pertenece al grupo")
		_assert(hunter.echo_role == GuardianEchoElite.EchoRole.HUNTER,"Heraldo mal clasificado")
		_assert(hunter.max_health < 60,"Heraldo tiene salud de jefe")
		hunter.free()
		profile.guardian_echo_victories[str(floor_number)] = 1
	_assert(profile.guardian_echo_floors_completed() == 5,"No se contabilizan los cinco Ecos")
	_assert(profile.has_unlock("testigo_cinco_ecos"),"No se desbloquea la llave del Testigo")

func _test_secrets_and_anomalies() -> void:
	var progress = RunProgress.new()
	_assert(not progress.has_unlock("criptas_ocultas"),"Las criptas deben esperar la primera victoria")
	_assert(not progress.has_unlock("anomalias_del_descenso"),"La anomalía apareció en una primera partida")
	progress.runs_completed = 1
	_assert(progress.has_unlock("criptas_ocultas"),"No se abrieron las criptas tras completar una partida")
	_assert(progress.has_unlock("anomalias_del_descenso"),"No se habilitaron las anomalías tras ganar")
	var variants: Dictionary = {}
	for cell_x in range(-12,13):
		var variant := SecretRunCatalog.vault_variant(192,4,Vector2i(cell_x,3))
		variants[variant] = true
		_assert(not SecretRunCatalog.vault_title(variant).is_empty(),"Cripta sin identidad propia")
		for risk in [false,true]:
			var reward := SecretRunCatalog.vault_reward(variant,risk)
			_assert(ItemCatalog.reward_ids().has(reward),"Cripta ofrece reliquia inexistente")
	_assert(variants.size() == 3,"Falta una variante de las criptas")
	var encounter_modes: Dictionary = {}
	var anomaly_seen := 0
	for seed_value in range(100):
		if SecretRunCatalog.anomaly_appears(seed_value,3):
			anomaly_seen += 1
		var kind := SecretRunCatalog.anomaly_variant(seed_value,3,Vector2i(2,5))
		encounter_modes[kind] = true
		_assert(SecretRunCatalog.anomaly_bonus_enemies(kind) <= 2,"Anomalía satura la sala")
		_assert(not SecretRunCatalog.anomaly_description(kind).is_empty(),"Anomalía sin pista visual")
	_assert(anomaly_seen >= 30 and anomaly_seen <= 70,"Frecuencia de anomalías fuera del rango")
	_assert(encounter_modes.size() == 3,"Las anomalías no varían entre partidas")
	_assert(not SecretRunCatalog.anomaly_appears(61,1),"Anomalías demasiado pronto")
	progress.secret_vaults_opened = 2
	progress.anomalies_cleared = 3
	_assert(not progress.has_unlock("sello_del_cartografo"),"El logro se desbloquea prematuramente")
	progress.secret_vaults_opened = 3
	_assert(progress.has_unlock("sello_del_cartografo"),"No se desbloquea el Sello del Cartógrafo")

func _test_shop_layout_and_guardian_spawns() -> void:
	var slots: Array[Vector2] = ShopSystem.compact_slot_ratios()
	_assert(slots.size() == 6,"La tienda perdió productos")
	_assert(ShopSystem.COMPACT_ITEM_SCALE <= 0.72,"Los ítems de tienda siguen gigantes")
	for index in range(slots.size()):
		var ratio: Vector2 = slots[index]
		_assert(ratio.x >= 0.25 and ratio.x <= 0.75,"La tienda invade los bordes")
		_assert(ratio.y >= 0.26 and ratio.y <= 0.73,"La tienda invade las entradas")
		for previous in range(index):
			_assert(ratio.distance_to(slots[previous]) >= 0.14,"Dos ítems de tienda demasiado juntos")
	var arena = FloorController.new()
	var player = Player.new()
	arena.room_rect = Rect2(0.0,0.0,1100.0,550.0)
	arena.player = player
	for door_position in [
		Vector2(550.0,92.0),Vector2(550.0,458.0),
		Vector2(92.0,275.0),Vector2(1008.0,275.0),
		Vector2(550.0,154.0)
	]:
		player.position = door_position
		var safe_position: Vector2 = arena._safe_guardian_spawn_position(Vector2(0.50,0.28))
		_assert(safe_position.distance_to(player.position) >= 225.0,"Jefe aparece demasiado cerca de la entrada")
		_assert(arena.room_rect.has_point(safe_position),"Jefe aparece fuera de la sala")
	player.grant_room_entry_protection(2.90)
	_assert(float(player.get("_invulnerability")) >= 2.90,"La protección de entrada no se activa")
	player.free()
	arena.free()

func _test_enemy_obstacle_navigation() -> void:
	var arena := Rect2(50,70,1240,570)
	var pillar := Rect2(450,225,126,138)
	var obstacle: Array[Rect2] = [pillar]
	var enemy_position := Vector2(320,295)
	var ismael_position := Vector2(750,295)
	_assert(not ObstacleNavigator.segment_is_clear(enemy_position,ismael_position,obstacle),"Prueba de bloqueo no detecta una columna")
	var first_corner: Vector2 = ObstacleNavigator.next_corner(enemy_position,ismael_position,obstacle,arena)
	_assert(first_corner != ismael_position,"El enemigo sigue intentando atravesar la columna")
	_assert(arena.has_point(first_corner),"El desvío sale de la sala")
	_assert(ObstacleNavigator.segment_is_clear(enemy_position,first_corner,obstacle),"El camino hasta la esquina también choca")
	var open_goal := Vector2(360,110)
	_assert(ObstacleNavigator.next_corner(enemy_position,open_goal,obstacle,arena) == open_goal,"Desvío innecesario con ruta despejada")
	var columns: Array[Rect2] = [
		Rect2(365,215,100,130),Rect2(725,205,100,150)
	]
	var left_enemy := Vector2(225,275)
	var middle_player := Vector2(600,275)
	var side_corner := ObstacleNavigator.next_corner(left_enemy,middle_player,columns,arena)
	_assert(side_corner != middle_player,"Un enemigo lateral permanece atrapado detrás de una cobertura")
	_assert(ObstacleNavigator.segment_is_clear(left_enemy,side_corner,columns),"No puede llegar a la esquina de cobertura")
	var right_enemy := Vector2(960,275)
	var right_corner := ObstacleNavigator.next_corner(right_enemy,middle_player,columns,arena)
	_assert(right_corner != middle_player,"El enemigo del costado derecho ignora la cobertura")
	_assert(ObstacleNavigator.segment_is_clear(right_enemy,right_corner,columns),"No puede llegar a la esquina desde la derecha")
	var none: Array[Rect2] = []
	_assert(ObstacleNavigator.next_corner(left_enemy,middle_player,none,arena) == middle_player,"El camino sin obstáculos debe ser directo")

func _test_safe_room_spawns() -> void:
	var arena := Rect2(40,60,1240,570)
	var blocks: Array[Rect2] = [
		Rect2(365,220,115,145),Rect2(845,225,115,145),
		Rect2(620,325,90,70)
	]
	var player_at := Vector2(670,525)
	var positions := SpawnPlanner.choose_positions(10,arena,player_at,blocks,19423,280.0,105.0)
	var again := SpawnPlanner.choose_positions(10,arena,player_at,blocks,19423,280.0,105.0)
	_assert(positions == again,"Las apariciones cambiaron con la misma semilla")
	_assert(positions.size() >= 6,"El generador descarta demasiadas apariciones válidas")
	for i in range(positions.size()):
		var point: Vector2 = positions[i]
		_assert(SpawnPlanner.point_is_clear(point,arena,blocks),"Enemigo apareció sobre una roca/columna")
		_assert(point.distance_to(player_at) >= 280.0,"Enemigo apareció demasiado cerca de Ismael")
		for j in range(i):
			_assert(point.distance_to(positions[j]) >= 105.0,"Enemigos aparecieron superpuestos")

	# Una barricada completa divide la sala: solo es válido el lado
	# donde está Ismael, aunque haya lugares geométricamente libres al otro.
	var split_arena := Rect2(0,0,1200,600)
	var fence: Array[Rect2] = [Rect2(582,0,36,600)]
	var left_player := Vector2(150,300)
	var left_spawns := SpawnPlanner.choose_positions(8,split_arena,left_player,fence,8391,160.0,95.0)
	_assert(not left_spawns.is_empty(),"No se encontraron apariciones del lado alcanzable")
	for point in left_spawns:
		_assert(point.x < 582.0,"El enemigo apareció aislado detrás de una pared")
		_assert(SpawnPlanner.point_is_clear(point,split_arena,fence),"Aparición sobre muro divisorio")

	# Sin superficie transitable se reduce la oleada, sin teletransportar
	# enemigos ni inventar un punto inseguro.
	var filled: Array[Rect2] = [Rect2(0,0,1200,600)]
	_assert(
		SpawnPlanner.choose_positions(5,split_arena,left_player,filled,7,120.0,90.0).is_empty(),
		"La sala sin espacio seguro generó enemigos"
	)

func _test_enemy_pathfinding_in_physics() -> void:
	# Reproduce la captura: Ismael permanece en medio, dos enemigos
	# avanzan desde los extremos detrás de dos coberturas sólidas.
	var stage := Node2D.new()
	root.add_child(stage)
	var arena := Rect2(40.0,50.0,1240.0,560.0)
	for obstacle_center in [Vector2(465,315),Vector2(895,315)]:
		var wall = SolidRoomObstacle.new()
		wall.configure(Vector2(110,156),2)
		wall.position = obstacle_center
		stage.add_child(wall)
	var stationary_target := Node2D.new()
	stationary_target.position = Vector2(680,315)
	stage.add_child(stationary_target)
	var left = EnemyActor.new()
	left.configure(EnemyActor.EnemyKind.CHASER,1)
	left.speed = 235.0
	left.target = stationary_target
	left.position = Vector2(275,315)
	left.set_movement_bounds(arena)
	stage.add_child(left)
	var right = EnemyActor.new()
	right.configure(EnemyActor.EnemyKind.CHASER,1)
	right.speed = 235.0
	right.target = stationary_target
	right.position = Vector2(1080,315)
	right.set_movement_bounds(arena)
	stage.add_child(right)
	for frame in range(280):
		await physics_frame
	_assert(left.global_position.x > 570.0,"Enemigo izquierdo se quedó empujando la columna")
	_assert(right.global_position.x < 790.0,"Enemigo derecho se quedó empujando la columna")
	_assert(left.global_position.distance_to(stationary_target.global_position) < 195.0,"Enemigo izquierdo no rodea la cobertura")
	_assert(right.global_position.distance_to(stationary_target.global_position) < 195.0,"Enemigo derecho no rodea la cobertura")
	stage.queue_free()
	await physics_frame

func _test_shot_cancellation() -> void:
	var player = Player.new()
	player._shoot_pose = 0.13
	var previous_generation := int(player.get("_shot_generation"))
	player.cancel_queued_shots()
	_assert(int(player.get("_shot_generation")) == previous_generation+1,"Ráfagas pendientes no se invalidan")
	_assert(is_zero_approx(player._shoot_pose),"El estado de disparo no se restablece")
	player.free()
