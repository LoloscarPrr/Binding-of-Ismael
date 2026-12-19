extends Node2D
class_name IsmaelRoomVisual

var room_rect := Rect2()
var room_kind := "combate"
var floor_index := 1
var room_index := 1
var _age := 0.0
var _visual_update_accum := 0.0
const VISUAL_REFRESH_SECONDS := 1.0/30.0

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	_age += delta
	_visual_update_accum += delta
	# El escenario se actualiza a 30 Hz; la física y los sprites
	# siguen a frecuencia completa. Se evita redibujar docenas de
	# polígonos, luces y partículas en cada frame de Android.
	if _visual_update_accum >= VISUAL_REFRESH_SECONDS:
		_visual_update_accum = fmod(_visual_update_accum,VISUAL_REFRESH_SECONDS)
		queue_redraw()

func configure(rect: Rect2, kind: String, floor_number: int, room_number: int) -> void:
	room_rect = rect
	room_kind = kind
	floor_index = floor_number
	room_index = room_number
	queue_redraw()

func _draw() -> void:
	if room_rect.size.x <= 1.0 or room_rect.size.y <= 1.0:
		return
	var viewport_size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO,viewport_size),_void_color())
	_draw_wall_shell()
	_draw_floor()
	_draw_room_markings()
	if room_kind == "jefe":
		_draw_boss_seal_arena()
	elif room_kind == "eco_guardian":
		_draw_guardian_echo_mark()
	elif room_kind == "anomalia":
		_draw_anomaly_floor_mark()
	elif room_kind == "supersecreta":
		_draw_secret_crypt_mark()
	# En el piloto la marca ya está grabada en las baldosas.
	if floor_index != 1 or room_kind != "inicio":
		_draw_ismael_sigil()
	_draw_debris()
	_draw_props()
	_draw_deep_floor_details()
	_draw_wall_torches()
	_draw_light_pools()
	_draw_airborne_motes()
	_draw_edge_shadows()

func _draw_wall_shell() -> void:
	var outer := room_rect.grow(42.0)
	var palette := _floor_palette()
	var wall: Color = palette["wall"]
	var wall_dark: Color = palette["wall_dark"]
	var trim: Color = palette["trim"]
	var highlight: Color = palette["highlight"]
	draw_rect(outer.grow(12.0),Color(0.0,0.0,0.0,0.58))
	draw_rect(outer,wall_dark)
	draw_rect(outer,trim,false,8.0)
	draw_rect(room_rect.grow(27.0),wall)
	draw_rect(room_rect.grow(19.0),highlight,false,7.0)
	var brick_w := 72.0
	var x := outer.position.x + 7.0
	var n := 0
	while x < outer.end.x - 8.0:
		var width := minf(brick_w,outer.end.x-8.0-x)
		var tone := wall.lightened(0.10) if n%2==0 else wall.darkened(0.08)
		var top_rect := Rect2(Vector2(x,outer.position.y+7.0),Vector2(width-3.0,28.0))
		var bottom_rect := Rect2(Vector2(x,outer.end.y-35.0),Vector2(width-3.0,28.0))
		draw_rect(top_rect,tone)
		draw_line(top_rect.position+Vector2(2,2),Vector2(top_rect.end.x-2,top_rect.position.y+2),Color(highlight.r,highlight.g,highlight.b,0.55),2.0)
		draw_line(Vector2(top_rect.position.x,top_rect.end.y-2),top_rect.end-Vector2(0,2),Color(0.03,0.02,0.018,0.72),3.0)
		draw_rect(bottom_rect,tone.darkened(0.08))
		draw_line(bottom_rect.position+Vector2(2,2),Vector2(bottom_rect.end.x-2,bottom_rect.position.y+2),Color(highlight.r,highlight.g,highlight.b,0.42),2.0)
		x += brick_w
		n += 1
	var y := outer.position.y + 39.0
	while y < outer.end.y - 40.0:
		for side_x in [outer.position.x+7.0,outer.end.x-34.0]:
			var block := Rect2(Vector2(side_x,y),Vector2(27.0,39.0))
			draw_rect(block,wall.darkened(0.05))
			draw_line(block.position+Vector2(2,1),Vector2(block.end.x-2,block.position.y+1),Color(highlight.r,highlight.g,highlight.b,0.42),2.0)
		y += 42.0

func _void_color() -> Color:
	match clampi(floor_index,1,7):
		1: return Color(0.014,0.012,0.012)
		2: return Color(0.012,0.016,0.014)
		3: return Color(0.015,0.014,0.020)
		4: return Color(0.010,0.010,0.014)
		5: return Color(0.006,0.006,0.010)
		6: return Color(0.007,0.013,0.012)
		_: return Color(0.014,0.009,0.007)

func _floor_palette() -> Dictionary:
	if floor_index == 1 and room_kind == "inicio":
		return {"floor":Color("#37343a"),"wall":Color("#302d32"),"wall_dark":Color("#16151a"),"trim":Color("#6b5846"),"highlight":Color("#746b63"),"light":Color("#d9a15c")}
	match clampi(floor_index,1,7):
		1: return {"floor":Color(0.185,0.145,0.116),"wall":Color(0.10,0.073,0.058),"wall_dark":Color(0.052,0.040,0.035),"trim":Color(0.26,0.18,0.12),"highlight":Color(0.20,0.145,0.105),"light":Color(1.0,0.48,0.12)}
		2: return {"floor":Color(0.115,0.145,0.115),"wall":Color(0.075,0.105,0.080),"wall_dark":Color(0.035,0.055,0.040),"trim":Color(0.18,0.28,0.18),"highlight":Color(0.14,0.22,0.14),"light":Color(0.78,0.70,0.28)}
		3: return {"floor":Color(0.125,0.105,0.145),"wall":Color(0.085,0.070,0.115),"wall_dark":Color(0.040,0.032,0.060),"trim":Color(0.25,0.19,0.34),"highlight":Color(0.19,0.15,0.27),"light":Color(0.78,0.42,0.86)}
		4: return {"floor":Color(0.085,0.082,0.105),"wall":Color(0.060,0.058,0.080),"wall_dark":Color(0.026,0.026,0.038),"trim":Color(0.18,0.17,0.24),"highlight":Color(0.13,0.13,0.18),"light":Color(0.48,0.58,0.86)}
		5: return {"floor":Color(0.055,0.050,0.070),"wall":Color(0.040,0.036,0.055),"wall_dark":Color(0.014,0.012,0.020),"trim":Color(0.15,0.12,0.20),"highlight":Color(0.10,0.085,0.14),"light":Color(0.62,0.30,0.88)}
		6: return {"floor":Color(0.090,0.122,0.105),"wall":Color(0.047,0.082,0.072),"wall_dark":Color(0.018,0.034,0.031),"trim":Color(0.32,0.22,0.13),"highlight":Color(0.19,0.34,0.27),"light":Color(0.34,0.86,0.66)}
		_: return {"floor":Color(0.135,0.104,0.090),"wall":Color(0.095,0.068,0.060),"wall_dark":Color(0.040,0.026,0.024),"trim":Color(0.31,0.18,0.13),"highlight":Color(0.27,0.18,0.15),"light":Color(1.0,0.63,0.34)}

func _floor_color() -> Color:
	var color: Color = _floor_palette()["floor"]
	match room_kind:
		"recompensa": color = Color(0.17,0.135,0.073)
		"jefe": color = Color(0.13,0.060,0.058)
		"eco_guardian": color = Color(0.070,0.100,0.135)
		"anomalia": color = Color(0.115,0.073,0.119)
		"supersecreta": color = Color(0.075,0.064,0.110)
		"tienda": color = Color(0.155,0.112,0.065)
		"desafio": color = Color(0.145,0.075,0.055)
		"minijefe": color = Color(0.115,0.055,0.065)
		"sacrificio": color = Color(0.125,0.045,0.052)
		"secreta": color = Color(0.095,0.105,0.085)
		"supersecreta": color = Color(0.075,0.075,0.105)
	return color

func _draw_floor() -> void:
	if floor_index == 1 and room_kind == "inicio":
		_draw_hollow_pilot_floor()
		return
	var base := _floor_color()
	draw_rect(room_rect,base)
	var cols := 9
	var rows := 5
	var tile_w := room_rect.size.x/float(cols)
	var tile_h := room_rect.size.y/float(rows)
	for row in range(rows):
		for col in range(cols):
			var tile := Rect2(room_rect.position+Vector2(col*tile_w,row*tile_h),Vector2(tile_w,tile_h))
			var variation := float((col*19+row*31+room_index*7+floor_index*11)%9)/100.0
			var tile_color := base.lightened(variation) if (col+row)%2==0 else base.darkened(variation*0.72)
			draw_rect(tile.grow(-1.0),tile_color)
			draw_line(tile.position+Vector2(2,2),Vector2(tile.end.x-2,tile.position.y+2),Color(1,0.78,0.55,0.045),1.5)
			draw_line(Vector2(tile.position.x+2,tile.end.y-2),tile.end-Vector2(2,2),Color(0.02,0.015,0.012,0.18),2.0)
	var trim: Color = _floor_palette()["trim"]
	draw_rect(room_rect,trim,false,6.0)
	if room_kind=="recompensa":
		var banner_y := room_rect.position.y+room_rect.size.y*0.18
		var banner := Rect2(room_rect.position.x+room_rect.size.x*0.39,banner_y,room_rect.size.x*0.22,8.0)
		draw_rect(banner,Color(0.32,0.20,0.09,0.38))
		draw_circle(Vector2(room_rect.get_center().x,banner_y+4.0),5.0,Color(0.78,0.60,0.25,0.55))
	if room_kind=="tienda":
		var rug := Rect2(room_rect.position+room_rect.size*Vector2(0.22,0.33),room_rect.size*Vector2(0.56,0.31))
		draw_rect(rug,Color(0.22,0.055,0.045,0.55))
		draw_rect(rug,Color(0.62,0.40,0.16,0.48),false,4.0)
		for i in range(1,6):
			var xx := rug.position.x+rug.size.x*float(i)/6.0
			draw_line(Vector2(xx,rug.position.y+5),Vector2(xx,rug.end.y-5),Color(0.68,0.45,0.18,0.16),2.0)

func _draw_room_markings() -> void:
	var center := room_rect.get_center()
	match room_kind:
		"emboscada":
			draw_circle(center,58.0,Color(0.34,0.07,0.05,0.16))
			draw_arc(center,62.0,0.0,TAU,40,Color(0.50,0.10,0.07,0.46),5.0)
			for a in range(0,360,60):
				var d := Vector2.RIGHT.rotated(deg_to_rad(float(a)))
				draw_line(center+d*31.0,center+d*55.0,Color(0.45,0.08,0.06,0.34),3.0)
		"recompensa":
			var left_mark := room_rect.position+room_rect.size*Vector2(0.37,0.54)
			var right_mark := room_rect.position+room_rect.size*Vector2(0.63,0.54)
			for mark: Vector2 in [left_mark,right_mark]:
				_draw_ellipse_shape(mark+Vector2(0,8),Vector2(76,22),Color(0.0,0.0,0.0,0.16))
				draw_arc(mark,48.0,0.0,TAU,32,Color(0.62,0.48,0.22,0.17),3.0)
		"jefe":
			draw_circle(center,72.0,Color(0.38,0.02,0.025,0.11))
			draw_arc(center,74.0,0.0,TAU,48,Color(0.55,0.05,0.045,0.34),6.0)
			draw_line(center+Vector2(-48,0),center+Vector2(48,0),Color(0.38,0.03,0.03,0.24),3.0)
			draw_line(center+Vector2(0,-48),center+Vector2(0,48),Color(0.38,0.03,0.03,0.18),3.0)
		"tienda":
			var shelf_y := room_rect.position.y+room_rect.size.y*0.25
			draw_rect(Rect2(Vector2(room_rect.position.x+room_rect.size.x*0.20,shelf_y),Vector2(room_rect.size.x*0.60,12)),Color(0.09,0.04,0.025,0.68))
			draw_rect(Rect2(Vector2(room_rect.position.x+room_rect.size.x*0.21,shelf_y-10),Vector2(room_rect.size.x*0.58,9)),Color(0.31,0.15,0.07,0.72))
		"desafio":
			draw_arc(center,88.0,0.0,TAU,48,Color(0.72,0.19,0.08,0.48),7.0)
			for a in range(0,360,45):
				var d := Vector2.RIGHT.rotated(deg_to_rad(float(a)))
				draw_line(center+d*54.0,center+d*82.0,Color(0.55,0.12,0.06,0.34),4.0)
		"minijefe":
			draw_circle(center,84.0,Color(0.26,0.02,0.035,0.13))
			draw_arc(center,86.0,0.0,TAU,48,Color(0.56,0.06,0.09,0.44),7.0)
			draw_colored_polygon(PackedVector2Array([
				center+Vector2(-22,-18),
				center+Vector2(0,-58),
				center+Vector2(22,-18),
				center+Vector2(0,20)
			]),Color(0.48,0.06,0.08,0.22))
		"sacrificio":
			draw_circle(center,62.0,Color(0.30,0.015,0.025,0.18))
			draw_arc(center,64.0,0.0,TAU,40,Color(0.64,0.08,0.10,0.42),5.0)
			for a in range(0,360,72):
				var d := Vector2.RIGHT.rotated(deg_to_rad(float(a)))
				draw_line(center+d*24.0,center+d*55.0,Color(0.48,0.06,0.08,0.38),3.0)
		"secreta":
			draw_arc(center,70.0,0.0,TAU,36,Color(0.44,0.52,0.30,0.22),4.0)
			draw_circle(center,10.0,Color(0.62,0.68,0.44,0.16))
		"supersecreta":
			for a in range(0,360,60):
				var d := Vector2.RIGHT.rotated(deg_to_rad(float(a)))
				draw_line(center+d*18.0,center+d*64.0,Color(0.48,0.42,0.72,0.22),3.0)
			draw_arc(center,72.0,0.0,TAU,42,Color(0.54,0.46,0.78,0.32),4.0)

func _draw_anomaly_floor_mark() -> void:
	var center := room_rect.get_center()
	var pulse := 0.45+0.55*sin(_age*1.9)
	var color := Color(0.81,0.40,0.86,0.17+pulse*0.08)
	draw_arc(center,105.0,0.18,PI*1.85,44,color,3.0)
	for i in range(3):
		var a := float(i)*TAU/3.0+_age*0.14
		var spoke := Vector2.RIGHT.rotated(a)
		draw_line(center+spoke*27.0,center+spoke*91.0,color,3.0)
		draw_circle(center+spoke*94.0,7.0,Color(color.r,color.g,color.b,0.21))
	draw_arc(center,43.0,PI*0.2,PI*1.9,26,Color(0.91,0.66,0.36,0.25+pulse*0.12),2.0)

func _draw_secret_crypt_mark() -> void:
	var center := room_rect.get_center()
	var flicker := 0.5+sin(_age*1.4)*0.5
	var ink := Color(0.46,0.82,0.89,0.16+flicker*0.08)
	draw_arc(center,87.0,0.0,TAU,48,ink,2.6)
	for side in [-1.0,1.0]:
		var x: float = center.x+float(side)*41.0
		draw_line(Vector2(x,center.y-48),Vector2(x,center.y+45),ink,3.0)
		draw_circle(Vector2(x,center.y-49),6.0,Color(0.86,0.60,0.35,0.23+flicker*0.16))
	draw_line(center+Vector2(-41,8),center+Vector2(41,8),ink,3.0)
	draw_arc(center+Vector2(0,-15),18.0,0.0,TAU,26,Color(0.91,0.62,0.35,0.22+flicker*0.16),2.0)

func _draw_guardian_echo_mark() -> void:
	var center := room_rect.get_center()
	var pulse := 0.5+sin(_age*1.35)*0.5
	var ink := Color(0.43,0.77,0.98,0.16+pulse*0.07)
	draw_circle(center,91.0,Color(0.05,0.15,0.24,0.17+pulse*0.04))
	draw_arc(center,89.0,0.0,TAU,52,ink,3.0)
	draw_arc(center,108.0,0.20,PI*1.80,45,Color(0.72,0.42,0.87,0.20),2.0)
	var corners: PackedVector2Array = PackedVector2Array()
	for i in range(5):
		var angle := -PI*0.5+float(i)*TAU/5.0
		var point := center+Vector2.RIGHT.rotated(angle)*67.0
		corners.append(point)
		var glyph_direction := Vector2.RIGHT.rotated(angle)
		draw_line(point,point+glyph_direction*15.0,ink,2.5)
	for i in range(5):
		draw_line(corners[i],corners[(i+2)%5],Color(ink.r,ink.g,ink.b,ink.a*0.63),1.9)
	var inner := Color(0.91,0.65,0.28,0.28+pulse*0.10)
	for i in range(clampi(floor_index,1,5)):
		var angle := float(i)*TAU/5.0-PI*0.5
		draw_circle(center+Vector2.RIGHT.rotated(angle)*25.0,4.0,inner)
	for ratio in [0.19,0.81]:
		var p := room_rect.position+room_rect.size*Vector2(ratio,0.19)
		draw_circle(p,14.0,Color(0.05,0.08,0.12,0.42))
		draw_arc(p,14.0,0.0,TAU,20,Color(0.42,0.77,0.99,0.25+pulse*0.18),2.5)

func _draw_boss_seal_arena() -> void:
	# La arena muestra desde el suelo qué sello custodia este piso.
	var center := room_rect.get_center()
	var tones: Array[Color] = [
		Color(0.73,0.24,0.20),Color(0.85,0.44,0.18),Color(0.56,0.38,0.81),
		Color(0.37,0.68,0.71),Color(0.77,0.31,0.62),
		Color(0.34,0.79,0.58),Color(0.94,0.56,0.30)
	]
	var tint: Color = tones[clampi(floor_index-1,0,6)]
	var pulse := 0.5+sin(_age*1.4)*0.5
	var ink := Color(tint.r,tint.g,tint.b,0.18+pulse*0.05)
	# La sala del guardián tiene identidad espacial propia: perímetro
	# ceremonial, arena central libre y altares laterales alineados.
	var stage := Rect2(
		room_rect.position+room_rect.size*Vector2(0.215,0.16),
		room_rect.size*Vector2(0.57,0.70)
	)
	draw_rect(stage,Color(0.015,0.010,0.019,0.18))
	draw_rect(stage,Color(tint.r,tint.g,tint.b,0.20),false,3.0)
	var inner_stage := stage.grow(-18.0)
	draw_rect(inner_stage,Color(tint.r,tint.g,tint.b,0.12),false,1.7)
	for side in [-1.0,1.0]:
		var side_x := center.x+float(side)*room_rect.size.x*0.34
		var upper := room_rect.position.y+room_rect.size.y*0.24
		var lower := room_rect.position.y+room_rect.size.y*0.75
		for y_value in [upper,lower]:
			var marker := Vector2(side_x,y_value)
			draw_circle(marker,17.0,Color(0.015,0.011,0.019,0.28))
			draw_arc(marker,17.0,0.0,TAU,24,Color(tint.r,tint.g,tint.b,0.28+pulse*0.08),2.5)
			draw_colored_polygon(PackedVector2Array([
				marker+Vector2(0,-12),marker+Vector2(8,0),
				marker+Vector2(0,12),marker+Vector2(-8,0)
			]),Color(tint.r,tint.g,tint.b,0.18))
	var boss_stage := room_rect.position+room_rect.size*Vector2(0.50,0.29)
	draw_arc(boss_stage,55.0,0.0,TAU,38,Color(tint.r,tint.g,tint.b,0.16+pulse*0.07),2.3)
	for direction in [Vector2(-1,0),Vector2(1,0)]:
		draw_line(
			boss_stage+direction*60.0,
			boss_stage+direction*82.0,
			Color(tint.r,tint.g,tint.b,0.30),3.0
		)
	draw_arc(center,100.0,0.0,TAU,52,ink,2.4)
	draw_arc(center,117.0,0.0,TAU,52,Color(tint.r,tint.g,tint.b,0.12),1.5)
	for i in range(8):
		var angle := float(i)*TAU/8.0
		var radial := Vector2.RIGHT.rotated(angle)
		draw_line(center+radial*99.0,center+radial*115.0,ink,2.5)
	match clampi(floor_index,1,7):
		1: # barrotes de prisión
			for i in range(-2,3):
				draw_line(center+Vector2(float(i)*15.0,-42.0),center+Vector2(float(i)*15.0,42.0),ink,3.0)
		2: # mandíbula de dientes
			for i in range(-3,4):
				var xx := float(i)*13.0
				draw_line(center+Vector2(xx,-28.0),center+Vector2(xx+6.0,-5.0),ink,3.0)
				draw_line(center+Vector2(xx,28.0),center+Vector2(xx+6.0,5.0),ink,3.0)
		3: # ojo que todo lo ve
			draw_arc(center,36.0,PI*0.10,PI*0.90,24,ink,3.0)
			draw_arc(center,36.0,PI*1.10,PI*1.90,24,ink,3.0)
			draw_circle(center,13.0,ink)
		4: # lápida y cruz
			draw_rect(Rect2(center-Vector2(27,39),Vector2(54,78)),ink,false,3.0)
			draw_line(center+Vector2(-19,-13),center+Vector2(19,-13),ink,3.0)
			draw_line(center+Vector2(0,-27),center+Vector2(0,24),ink,3.0)
		5: # ausencia en el centro de El Hueco
			draw_arc(center,40.0,0.38,PI*1.82,34,ink,4.0)
			for i in range(5):
				var a := _age*0.18+float(i)*TAU/5.0
				var p := center+Vector2.RIGHT.rotated(a)*53.0
				draw_line(p,p+Vector2.RIGHT.rotated(a)*12.0,ink,3.0)
		6: # oxido: ruedas dentadas quebradas
			for i in range(8):
				var angle := float(i)*TAU/8.0
				var direction := Vector2.RIGHT.rotated(angle)
				draw_line(center+direction*34.0,center+direction*47.0,ink,3.0)
			draw_arc(center,27.0,0.0,TAU,30,ink,3.0)
		_: # campana quebrada y badajo
			draw_arc(center+Vector2(0,-6),39.0,PI*1.1,PI*1.9,25,ink,4.0)
			draw_line(center+Vector2(-35,6),center+Vector2(35,6),ink,4.0)
			draw_line(center+Vector2(0,8),center+Vector2(0,32),ink,3.0)
			draw_circle(center+Vector2(0,32),6.0,ink)

func _draw_ismael_sigil() -> void:
	var center := room_rect.get_center()
	var palette := _floor_palette()
	var accent: Color = palette["light"]
	var alpha := 0.11
	if room_kind in ["jefe","minijefe","desafio","maldicion"]:
		alpha = 0.18
	var pulse := 1.0+sin(_age*1.35)*0.025
	draw_set_transform(center,0.0,Vector2(pulse,pulse))
	# Binding of Ismael identity mark: broken halo + vertical tear + lower hook.
	draw_arc(Vector2.ZERO,84.0,-PI*0.92,-PI*0.12,32,Color(accent.r,accent.g,accent.b,alpha),4.0)
	draw_arc(Vector2.ZERO,84.0,PI*0.08,PI*0.88,32,Color(accent.r,accent.g,accent.b,alpha),4.0)
	draw_line(Vector2(0,-58),Vector2(0,46),Color(accent.r,accent.g,accent.b,alpha*0.92),5.0)
	draw_line(Vector2(0,46),Vector2(18,66),Color(accent.r,accent.g,accent.b,alpha*0.92),5.0)
	draw_line(Vector2(18,66),Vector2(34,51),Color(accent.r,accent.g,accent.b,alpha*0.92),5.0)
	draw_circle(Vector2(0,-70),7.0,Color(accent.r,accent.g,accent.b,alpha*1.35))
	for side in [-1.0,1.0]:
		var sx: float = side*46.0
		draw_line(Vector2(sx,-24),Vector2(sx+side*18.0,-8),Color(accent.r,accent.g,accent.b,alpha*0.66),3.0)
		draw_line(Vector2(sx+side*18.0,-8),Vector2(sx,8),Color(accent.r,accent.g,accent.b,alpha*0.66),3.0)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)

	# Each floor corrupts the same symbol differently, so the world has one visual language.
	match clampi(floor_index,1,7):
		1:
			draw_arc(center,108.0,PI*0.12,PI*0.88,24,Color(accent.r,accent.g,accent.b,alpha*0.42),2.0)
		2:
			for side in [-1.0,1.0]:
				var p := center+Vector2(side*100.0,20.0)
				draw_line(p,p+Vector2(side*28.0,18.0),Color(accent.r,accent.g,accent.b,alpha*0.52),3.0)
		3:
			draw_arc(center,118.0,_age*0.08,_age*0.08+PI*1.18,28,Color(accent.r,accent.g,accent.b,alpha*0.45),2.0)
		4:
			for i in range(4):
				var a := PI*0.25+float(i)*PI*0.5
				var d := Vector2.RIGHT.rotated(a)
				draw_line(center+d*96.0,center+d*126.0,Color(accent.r,accent.g,accent.b,alpha*0.50),3.0)
		5:
			for i in range(5):
				var a := _age*0.10+TAU*float(i)/5.0
				draw_circle(center+Vector2.RIGHT.rotated(a)*112.0,4.5,Color(accent.r,accent.g,accent.b,alpha*0.72))
		6:
			for i in range(6):
				var a := TAU*float(i)/6.0
				draw_line(center+Vector2.RIGHT.rotated(a)*98.0,center+Vector2.RIGHT.rotated(a)*122.0,Color(accent.r,accent.g,accent.b,alpha*0.60),3.0)
		_:
			draw_arc(center,116.0,0.0,PI*1.70,32,Color(accent.r,accent.g,accent.b,alpha*0.53),2.0)

func _draw_debris() -> void:
	var debris_count := 10 if room_kind in ["recompensa","secreta","supersecreta","sacrificio"] else 28
	for i in range(debris_count):
		var sx := float((room_index*47+floor_index*29+i*71)%997)/997.0
		var sy := float((room_index*83+floor_index*41+i*43)%991)/991.0
		var p := room_rect.position+Vector2(room_rect.size.x*(0.05+sx*0.90),room_rect.size.y*(0.08+sy*0.84))
		var radius := 2.5+float(i%4)*1.6
		var stain := Color(0.12,0.035,0.028,0.28) if i%3==0 else Color(0.05,0.045,0.038,0.22)
		draw_circle(p,radius,stain)
		if i%4==0:
			var branch := Vector2(11.0+float(i%3)*3.0,4.0).rotated(float(i)*0.77)
			draw_line(p-branch*0.45,p+branch*0.55,Color(0.055,0.036,0.03,0.44),2.0)
			draw_line(p+branch*0.1,p+branch*0.1+Vector2(-branch.y,branch.x)*0.30,Color(0.055,0.036,0.03,0.36),1.5)
		if i%7==0:
			draw_circle(p+Vector2(4,-3),radius*1.8,Color(0.20,0.025,0.022,0.16))
			draw_circle(p+Vector2(-3,2),radius*1.1,Color(0.26,0.035,0.028,0.12))

func _draw_props() -> void:
	var points := [
		room_rect.position+Vector2(90,88),
		Vector2(room_rect.end.x-96,room_rect.position.y+96),
		Vector2(room_rect.position.x+112,room_rect.end.y-86),
		room_rect.end-Vector2(112,90)
	]
	for i in range(points.size()):
		var p: Vector2 = points[i]
		_draw_ellipse_shape(p+Vector2(4,9),Vector2(18,7),Color(0,0,0,0.34))
		if i%2==0:
			draw_circle(p,15.0,Color(0.16,0.14,0.13))
			draw_arc(p,15.0,PI,TAU,16,Color(0.35,0.29,0.22),3.0)
			draw_line(p+Vector2(-10,4),p+Vector2(8,-6),Color(0.07,0.06,0.055,0.7),2.0)
		else:
			draw_circle(p,13.0,Color(0.24,0.09,0.06))
			draw_rect(Rect2(p+Vector2(-9,-16),Vector2(18,6)),Color(0.36,0.16,0.09))
	if room_kind=="desafio":
		for ratio in [0.18,0.82]:
			var p := room_rect.position+room_rect.size*Vector2(ratio,0.28)
			draw_circle(p,10.0,Color(0.24,0.03,0.025))
			draw_colored_polygon(PackedVector2Array([p+Vector2(-5,-4),p+Vector2(0,-20),p+Vector2(6,-4)]),Color(0.82,0.23,0.06,0.70))
	if room_kind=="sacrificio":
		for ratio in [0.34,0.66]:
			var p := room_rect.position+room_rect.size*Vector2(ratio,0.34)
			draw_circle(p,8.0,Color(0.19,0.025,0.03))
			draw_line(p+Vector2(0,-16),p+Vector2(0,10),Color(0.38,0.08,0.08),4.0)
	if room_kind=="secreta" or room_kind=="supersecreta":
		for ratio in [0.22,0.78]:
			var p := room_rect.position+room_rect.size*Vector2(ratio,0.22)
			draw_circle(p,7.0,Color(0.12,0.13,0.10))
			draw_circle(p,3.0,Color(0.48,0.54,0.32,0.42))
	if room_kind=="tienda":
		for ratio in [0.31,0.50,0.69]:
			var p := room_rect.position+room_rect.size*Vector2(ratio,0.68)
			_draw_ellipse_shape(p+Vector2(0,6),Vector2(45,11),Color(0,0,0,0.24))
			draw_circle(p,4.0,Color(0.84,0.57,0.15,0.78))
	if room_kind=="jefe":
		for side in [-1.0,1.0]:
			var p := room_rect.get_center()+Vector2(side*room_rect.size.x*0.32,-room_rect.size.y*0.30)
			draw_circle(p,13.0,Color(0.12,0.04,0.025))
			draw_colored_polygon(PackedVector2Array([p+Vector2(-6,-7),p+Vector2(0,-28),p+Vector2(7,-7)]),Color(0.75,0.18,0.06,0.72))

# P6/P7 añaden detalles físicos NO COLISIONABLES, ligeros para Android.
# Se dibujan únicamente en las orillas, sin tapar disparos ni rutas.
func _draw_deep_floor_details() -> void:
	if floor_index < 6:
		return
	var ink: Color = _floor_palette()["light"]
	for i in range(8):
		var along := 0.11+float(i)*0.11
		var lower := i%2==0
		var position_y := room_rect.end.y-28.0 if lower else room_rect.position.y+30.0
		var p := Vector2(room_rect.position.x+room_rect.size.x*along,position_y)
		if floor_index == 6:
			# Canales corroídos, pernos y pequeñas pozas de óxido.
			draw_rect(Rect2(p-Vector2(28,5),Vector2(56,10)),Color(0.15,0.26,0.22,0.42))
			draw_line(p-Vector2(28,4),p+Vector2(28,4),Color(ink.r,ink.g,ink.b,0.20),1.6)
			for side in [-18.0,18.0]:
				draw_circle(p+Vector2(side,0),3.0,Color(0.48,0.28,0.15,0.60))
		else:
			# Ceniza suspendida y fisuras iluminadas alrededor del perímetro.
			var line_start := p-Vector2(22,0)
			var line_end := p+Vector2(22,0)
			draw_line(line_start,p+Vector2(-4,7),Color(ink.r,ink.g,ink.b,0.23),2.1)
			draw_line(p+Vector2(-4,7),line_end,Color(ink.r,ink.g,ink.b,0.17),2.1)
			draw_circle(p+Vector2(0,-7),2.0,Color(ink.r,ink.g,ink.b,0.32))

func _draw_wall_torches() -> void:
	var flicker := 0.86 + sin(_age*7.0)*0.08 + sin(_age*11.3)*0.04
	var flame: Color = _floor_palette()["light"]
	var torch_y := room_rect.position.y + 22.0
	for ratio in [0.22,0.78]:
		var p := Vector2(room_rect.position.x+room_rect.size.x*ratio,torch_y)
		draw_rect(Rect2(p+Vector2(-4,-5),Vector2(8,22)),Color(0.10,0.055,0.025))
		draw_colored_polygon(PackedVector2Array([p+Vector2(-7,-6),p+Vector2(0,-28*flicker),p+Vector2(8,-5),p+Vector2(0,5)]),Color(flame.r,flame.g,flame.b,0.76))
		var inner_flame := flame.lightened(0.30)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-4,-6),p+Vector2(0,-20*flicker),p+Vector2(5,-5),p+Vector2(0,1)]),Color(inner_flame.r,inner_flame.g,inner_flame.b,0.90))
		draw_circle(p+Vector2(0,-10),34.0,Color(flame.r,flame.g,flame.b,0.060))

func _draw_light_pools() -> void:
	var center := room_rect.get_center()
	var light: Color = _floor_palette()["light"]
	for radius in [290.0,220.0,155.0]:
		var alpha := 0.018 if radius>250.0 else (0.026 if radius>180.0 else 0.036)
		draw_circle(center,radius,Color(light.r,light.g,light.b,alpha))
	for ratio in [0.22,0.78]:
		var p := Vector2(room_rect.position.x+room_rect.size.x*ratio,room_rect.position.y+58.0)
		for r in [110.0,80.0,52.0]:
			var a := 0.018 if r>100.0 else (0.028 if r>70.0 else 0.042)
			draw_circle(p,r,Color(light.r,light.g,light.b,a))

# Motas y ceniza en movimiento, deterministas y sin nodos/partículas nuevas.
# Cada piso tiene tono y velocidad propios, con un coste constante.
func _draw_airborne_motes() -> void:
	var area_width := room_rect.size.x
	var area_height := room_rect.size.y
	if area_width < 100.0 or area_height < 100.0:
		return
	var palette: Dictionary = _floor_palette()
	var light: Color = palette["light"]
	var count := 23 if room_kind == "jefe" else 16
	var seed := floor_index*383+room_index*137+room_kind.length()*61
	for i in range(count):
		var marker := seed + i*173
		var x_ratio := float(posmod(marker*29+31,991))/991.0
		var y_ratio := float(posmod(marker*47+113,983))/983.0
		var direction := -1.0 if floor_index >= 3 else 1.0
		var speed_value := 6.0+float(posmod(marker,13))
		var x_drift := sin(_age*0.8+float(i)*2.1)*8.0
		var y_motion := fposmod(y_ratio*area_height+_age*speed_value*direction,area_height)
		var point := room_rect.position+Vector2(x_ratio*area_width+x_drift,y_motion)
		var pulse := 0.52+0.48*sin(_age*1.6+float(i)*1.9)
		var alpha := (0.12 if floor_index == 5 else 0.16)*(0.50+pulse*0.50)
		var radius := 0.9+float(posmod(marker,5))*0.35
		draw_circle(point,radius,Color(light.r,light.g,light.b,alpha))
		if posmod(i,4) == 0:
			draw_line(point,point+Vector2(-0.9,-4.0*direction),Color(light.r,light.g,light.b,alpha*0.57),1.1)
	if room_kind in ["jefe","minijefe"]:
		var center := room_rect.get_center()
		var breathe := 0.5+sin(_age*1.5)*0.5
		draw_arc(center,96.0+breathe*13.0,0.12,PI-0.12,42,Color(light.r,light.g,light.b,0.11+breathe*0.06),2.4)

func _draw_edge_shadows() -> void:
	var depth := 34.0
	draw_rect(Rect2(room_rect.position,Vector2(room_rect.size.x,depth)),Color(0,0,0,0.22))
	draw_rect(Rect2(Vector2(room_rect.position.x,room_rect.end.y-depth),Vector2(room_rect.size.x,depth)),Color(0,0,0,0.14))
	draw_rect(Rect2(room_rect.position,Vector2(depth,room_rect.size.y)),Color(0,0,0,0.12))
	draw_rect(Rect2(Vector2(room_rect.end.x-depth,room_rect.position.y),Vector2(depth,room_rect.size.y)),Color(0,0,0,0.12))

func _draw_ellipse_shape(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU*float(i)/24.0
		points.append(center+Vector2(cos(angle)*radii.x,sin(angle)*radii.y))
	draw_colored_polygon(points,color)

# Piloto visual: la cámara inicial conserva las mismas dimensiones, accesos y colisiones.
# La piedra, juntas y grietas son exclusivamente decorativas.
func _draw_hollow_pilot_floor() -> void:
	var base := Color("#37343a")
	draw_rect(room_rect,Color("#26232a"))
	var tile_size := Vector2(76.0,58.0)
	var rows := ceili(room_rect.size.y/tile_size.y)
	var cols := ceili(room_rect.size.x/tile_size.x)+1
	for row in range(rows):
		var offset := tile_size.x*0.5 if row%2==1 else 0.0
		for col in range(cols):
			var p := room_rect.position+Vector2(col*tile_size.x-offset,row*tile_size.y)
			var tile := Rect2(p,tile_size).intersection(room_rect)
			if tile.size.x < 6.0 or tile.size.y < 6.0:
				continue
			var variation := float(posmod(col*17+row*23+room_index*3,7))/105.0
			var face := tile.grow(-2.0)
			draw_rect(face,base.lightened(variation) if (col+row)%2==0 else base.darkened(variation))
			draw_rect(Rect2(face.position+Vector2(2,2),Vector2(face.size.x-4,2)),Color("#59535a"))
			draw_rect(Rect2(Vector2(face.position.x+2,face.end.y-4),Vector2(face.size.x-4,2)),Color("#252229"))
			if posmod(col*11+row*7,9)==0 and face.size.x>32 and face.size.y>30:
				var q := face.position+face.size*0.40
				draw_polyline(PackedVector2Array([q+Vector2(-11,-7),q+Vector2(-4,-7),q+Vector2(-4,1),q+Vector2(5,1),q+Vector2(5,9)]),Color("#252229"),2.0)
	var edge := room_rect.grow(-10.0)
	draw_rect(edge,Color("#74604c"),false,3.0)
	draw_rect(edge.grow(-5.0),Color("#4d4545"),false,2.0)
	# Motivo quebrado de la marca del Hueco; poco contraste para que no parezca un peligro.
	var center := room_rect.get_center()
	var ink := Color(0.65,0.51,0.34,0.22)
	draw_arc(center,78.0,-PI*0.85,PI*0.2,24,ink,4.0)
	draw_arc(center,78.0,PI*0.35,PI*1.02,18,ink,4.0)
	draw_line(center+Vector2(0,-44),center+Vector2(0,42),ink,4.0)
	draw_line(center+Vector2(-13,24),center+Vector2(0,42),ink,4.0)
	draw_line(center+Vector2(13,24),center+Vector2(0,42),ink,4.0)
