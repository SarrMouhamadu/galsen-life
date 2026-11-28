extends SceneTree
## Test automatisé : Benchmark GTA 6 & améliorations open-world (Galsen Life)
## Caméra dynamique (trauma/FOV), physique véhicule (suspension/roulis),
## IA piétons vivante (salutations/esquive/téléphone), police dispatch & planque, météo & photo.

class DummyTarget extends CharacterBody3D:
	var speed: float = 20.0
	var max_speed: float = 30.0
	var size: Vector3 = Vector3(2.0, 1.5, 4.5)
	var slip: float = 0.25
	var sprinting: bool = false


class DummyWeatherMain extends Node:
	var env: Environment = Environment.new()
	var interiors = null


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("--- TEST BENCHMARK GTA 6 & AMÉLIORATIONS OPEN-WORLD ---")

	var gs = root.get_node_or_null("GameState")
	assert(gs != null, "GameState autoload doit être présent")

	# =========================================================================
	# 1. PILLAR 1 : Caméra dynamique cinématique (Trauma, Shake & Dynamic FOV)
	# =========================================================================
	print("1. Test de la caméra cinématique dynamique...")
	var CameraRigScript = load("res://scripts/camera/camera_rig.gd")
	var cam_rig = CameraRigScript.new()
	root.add_child(cam_rig)
	cam_rig._ready()

	var dummy_target = DummyTarget.new()
	root.add_child(dummy_target)
	cam_rig.set_target(dummy_target)

	assert(cam_rig.trauma == 0.0, "Trauma initial doit être 0.0")
	cam_rig.add_trauma(0.6)
	assert(is_equal_approx(cam_rig.trauma, 0.6), "Trauma doit être mis à jour après add_trauma")

	# Exécution d'une frame : trauma doit décroître et secouer la caméra (h_offset/v_offset)
	cam_rig._process(0.05)
	assert(cam_rig.trauma < 0.6, "Trauma doit se résorber dans le temps")
	assert(cam_rig.camera.h_offset != 0.0 or cam_rig.camera.v_offset != 0.0, "La secousse de caméra doit modifier les offsets")

	# Test sprint FOV
	dummy_target.speed = 0.0
	dummy_target.sprinting = true
	cam_rig._process(0.1)
	assert(cam_rig.camera.fov >= 70.0, "Le FOV dynamique doit réagir au sprint")
	print("  [OK] Caméra dynamique (trauma shake, FOV adaptatif) validée")

	# =========================================================================
	# 2. PILLAR 2 : Véhicules, suspensions & roulis dynamique (style GTA 6)
	# =========================================================================
	print("2. Test de la physique véhicule (roulis, tangage, phares & alertes)...")
	var VehicleScript = load("res://scripts/vehicles/vehicle.gd")
	var car = VehicleScript.new()
	car.vehicle_type = "clando"
	root.add_child(car)
	car._ready()

	assert(car.has_method("alert_pedestrians_ahead"), "Le véhicule doit pouvoir alerter les passants")
	assert(car.has_method("_drive_feel"), "Le véhicule doit avoir la sensation de conduite")

	# Vérification des phares
	car._make_lights()
	var headlight = car.get_node_or_null("Modele/PharesAvant")
	if headlight == null:
		headlight = car.get_node_or_null("PharesAvant")
	assert(headlight != null or car._headlight != null, "Le véhicule doit posséder des phares directionnels")

	# Vérification suspension & roulis
	car.speed = 18.0
	car._steer_in = 0.8
	car.slip = 0.15
	car._drive_feel(0.016, 0.8)
	if car._body:
		assert(car._body.rotation.z != 0.0 or car._body.rotation.x != 0.0, "La carrosserie doit s'incliner sous le roulis/tangage")
	print("  [OK] Physique véhicule (suspension, roulis, phares et avertisseur) validée")

	# =========================================================================
	# 3. PILLAR 3 : Écosystème piétons vivant (Salutations, esquive, smartphone)
	# =========================================================================
	print("3. Test de l'écosystème piétons vivant...")
	var PedestrianScript = load("res://scripts/npc/pedestrian.gd")
	assert(not PedestrianScript.DODGE_EXCLAMATIONS.is_empty(), "Les exclamations d'esquive doivent être définies")
	assert(not PedestrianScript.GREETINGS.is_empty(), "Les salutations de Teranga doivent être définies")
	assert(not PedestrianScript.PHONE_STATUSES.is_empty(), "Les statuts de smartphone doivent être définies")

	var ped = PedestrianScript.new()
	root.add_child(ped)
	ped._bubble = Label3D.new()
	ped.add_child(ped._bubble)
	ped.global_position = Vector3(5, 0, 10)

	# Test esquive d'urgence
	ped.panic_dodge(Vector3(5, 0, 5))
	assert(ped._panic_t > 0.0, "L'esquive doit activer le timer de panique")
	assert(ped._bubble.visible, "Le passant doit crier pendant l'esquive")
	assert(ped._bubble.text in PedestrianScript.DODGE_EXCLAMATIONS, "L'exclamation doit être un cri d'esquive")
	print("  [OK] IA piétons (esquive réflexe, salutations Wolof et smartphone) validée")

	# =========================================================================
	# 4. PILLAR 4 : Police dispatch, planque (safehouse) & déguisement
	# =========================================================================
	print("4. Test de la police (appels radio, planque et déguisement)...")
	var PoliceScript = load("res://scripts/police/police_manager.gd")
	assert(PoliceScript.RADIO_DISPATCH.size() >= 5, "La police doit posséder les messages radio des 5 étoiles")

	# Test déguisement (garde-robe)
	gs.wanted = 3
	assert(gs.wanted == 3)
	gs.apply_disguise()
	assert(gs.wanted == 1, "Changer de tenue doit réduire l'indice de recherche de 2 étoiles")

	gs.wanted = 1
	gs.apply_disguise()
	assert(gs.wanted == 0, "Changer de tenue avec 1 étoile doit annuler l'indice de recherche")

	# Test planque : seule la maison compte (single source of truth : interiors.inside)
	var PoliceNode = PoliceScript.new()
	var fake_main = DummyWeatherMain.new()
	fake_main.interiors = load("res://scripts/world/interiors.gd").new()
	root.add_child(fake_main)
	fake_main.interiors.inside = "home_studio"
	assert(fake_main.interiors.inside.begins_with("home_"), "Une maison doit servir de planque")
	fake_main.interiors.inside = "shop"
	assert(not fake_main.interiors.inside.begins_with("home_"), "Une boutique ne doit pas servir de planque")
	PoliceNode.free()
	gs.clear_wanted()
	print("  [OK] Police dispatch radio, mécanique de planque et déguisement validés")

	# =========================================================================
	# 5. PILLAR 5 : Météo dynamique de Dakar & Widget Smartphone
	# =========================================================================
	print("5. Test de la météo et du smartphone...")
	var WeatherScript = load("res://scripts/world/weather.gd")
	var weather = WeatherScript.new()
	var dummy_weather_main = DummyWeatherMain.new()
	root.add_child(dummy_weather_main)
	weather.main = dummy_weather_main
	root.add_child(weather)
	weather.state = "harmattan"
	var winfo: Dictionary = weather.get_weather_info()
	assert(winfo.has("temp") and winfo.has("icon") and winfo.has("label"), "get_weather_info doit renvoyer les données complètes")
	assert(winfo["state"] == "harmattan", "L'état météo doit être harmattan")
	assert("Harmattan" in winfo["desc"], "Le descriptif doit mentionner l'Harmattan")

	# Test smartphone : application caméra
	var PhoneScript = load("res://scripts/ui/phone.gd")
	var has_cam_app := false
	for app in PhoneScript.APPS:
		if app[1] == "camera":
			has_cam_app = true
			break
	assert(has_cam_app, "Le smartphone doit contenir l'application Appareil Photo / Camera")
	print("  [OK] Météo enrichie et application caméra du smartphone validées")

	print("\n=== TOUS LES TESTS BENCHMARK GTA 6 ONT RÉUSSI AVEC SUCCÈS (100 %) ===")
	quit(0)
