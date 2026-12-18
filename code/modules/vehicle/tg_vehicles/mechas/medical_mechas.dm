/obj/tgvehicle/sealed/mecha/medical
	turnsound = 'sound/mecha/mechmove01.ogg'

/obj/tgvehicle/sealed/mecha/medical/odysseus
	name = "Odysseus"
	desc = "These exosuits are developed and produced by DeForest Medical Corporation, for rescue operations."
	icon_state = "odysseus"
	step_delay = 3
	max_temperature = 15000
	max_integrity = 120
	wreckage = /obj/structure/mecha_wreckage/odysseus
	internal_damage_threshold = 35
	deflect_chance = 15
	step_energy_drain = 6

/obj/tgvehicle/sealed/mecha/medical/odysseus/examine_more(mob/user)
	. = ..()
	. += "<i>The Odysseus is a relatively fast, lightweight, and easy-to-maintain exosuit developed by DeForest Medical Corporation. \
	Initially designed for patient rescue and care within hostile environments, it has seen semi-widespread use throughout the sector, usually by larger corporations and military groups who value its ability to get in and out of even the most rugged disaster zones.</i>"
	. += ""
	. += "<i>DeForest has seen modest success from the Odysseus, with only minor complaints arising from its sluggish pace and lack of armor or defensive capabilities. \
	Despite these flaws, it has found a home amid Nanotrasen medical teams, where Paramedics find solid uses for it and its varied equipment loadout. \
	As with all station-side mechs, Nanotrasen has purchased the license to produce the Odysseus in their facilities.</i>"

/obj/tgvehicle/sealed/mecha/medical/odysseus/after_add_occupant(mob/M)
	. = ..()
	var/datum/atom_hud/data/human/medical/advanced/A = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	A.add_hud_to(M, src)

/obj/tgvehicle/sealed/mecha/medical/odysseus/after_remove_occupant(mob/M)
	. = ..()
	var/datum/atom_hud/data/human/medical/advanced/A = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	A.remove_hud_from(M, src)
