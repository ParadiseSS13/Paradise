/obj/tgvehicle/sealed/mecha/working
	internal_damage_threshold = 60
	var/list/cargo = list()
	var/cargo_capacity = 15

/obj/tgvehicle/sealed/mecha/working/ripley
	name = "APLU \"Ripley\""
	desc = "Autonomous Power Loader Unit. This newer model is refitted with powerful armour against the dangers of the EVA mining process."
	icon_state = "ripley"
	step_delay = 4
	var/low_pressure_step_delay = 2
	enter_delay = 3 SECONDS
	max_temperature = 20000
	max_integrity = 200
	headlight_power = 7
	deflect_chance = 15
	armor = list(MELEE = 40, BULLET = 20, LASER = 10, ENERGY = 20, BOMB = 40, RAD = 0, FIRE = 100, ACID = 100)
	max_equip = 6
	wreckage = /obj/structure/mecha_wreckage/ripley
	flags_2 = RAD_PROTECT_CONTENTS_2

	/// How many goliath hides does the Ripley have? Does not stack with other armor
	var/hides = 0
	/// How many drake hides does the Ripley have? Does not stack with other armor
	var/drake_hides = 0
	/// How many plates does the Ripley have? Does not stack with other armor
	var/plates = 0

/obj/tgvehicle/sealed/mecha/working/ripley/examine(mob/user)
	. = ..()
	if(drake_hides)
		. += SPAN_NOTICE("It's every corner is covered in monstrous ashen hide and bone, it's pilot must be a legendary hunter.")
		. += SPAN_NOTICE("There are [drake_hides] pieces of drake hide attached.")
	if(hides)
		. += SPAN_NOTICE("It's wearing a fearsome carapace entirely composed of goliath hide plates, the sign of an experienced hunter.")
		. += SPAN_NOTICE("There are [hides] pieces of goliath hide attached.")
	if(plates)
		. += SPAN_NOTICE("It's armor is lined with metal additional plating.")
		. += SPAN_NOTICE("There are [hides] pieces of plating hide attached.")

/obj/tgvehicle/sealed/mecha/working/ripley/examine_more(mob/user)
	. = ..()
	. += "<i>The Ripley is a robust, venerable utility exosuit originally produced by Hephaestus Industries. \
	It now sees widespread use in and around the Orion sector, being one of the most pervasive mechs ever produced. \
	Shortly after initial production, Hephaestus licensed production rights for the Ripley to other corporations, earning royalties as the exosuit grew more popular.</i>"
	. += ""
	. += "<i>Depending on the configuration, the Ripley can be used for many purposes, including mining, construction, and even goods transport. \
	To this day, it remains one of the most valuable mechs ever produced, and Hephaestus enjoys a substantial profit from sales of this aging but rugged design. \
	As with all station-side mechs, Nanotrasen has purchased the license to make the Ripley in their facilities.</i>"

/obj/tgvehicle/sealed/mecha/working/ripley/update_overlays()
	. = ..()
	if(drake_hides)
		if(drake_hides == MECHA_MAX_PLATES)
			underlays.Cut()
			underlays += emissive_appearance(emissive_appearance_icon, driver_amount() ? "ripley-d-full_lightmask" : "ripley-d-full-open_lightmask")
			. += driver_amount() ? "ripley-d-full" : "ripley-d-full-open"
		else
			. += driver_amount() ? "ripley-d" : "ripley-d-open"
	if(hides)
		if(hides == MECHA_MAX_PLATES)
			. += driver_amount() ? "ripley-g-full" : "ripley-g-full-open"
		else
			. += driver_amount() ? "ripley-g" : "ripley-g-open"
	if(plates)
		if(plates == MECHA_MAX_PLATES)
			. += driver_amount() ? "ripley-m-full" : "ripley-m-full-open"
		else
			. += driver_amount() ? "ripley-m" : "ripley-m-open"

/obj/tgvehicle/sealed/mecha/working/ripley/after_move()
	. = ..()
	update_pressure()
	collect_ore()

/obj/tgvehicle/sealed/mecha/working/ripley/proc/collect_ore()
	if(locate(/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp) in equipment)
		var/obj/structure/ore_box/ore_box = locate(/obj/structure/ore_box) in cargo
		if(ore_box)
			for(var/obj/item/stack/ore/ore in range(1, src))
				if(ore.Adjacent(src) && ((get_dir(src, ore) & dir) || ore.loc == loc)) //we can reach it and it's in front of us? grab it!
					ore.forceMove(ore_box)

/obj/tgvehicle/sealed/mecha/working/ripley/proc/update_pressure()
	var/turf/T = get_turf(loc)

	if(lavaland_equipment_pressure_check(T))
		step_delay = low_pressure_step_delay
		for(var/obj/item/mecha_parts/mecha_equipment/drill/drill in equipment)
			drill.equip_cooldown = initial(drill.equip_cooldown) / 2
	else
		step_delay = initial(step_delay)
		for(var/obj/item/mecha_parts/mecha_equipment/drill/drill in equipment)
			drill.equip_cooldown = initial(drill.equip_cooldown)

/obj/tgvehicle/sealed/mecha/working/ripley/firefighter
	name = "test firefighter"
	icon_state = "firefighter"
