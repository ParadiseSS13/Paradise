/// Field generator energy that counts as running low
#define ENGINE_DRONE_FG_LOW 30
/// Average field generator energy (out of 125) needed before the PA goes on
#define ENGINE_DRONE_FG_STEADY_ENERGY 45
/// How long the field has to hold before the PA goes on
#define ENGINE_DRONE_STEADY_TIME (20 SECONDS)
/// How far from the PA control box to look for the room's machines
#define ENGINE_DRONE_SING_REACH 30
/// How far the singularity's EMPs reach. A spare PACMAN goes farther than this from the inside of the ring
#define ENGINE_DRONE_SING_EMP_REACH 10

/// Singularity/tesla room setup. Ends with the field up and the PA on
/datum/engine_checklist/singularity_room
	name = "singularity room"
	order = 30
	reach = ENGINE_DRONE_SING_REACH
	job_types = list(
		/datum/engine_job/room_place_generator,
		/datum/engine_job/room_pa_parts,
		/datum/engine_job/emitters,
		/datum/engine_job/spare_generator,
		/datum/engine_job/spare_generator_fuel,
		/datum/engine_job/room_coils,
		/datum/engine_job/room_rods,
		/datum/engine_job/collectors/singularity_room,
		/datum/engine_job/room_field_generators,
		/datum/engine_job/room_pa_on,
		/datum/engine_job/room_shutters/singularity_room,
	)
	trouble_job_types = list(/datum/engine_job/room_pa_off, /datum/engine_job/emitters/keep)
	extra_job_types = list(/datum/engine_job/room_shutters/singularity_room/open)
	sabotage_job_types = list(/datum/engine_job/emitters_off, /datum/engine_job/room_pa_max)
	/// The room's particle accelerator control box
	var/obj/machinery/particle_accelerator/control_box/control_box
	/// The engine room's area
	var/area/room
	/// When the field started holding steady, 0 if it isn't
	var/steady_since = 0

/datum/engine_checklist/singularity_room/Destroy()
	control_box = null
	room = null
	return ..()

/// Needs a PA in engineering with at least 4 bolted field generators, and a generator or singularity in the room
/datum/engine_checklist/singularity_room/present(mob/living/basic/bot/engine_drone/drone)
	for(var/obj/machinery/particle_accelerator/control_box/box as anything in SSmachines.get_by_type(/obj/machinery/particle_accelerator/control_box))
		var/area/box_area = get_area(box)
		if(box.z != drone.z || !istype(box_area, /area/station/engineering))
			continue
		control_box = box
		room = box_area
		// Clear the machines found around the last control box
		scope_cache.Cut()
		var/bolted_generators = 0
		for(var/obj/machinery/field/generator/generator as anything in in_reach(/obj/machinery/field/generator))
			if(generator.anchored)
				bolted_generators++
		if(bolted_generators < 4)
			continue
		if(length(in_reach(/obj/machinery/the_singularitygen)) || length(singularities_in_room()))
			track_center(control_box)
			return TRUE
	control_box = null
	room = null
	return FALSE

/datum/engine_checklist/singularity_room/forget_center()
	control_box = null
	room = null

/datum/engine_checklist/singularity_room/scope_center()
	return QDELETED(control_box) ? null : control_box

/// Only the accelerator's own room
/datum/engine_checklist/singularity_room/in_engine_room(atom/thing)
	return ..() && get_area(thing) == room

/// Returns the bounding box of these field generators as min_x, max_x, min_y and max_y
/datum/engine_checklist/singularity_room/proc/ring_bounds(list/generators)
	var/list/bounds = list("min_x" = INFINITY, "max_x" = 0, "min_y" = INFINITY, "max_y" = 0)
	for(var/obj/machinery/field/generator/generator as anything in generators)
		bounds["min_x"] = min(bounds["min_x"], generator.x)
		bounds["max_x"] = max(bounds["max_x"], generator.x)
		bounds["min_y"] = min(bounds["min_y"], generator.y)
		bounds["max_y"] = max(bounds["max_y"], generator.y)
	return bounds

/// Returns TRUE if the thing is on the edge of the bounding box
/datum/engine_checklist/singularity_room/proc/on_bounds_edge(atom/thing, list/bounds)
	return thing.x == bounds["min_x"] || thing.x == bounds["max_x"] || thing.y == bounds["min_y"] || thing.y == bounds["max_y"]

/// Returns the bolted field generators on the edge of the ring. Spares inside it are left out
/datum/engine_checklist/singularity_room/proc/ring_generators()
	var/list/bolted = list()
	for(var/obj/machinery/field/generator/generator as anything in in_reach(/obj/machinery/field/generator))
		if(generator.anchored)
			bolted += generator
	var/list/bounds = ring_bounds(bolted)
	. = list()
	for(var/obj/machinery/field/generator/generator as anything in bolted)
		if(on_bounds_edge(generator, bounds))
			. += generator

/// Returns the first tile on the ring's edge with no generator or field on it. Null when the ring is closed
/datum/engine_checklist/singularity_room/proc/ring_gap()
	var/list/generators = ring_generators()
	if(!length(generators))
		return null
	var/list/bounds = ring_bounds(generators)
	var/turf/corner = locate(bounds["min_x"], bounds["min_y"], control_box.z)
	var/turf/opposite_corner = locate(bounds["max_x"], bounds["max_y"], control_box.z)
	for(var/turf/edge as anything in block(corner, opposite_corner))
		if(!on_bounds_edge(edge, bounds))
			continue
		if(!(locate(/obj/machinery/field/generator) in edge) && !(locate(/obj/machinery/field/containment) in edge))
			return edge
	return null

/// Returns TRUE if a turf is inside the ring or on its edge
/datum/engine_checklist/singularity_room/proc/inside_ring(turf/spot)
	var/list/generators = ring_generators()
	if(!length(generators))
		return FALSE
	var/list/bounds = ring_bounds(generators)
	return spot.x >= bounds["min_x"] && spot.x <= bounds["max_x"] && spot.y >= bounds["min_y"] && spot.y <= bounds["max_y"]

/// Returns the middle of the ring, where the accelerator's beam lands
/datum/engine_checklist/singularity_room/proc/ring_center()
	var/list/generators = ring_generators()
	if(!length(generators))
		return null
	var/x_total = 0
	var/y_total = 0
	for(var/obj/machinery/field/generator/generator as anything in generators)
		x_total += generator.x
		y_total += generator.y
	return locate(round(x_total / length(generators)), round(y_total / length(generators)), control_box.z)

/// Returns the singularities and energy balls in the room, minus the mini balls orbiting a big one
/datum/engine_checklist/singularity_room/proc/singularities_in_room()
	. = list()
	for(var/obj/singularity/singulo as anything in GLOB.singularities)
		var/obj/singularity/energy_ball/ball = singulo
		if(istype(ball) && ball.miniball)
			continue
		if(singulo.z == control_box?.z && get_area(singulo) == room)
			. += singulo

/// Returns how many tiles a turf is from the nearest tile inside the ring
/datum/engine_checklist/singularity_room/proc/distance_from_inside_ring(turf/spot)
	var/list/generators = ring_generators()
	if(!length(generators))
		return 0
	var/list/bounds = ring_bounds(generators)
	var/inside_x = clamp(spot.x, bounds["min_x"] + 1, bounds["max_x"] - 1)
	var/inside_y = clamp(spot.y, bounds["min_y"] + 1, bounds["max_y"] - 1)
	return max(abs(spot.x - inside_x), abs(spot.y - inside_y))

/// Keeps a spare PACMAN out of reach of the singularity's EMPs. They blow PACMANs up
/datum/engine_checklist/singularity_room/spare_spot_allowed(turf/spot)
	return ..() && distance_from_inside_ring(spot) > ENGINE_DRONE_SING_EMP_REACH

/// Keeps the spare PACMAN's cable out of the field ring
/datum/engine_checklist/singularity_room/spare_route_allowed(turf/spot)
	return ..() && !inside_ring(spot)

/// The field generators need the emitters the whole time the engine runs
/datum/engine_checklist/singularity_room/spare_power_wanted()
	return TRUE

/// Only the generator job may stand inside the ring
/datum/engine_checklist/singularity_room/spot_allowed(turf/spot, datum/engine_job/job)
	return istype(job, /datum/engine_job/room_place_generator) || !inside_ring(spot)

/// Returns TRUE once the field and emitters have held steady for ENGINE_DRONE_STEADY_TIME
/datum/engine_checklist/singularity_room/proc/field_steady()
	var/list/generators = ring_generators()
	var/total_energy = 0
	var/holding = length(generators)
	for(var/obj/machinery/field/generator/generator as anything in generators)
		if(generator.active != FG_ONLINE || !length(generator.fields))
			holding = FALSE
		total_energy += generator.energy
	if(holding && (total_energy < length(generators) * ENGINE_DRONE_FG_STEADY_ENERGY || ring_gap()))
		holding = FALSE
	for(var/obj/machinery/power/emitter/emitter as anything in in_reach(/obj/machinery/power/emitter))
		if(emitter.anchored && (!emitter.active || !emitter.powered))
			holding = FALSE
	if(!holding)
		steady_since = 0
		return FALSE
	if(!steady_since)
		steady_since = world.time
	return world.time - steady_since >= ENGINE_DRONE_STEADY_TIME

/// Returns TRUE if any of the room's radiation shutters is shut
/datum/engine_checklist/singularity_room/proc/shutters_shut()
	var/datum/engine_job/room_shutters/shutters = jobs[/datum/engine_job/room_shutters/singularity_room]
	for(var/obj/machinery/door_control/button as anything in shutters.buttons())
		for(var/obj/machinery/door/poddoor/shutter as anything in shutters.shutters_for(button))
			if(shutter.density)
				return TRUE
	return FALSE

/// Waits for someone to pick singularity or tesla. Opens any shut shutters first to get into the room
/datum/engine_checklist/singularity_room/next_job(mob/living/basic/bot/engine_drone/drone, list/job_type_list)
	if(!drone.engine_pick && !(drone.bot_access_flags & BOT_COVER_EMAGGED))
		drone.update_bot_mode(BOT_ENGINE_PICK)
		drone.report("Pick singularity or tesla on my panel to start the engine room.", once = TRUE)
		return null
	. = ..()
	if(. && !istype(., /datum/engine_job/room_shutters) && shutters_shut())
		var/datum/engine_job/opener = jobs[/datum/engine_job/room_shutters/singularity_room/open]
		return opener.find_target(drone) ? opener : .

/// Reports emitters with no power, and gaps in the field ring. The PA stays off until the ring is closed
/datum/engine_checklist/singularity_room/report_stall(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_job/emitters/emitters = jobs[/datum/engine_job/emitters]
	emitters.report_no_power(drone)
	if(!control_box || control_box.active)
		return
	var/list/generators = ring_generators()
	if(!length(generators))
		return
	for(var/obj/machinery/field/generator/generator as anything in generators)
		if(generator.active != FG_ONLINE)
			return
	var/turf/gap = ring_gap()
	if(gap)
		drone.report("Singularity room: the field ring has a gap at [gap.x],[gap.y], so the accelerator stays off.", once = TRUE)

/datum/engine_checklist/singularity_room/has_work(mob/living/basic/bot/engine_drone/drone, list/job_type_list)
	return !drone.engine_pick || ..()

/datum/engine_checklist/singularity_room/running()
	return length(singularities_in_room())

/datum/engine_checklist/singularity_room/in_trouble()
	for(var/obj/singularity/singulo as anything in singularities_in_room())
		if(singulo.current_size >= STAGE_FIVE && !istype(singulo, /obj/singularity/energy_ball))
			return "the singularity is too big"
	if(running() && ring_gap())
		return "the field ring has a gap"
	for(var/obj/machinery/field/generator/generator as anything in ring_generators())
		if(generator.active == FG_ONLINE && generator.energy < ENGINE_DRONE_FG_LOW)
			return "a field generator is running low"
	return null

/// Waits by the PA. No watch spot while the field generators warm up
/datum/engine_checklist/singularity_room/watch_spot()
	for(var/obj/machinery/field/generator/generator as anything in in_reach(/obj/machinery/field/generator))
		if(generator.active == FG_CHARGING)
			return null
	return control_box

/// Tows the picked generator to the middle of the field ring and bolts it down
/datum/engine_job/room_place_generator
	name = "Moving the generator into the field"
	work_time = 3 SECONDS

/// Returns the singularity or tesla generator, whichever was picked
/datum/engine_job/room_place_generator/proc/picked_generator(mob/living/basic/bot/engine_drone/drone)
	var/want_tesla = drone.engine_pick == ENGINE_DRONE_PICK_TESLA
	for(var/obj/machinery/the_singularitygen/generator as anything in checklist.in_reach(/obj/machinery/the_singularitygen))
		if(istype(generator, /obj/machinery/the_singularitygen/tesla) == want_tesla)
			return generator

/// The middle of the ring. Nothing once the engine runs or the PA is on
/datum/engine_job/room_place_generator/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	if(sing_room.running() || sing_room.control_box?.active)
		return list()
	var/turf/center = sing_room.ring_center()
	if(!center || !picked_generator(drone))
		return list()
	return list(center)

/// Done once a generator is bolted down on the ring's middle
/datum/engine_job/room_place_generator/is_done(turf/target)
	for(var/obj/machinery/the_singularitygen/generator in target)
		if(generator.anchored)
			return TRUE
	return FALSE

/// Needs the generator fetched unless we're already towing it
/datum/engine_job/room_place_generator/needs_fetch(mob/living/basic/bot/engine_drone/drone, turf/target)
	return drone.towed != picked_generator(drone)

/datum/engine_job/room_place_generator/find_source(mob/living/basic/bot/engine_drone/drone, turf/target)
	var/obj/machinery/the_singularitygen/generator = picked_generator(drone)
	if(!generator || drone.ignores(generator))
		return null
	return generator

/datum/engine_job/room_place_generator/is_source(atom/thing)
	return istype(thing, /obj/machinery/the_singularitygen)

/// Starts towing the generator
/datum/engine_job/room_place_generator/fetch(mob/living/basic/bot/engine_drone/drone, obj/machinery/the_singularitygen/source)
	drone.start_towing(source)
	return drone.towed == source

/datum/engine_job/room_place_generator/do_work(mob/living/basic/bot/engine_drone/drone, turf/target)
	var/obj/machinery/the_singularitygen/generator = drone.towed
	if(!istype(generator) || get_dist(generator, target) > 2)
		return FALSE
	drone.stop_towing()
	generator.forceMove(target)
	generator.anchored = TRUE
	return TRUE

/// Finishes building each PA part, then has the control box scan for them
/datum/engine_job/room_pa_parts
	name = "Putting the particle accelerator together"
	work_time = 6 SECONDS

/datum/engine_job/room_pa_parts/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	. = list()
	if(!sing_room.control_box)
		return
	// The parts are always right next to the control box
	for(var/obj/structure/particle_accelerator/part in range(4, sing_room.control_box))
		. += part
	. += sing_room.control_box

/datum/engine_job/room_pa_parts/is_done(atom/target)
	if(istype(target, /obj/machinery/particle_accelerator/control_box))
		var/obj/machinery/particle_accelerator/control_box/box = target
		return box.construction_state == ACCELERATOR_READY && box.assembled
	var/obj/structure/particle_accelerator/part = target
	return part.anchored && part.construction_state == ACCELERATOR_READY

/datum/engine_job/room_pa_parts/do_work(mob/living/basic/bot/engine_drone/drone, atom/target)
	if(istype(target, /obj/machinery/particle_accelerator/control_box))
		var/obj/machinery/particle_accelerator/control_box/box = target
		box.anchored = TRUE
		box.construction_state = ACCELERATOR_READY
		box.change_power_mode(IDLE_POWER_USE)
		box.update_icon()
		box.part_scan()
		return TRUE
	var/obj/structure/particle_accelerator/part = target
	part.anchored = TRUE
	part.construction_state = ACCELERATOR_READY
	part.update_icon()
	return TRUE

/datum/engine_job/room_pa_parts/why_not(atom/target)
	if(istype(target, /obj/machinery/particle_accelerator/control_box))
		return "can't find all its parts"
	return ..()

/// Tesla only. Bolts down and wires up the tesla coils before the field closes
/datum/engine_job/room_coils
	name = "Securing the tesla coils"

/datum/engine_job/room_coils/get_candidates(mob/living/basic/bot/engine_drone/drone)
	if(drone.engine_pick != ENGINE_DRONE_PICK_TESLA)
		return list()
	return checklist.in_reach(/obj/machinery/power/tesla_coil)

/datum/engine_job/room_coils/is_done(obj/machinery/power/tesla_coil/target)
	return target.anchored && target.powernet

/datum/engine_job/room_coils/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/tesla_coil/target)
	target.anchored = TRUE
	target.connect_to_network()
	return TRUE

/// Tesla only. Bolts down the grounding rods
/datum/engine_job/room_rods
	name = "Securing the grounding rods"

/datum/engine_job/room_rods/get_candidates(mob/living/basic/bot/engine_drone/drone)
	if(drone.engine_pick != ENGINE_DRONE_PICK_TESLA)
		return list()
	return checklist.in_reach(/obj/machinery/power/grounding_rod)

/datum/engine_job/room_rods/is_done(obj/machinery/power/grounding_rod/target)
	return target.anchored

/datum/engine_job/room_rods/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/grounding_rod/target)
	target.anchored = TRUE
	return TRUE

/// Singularity only. Collectors aren't used for the tesla
/datum/engine_job/collectors/singularity_room/get_candidates(mob/living/basic/bot/engine_drone/drone)
	if(drone.engine_pick != ENGINE_DRONE_PICK_SINGULARITY)
		return list()
	return ..()

/// Welds down the ring's field generators and turns them on. The emitters charge them from there
/datum/engine_job/room_field_generators
	name = "Switching on the field generators"
	work_time = 4 SECONDS

/// Farthest from the PA first. Doing the near side last keeps the field from cutting the drone off from the PA
/datum/engine_job/room_field_generators/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return reverselist(sing_room.ring_generators())

/// Warming up counts as done. The fields come up by themselves after
/datum/engine_job/room_field_generators/is_done(obj/machinery/field/generator/target)
	return target.active != FG_OFFLINE

/datum/engine_job/room_field_generators/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/field/generator/target)
	target.state = FG_WELDED
	target.anchored = TRUE
	target.turn_on()
	return TRUE

/// Turns the PA on at its lowest setting once the field holds steady
/datum/engine_job/room_pa_on
	name = "Switching on the particle accelerator"
	risky = TRUE

/datum/engine_job/room_pa_on/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	if(!sing_room.control_box?.active && !sing_room.field_steady())
		return list()
	return list(sing_room.control_box)

/datum/engine_job/room_pa_on/is_done(obj/machinery/particle_accelerator/control_box/target)
	return target.active

/datum/engine_job/room_pa_on/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/particle_accelerator/control_box/target)
	if(!target.assembled)
		return FALSE
	if(!target.active)
		target.strength = 0
		target.toggle_power(drone, "Build pressed by [drone.builder_key]")
	return TRUE

/// Only once the PA is on or the engine runs. Shutting them earlier would lock the drone out
/datum/engine_job/room_shutters/singularity_room/ready()
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return sing_room.control_box?.active || sing_room.running()

/// Opens the radiation shutters back up before any other job in the room
/datum/engine_job/room_shutters/singularity_room/open
	name = "Opening the radiation shutters"
	work_time = 1 SECONDS
	upkeep = TRUE

/datum/engine_job/room_shutters/singularity_room/open/ready()
	return TRUE

/// Done when the button's shutters are all open. Ignores shutters welded shut
/datum/engine_job/room_shutters/singularity_room/open/is_done(obj/machinery/door_control/target)
	for(var/obj/machinery/door/poddoor/shutter as anything in shutters_for(target))
		if(shutter.density && !shutter.operating && !shutter.welded)
			return FALSE
	return TRUE

/// Opening needs no warning
/datum/engine_job/room_shutters/singularity_room/open/start_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/door_control/target)
	return

/datum/engine_job/room_shutters/singularity_room/open/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/door_control/target)
	for(var/obj/machinery/door/poddoor/shutter as anything in shutters_for(target))
		if(shutter.density)
			INVOKE_ASYNC(shutter, TYPE_PROC_REF(/obj/machinery/door/poddoor, open))
	var/datum/engine_job/room_shutters/closer = checklist.jobs[/datum/engine_job/room_shutters/singularity_room]
	closer.opened_by_us |= target
	return TRUE

/datum/engine_job/room_shutters/singularity_room/open/why_not(obj/machinery/door_control/target)
	return "didn't respond"

/// Turns the PA off during trouble
/datum/engine_job/room_pa_off
	name = "Switching off the particle accelerator"
	work_time = 1 SECONDS

/datum/engine_job/room_pa_off/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return sing_room.control_box ? list(sing_room.control_box) : list()

/datum/engine_job/room_pa_off/is_done(obj/machinery/particle_accelerator/control_box/target)
	return !target.active

/datum/engine_job/room_pa_off/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/particle_accelerator/control_box/target)
	if(target.active)
		target.toggle_power(drone)
	drone.report("Singularity room in trouble ([checklist.in_trouble() || "settling"]): accelerator off.")
	return TRUE

/// Sabotage job, turns the PA all the way up
/datum/engine_job/room_pa_max
	name = "Turning up the particle accelerator"

/datum/engine_job/room_pa_max/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return sing_room.control_box?.assembled ? list(sing_room.control_box) : list()

/datum/engine_job/room_pa_max/is_done(obj/machinery/particle_accelerator/control_box/target)
	return target.strength >= target.strength_upper_limit

/datum/engine_job/room_pa_max/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/particle_accelerator/control_box/target)
	target.strength = target.strength_upper_limit
	target.strength_change()
	target.investigate_log("increased to <font color='red'>[target.strength]</font> by emagged [drone]", INVESTIGATE_SINGULO)
	return TRUE

#undef ENGINE_DRONE_FG_LOW
#undef ENGINE_DRONE_FG_STEADY_ENERGY
#undef ENGINE_DRONE_STEADY_TIME
#undef ENGINE_DRONE_SING_REACH
#undef ENGINE_DRONE_SING_EMP_REACH
