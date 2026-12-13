/obj/tgvehicle/sealed/mecha/combat
	force = 30
	var/maxsize = 2
	maint_access = 0
	armor = list(MELEE = 30, BULLET = 30, LASER = 15, ENERGY = 20, BOMB = 20, RAD = 0, FIRE = 100)
	destruction_sleep_duration = 4 SECONDS

/obj/tgvehicle/sealed/mecha/combat/after_add_occupant(mob/M)
	. = ..()
	M.add_mousepointer(MP_MECHA_PRIORITY, 'icons/mouse_icons/mecha_mouse.dmi')

/obj/tgvehicle/sealed/mecha/combat/after_remove_occupant(mob/M)
	. = ..()
	M.remove_mousepointer(MP_MECHA_PRIORITY)

// MARK: Gygax
/obj/tgvehicle/sealed/mecha/combat/gygax
	name = "Gygax"
	desc = "A lightweight security exosuit. Popular among private and corporate security."
	icon_state = "gygax"
	step_delay = 3
	max_integrity = 250
	deflect_chance = 5
	armor = list(MELEE = 25, BULLET = 20, LASER = 30, ENERGY = 15, BOMB = 0, RAD = 0, FIRE = 100, ACID = 75)
	wreckage = /obj/structure/mecha_wreckage/gygax
	internal_damage_threshold = 35
	step_energy_drain = 3
	infra_luminosity = 6
	var/overloaded = FALSE
	var/step_damage = 1

/obj/tgvehicle/sealed/mecha/combat/gygax/examine_more(mob/user)
	. = ..()
	. += "<i>A light, fast and cheap combat mech designed and produced by Shellguard Munitions. \
	Originally developed as a mobile flanker for open combat scenarios, a substantial flaw in the mech's Leg Overdrive systems caused poor sales. \
	When using this system, the legs of the Gygax are prone to overheating and damaging the rest of the machine, leading overzealous pilots to harm themselves more than the enemy.</i>"
	. += ""
	. += "<i>Despite this flaw, Shellguard was able to reconsider the use of the mech and instead marketed it as a civil defence and policing mech. \
	Popularity soared, especially among corporations like Nanotrasen, who were seeking a light, fast, cheap design to use to equip their security teams. \
	As with all station-side mechs, Nanotrasen has purchased the license to produce the Gygax in their facilities.</i>"

/obj/tgvehicle/sealed/mecha/combat/gygax/loaded
	default_equipment = list(
		/obj/item/mecha_parts/mecha_equipment/weapon/energy/disabler,
		/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang,
	)

/obj/tgvehicle/sealed/mecha/combat/gygax/generate_actions()
	. = ..()
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/leg_overload, VEHICLE_CONTROL_DRIVE)

/obj/tgvehicle/sealed/mecha/combat/gygax/after_move()
	. = ..()
	if(overloaded)
		take_damage(step_damage, BRUTE, FALSE, FALSE)

// MARK: Dark Gygax
/obj/tgvehicle/sealed/mecha/combat/gygax/dark
	name = "Dark Gygax"
	desc = "A lightweight exosuit, painted in a dark scheme. This model appears to have some modifications."
	icon_state = "darkgygax"
	max_integrity = 300
	deflect_chance = 20
	armor = list(MELEE = 40, BULLET = 40, LASER = 50, ENERGY = 35, BOMB = 20, RAD =20, FIRE = 100, ACID = 100)
	max_temperature = 35000
	req_access = list(ACCESS_SYNDICATE)
	wreckage = /obj/structure/mecha_wreckage/gygax/dark
	default_cell = /obj/item/stock_parts/cell/bluespace
	max_equip = 5
	default_voice_kit = /obj/item/mecha_modkit/voice/syndicate
	destruction_sleep_duration = 2 SECONDS

/obj/tgvehicle/sealed/mecha/combat/gygax/dark/examine_more(mob/user)
	..()
	. = list()
	. += "<i>A light, fast and cheap combat mech designed and produced by Shellguard Munitions, though this one appears to be modified. \
	With minor alterations to the loadout, armor, and a slick black paint job, this variant strikes a menacing silhouette, its owner clearly being someone you should not mess with.</i>"
	. += ""
	. += "<i>Despite the flaws of the base model, this modified Gygax has no trouble being a speedy, dangerous killing machine. \
	Alterations such as this are common amongst fringe users and outlaw groups, and the upgrades are most certainly illegal. Don't cut yourself.</i>"

/obj/tgvehicle/sealed/mecha/combat/gygax/dark/loaded
	default_equipment = list(
		/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot/syndie,
		/obj/item/mecha_parts/mecha_equipment/anticcw_armor_booster,
		/obj/item/mecha_parts/mecha_equipment/antiproj_armor_booster,
		/obj/item/mecha_parts/mecha_equipment/tesla_energy_relay,
		/obj/item/mecha_parts/mecha_equipment/thrusters,
	)

/obj/tgvehicle/sealed/mecha/combat/gygax/dark/trader
	req_access = list() //Jailbroken mech

// MARK: Durand
/obj/tgvehicle/sealed/mecha/combat/durand
	name = "Durand Mk. II"
	desc = "A heavily armored exosuit designed for front-line combat."
	icon_state = "durand"
	step_delay = 4
	max_integrity = 400
	deflect_chance = 20
	armor = list(MELEE = 40, BULLET = 35, LASER = 15, ENERGY = 10, BOMB = 20, RAD = 50, FIRE = 100, ACID = 75)
	max_temperature = 30000
	infra_luminosity = 8
	force = 40
	wreckage = /obj/structure/mecha_wreckage/durand
	/// Is defence mode active?
	var/fortified = FALSE

/obj/tgvehicle/sealed/mecha/combat/durand/examine_more(mob/user)
	. = ..()
	. += "<i>A durable heavyweight combat mech designed and produced by Defiance Arms. \
	The Durand is an outdated design among Defiance's line of battlemechs and was initially created to fulfill the role of a combat spearhead, breaking into enemy combat formations. \
	Supplanted by newer, more advanced models, these old machines found themselves on the open market and are popular among corporations, private security firms, and planetary militia.</i>"
	. += ""
	. += "<i>Able to bear a wide array of heavy weapons and defensive tools, Nanotrasen found a use for the Durand as a machine to counter biohazards and hostile alien lifeforms, using it to secure new research installations or to fend off hostile fauna and bioforms. \
	As with all station-side mechs, Nanotrasen has purchased the license to produce the Durand in their facilities.</i>"

/obj/tgvehicle/sealed/mecha/combat/durand/generate_actions()
	. = ..()
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/defence_mode, VEHICLE_CONTROL_DRIVE)

/obj/tgvehicle/sealed/mecha/combat/durand/loaded
	default_equipment = list(
		/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser/heavy,
		/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack
	)

// MARK: Old Durand
/obj/tgvehicle/sealed/mecha/combat/durand/old
	name = "Old Durand"
	desc = "A retired, third-generation combat exosuit designed by Defiance Arms. Originally developed to combat hostile alien lifeforms"
	icon_state = "old_durand"
	armor = list(MELEE = 50, BULLET = 35, LASER = 15, ENERGY = 15, BOMB = 20, RAD = 50, FIRE = 100, ACID = 100)
	wreckage = /obj/structure/mecha_wreckage/durand/old

/obj/tgvehicle/sealed/mecha/combat/durand/old/examine_more(mob/user)
	..()
	. = list()
	. += "<i>A relic of a mech, once produced by Defiance Arms in the decade of 2470. \
	It is now sought after by collectors and museums alike and has found its way into the hands of many a black market over the decades since its later versions replaced it.</i>"
	. += ""
	. += "<i>Built initially to break into and destroy Xenomorph infestations, bigger and better war machines exist. \
	But many still uphold this version of the Durand as an unstoppable classic, and finding one intact and functional has become increasingly rare.</i>"

// MARK: Phazon
/obj/tgvehicle/sealed/mecha/combat/phazon
	name = "Phazon"
	desc = "An experimental, phase-shifting exosuit developed by Nanotrasen's research division."
	icon_state = "phazon"
	step_delay = 2
	step_energy_drain = 3
	max_integrity = 200
	deflect_chance = 30
	armor = list(MELEE = 30, BULLET = 30, LASER = 30, ENERGY = 30, BOMB = 30, RAD = 50, FIRE = 100, ACID = 75)
	infra_luminosity = 3
	wreckage = /obj/structure/mecha_wreckage/phazon
	internal_damage_threshold = 25
	force = 15

/obj/tgvehicle/sealed/mecha/combat/phazon/examine_more(mob/user)
	. = ..()
	. += "<i>The Phazon is an experimental Nanotrasen combat design, using a Bluespace Anomaly Core as its heart. \
	This odd crystal allows the mech to phase part way out of reality, letting it pass through walls, floors, and other structures as if they never existed in the first place. \
	Designed by an NT research team, the design has recently been distributed to their science stations for testing and preliminary production.</i>"
	. += ""
	. += "<i>Due to the nature of finding Anomaly Cores, Phazons are exceedingly rare. \
	It seems to hum with stored energy, the edges of its chassis blurry in the eyes of others, even at rest. \
	Early test pilots report strange hallucinations and “visions” after extensive use of the phasing ability.</i>"

/obj/tgvehicle/sealed/mecha/combat/phazon/update_icon_state()
	if(..() && phasing)
		icon_state += "-phase"

/obj/tgvehicle/sealed/mecha/combat/phazon/generate_actions()
	. = ..()
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/phase, VEHICLE_CONTROL_DRIVE)

/obj/tgvehicle/sealed/mecha/combat/honker
	name = "test honk"
	icon_state = "honker"

/obj/tgvehicle/sealed/mecha/combat/reticence
	name = "test reticence"
	icon_state = "mime"
