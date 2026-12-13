/obj/tgvehicle/sealed/mecha/janitorial
	turnsound = 'sound/mecha/mechmove01.ogg'

/obj/tgvehicle/sealed/mecha/janitorial/nkarrdem
	name = "Nkarrdem"
	desc = "A heavy duty sanitation exosuit; optimized for the removal of mass amounts of dirt, grime, and grease."
	icon_state = "nkarrdem"
	step_delay = 3
	max_temperature = 10000
	max_integrity = 110
	max_equip = 4
	wreckage = /obj/structure/mecha_wreckage/nkarrdem
	internal_damage_threshold = 35
	deflect_chance = 15
	step_energy_drain = 6
	/// Are we currently cleaning floors we step over?
	var/floor_buffer = FALSE
	/// Extra delay added to each step while the buffer is active.
	var/buffer_delay = 1

/obj/tgvehicle/sealed/mecha/janitorial/nkarrdem/examine_more(mob/user)
	..()
	. = list()
	. += "<i>The Nkarrdem is an older-generation CBRN mech developed jointly by Interdyne and Shellguard for rapid decontamination during a period where biological weapons are frequently used, though it suffered from several \
	cost-cutting measures that exposes the operator to the hazardous environments. Surplus units are then sold for cleaning purposes.</i>"
	. += ""
	. += "<i>The name 'Nkarrdem' comes from Skrellian legend, meaning 'Turquoise Fields'. The Turquoise Fields are an algae plataeu, where the kings of old would go to their final rest.</i>"

/obj/tgvehicle/sealed/mecha/janitorial/nkarrdem/generate_actions()
	. = ..()
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/floor_buffer, VEHICLE_CONTROL_DRIVE)

/obj/tgvehicle/sealed/mecha/janitorial/nkarrdem/after_add_occupant(mob/M)
	. = ..()
	var/datum/atom_hud/data/janitor/jani_hud = GLOB.huds[DATA_HUD_JANITOR]
	jani_hud.add_hud_to(M, src)

/obj/tgvehicle/sealed/mecha/janitorial/nkarrdem/after_remove_occupant(mob/M)
	. = ..()
	var/datum/atom_hud/data/janitor/jani_hud = GLOB.huds[DATA_HUD_JANITOR]
	jani_hud.add_hud_to(M, src)

/obj/tgvehicle/sealed/mecha/janitorial/nkarrdem/after_move()
	. = ..()
	if(!floor_buffer)
		return
	var/turf/tile = get_turf(src)
	if(!isturf(tile))
		return
	tile.clean_blood()
	for(var/obj/effect/E in tile)
		if(E.is_cleanable())
			qdel(E)
