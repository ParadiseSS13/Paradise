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
	name = "test gygax"
	icon_state = "gygax"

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
