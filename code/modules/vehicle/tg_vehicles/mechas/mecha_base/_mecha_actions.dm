/obj/tgvehicle/sealed/mecha/generate_actions()
	initialize_passenger_action_type(/datum/action/vehicle/sealed/mecha/eject)
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/internals, VEHICLE_CONTROL_SETTINGS)
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/headlights, VEHICLE_CONTROL_SETTINGS)
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/diagnostics, VEHICLE_CONTROL_SETTINGS)

/obj/tgvehicle/sealed/mecha/generate_action_type()
	var/datum/action/vehicle/sealed/mecha/M = ..()
	. = M
	if(istype(M))
		M.chassis = src

/datum/action/vehicle/sealed/mecha
	var/obj/tgvehicle/sealed/mecha/chassis = null
	button_icon = 'icons/mob/actions/actions_mecha.dmi'
	background_icon = 'icons/mob/actions/actions_mecha.dmi'
	background_icon_state = "mech_bg_off"

/// Put changes to the button icon here so it can be correctly updated when its modified through the mech panel.
/datum/action/vehicle/sealed/mecha/proc/update()
	build_all_button_icons()
	return

/datum/action/vehicle/sealed/mecha/eject
	name = "Eject"
	desc = "Leave the loving embrace of your mech, watch your step!"
	button_icon_state = "mech_eject"

/datum/action/vehicle/sealed/mecha/eject/Trigger(left_click)
	if(..() && istype(chassis))
		chassis.mob_try_exit(owner, owner)

/datum/action/vehicle/sealed/mecha/internals
	name = "Toggle Internal Airtank"
	desc = "Switch the cabin between a closed and open air system."
	button_icon_state = "mech_internals"

/datum/action/vehicle/sealed/mecha/internals/Trigger(left_click)
	if(..() && istype(chassis))
		chassis.toggle_tank()
		chassis.pilot_message("Now taking air from [chassis.use_internal_tank ? "internal airtank" : "environment"].")
		chassis.log_message("Air system changed to: [chassis.use_internal_tank ? "internal airtank" : "environment"].")
		update()

/datum/action/vehicle/sealed/mecha/internals/update()
	background_icon_state = "mech_bg_[chassis.use_internal_tank ? "on" : "off"]"
	..()

/datum/action/vehicle/sealed/mecha/headlights
	name = "Toggle Lights"
	desc = "High-power lights mounted on the mech."
	button_icon_state = "mech_lights"

/datum/action/vehicle/sealed/mecha/headlights/Trigger(left_click)
	if(..() && istype(chassis))
		chassis.toggle_headlights()
		chassis.pilot_message(SPAN_NOTICE("You turn [chassis.headlights_toggle ? "on" : "off"] [chassis]'s lights"))
		chassis.log_message("Exosuit lights [chassis.headlights_toggle ? "enabled" : "disabled"]")
		update()

/datum/action/vehicle/sealed/mecha/headlights/update()
	background_icon_state = "mech_bg_[chassis.headlights_toggle ? "on" : "off"]"
	..()

/datum/action/vehicle/sealed/mecha/diagnostics
	name = "Open Diagnostics Computer"
	desc = "Display a detailed control and diagnostics panel for your mech."
	button_icon_state = "mech_panel"

/datum/action/vehicle/sealed/mecha/diagnostics/Trigger(left_click)
	if(!(..()) || !istype(chassis))
		return
	chassis.ui_interact(owner)

/datum/action/vehicle/sealed/mecha/thrusters
	name = "Toggle Exosuit Thrusters"
	desc = "Heavy duty thrusters capable of propelling exosuits through space."
	button_icon_state = "mech_thrusters"

/datum/action/vehicle/sealed/mecha/thrusters/Trigger(left_click)
	if(!(..()) || !istype(chassis))
		return
	chassis.toggle_thrusters()

/datum/action/vehicle/sealed/mecha/thrusters/update()
	background_icon_state = "mech_bg_[chassis.thrusting ? "on" : "off"]"
	..()

/datum/action/vehicle/sealed/mecha/equipment
	name = "you shouldnt see this."
	var/obj/item/mecha_parts/mecha_equipment/equipment

/datum/action/vehicle/sealed/mecha/equipment/Grant(mob/living/L, obj/tgvehicle/sealed/mecha/M, obj/item/mecha_parts/mecha_equipment/_equipment)
	if(!istype(_equipment) || !istype(M))
		return
	chassis = M
	equipment = _equipment
	button_icon = equipment.icon
	button_icon_state = equipment.icon_state
	name = "Switch module to [equipment.name]"
	..()

/datum/action/vehicle/sealed/mecha/equipment/Trigger(left_click)
	if(!owner || !chassis || !chassis.return_amount_of_controllers_with_flag(VEHICLE_CONTROL_EQUIPMENT))
		return
	if(chassis.selected)
		var/temp = chassis.selected
		chassis.selected.on_unequip()
		if(temp == equipment)
			chassis.pilot_message(SPAN_NOTICE("You switch from [equipment.name]."))
			chassis.visible_message("[chassis] lowers [equipment.name]")
			background_icon_state = "mech_bg_off"
			build_all_button_icons()
			return // Let us have no equipment if we dont want it
	chassis.selected = equipment
	update()
	chassis.selected.on_equip()
	chassis.pilot_message(SPAN_NOTICE("You switch to [equipment.name]."))
	chassis.visible_message("[chassis] raises [equipment.name]")

/datum/action/vehicle/sealed/mecha/equipment/update()
	for(var/i in chassis.select_actions)
		var/datum/action/vehicle/sealed/mecha/equipment/E = chassis.select_actions[i]
		E.background_icon_state = "mech_bg_off"
		E.build_all_button_icons()
	background_icon_state = "mech_bg_[(chassis.selected == equipment) ? "on" : "off"]"
	..()

// MARK: Leg Overload
/datum/action/vehicle/sealed/mecha/leg_overload
	name = "Overload Leg Actuators"
	button_icon_state = "mech_overload"
	desc = "Overload the leg actuators, increasing speed at the cost of rapid wear and tear."
	var/power_use = 100 // While the original was a multiplier it always ended up as a minimal value of 100.
	var/delay_mult = 0.5
	var/damage = 1

/datum/action/vehicle/sealed/mecha/leg_overload/Trigger(left_click)
	if(!owner || !chassis || !chassis.return_amount_of_controllers_with_flag(VEHICLE_CONTROL_EQUIPMENT))
		return
	if(!istype(chassis, /obj/tgvehicle/sealed/mecha/combat/gygax))
		return
	var/obj/tgvehicle/sealed/mecha/combat/gygax/G = chassis
	G.overloaded ? reset(G) : overload(G)
	G.log_message("Leg actuators overload [G.overloaded ? "enabled" : "disabled"].")
	G.pilot_message(SPAN_DANGER("You [G.overloaded ? "enable" : "disable"] leg actuator overload."))
	background_icon_state = "mech_bg_[G.overloaded ? "on" : "off"]"
	build_all_button_icons()

/datum/action/vehicle/sealed/mecha/leg_overload/proc/overload(obj/tgvehicle/sealed/mecha/combat/gygax/G)
	if(G.overloaded)
		return
	G.overloaded = TRUE
	if(G.obj_integrity < G.max_integrity - G.max_integrity / 3)
		G.pilot_message(SPAN_DANGER("The leg actuators are too damaged to overload!"))
		return
	G.step_delay_mult *= delay_mult
	G.step_energy_drain += power_use
	if(istype(G.selected, /obj/item/mecha_parts/mecha_equipment/pulse_shield))
		G.pilot_message(SPAN_DANGER("Your shields turn off as your actuators overload."))
		G.selected.on_unequip()

/datum/action/vehicle/sealed/mecha/leg_overload/proc/reset(obj/tgvehicle/sealed/mecha/combat/gygax/G)
	if(!G.overloaded)
		return
	G.overloaded = FALSE
	G.step_delay_mult /= delay_mult
	G.step_energy_drain -= power_use

// MARK: Defence Mode
/datum/action/vehicle/sealed/mecha/defence_mode
	name = "Toggle Fortress Mode"
	button_icon_state = "mech_defense"
	desc = "Anchor the chassis in place and deploy additonal plating, boosting its ability to deflect attacks. Become the wall."
	var/fortified_deflect_chance = 35

/datum/action/vehicle/sealed/mecha/defence_mode/Trigger(left_click)
	if(!owner || !chassis || !chassis.return_amount_of_controllers_with_flag(VEHICLE_CONTROL_EQUIPMENT))
		return
	if(!istype(chassis, /obj/tgvehicle/sealed/mecha/combat/durand))
		return
	var/obj/tgvehicle/sealed/mecha/combat/durand/D = chassis
	D.fortified ? unfortify(D) : fortify(D)
	D.log_message("Fortress mode [D.fortified ? "enabled" : "disabled"].")
	D.pilot_message(SPAN_DANGER("You [D.fortified ? "enable" : "disable"] fortress mode."))
	background_icon_state = "mech_bg_[D.fortified ? "on" : "off"]"
	build_all_button_icons()

/datum/action/vehicle/sealed/mecha/defence_mode/proc/fortify(obj/tgvehicle/sealed/mecha/combat/durand/D)
	if(D.fortified)
		return
	D.fortified = TRUE
	D.anchored = TRUE
	D.deflect_chance = fortified_deflect_chance

/datum/action/vehicle/sealed/mecha/defence_mode/proc/unfortify(obj/tgvehicle/sealed/mecha/combat/durand/D)
	if(!D.fortified)
		return
	D.fortified = FALSE
	D.anchored = FALSE
	D.deflect_chance = initial(D.deflect_chance)

// MARK: Phasing
/datum/action/vehicle/sealed/mecha/phase
	name = "Toggle Phasing"
	button_icon_state = "mech_phasing"
	desc = "Utilize the power of a bluespace core to phase through solid objects."

/datum/action/vehicle/sealed/mecha/phase/Trigger(left_click)
	if(!owner || !chassis || !chassis.return_amount_of_controllers_with_flag(VEHICLE_CONTROL_EQUIPMENT))
		return
	chassis.toggle_phase()
	chassis.log_message("Phase state [chassis.phasing ? "activated" : "deactivated"].")
	chassis.pilot_message(SPAN_DANGER("You [chassis.phasing ? "activate" : "deactivate"] the bluespace core's phase state."))
	background_icon_state = "mech_bg_[chassis.phasing ? "on" : "off"]"
	chassis.update_icon()
	build_all_button_icons()

/datum/action/vehicle/sealed/mecha/floor_buffer
	name = "Toggle Floor Buffer"
	button_icon = 'icons/obj/vehicles.dmi'
	button_icon_state = "upgrade"

/datum/action/vehicle/sealed/mecha/floor_buffer/Trigger(left_click)
	if(!owner || !chassis || !chassis.return_amount_of_controllers_with_flag(VEHICLE_CONTROL_EQUIPMENT))
		return
	if(!istype(chassis, /obj/tgvehicle/sealed/mecha/janitorial/nkarrdem))
		return
	var/obj/tgvehicle/sealed/mecha/janitorial/nkarrdem/N = chassis
	N.floor_buffer = !N.floor_buffer
	if(N.floor_buffer)
		N.step_delay += N.buffer_delay
	else
		N.step_delay -= N.buffer_delay
	N.log_message("Floor_buffer [N.floor_buffer ? "activated" : "deactivated"].")
	N.pilot_message(SPAN_DANGER("You [N.floor_buffer ? "activate" : "deactivate"] the floor buffer."))
	background_icon_state = "mech_bg_[N.floor_buffer ? "on" : "off"]"
	build_all_button_icons()
