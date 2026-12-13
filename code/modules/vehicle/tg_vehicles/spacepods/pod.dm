// MARK: Space Pods
// Based on Space Pods from Ark-Station, which was based on Vectorcrafts from SPLURT

// TODO: Add extensions (weapon systems, cargo bay)

/obj/tgvehicle/sealed/vectorcraft/spacepod
	name = "ABP-01 'Pallas'"
	desc = "A lightly-armored space pod designed for civilian use."
	icon = 'icons/obj/spacepods/raptor.dmi'
	base_icon_state = "raptor"
	icon_state = "raptor-off"
	mouse_pointer = 'icons/mouse_icons/mecha_mouse.dmi'
	max_acceleration = 4
	move_resist = MOVE_FORCE_STRONG
	accel_step = 0.22
	acceleration = 0.30
	max_integrity = 400
	/// Pod flags, currently keyed to what's available for mechs.
	var/pod_flags = MECH_HAS_LIGHTS
	/// Reagent container holding plasma fuel.
	var/obj/item/reagent_containers/pod_fueltank
	/// Should the tank be full when spawned?
	var/starting_fuel = FALSE
	/// Maximum amount of fuel
	var/max_fuel = 1200
	/// DNA lock.
	var/dna_lock
	/// The effect system for the engine trail
	var/datum/effect_system/trail_follow/trail
	/// The typepath to instansiate our trail as, when we need it
	var/trail_effect_type = /datum/effect_system/trail_follow/ion
	/// Power of built-in light.
	var/lights_power = 5
	/// Range of built-in light.
	var/lights_range = 5
	/// Time of the last thrust input, used for properly displaying the ion trail
	var/last_thrust_time = 0

	// Internal atmos
	var/obj/item/tank/internals/internal_tank
	var/internal_tank_valve = ONE_ATMOSPHERE
	var/datum/gas_mixture/cabin_air
	/// Timer for updating air.
	///
	/// We can't update_air() in process() because pods are processed by
	/// SSvectorcraft, which not only runs every tick (expensive), but is only
	/// processed when the engine is on.
	var/air_timer_id

/obj/tgvehicle/sealed/vectorcraft/spacepod/Initialize(mapload)
	. = ..()

	transform = transform.Translate(-32, -32)
	pod_fueltank = new(src)
	pod_fueltank.volume = max_fuel
	pod_fueltank.create_reagents(max_fuel)
	pod_flags &= ~MECH_LIGHTS_ON
	if(starting_fuel)
		pod_fueltank.reagents.add_reagent("plasma", max_fuel)

	trail = new trail_effect_type
	trail.auto_process = FALSE
	trail.set_up(src)
	trail.start()

	cabin_air = new
	cabin_air.set_temperature(T20C)
	cabin_air.volume = 200
	cabin_air.set_oxygen(O2STANDARD * cabin_air.volume / (R_IDEAL_GAS_EQUATION * cabin_air.temperature()))
	cabin_air.set_nitrogen(N2STANDARD * cabin_air.volume / (R_IDEAL_GAS_EQUATION * cabin_air.temperature()))

	air_timer_id = addtimer(CALLBACK(src, PROC_REF(update_air)), 2 SECONDS, TIMER_STOPPABLE | TIMER_LOOP)

/obj/tgvehicle/sealed/vectorcraft/spacepod/Destroy()
	deltimer(air_timer_id)
	air_timer_id = null

	var/turf/T = get_turf(src)
	if(T)
		T.blind_release_air(cabin_air)
	else
		qdel(cabin_air)

	if(internal_tank)
		if(T)
			internal_tank.forceMove(T)
		else
			qdel(internal_tank)
		internal_tank = null

	cabin_air = null

	. = ..()
	for(var/ejectee in occupants)
		mob_exit(ejectee, silent = TRUE)

	stop_engine()

	if(trail)
		QDEL_NULL(trail)

/obj/tgvehicle/sealed/vectorcraft/spacepod/update_icon_state()
	// best signal as to if the pod is "on" or not
	icon_state = "[base_icon_state]-[isprocessing ? "on" : "off"]"

/obj/tgvehicle/sealed/vectorcraft/spacepod/item_interaction(mob/living/user, obj/item/used, list/modifiers)
	var/obj/item/reagent_containers/container = used
	if(istype(container))
		return try_use_reagent_container(user, container, modifiers)

	var/obj/item/tank/internals/tank = used
	if(istype(tank))
		return try_use_internals_tank(user, tank, modifiers)

	return ..()

/obj/tgvehicle/sealed/vectorcraft/spacepod/proc/try_use_reagent_container(mob/living/user, obj/item/reagent_containers/container, list/modifiers)
	if(!container.is_open_container())
		to_chat(user, SPAN_NOTICE("You must open [container] before using it to refill the tank."))
		return ITEM_INTERACT_COMPLETE

	if(!container.reagents.total_volume)
		to_chat(user, SPAN_NOTICE("[container] is empty!"))
		return ITEM_INTERACT_COMPLETE

	// check to ensure that only plasma is in the container
	if(length(container.reagents.reagent_list) != 1 || !container.reagents.has_reagent("plasma"))
		to_chat(user, SPAN_NOTICE("[src] can only be refuelled with pure liquid plasma."))
		return ITEM_INTERACT_COMPLETE

	if(pod_fueltank.reagents.holder_full())
		to_chat(user, SPAN_NOTICE("[src]'s fuel tank is full."))
		return ITEM_INTERACT_COMPLETE

	var/transferred = container.reagents.trans_to(pod_fueltank, container.amount_per_transfer_from_this)
	to_chat(user, SPAN_NOTICE("You transfer [transferred] unit\s of plasma into [src]'s fuel tank."))
	return ITEM_INTERACT_COMPLETE

/obj/tgvehicle/sealed/vectorcraft/spacepod/mob_try_enter(mob/M)
	if(!ishuman(M))
		return
	if(M.dna?.species?.greater_form)
		to_chat(M, SPAN_WARNING("The knowledge of how to use this device eludes you!"))
		return
	if(dna_lock && M.dna)
		var/mob/living/carbon/entering_carbon = M
		if(entering_carbon.dna.unique_enzymes != dna_lock)
			to_chat(M, SPAN_WARNING("Access denied. [name] is secured with a DNA lock."))
			return
	if(!allowed(M))
		to_chat(M, SPAN_WARNING("Access denied. Insufficient operation keycodes."))
		return
	if(M.abiotic())
		to_chat(M, SPAN_NOTICE("You must empty your hands before entering [src]."))
		return
	. = ..()
	if(.)
		moved_inside(M)

/obj/tgvehicle/sealed/vectorcraft/spacepod/proc/try_use_internals_tank(mob/living/user, obj/item/tank/internals/tank, list/modifiers)
	if(internal_tank)
		to_chat(user, SPAN_NOTICE("[src] already contains an internals tank."))
		return ITEM_INTERACT_COMPLETE

	if(!user.unequip(tank))
		to_chat(user, SPAN_WARNING("[tank] is stuck to you!"))
		return ITEM_INTERACT_COMPLETE

	tank.forceMove(src)
	internal_tank = tank

	user.visible_message(
		SPAN_NOTICE("[user] inserts [tank] into [src]."),
		SPAN_NOTICE("You insert [tank] into [src]."),
		SPAN_NOTICE("You hear a pressure valve opening."),
	)

	return ITEM_INTERACT_COMPLETE

/obj/tgvehicle/sealed/vectorcraft/spacepod/return_obj_air()
	return cabin_air

/obj/tgvehicle/sealed/vectorcraft/spacepod/proc/moved_inside(mob/living/newoccupant)
	if(!(newoccupant?.client))
		return FALSE
	if(ishuman(newoccupant) && !Adjacent(newoccupant))
		return FALSE
	add_occupant(newoccupant)
	newoccupant.forceMove(src)
	add_fingerprint(newoccupant)
	setDir(SOUTH)
	playsound(src, 'sound/machines/windowdoor.ogg', 50, TRUE)
	set_mouse_pointer()
	return TRUE

/obj/tgvehicle/sealed/vectorcraft/spacepod/proc/set_mouse_pointer()
	mouse_pointer = 'icons/mouse_icons/mecha_mouse.dmi'

	for(var/mob/mob_occupant as anything in occupants)
		mob_occupant.update_mousepointer()

/obj/tgvehicle/sealed/vectorcraft/spacepod/proc/get_fuel()
	return pod_fueltank.reagents.get_reagent_amount("plasma")

/obj/tgvehicle/sealed/vectorcraft/spacepod/proc/update_air()
	if(!internal_tank)
		return

	var/datum/gas_mixture/tank_air = internal_tank.return_obj_air()
	var/cabin_pressure = cabin_air.return_pressure()
	var/pressure_delta = min(internal_tank_valve - cabin_pressure, (tank_air.return_pressure() - cabin_pressure) / 2)
	if(pressure_delta <= 0 || tank_air.temperature() <= 0)
		return

	var/transfer_moles = pressure_delta * cabin_air.return_volume() / (cabin_air.temperature() * R_IDEAL_GAS_EQUATION)
	cabin_air.merge(tank_air.remove(transfer_moles))

/obj/tgvehicle/sealed/vectorcraft/spacepod/proc/eject_internals_tank(mob/user)
	var/turf/T = get_turf(src)
	internal_tank.forceMove(T)
	to_chat(user, SPAN_NOTICE("You eject [internal_tank] from [src]."))
	internal_tank = null

/obj/tgvehicle/sealed/vectorcraft/spacepod/mob_enter(mob/living/M)
	if(!driver)
		driver = M
	if(get_fuel() >= 1)
		start_engine()
	else
		stop_engine()
	return ..()

/obj/tgvehicle/sealed/vectorcraft/spacepod/mob_exit(mob/living/M, silent = FALSE, randomstep = FALSE)
	. = ..()
	if(!driver)
		stop_engine()
		return
	if(driver.client)
		driver.client.pixel_x = 0
		driver.client.pixel_y = 0
	driver.pixel_x = 0
	driver.pixel_y = 0
	if(M == driver)
		driver = null
	stop_engine()
	icon_state = base_icon_state + "-off"

/obj/tgvehicle/sealed/vectorcraft/spacepod/vehicle_move(cached_direction)
	if(!driver)
		stop_engine()
	if(driver.stat == DEAD)
		mob_exit(driver)
	if(get_fuel() >= 1)
		start_engine()
	else
		stop_engine()
	dir = cached_direction
	calc_acceleration()
	calc_vector(cached_direction)
	if(pod_fueltank.reagents.has_reagent("plasma", 0.1))
		fuel_waste()

	last_thrust_time = world.time

// Because the pixel-movement/drift behavior doesn't actually go through
// the standard Moved proc, we have to do some cleanup manually.
/obj/tgvehicle/sealed/vectorcraft/spacepod/after_move(direction)
	. = ..()
	update_light()

	if(!trail)
		return

	if(world.time - last_thrust_time <= 2) // two tick's grace for holding down the thruster
		trail.generate_effect()
	else
		trail.oldposition = get_turf(src)

/obj/tgvehicle/sealed/vectorcraft/spacepod/proc/fuel_waste()
	if(prob(50))
		pod_fueltank.reagents.remove_reagent("plasma", 0.1)

/obj/tgvehicle/sealed/vectorcraft/spacepod/start_engine()
	if(dead_check())
		return
	START_PROCESSING(SSvectorcraft, src)
	if(driver)
		update_icon(UPDATE_ICON_STATE)
	else
		stop_engine()

/obj/tgvehicle/sealed/vectorcraft/spacepod/proc/toggle_lights(forced_state = null, mob/user)
	pod_flags ^= MECH_LIGHTS_ON

	for(var/mob/occupant as anything in occupants)
		var/datum/action/act = locate(/datum/action/vehicle/sealed/pod/mech_toggle_lights) in occupant.actions
		if(pod_flags & MECH_LIGHTS_ON)
			set_light(lights_range, lights_power)
			act.button_icon_state = "mech_lights_on"
		else
			set_light(MINIMUM_USEFUL_LIGHT_RANGE, LIGHTING_MINIMUM_POWER)
			act.button_icon_state = "mech_lights_off"
		to_chat(occupant, SPAN_NOTICE("Turned lights [pod_flags & MECH_LIGHTS_ON ? "on" : "off"]."))

		act.build_all_button_icons()

/obj/tgvehicle/sealed/vectorcraft/spacepod/generate_action_type()
	. = ..()
	if(istype(., /datum/action/vehicle/sealed/pod))
		var/datum/action/vehicle/sealed/pod/mecha_action = .
		mecha_action.set_chassis(src)

/obj/tgvehicle/sealed/vectorcraft/spacepod/generate_actions()
	. = ..()
	initialize_controller_action_type(/datum/action/vehicle/sealed/pod/mech_toggle_lights, VEHICLE_CONTROL_DRIVE)
	initialize_controller_action_type(/datum/action/vehicle/sealed/pod/mech_view_stats, VEHICLE_CONTROL_DRIVE)
	initialize_controller_action_type(/datum/action/vehicle/sealed/pod/eject_internals_tank, VEHICLE_CONTROL_DRIVE)

// MARK: UI

/obj/tgvehicle/sealed/vectorcraft/spacepod/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Pod", name)
		ui.open()

/obj/tgvehicle/sealed/vectorcraft/spacepod/ui_status(mob/user)
	if(contains(user))
		return UI_INTERACTIVE
	return UI_CLOSE

/obj/tgvehicle/sealed/vectorcraft/spacepod/ui_static_data(mob/user)
	var/list/data = list()

	// map of relevant flags to check tgui side, not every flag needs to be here
	data["mechflag_keys"] = list(
		"MECH_LIGHTS_ON" = MECH_LIGHTS_ON,
	)
	return data

/obj/tgvehicle/sealed/vectorcraft/spacepod/ui_data(mob/user)
	var/list/data = list()
	var/isoperator = (user in occupants) // maintenance mode outside of mech
	data["isoperator"] = isoperator
	data["name"] = name
	data["integrity"] = obj_integrity
	data["integrity_max"] = max_integrity
	data["power_level"] = pod_fueltank.reagents.total_volume
	data["power_max"] = max_fuel
	data["mecha_flags"] = pod_flags
	data["internals_pressure"] = internal_tank ? round(internal_tank.air_contents.return_pressure()) : null
	data["cabin_pressure"] = round(cabin_air.return_pressure())
	data["cabin_pressure_target"] = internal_tank_valve
	data["cabin_pressure_warning"] = WARNING_LOW_PRESSURE
	data["cabin_pressure_hazard"] = HAZARD_LOW_PRESSURE
	data["dna_lock"] = dna_lock
	return data

/obj/tgvehicle/sealed/vectorcraft/spacepod/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	switch(action)
		if("change_name")
			var/userinput = tgui_input_text(
				usr,
				message = "Choose a new pod name:",
				title = "Rename Pod",
				max_length = MAX_NAME_LEN,
				default = name
			)
			if(!userinput)
				return
			if(userinput == format_text(name))
				to_chat(usr, SPAN_NOTICE("You rename [name] to... well, [userinput]."))
				return
			name = userinput
		if("dna_lock")
			var/mob/living/carbon/user = usr
			if(!istype(user) || !user.dna)
				to_chat(user, SPAN_WARNING("You can't create a DNA lock with no DNA!"))
				return
			dna_lock = user.dna.unique_enzymes
			to_chat(user, SPAN_NOTICE("You feel a prick as the needle takes your DNA sample."))
		if("reset_dna")
			dna_lock = null
		if("toggle_lights")
			toggle_lights(user = usr)
	return TRUE

/obj/tgvehicle/sealed/vectorcraft/spacepod/fueled
	starting_fuel = TRUE

// MARK: Variants

/obj/tgvehicle/sealed/vectorcraft/spacepod/explorer
	name = "AVP-02 'Athena'"
	icon = 'icons/obj/spacepods/raptor_explorer.dmi'
	base_icon_state = "raptor_explorer"
	icon_state = "raptor_explorer-off"
	desc = "A space pod designed for exploring hazardous locations."
	max_integrity = 600

/obj/tgvehicle/sealed/vectorcraft/spacepod/sec
	name = "ASP-03 'Themis'"
	icon = 'icons/obj/spacepods/raptor_sec.dmi'
	base_icon_state = "raptor_sec"
	icon_state = "raptor_sec-off"
	desc = "An armored pod designed for security operations in the space nearby an installation."
	max_integrity = 800

/obj/tgvehicle/sealed/vectorcraft/spacepod/sec/fueled
	starting_fuel = TRUE
