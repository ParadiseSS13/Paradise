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

/obj/tgvehicle/sealed/mecha/combat/gygax/generate_actions()
	. = ..()
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/leg_overload, VEHICLE_CONTROL_DRIVE)

/obj/tgvehicle/sealed/mecha/combat/gygax/after_move()
	. = ..()
	if(overloaded)
		take_damage(step_damage, BRUTE, FALSE, FALSE)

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
