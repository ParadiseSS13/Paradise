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
	desc = "A lightweight exosuit, painted in a dark scheme. This model appears to have some modifications."
	name = "Dark Gygax"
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

/obj/tgvehicle/sealed/mecha/combat/gygax/dark/trader
	req_access = list() //Jailbroken mech

/obj/tgvehicle/sealed/mecha/combat/gygax/dark/loaded
	default_equipment = list(
		/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot/syndie,
		/obj/item/mecha_parts/mecha_equipment/anticcw_armor_booster,
		/obj/item/mecha_parts/mecha_equipment/antiproj_armor_booster,
		/obj/item/mecha_parts/mecha_equipment/tesla_energy_relay,
		/obj/item/mecha_parts/mecha_equipment/thrusters,
	)

/obj/tgvehicle/sealed/mecha/combat/durand
	name = "test durand"
	icon_state = "durand"

/obj/tgvehicle/sealed/mecha/combat/honker
	name = "test honk"
	icon_state = "honker"

/obj/tgvehicle/sealed/mecha/combat/reticence
	name = "test reticence"
	icon_state = "mime"

/obj/tgvehicle/sealed/mecha/combat/phazon
