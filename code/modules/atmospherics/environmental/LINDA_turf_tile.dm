/turf/simulated/Initialize(mapload)
	. = ..()
	if(!blocks_air)
		var/datum/milla_safe/turf_set_initial_air/milla = new()
		milla.invoke_async(src)

/// Gives a turf the air it starts with
/datum/milla_safe/turf_set_initial_air

/datum/milla_safe/turf_set_initial_air/on_run(turf/simulated/T)
	if(isnull(T))
		return
	if(!isnull(T.bound_air))
		// Something already read this turf's air and holds a copy. Update the copy too
		get_turf_air(T).copy_from(T.get_initial_air())
		return
	// Nothing has read it yet. Skip making a gas mixture and write straight to MILLA
	set_tile_atmos(T, oxygen = T.oxygen, carbon_dioxide = T.carbon_dioxide, nitrogen = T.nitrogen, toxins = T.toxins, sleeping_agent = T.sleeping_agent, agent_b = T.agent_b, hydrogen = T.hydrogen, water_vapor = T.water_vapor, temperature = T.temperature)
	// Anything read from MILLA before this write may now be out of date
	SSair.watched_tiles = null

/turf/simulated/proc/get_initial_air()
	var/datum/gas_mixture/air = new()
	if(!blocks_air)
		air.set_oxygen(oxygen)
		air.set_carbon_dioxide(carbon_dioxide)
		air.set_nitrogen(nitrogen)
		air.set_toxins(toxins)
		air.set_sleeping_agent(sleeping_agent)
		air.set_agent_b(agent_b)
		air.set_hydrogen(hydrogen)
		air.set_water_vapor(water_vapor)
		air.set_temperature(temperature)
	else
		air.set_oxygen(0)
		air.set_carbon_dioxide(0)
		air.set_nitrogen(0)
		air.set_toxins(0)
		air.set_sleeping_agent(0)
		air.set_agent_b(0)
		air.set_hydrogen(0)
		air.set_water_vapor(0)
		air.set_temperature(0)
	return air

/turf/simulated/Destroy()
	QDEL_NULL(active_hotspot)
	QDEL_NULL(wet_overlay)
	QDEL_NULL(wind_effect)
	return ..()

/turf/simulated/proc/mimic_temperature_solid(turf/model, conduction_coefficient)
	var/delta_temperature = (temperature_archived - model.temperature)
	if((heat_capacity > 0) && (abs(delta_temperature) > MINIMUM_TEMPERATURE_DELTA_TO_CONSIDER))

		var/heat = conduction_coefficient*delta_temperature* \
			(heat_capacity*model.heat_capacity/(heat_capacity+model.heat_capacity))
		temperature -= heat/heat_capacity

/turf/simulated/proc/share_temperature_mutual_solid(turf/simulated/sharer, conduction_coefficient)
	var/delta_temperature = (temperature_archived - sharer.temperature_archived)
	if(abs(delta_temperature) > MINIMUM_TEMPERATURE_DELTA_TO_CONSIDER && heat_capacity && sharer.heat_capacity)

		var/heat = conduction_coefficient*delta_temperature* \
			(heat_capacity*sharer.heat_capacity/(heat_capacity+sharer.heat_capacity))

		temperature -= heat/heat_capacity
		sharer.temperature += heat/sharer.heat_capacity

/turf/simulated/proc/update_visuals(use_initial_air = FALSE)
	var/new_overlay_type
	if(use_initial_air)
		new_overlay_type = initial_tile_graphic()
	else
		new_overlay_type = tile_graphic(get_readonly_air())
	if(new_overlay_type == atmos_overlay_type)
		return
	var/atmos_overlay = get_atmos_overlay_by_name(atmos_overlay_type)
	if(atmos_overlay)
		vis_contents -= atmos_overlay
		atmos_overlay_type = null

	atmos_overlay = get_atmos_overlay_by_name(new_overlay_type)
	if(atmos_overlay)
		vis_contents += atmos_overlay
		atmos_overlay_type = new_overlay_type

/turf/simulated/proc/get_atmos_overlay_by_name(name)
	switch(name)
		if("plasma")
			return GLOB.plmaster
		if("sleeping_agent")
			return GLOB.slmaster
		if("water_vapor")
			return GLOB.wvmaster
	return null

/// Returns the tile_graphic() for the gases a turf starts with, read straight from its vars
/turf/simulated/proc/initial_tile_graphic()
	if(blocks_air)
		return
	if(toxins > MOLES_PLASMA_VISIBLE)
		return "plasma"

	if(sleeping_agent > 1)
		return "sleeping_agent"

	if(water_vapor > MOLES_WATER_VAPOR_VISIBLE)
		return "water_vapor"
	return null

/turf/simulated/proc/tile_graphic(datum/gas_mixture/air)
	if(blocks_air)
		return
	if(!istype(air))
		air = get_readonly_air()
	if(air.toxins() > MOLES_PLASMA_VISIBLE)
		return "plasma"

	if(air.sleeping_agent() > 1)
		return "sleeping_agent"

	if(air.water_vapor() > MOLES_WATER_VAPOR_VISIBLE)
		return "water_vapor"
	return null

/turf/proc/high_pressure_movements(flow_x, flow_y)
	for(var/atom/movable/M in src)
		if(QDELETED(M))
			continue
		if(M.anchored)
			continue
		if(M.pulledby)
			continue
		M.experience_pressure_difference(flow_x, flow_y)

/proc/wind_direction(flow_x, flow_y)
	var/direction = 0
	if(flow_x > 0.5)
		direction |= EAST
	if(flow_x < -0.5)
		direction |= WEST
	if(flow_y > 0.5)
		direction |= NORTH
	if(flow_y < -0.5)
		direction |= SOUTH

	return direction

/atom/movable/proc/experience_pressure_difference(flow_x, flow_y)
	if(move_resist == INFINITY)
		return

	var/force_needed = max(move_resist, 1)
	if(anchored)
		force_needed *= MOVE_FORCE_FORCEPUSH_RATIO
	else
		force_needed *= MOVE_FORCE_PUSH_RATIO

	var/turf/my_turf = get_turf(src)
	var/moles
	var/turf/simulated/windy = my_turf
	var/datum/gas_mixture/bound_to_turf/bound = my_turf.bound_air
	if(istype(windy) && windy.wind_tick == SSair.milla_tick && !SSair.written_tiles[windy] && (isnull(bound) || (bound.good_until < SSair.milla_frame && !bound.dirty)))
		// Out-of-date copy, but MILLA sent the moles with the wind
		moles = windy.wind_moles
	else
		var/datum/gas_mixture/my_air = my_turf.get_readonly_air()
		moles = my_air.total_moles()

	var/air = moles / MOLES_CELLSTANDARD
	var/wind = sqrt(flow_x ** 2 + flow_y ** 2)
	var/force = wind * air * (MOVE_FORCE_DEFAULT / 5)

	if(force < force_needed)
		return

	var/direction = wind_direction(flow_x, flow_y)
	if(direction == 0)
		return

	if(last_high_pressure_movement_time >= SSair.milla_tick - 3)
		return
	last_high_pressure_movement_time = SSair.milla_tick

	air_push(direction, (force - force_needed) / force_needed)

/atom/movable/proc/air_push(direction, strength)
	step(src, direction)

/mob/living/air_push(direction, strength)
	if(HAS_TRAIT(src, TRAIT_MAGPULSE))
		return

	apply_status_effect(STATUS_EFFECT_UNBALANCED)
	apply_status_effect(STATUS_EFFECT_DIRECTIONAL_SLOW, 1 SECONDS, REVERSE_DIR(direction), min(10, strength * 5))

	if(client?.input_data?.desired_move_dir)
		return
	if(!pulling)
		return ..()

	// Make sure we don't let go of something just because the wind pushed us into it.
	var/atom/movable/was_pulling = pulling
	. = ..()
	// We were just pulling it, so we can skip all the other stuff in start_pulling and just re-establish the pull.
	pulling = was_pulling
	was_pulling.pulledby = src

/turf/simulated/proc/radiate_to_spess() //Radiate excess tile heat to space
	if(temperature > T0C) //Considering 0 degC as te break even point for radiation in and out
		var/delta_temperature = (temperature_archived - TCMB) //hardcoded space temperature
		if((heat_capacity > 0) && (abs(delta_temperature) > MINIMUM_TEMPERATURE_DELTA_TO_CONSIDER))

			var/heat = thermal_conductivity*delta_temperature* \
				(heat_capacity*HEAT_CAPACITY_VACUUM/(heat_capacity+HEAT_CAPACITY_VACUUM)) //700000 is the heat_capacity from a space turf, hardcoded here
			temperature -= heat/heat_capacity

#define INDEX_NORTH	1
#define INDEX_EAST	2
#define INDEX_SOUTH	3
#define INDEX_WEST	4

/turf/proc/Initialize_Atmos(milla_tick)
	// This is one of two places expected to call this otherwise-unsafe method.
	var/list/connectivity = private_unsafe_recalculate_atmos_connectivity()
	var/list/air = list(oxygen, carbon_dioxide, nitrogen, toxins, sleeping_agent, agent_b, hydrogen, water_vapor, temperature)
	milla_data = connectivity[1] + list(atmos_mode, SSmapping.environments[atmos_environment]) +  air + connectivity[2]

/turf/space/Initialize_Atmos(milla_tick)
	if(blocks_air || length(contents))
		return ..()
	// Nothing here can block air. Every side is open
	milla_data = list(FALSE, FALSE, FALSE, FALSE, atmos_mode, SSmapping.environments[atmos_environment], oxygen, carbon_dioxide, nitrogen, toxins, sleeping_agent, agent_b, hydrogen, water_vapor, temperature, OPEN_HEAT_TRANSFER_COEFFICIENT, OPEN_HEAT_TRANSFER_COEFFICIENT, OPEN_HEAT_TRANSFER_COEFFICIENT, OPEN_HEAT_TRANSFER_COEFFICIENT)

/turf/simulated/Initialize_Atmos(milla_tick)
	..()
	update_visuals(TRUE)

/turf/proc/recalculate_atmos_connectivity()
	// Atmos works this out for every turf when it starts
	if(!SSair.initialized)
		return
	var/datum/milla_safe/recalculate_atmos_connectivity/milla = new()
	milla.invoke_async(src)

/datum/milla_safe/recalculate_atmos_connectivity

/datum/milla_safe/recalculate_atmos_connectivity/on_run(turf/T)
	if(!istype(T))
		return

	// This is one of two places expected to call this otherwise-unsafe method.
	var/list/connectivity = T.private_unsafe_recalculate_atmos_connectivity()

	set_tile_airtight(T, connectivity[1])
	reset_superconductivity(T)
	reduce_superconductivity(T, connectivity[2])

/// This method is unsafe to use because it only updates milla_* properties, but does not write them to MILLA. Use recalculate_atmos_connectivity() instead.
/turf/proc/private_unsafe_recalculate_atmos_connectivity()
	if(blocks_air)
		var/milla_atmos_airtight = list(TRUE, TRUE, TRUE, TRUE)
		var/milla_superconductivity = list(0, 0, 0, 0)
		return list(milla_atmos_airtight, milla_superconductivity)

	var/milla_atmos_airtight = list(
		!CanAtmosPass(NORTH, FALSE),
		!CanAtmosPass(EAST, FALSE),
		!CanAtmosPass(SOUTH, FALSE),
		!CanAtmosPass(WEST, FALSE))

	var/milla_superconductivity = list(
		OPEN_HEAT_TRANSFER_COEFFICIENT,
		OPEN_HEAT_TRANSFER_COEFFICIENT,
		OPEN_HEAT_TRANSFER_COEFFICIENT,
		OPEN_HEAT_TRANSFER_COEFFICIENT)

	for(var/obj/O in src)
		if(istype(O, /obj/item))
			// Items can't block atmos.
			continue
		if(QDELING(O))
			// It's on its way out, so it's not blocking anything.
			continue
		if(!O.CanAtmosPass(NORTH))
			milla_atmos_airtight[INDEX_NORTH] = TRUE
		if(!O.CanAtmosPass(EAST))
			milla_atmos_airtight[INDEX_EAST] = TRUE
		if(!O.CanAtmosPass(SOUTH))
			milla_atmos_airtight[INDEX_SOUTH] = TRUE
		if(!O.CanAtmosPass(WEST))
			milla_atmos_airtight[INDEX_WEST] = TRUE
		milla_superconductivity[INDEX_NORTH] = min(milla_superconductivity[INDEX_NORTH], O.get_superconductivity(NORTH))
		milla_superconductivity[INDEX_EAST] = min(milla_superconductivity[INDEX_EAST], O.get_superconductivity(EAST))
		milla_superconductivity[INDEX_SOUTH] = min(milla_superconductivity[INDEX_SOUTH], O.get_superconductivity(SOUTH))
		milla_superconductivity[INDEX_WEST] = min(milla_superconductivity[INDEX_WEST], O.get_superconductivity(WEST))

	return list(milla_atmos_airtight, milla_superconductivity)

/obj/effect/wind
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	icon = 'icons/effects/tile_effects.dmi'
	icon_state = "wind"
	layer = MASSIVE_OBJ_LAYER
	blend_mode = BLEND_OVERLAY

	// See comment on attempt_init.
	initialized = TRUE

// Wind has nothing it needs to initialize, and it's not surprising if it gets both created and qdeleted during an init freeze. Prevent that from causing an init sanity error.
/obj/effect/wind/attempt_init(...)
	initialized = TRUE
	return

#undef INDEX_NORTH
#undef INDEX_EAST
#undef INDEX_SOUTH
#undef INDEX_WEST
