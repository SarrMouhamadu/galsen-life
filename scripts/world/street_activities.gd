extends Node3D
## Activités vivantes de jeunesse dans les rues de Dakar :
## - Football de rue (Navétanes / 2v2 avec ballon, passes, tirs et petits buts)
## - Basketball de rue (Streetball 3x3 avec panier, panneau, dribbles et tirs paraboliques)
## - Skateboarding (skateurs avec planches 3D, slalom, rampe, ollies et kickflips)
## - Lutte sénégalaise de quartier (Mbappat / entraînement Lamb : cercle de sable, bàkk, lutte et spectateurs)

const Mk = preload("res://scripts/util/mk.gd")
const RealCharacter = preload("res://scripts/util/real_character.gd")

const ACTIVE_RANGE := 95.0
const FULL_ANIM_RANGE := 38.0
const DYNAMIC_RECYCLE_DIST := 115.0

const FOOT_SHOUTS := ["Passe ! Passe !", "Balle bi !", "GOOOAL !", "Joli dribble !", "Tire ! Tire !"]
const BASKET_SHOUTS := ["3 points !", "Swish !", "Rebond !", "Défends !", "Allez Dakar !"]
const SKATE_SHOUTS := ["Ollie !", "Kickflip !", "Galsen Skate !", "Propre !", "360 !"]
const LUTTE_SHOUTS := ["Bàkk ! Bàkk !", "Daan ko !", "Mbappat !", "Bàyyi ko !", "Woy ! Champion !"]

var main = null
var _spots: Array = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 221
	if main == null or main.city == null:
		return
	_spawn_all_spots()


func _spawn_all_spots() -> void:
	var places: Dictionary = main.city.places
	# 1. Place de l'Indépendance (juste autour de l'esplanade centrale, visibles immédiatement)
	if places.has("Place de l'Indépendance"):
		var p: Vector3 = places["Place de l'Indépendance"]
		_spawn_football_spot(_safe_pos(p + Vector3(18.0, 0.0, -14.0)), 0.0)
		_spawn_basketball_spot(_safe_pos(p + Vector3(-18.0, 0.0, -14.0)), 0.0)
		_spawn_skate_spot(_safe_pos(p + Vector3(0.0, 0.0, 18.0)), 0.0)
		_spawn_lutte_spot(_safe_pos(p + Vector3(20.0, 0.0, 15.0)))

	# 2. Marché Sandaga (foot + lutte)
	if places.has("Marché Sandaga"):
		var p: Vector3 = places["Marché Sandaga"]
		_spawn_lutte_spot(_safe_pos(p + Vector3(-16.0, 0.0, -14.0)))
		_spawn_football_spot(_safe_pos(p + Vector3(18.0, 0.0, -16.0)), 0.4)

	# 3. Marché Tilène / Médina (basket + foot)
	if places.has("Marché Tilène"):
		var p: Vector3 = places["Marché Tilène"]
		_spawn_basketball_spot(_safe_pos(p + Vector3(16.0, 0.0, -14.0)), PI * 0.5)
		_spawn_lutte_spot(_safe_pos(p + Vector3(-16.0, 0.0, 14.0)))

	# 4. Gare routière Petersen & Gare de Dakar (skate + basket)
	if places.has("Gare routière Petersen"):
		var p: Vector3 = places["Gare routière Petersen"]
		_spawn_skate_spot(_safe_pos(p + Vector3(14.0, 0.0, 14.0)), 0.2)
		_spawn_football_spot(_safe_pos(p + Vector3(-16.0, 0.0, -12.0)), -0.3)
	if places.has("Gare de Dakar"):
		var p: Vector3 = places["Gare de Dakar"]
		_spawn_skate_spot(_safe_pos(p + Vector3(-16.0, 0.0, 16.0)), 0.1)
		_spawn_basketball_spot(_safe_pos(p + Vector3(16.0, 0.0, 14.0)), 0.0)

	# 5. Grande Mosquée & Marché Kermel
	if places.has("Grande Mosquée"):
		var p: Vector3 = places["Grande Mosquée"]
		_spawn_football_spot(_safe_pos(p + Vector3(18.0, 0.0, 16.0)), 0.0)
	if places.has("Marché Kermel"):
		var p: Vector3 = places["Marché Kermel"]
		_spawn_skate_spot(_safe_pos(p + Vector3(14.0, 0.0, -14.0)), -0.2)

	# 6. Porte du Millénaire / Corniche (skate + basket)
	if places.has("Porte du Millénaire"):
		var p: Vector3 = places["Porte du Millénaire"]
		_spawn_skate_spot(_safe_pos(p + Vector3(-16.0, 0.0, 18.0)), -0.4)
		_spawn_basketball_spot(_safe_pos(p + Vector3(16.0, 0.0, -16.0)), 0.2)

	# 7. Stade Iba Mar Diop (foot de rue + mbappat)
	if places.has("Stade Iba Mar Diop"):
		var p: Vector3 = places["Stade Iba Mar Diop"]
		_spawn_football_spot(_safe_pos(p + Vector3(20.0, 0.0, -14.0)), 0.3)
		_spawn_lutte_spot(_safe_pos(p + Vector3(-20.0, 0.0, -16.0)))

	# 8. 4 spots dynamiques qui se replacent automatiquement dans le quartier du joueur
	# pour qu'il y ait TOUJOURS foot, basket, skate et lutte près de toi où que tu ailles !
	var pp: Vector3 = main.player.global_position if main.player else Vector3.ZERO
	_spawn_football_spot(_find_dynamic_spot(pp, 0.0), 0.0, true)
	_spawn_basketball_spot(_find_dynamic_spot(pp, PI * 0.5), 0.0, true)
	_spawn_skate_spot(_find_dynamic_spot(pp, PI), 0.0, true)
	_spawn_lutte_spot(_find_dynamic_spot(pp, PI * 1.5), true)


func _find_dynamic_spot(around: Vector3, angle_hint: float) -> Vector3:
	var best := around + Vector3(cos(angle_hint) * 34.0, 0.0, sin(angle_hint) * 34.0)
	if main.city != null and main.city.get("node_pos") != null and not main.city.node_pos.is_empty():
		var nodes: PackedVector3Array = main.city.node_pos
		var n_count := nodes.size()
		var best_score := 999999.0
		var desired := around + Vector3(cos(angle_hint) * 42.0, 0.0, sin(angle_hint) * 42.0)
		for _k in 24:
			var idx := _rng.randi() % n_count
			var np: Vector3 = nodes[idx]
			var d := Vector2(np.x - around.x, np.z - around.z).length()
			if d < 24.0 or d > 72.0:
				continue
			var sc := Vector2(np.x - desired.x, np.z - desired.z).length()
			if sc < best_score:
				best_score = sc
				best = np
	return _safe_pos(best)


func _safe_pos(pos: Vector3) -> Vector3:
	if main.city.has_method("off_road"):
		var n := Vector3(1.0, 0.0, 0.0)
		var res: Vector3 = main.city.off_road(pos, n, 4.0)
		res.y = 0.0
		return res
	return Vector3(pos.x, 0.0, pos.z)


func _make_bubble(parent: Node3D, text: String = "") -> Label3D:
	var lb := Label3D.new()
	lb.text = text
	lb.position = Vector3(0, 2.25, 0)
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.font_size = 24
	lb.pixel_size = 0.0042
	lb.outline_size = 6
	lb.modulate = Color(1.0, 0.96, 0.85)
	lb.visible = false
	parent.add_child(lb)
	return lb


func _make_ball(parent: Node3D, radius: float, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = radius
	sph.height = radius * 2.0
	sph.radial_segments = 12
	sph.rings = 8
	mi.mesh = sph
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.45
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _make_skateboard(parent: Node3D, deck_color: Color) -> Node3D:
	var board := Node3D.new()
	parent.add_child(board)
	# Deck principal + grip noir
	Mk.box(board, Vector3(0.24, 0.025, 0.82), Vector3(0, 0.075, 0), deck_color, false)
	Mk.box(board, Vector3(0.22, 0.008, 0.78), Vector3(0, 0.09, 0), Color("18181b"), false)
	# Nose & tail légèrement relevés
	var nose := Mk.box(board, Vector3(0.23, 0.022, 0.14), Vector3(0, 0.095, -0.44), deck_color, false)
	nose.rotation.x = 0.28
	var tail := Mk.box(board, Vector3(0.23, 0.022, 0.14), Vector3(0, 0.095, 0.44), deck_color, false)
	tail.rotation.x = -0.28
	# 2 trucks + 4 roues colorées
	for z_off in [-0.26, 0.26]:
		Mk.box(board, Vector3(0.22, 0.025, 0.04), Vector3(0, 0.045, z_off), Color("cbd5e1"), false)
		for x_off in [-0.11, 0.11]:
			var w := Mk.cyl(board, 0.032, 0.032, 0.028, Vector3(x_off, 0.032, z_off), Color("facc15"), false, 8)
			w.rotation.z = PI * 0.5
	return board


# --- 1. FOOTBALL DE RUE (NAVÉTANES) -------------------------------------------

func _spawn_football_spot(center: Vector3, yaw: float, is_dynamic := false) -> void:
	var root := Node3D.new()
	root.name = "StreetFootball"
	root.position = center
	root.rotation.y = yaw
	add_child(root)

	# Petit terrain poussière/sable tassé + lignes blanches
	Mk.box(root, Vector3(13.0, 0.03, 8.5), Vector3(0, 0.015, 0), Color("c9a875"), false)
	Mk.box(root, Vector3(0.08, 0.04, 8.0), Vector3(0, 0.02, 0), Color("f8fafc"), false)
	# 2 petits buts de quartier (poteaux rouge/blanc)
	for side in [-1.0, 1.0]:
		var gx: float = side * 6.0
		Mk.cyl(root, 0.045, 0.045, 1.5, Vector3(gx, 0.75, -1.2), Color("ef4444"), false, 6)
		Mk.cyl(root, 0.045, 0.045, 1.5, Vector3(gx, 0.75, 1.2), Color("ef4444"), false, 6)
		var bar := Mk.cyl(root, 0.045, 0.045, 2.48, Vector3(gx, 1.5, 0.0), Color("f8fafc"), false, 6)
		bar.rotation.x = PI * 0.5

	var ball := _make_ball(root, 0.14, Color("f8fafc"))
	ball.position = Vector3(0, 0.16, 0)

	var models := ["footballeur1", "footballeur2", "footballeur3", "homme_afro"]
	var homes := [
		Vector3(-3.2, 0.0, -1.8),
		Vector3(-2.6, 0.0, 2.0),
		Vector3(3.2, 0.0, 1.8),
		Vector3(2.6, 0.0, -2.0),
	]
	var actors: Array = []
	for i in 4:
		var holder := Node3D.new()
		holder.position = homes[i]
		root.add_child(holder)
		var ch = RealCharacter.create(holder, models[i], 300 + i * 7 + _spots.size() * 19)
		var bub := _make_bubble(holder)
		actors.append({"node": holder, "char": ch, "home": homes[i], "bubble": bub, "bub_t": 0.0})

	_spots.append({
		"type": "football",
		"root": root,
		"pos": center,
		"actors": actors,
		"ball": ball,
		"ball_from": homes[0],
		"ball_to": homes[1],
		"ball_t": 0.0,
		"ball_dur": 0.9,
		"carrier": 0,
		"shout_t": _rng.randf_range(2.0, 6.0),
		"phase": _rng.randf_range(0.0, TAU),
		"active": true,
		"dynamic": is_dynamic,
	})


# --- 2. BASKETBALL DE RUE (STREETBALL) ----------------------------------------

func _spawn_basketball_spot(center: Vector3, yaw: float, is_dynamic := false) -> void:
	var root := Node3D.new()
	root.name = "StreetBasketball"
	root.position = center
	root.rotation.y = yaw
	add_child(root)

	# Sol de terrain de streetball + raquette
	Mk.box(root, Vector3(11.0, 0.03, 9.0), Vector3(0, 0.015, 0), Color("334155"), false)
	Mk.box(root, Vector3(4.2, 0.035, 3.8), Vector3(0, 0.02, -2.5), Color("b45309"), false)

	# Poteau + panneau + arceau orange + filet blanc
	var hoop_z := -4.1
	Mk.cyl(root, 0.09, 0.11, 3.3, Vector3(0, 1.65, hoop_z - 0.55), Color("475569"), false, 8)
	Mk.box(root, Vector3(0.12, 0.12, 0.65), Vector3(0, 3.15, hoop_z - 0.25), Color("475569"), false)
	Mk.box(root, Vector3(1.65, 1.05, 0.06), Vector3(0, 3.25, hoop_z), Color("f8fafc"), false)
	Mk.box(root, Vector3(0.55, 0.42, 0.07), Vector3(0, 3.05, hoop_z + 0.01), Color("dc2626"), false)
	var rim_pos := Vector3(0, 2.85, hoop_z + 0.35)
	Mk.box(root, Vector3(0.46, 0.05, 0.46), rim_pos, Color("ea580c"), false)
	Mk.cyl(root, 0.21, 0.14, 0.42, rim_pos - Vector3(0, 0.23, 0), Color("e2e8f0"), false, 8)

	var ball := _make_ball(root, 0.14, Color("ea580c"))
	ball.position = Vector3(0, 1.0, 1.5)

	var models := ["homme_afro", "homme_ville", "footballeur2", "femme_ville"]
	var homes := [
		Vector3(0.0, 0.0, 2.2),
		Vector3(-2.8, 0.0, 0.4),
		Vector3(2.8, 0.0, 0.4),
		Vector3(0.0, 0.0, -1.2),
	]
	var actors: Array = []
	for i in 4:
		var holder := Node3D.new()
		holder.position = homes[i]
		root.add_child(holder)
		var ch = RealCharacter.create(holder, models[i], 400 + i * 11 + _spots.size() * 23)
		var bub := _make_bubble(holder)
		actors.append({"node": holder, "char": ch, "home": homes[i], "bubble": bub, "bub_t": 0.0})

	_spots.append({
		"type": "basketball",
		"root": root,
		"pos": center,
		"actors": actors,
		"ball": ball,
		"rim": rim_pos,
		"shooter": 0,
		"state": "dribble",
		"state_t": 0.0,
		"shot_from": Vector3(0, 1.8, 2.0),
		"shout_t": _rng.randf_range(2.5, 6.5),
		"phase": _rng.randf_range(0.0, TAU),
		"active": true,
		"dynamic": is_dynamic,
	})


# --- 3. SKATEBOARDING (GALSEN SKATE) ------------------------------------------

func _spawn_skate_spot(center: Vector3, yaw: float, is_dynamic := false) -> void:
	var root := Node3D.new()
	root.name = "StreetSkate"
	root.position = center
	root.rotation.y = yaw
	add_child(root)

	# Petit module de street-skate : rampe béton + rail métallique jaune
	Mk.box(root, Vector3(3.4, 0.42, 1.8), Vector3(0, 0.21, 0), Color("64748b"), false)
	var ramp_l := Mk.box(root, Vector3(1.6, 0.1, 1.8), Vector3(-2.35, 0.21, 0), Color("94a3b8"), false)
	ramp_l.rotation.z = 0.26
	var ramp_r := Mk.box(root, Vector3(1.6, 0.1, 1.8), Vector3(2.35, 0.21, 0), Color("94a3b8"), false)
	ramp_r.rotation.z = -0.26
	Mk.cyl(root, 0.035, 0.035, 3.2, Vector3(0, 0.62, 0.0), Color("facc15"), false, 6).rotation.z = PI * 0.5
	Mk.cyl(root, 0.035, 0.035, 0.24, Vector3(-1.3, 0.5, 0.0), Color("475569"), false, 6)
	Mk.cyl(root, 0.035, 0.035, 0.24, Vector3(1.3, 0.5, 0.0), Color("475569"), false, 6)

	var models := ["homme_ville", "homme_afro", "femme_ville"]
	var deck_colors := [Color("ef4444"), Color("10b981"), Color("3b82f6")]
	var actors: Array = []
	for i in 3:
		var holder := Node3D.new()
		root.add_child(holder)
		var board := _make_skateboard(holder, deck_colors[i])
		var rider := Node3D.new()
		rider.position = Vector3(0, 0.11, 0)
		holder.add_child(rider)
		var ch = RealCharacter.create(rider, models[i], 500 + i * 13 + _spots.size() * 29)
		ch.rotation.y = PI * 0.42 # posture de profil sur le skate
		var bub := _make_bubble(holder)
		actors.append({
			"node": holder,
			"rider": rider,
			"board": board,
			"char": ch,
			"angle": i * TAU / 3.0,
			"radius_x": 5.8 + i * 0.9,
			"radius_z": 3.2 + i * 0.65,
			"speed": 0.58 + i * 0.08,
			"trick_t": 0.0,
			"trick_cd": _rng.randf_range(2.0, 5.0),
			"bubble": bub,
			"bub_t": 0.0,
		})

	_spots.append({
		"type": "skate",
		"root": root,
		"pos": center,
		"actors": actors,
		"shout_t": _rng.randf_range(3.0, 7.0),
		"active": true,
		"dynamic": is_dynamic,
	})


# --- 4. LUTTE SÉNÉGALAISE DE QUARTIER (MBAPPAT / LAMB) ------------------------

func _spawn_lutte_spot(center: Vector3, is_dynamic := false) -> void:
	var root := Node3D.new()
	root.name = "StreetLutte"
	root.position = center
	add_child(root)

	# Cercle de sable doré (Mbappat) + bordure corde/pneus
	Mk.cyl(root, 4.6, 4.7, 0.05, Vector3(0, 0.025, 0), Color("e5c185"), false, 18)
	Mk.cyl(root, 4.85, 4.9, 0.03, Vector3(0, 0.015, 0), Color("b45309"), false, 18)
	# Tam-tam sabar posé au bord du cercle
	Mk.cyl(root, 0.18, 0.12, 0.68, Vector3(0, 0.34, -4.3), Color("92400e"), false, 8)
	Mk.cyl(root, 0.19, 0.19, 0.04, Vector3(0, 0.69, -4.3), Color("fef3c7"), false, 8)

	var actors: Array = []
	# 2 lutteurs au centre
	var w_models := ["lutteur1", "lutteur2"]
	for i in 2:
		var holder := Node3D.new()
		holder.position = Vector3(-1.6 if i == 0 else 1.6, 0.04, 0.0)
		root.add_child(holder)
		var ch = RealCharacter.create(holder, w_models[i], 600 + i * 5 + _spots.size() * 17)
		var bub := _make_bubble(holder)
		actors.append({"node": holder, "char": ch, "role": "wrestler", "side": -1.0 if i == 0 else 1.0, "bubble": bub, "bub_t": 0.0})

	# 3 jeunes spectateurs / griot autour du cercle
	var spec_models := ["homme_tunique", "femme_robe", "homme_afro"]
	var spec_angles := [-PI * 0.5, 0.55, PI - 0.55]
	for i in 3:
		var ang: float = spec_angles[i]
		var holder := Node3D.new()
		holder.position = Vector3(cos(ang) * 5.0, 0.0, sin(ang) * 5.0)
		holder.rotation.y = atan2(-holder.position.x, -holder.position.z) + PI
		root.add_child(holder)
		var ch = RealCharacter.create(holder, spec_models[i], 700 + i * 9 + _spots.size() * 31)
		var bub := _make_bubble(holder)
		actors.append({"node": holder, "char": ch, "role": "spectator", "bubble": bub, "bub_t": 0.0})

	_spots.append({
		"type": "lutte",
		"root": root,
		"pos": center,
		"actors": actors,
		"phase": _rng.randf_range(0.0, 14.0),
		"shout_t": _rng.randf_range(2.0, 5.5),
		"active": true,
		"dynamic": is_dynamic,
	})


# --- MISE À JOUR & ANIMATIONS -------------------------------------------------

func _process(delta: float) -> void:
	if main == null or main.player == null or _spots.is_empty():
		return
	var pp: Vector3 = main.player.global_position
	for idx in _spots.size():
		var spot: Dictionary = _spots[idx]
		var dist := Vector2(spot["pos"].x - pp.x, spot["pos"].z - pp.z).length()
		if spot.get("dynamic", false) and dist > DYNAMIC_RECYCLE_DIST:
			var np := _find_dynamic_spot(pp, float(idx % 4) * PI * 0.5 + _rng.randf_range(-0.4, 0.4))
			spot["pos"] = np
			spot["root"].position = np
			dist = Vector2(np.x - pp.x, np.z - pp.z).length()
		var is_active := dist <= ACTIVE_RANGE
		if spot["active"] != is_active:
			spot["active"] = is_active
			spot["root"].visible = is_active
			spot["root"].process_mode = Node.PROCESS_MODE_INHERIT if is_active else Node.PROCESS_MODE_DISABLED
		if not is_active:
			continue
		var hz := 0.0 if dist <= FULL_ANIM_RANGE else (10.0 if dist <= 65.0 else 4.0)
		for a in spot["actors"]:
			if is_instance_valid(a["char"]):
				a["char"].set_anim_rate(hz)
			if a["bub_t"] > 0.0:
				a["bub_t"] -= delta
				if a["bub_t"] <= 0.0 and is_instance_valid(a["bubble"]):
					a["bubble"].visible = false

		match spot["type"]:
			"football":
				_update_football(spot, delta)
			"basketball":
				_update_basketball(spot, delta)
			"skate":
				_update_skate(spot, delta)
			"lutte":
				_update_lutte(spot, delta)


func _say(actor: Dictionary, msg: String, dur := 2.6) -> void:
	if is_instance_valid(actor["bubble"]):
		actor["bubble"].text = msg
		actor["bubble"].visible = true
		actor["bub_t"] = dur


func _face_local(node: Node3D, target: Vector3) -> void:
	var d := Vector2(target.x - node.position.x, target.z - node.position.z)
	if d.length() > 0.05:
		node.rotation.y = atan2(-d.x, -d.y)


func _update_football(spot: Dictionary, delta: float) -> void:
	spot["phase"] += delta
	var actors: Array = spot["actors"]
	spot["ball_t"] += delta / spot["ball_dur"]
	if spot["ball_t"] >= 1.0:
		spot["ball_t"] = 0.0
		var next_idx: int = (spot["carrier"] + _rng.randi_range(1, 3)) % actors.size()
		spot["ball_from"] = actors[spot["carrier"]]["node"].position
		spot["ball_to"] = actors[next_idx]["node"].position
		spot["ball_dur"] = _rng.randf_range(0.75, 1.35)
		actors[spot["carrier"]]["char"].play_clip("kick", 0.1, 1.25)
		spot["carrier"] = next_idx

	var t: float = clampf(spot["ball_t"], 0.0, 1.0)
	var bpos: Vector3 = spot["ball_from"].lerp(spot["ball_to"], t)
	bpos.y = 0.16 + sin(t * PI) * 0.75
	spot["ball"].position = bpos
	spot["ball"].rotate_x(delta * 8.0)

	var ph: float = spot["phase"]
	for i in actors.size():
		var a: Dictionary = actors[i]
		var home: Vector3 = a["home"]
		var offset := Vector3(sin(ph * 1.4 + i * 1.7) * 1.6, 0.0, cos(ph * 1.1 + i * 2.1) * 1.4)
		var target := home + offset
		var diff: Vector3 = target - a["node"].position
		var spd := minf(diff.length() * 2.2, 3.6)
		if diff.length() > 0.08:
			a["node"].position += diff.normalized() * spd * delta
		_face_local(a["node"], bpos)
		if i == spot["carrier"] and t < 0.25:
			continue
		a["char"].locomote(spd)

	spot["shout_t"] -= delta
	if spot["shout_t"] <= 0.0:
		spot["shout_t"] = _rng.randf_range(3.5, 7.5)
		_say(actors[_rng.randi() % actors.size()], FOOT_SHOUTS[_rng.randi() % FOOT_SHOUTS.size()])


func _update_basketball(spot: Dictionary, delta: float) -> void:
	spot["phase"] += delta
	spot["state_t"] += delta
	var actors: Array = spot["actors"]
	var rim: Vector3 = spot["rim"]
	var shooter_a: Dictionary = actors[spot["shooter"]]
	var shooter_pos: Vector3 = shooter_a["node"].position

	if spot["state"] == "dribble":
		# Dribble rapide au sol devant le tireur
		var bounce := absf(sin(spot["state_t"] * 9.0))
		spot["ball"].position = shooter_pos + Vector3(0.32, 0.15 + bounce * 0.85, -0.35)
		if spot["state_t"] >= 2.2:
			spot["state"] = "shoot"
			spot["state_t"] = 0.0
			spot["shot_from"] = shooter_pos + Vector3(0.0, 1.9, 0.0)
			shooter_a["char"].play_clip("jump", 0.1, 1.15)
	elif spot["state"] == "shoot":
		var t: float = clampf(spot["state_t"] / 0.95, 0.0, 1.0)
		var p: Vector3 = spot["shot_from"].lerp(rim, t)
		p.y += sin(t * PI) * 1.65
		spot["ball"].position = p
		if t >= 1.0:
			spot["state"] = "drop"
			spot["state_t"] = 0.0
	else:
		# Ballon retombe à travers le filet puis passe au prochain joueur
		var t: float = clampf(spot["state_t"] / 0.7, 0.0, 1.0)
		var next_s: int = (spot["shooter"] + 1) % actors.size()
		var land: Vector3 = actors[next_s]["node"].position + Vector3(0.25, 0.15, -0.25)
		var p: Vector3 = rim.lerp(land, t)
		p.y = lerpf(rim.y, 0.15, t * t)
		spot["ball"].position = p
		if t >= 1.0:
			spot["shooter"] = next_s
			spot["state"] = "dribble"
			spot["state_t"] = 0.0

	var ph: float = spot["phase"]
	for i in actors.size():
		var a: Dictionary = actors[i]
		var home: Vector3 = a["home"]
		var offset := Vector3(cos(ph * 1.3 + i * 1.5) * 1.25, 0.0, sin(ph * 1.0 + i * 2.0) * 1.0)
		var target := home + offset
		var diff: Vector3 = target - a["node"].position
		var spd := minf(diff.length() * 2.0, 2.8)
		if diff.length() > 0.08:
			a["node"].position += diff.normalized() * spd * delta
		_face_local(a["node"], rim if i == spot["shooter"] else spot["ball"].position)
		if i == spot["shooter"] and spot["state"] == "shoot" and spot["state_t"] < 0.45:
			continue
		a["char"].locomote(spd)

	spot["shout_t"] -= delta
	if spot["shout_t"] <= 0.0:
		spot["shout_t"] = _rng.randf_range(3.5, 7.5)
		_say(actors[_rng.randi() % actors.size()], BASKET_SHOUTS[_rng.randi() % BASKET_SHOUTS.size()])


func _update_skate(spot: Dictionary, delta: float) -> void:
	var actors: Array = spot["actors"]
	for a in actors:
		a["angle"] += a["speed"] * delta
		var ang: float = a["angle"]
		var rx: float = a["radius_x"]
		var rz: float = a["radius_z"]
		var pos := Vector3(cos(ang) * rx, 0.0, sin(ang) * rz)
		var vel := Vector3(-sin(ang) * rx * a["speed"], 0.0, cos(ang) * rz * a["speed"])
		a["node"].position = pos
		a["node"].rotation.y = atan2(-vel.x, -vel.z)

		# Ollie / Kickflip périodique
		a["trick_cd"] -= delta
		if a["trick_cd"] <= 0.0 and a["trick_t"] <= 0.0:
			a["trick_t"] = 0.65
			a["trick_cd"] = _rng.randf_range(3.2, 6.5)
			a["char"].play_clip("jump", 0.08, 1.25)

		if a["trick_t"] > 0.0:
			a["trick_t"] -= delta
			var p := clampf(1.0 - a["trick_t"] / 0.65, 0.0, 1.0)
			var h := sin(p * PI) * 0.72
			a["board"].position.y = h
			a["rider"].position.y = 0.11 + h
			a["board"].rotation.z = sin(p * PI) * TAU # kickflip rotation!
			a["board"].rotation.x = sin(p * PI) * 0.35
		else:
			a["board"].position.y = 0.0
			a["rider"].position.y = 0.11
			a["board"].rotation = Vector3.ZERO
			# Glisse avec léger carving
			a["node"].rotation.z = sin(ang * 2.0) * 0.08
			a["char"].play_clip("idle", 0.25, 0.8)

	spot["shout_t"] -= delta
	if spot["shout_t"] <= 0.0:
		spot["shout_t"] = _rng.randf_range(4.0, 8.0)
		_say(actors[_rng.randi() % actors.size()], SKATE_SHOUTS[_rng.randi() % SKATE_SHOUTS.size()])


func _update_lutte(spot: Dictionary, delta: float) -> void:
	spot["phase"] = fmod(spot["phase"] + delta, 14.0)
	var ph: float = spot["phase"]
	var actors: Array = spot["actors"]
	for a in actors:
		if a["role"] == "spectator":
			a["char"].play_clip("dance" if ph < 5.0 else "talk", 0.25, 1.05)
			continue
		var s: float = a["side"]
		if ph < 4.5:
			# Phase 1 : Bàkk (danse rythmée d'intimidation)
			var ang := ph * 1.1 + (0.0 if s < 0.0 else PI)
			a["node"].position = Vector3(cos(ang) * 2.2, 0.04, sin(ang) * 2.2)
			_face_local(a["node"], Vector3.ZERO)
			a["char"].play_clip("dance", 0.2, 1.15)
		elif ph < 9.0:
			# Phase 2 : Garde circulaire face à face
			var ang := (ph - 4.5) * 0.7 + (0.0 if s < 0.0 else PI)
			a["node"].position = Vector3(cos(ang) * 1.35, 0.04, sin(ang) * 1.35)
			_face_local(a["node"], Vector3.ZERO)
			a["char"].locomote(1.3)
		else:
			# Phase 3 : Corps-à-corps / assauts de lutte
			var lunge := sin((ph - 9.0) * 4.0) * 0.25
			a["node"].position = Vector3(s * (0.78 + lunge), 0.04, 0.0)
			_face_local(a["node"], Vector3.ZERO)
			a["char"].play_clip("punch" if (int(ph * 2.0) + (0 if s < 0.0 else 1)) % 2 == 0 else "push", 0.15, 1.1)

	spot["shout_t"] -= delta
	if spot["shout_t"] <= 0.0:
		spot["shout_t"] = _rng.randf_range(3.0, 6.5)
		_say(actors[_rng.randi() % actors.size()], LUTTE_SHOUTS[_rng.randi() % LUTTE_SHOUTS.size()])
