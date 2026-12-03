/// Field generator active state when its fields are up
#define ENGINE_DRONE_FG_ONLINE 2
/// Field generator state when welded to the floor
#define ENGINE_DRONE_FG_WELDED 2
/// Particle accelerator part state when finished
#define ENGINE_DRONE_PA_READY 3
/// Field generator energy below which the field counts as failing
#define ENGINE_DRONE_FG_LOW 30
/// Average field generator energy, out of 125, the field needs before the accelerator goes on
#define ENGINE_DRONE_FG_STEADY_ENERGY 45
/// How long the field must hold before the accelerator goes on
#define ENGINE_DRONE_STEADY_TIME (20 SECONDS)

/// Singularity/tesla room: the picked generator into the field ring, accelerator, emitters, coils and rods or collectors,
/// field generators, then the accelerator on and the radiation shutters shut
/datum/engine_checklist/singularity_room
	name = "singularity room"
	order = 30
	job_types = list(
		/datum/engine_job/room_place_generator,
		/datum/engine_job/room_pa_parts,
		/datum/engine_job/emitters/singularity_room,
		/datum/engine_job/room_coils,
		/datum/engine_job/room_rods,
		/datum/engine_job/collectors/singularity_room,
		/datum/engine_job/room_field_generators,
		/datum/engine_job/room_pa_on,
		/datum/engine_job/room_shutters,
	)
	trouble_job_types = list(/datum/engine_job/room_pa_off, /datum/engine_job/emitters/singularity_room/keep)
	extra_job_types = list(/datum/engine_job/room_shutters/open)
	sabotage_job_types = list(/datum/engine_job/emitters_off/singularity_room, /datum/engine_job/room_pa_max)
	/// The room's particle accelerator control box
	var/obj/machinery/particle_accelerator/control_box/control_box
	/// The engine room's area
	var/area/room
	/// When the field was last seen start holding steadily, or 0
	var/steady_since = 0

/datum/engine_checklist/singularity_room/Destroy()
	control_box = null
	room = null
	return ..()

/// An accelerator in an engineering room on the drone's level with a field ring bolted down and a generator or a
/// singularity still there; spares in storage don't count
/datum/engine_checklist/singularity_room/present(mob/living/basic/bot/engine_drone/drone)
	for(var/obj/machinery/particle_accelerator/control_box/box as anything in SSmachines.get_by_type(/obj/machinery/particle_accelerator/control_box))
		var/area/box_area = get_area(box)
		if(box.z != drone.z || !istype(box_area, /area/station/engineering))
			continue
		control_box = box
		room = box_area
		var/bolted_generators = 0
		for(var/obj/machinery/field/generator/generator as anything in things_in_room(/obj/machinery/field/generator))
			if(generator.anchored)
				bolted_generators++
		if(bolted_generators < 4)
			continue
		if(length(things_in_room(/obj/machinery/the_singularitygen)) || length(singularities_in_room()))
			return TRUE
	control_box = null
	room = null
	return FALSE

/// Things of a type standing in the room
/datum/engine_checklist/singularity_room/proc/things_in_room(thing_type)
	. = list()
	if(!control_box)
		return
	var/list/candidates = ispath(thing_type, /obj/machinery) ? SSmachines.get_by_type(thing_type) : range(20, control_box)
	for(var/atom/thing as anything in candidates)
		if(istype(thing, thing_type) && thing.z == control_box.z && get_area(thing) == room)
			. += thing

/// Singularities and energy balls in the room, not counting the small balls that orbit a big one
/datum/engine_checklist/singularity_room/proc/singularities_in_room()
	. = list()
	for(var/obj/singularity/singulo as anything in GLOB.singularities)
		var/obj/singularity/energy_ball/ball = singulo
		if(istype(ball) && ball.miniball)
			continue
		if(singulo.z == control_box?.z && get_area(singulo) == room)
			. += singulo

/// The middle of the field generators' ring, where the accelerator's beam lands
/datum/engine_checklist/singularity_room/proc/ring_center()
	var/list/generators = things_in_room(/obj/machinery/field/generator)
	if(!length(generators))
		return null
	var/x_total = 0
	var/y_total = 0
	for(var/obj/machinery/field/generator/generator as anything in generators)
		x_total += generator.x
		y_total += generator.y
	return locate(round(x_total / length(generators)), round(y_total / length(generators)), control_box.z)

/// Whether a turf is inside the field generators' box or on its edge, where the fields would wall the drone in
/datum/engine_checklist/singularity_room/proc/inside_ring(turf/spot)
	var/list/generators = things_in_room(/obj/machinery/field/generator)
	if(!length(generators))
		return FALSE
	var/min_x = INFINITY
	var/max_x = 0
	var/min_y = INFINITY
	var/max_y = 0
	for(var/obj/machinery/field/generator/generator as anything in generators)
		min_x = min(min_x, generator.x)
		max_x = max(max_x, generator.x)
		min_y = min(min_y, generator.y)
		max_y = max(max_y, generator.y)
	return spot.x >= min_x && spot.x <= max_x && spot.y >= min_y && spot.y <= max_y

/// Only the generator is set down inside the ring; every other job is done from outside it, and shutters off a shutter
/datum/engine_checklist/singularity_room/spot_allowed(turf/spot, datum/engine_job/job)
	if(istype(job, /datum/engine_job/room_shutters) && (locate(/obj/machinery/door/poddoor) in spot))
		return FALSE
	return istype(job, /datum/engine_job/room_place_generator) || !inside_ring(spot)

/// Every field generator online with fields and charged, and every emitter firing, for ENGINE_DRONE_STEADY_TIME
/datum/engine_checklist/singularity_room/proc/field_steady()
	var/list/generators = things_in_room(/obj/machinery/field/generator)
	var/total_energy = 0
	var/holding = length(generators)
	for(var/obj/machinery/field/generator/generator as anything in generators)
		if(generator.active != ENGINE_DRONE_FG_ONLINE || !length(generator.fields))
			holding = FALSE
		total_energy += generator.energy
	if(holding && total_energy < length(generators) * ENGINE_DRONE_FG_STEADY_ENERGY)
		holding = FALSE
	for(var/obj/machinery/power/emitter/emitter as anything in things_in_room(/obj/machinery/power/emitter))
		if(emitter.anchored && (!emitter.active || !emitter.powered))
			holding = FALSE
	if(!holding)
		steady_since = 0
		return FALSE
	if(!steady_since)
		steady_since = world.time
	return world.time - steady_since >= ENGINE_DRONE_STEADY_TIME

/// Whether any of the room's radiation shutters is shut
/datum/engine_checklist/singularity_room/proc/shutters_shut()
	var/datum/engine_job/room_shutters/shutters = jobs[/datum/engine_job/room_shutters]
	for(var/obj/machinery/door_control/button as anything in shutters.buttons())
		for(var/obj/machinery/door/poddoor/shutter as anything in shutters.shutters_for(button))
			if(shutter.density)
				return TRUE
	return FALSE

/// Picking singularity or tesla comes first; shut shutters are opened before any other job in the room
/datum/engine_checklist/singularity_room/next_job(mob/living/basic/bot/engine_drone/drone, list/job_type_list)
	if(!drone.engine_pick && !(drone.bot_access_flags & BOT_COVER_EMAGGED))
		drone.update_bot_mode(BOT_ENGINE_PICK)
		drone.report("Pick singularity or tesla on my panel to start the engine room.", once = TRUE)
		return null
	. = ..()
	if(. && !istype(., /datum/engine_job/room_shutters) && shutters_shut())
		var/datum/engine_job/opener = jobs[/datum/engine_job/room_shutters/open]
		return opener.find_target(drone) ? opener : .

/datum/engine_checklist/singularity_room/has_work(mob/living/basic/bot/engine_drone/drone, list/job_type_list)
	return !drone.engine_pick || ..()

/datum/engine_checklist/singularity_room/running()
	return length(singularities_in_room())

/datum/engine_checklist/singularity_room/in_trouble()
	var/list/generators = things_in_room(/obj/machinery/field/generator)
	for(var/obj/singularity/singulo as anything in singularities_in_room())
		if(singulo.current_size >= STAGE_FIVE && !istype(singulo, /obj/singularity/energy_ball))
			return "the singularity is too big"
	for(var/obj/machinery/field/generator/generator as anything in generators)
		if(generator.active == ENGINE_DRONE_FG_ONLINE && generator.energy < ENGINE_DRONE_FG_LOW)
			return "a field generator is running low"
	return null

/// By the accelerator, but nowhere while field generators warm up: the drone stays outside the ring until the fields are up
/datum/engine_checklist/singularity_room/watch_spot()
	for(var/obj/machinery/field/generator/generator as anything in things_in_room(/obj/machinery/field/generator))
		if(generator.active && generator.active != ENGINE_DRONE_FG_ONLINE)
			return null
	return control_box

/// The picked generator towed to the middle of the field ring and bolted down there
/datum/engine_job/room_place_generator
	name = "Moving the generator into the field"
	work_time = 3 SECONDS

/// The generator the drone was told to start
/datum/engine_job/room_place_generator/proc/picked_generator(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	for(var/obj/machinery/the_singularitygen/generator as anything in sing_room.things_in_room(/obj/machinery/the_singularitygen))
		if(istype(generator, /obj/machinery/the_singularitygen/tesla) == (drone.engine_pick == "tesla"))
			return generator

/datum/engine_job/room_place_generator/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/obj/machinery/the_singularitygen/generator = picked_generator(drone)
	return generator ? list(generator) : list()

/// The generator until the drone is towing it, then the ring's middle; nothing while the middle can't be reached
/datum/engine_job/room_place_generator/find_target(mob/living/basic/bot/engine_drone/drone)
	. = ..()
	if(!.)
		return
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	var/turf/center = sing_room.ring_center()
	if(LAZYACCESS(drone.ai_controller?.blackboard[BB_TEMPORARY_IGNORE_LIST], center))
		return null
	if(drone.towed == .)
		return center

/datum/engine_job/room_place_generator/is_done(atom/target)
	var/obj/machinery/the_singularitygen/generator = target
	if(!istype(generator))
		return FALSE
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return generator.anchored && get_turf(generator) == sing_room.ring_center()

/datum/engine_job/room_place_generator/do_work(mob/living/basic/bot/engine_drone/drone, atom/target)
	var/obj/machinery/the_singularitygen/generator = picked_generator(drone)
	if(!generator)
		return FALSE
	if(target == generator)
		drone.start_towing(generator)
		return TRUE
	if(drone.towed != generator || get_dist(generator, target) > 2)
		return FALSE
	drone.stop_towing()
	generator.forceMove(target)
	generator.anchored = TRUE
	return TRUE

/datum/engine_job/room_place_generator/work_done(mob/living/basic/bot/engine_drone/drone, atom/target)
	var/obj/machinery/the_singularitygen/generator = picked_generator(drone)
	if(target == generator)
		return drone.towed == generator
	return is_done(generator)

/// Accelerator parts bolted, wired and closed, then the control box scans them
/datum/engine_job/room_pa_parts
	name = "Putting the particle accelerator together"
	work_time = 6 SECONDS

/datum/engine_job/room_pa_parts/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	. = list()
	for(var/obj/structure/particle_accelerator/part in range(4, sing_room.control_box))
		. += part
	. += sing_room.control_box

/datum/engine_job/room_pa_parts/is_done(atom/target)
	if(istype(target, /obj/machinery/particle_accelerator/control_box))
		var/obj/machinery/particle_accelerator/control_box/box = target
		return box.construction_state == ENGINE_DRONE_PA_READY && box.assembled
	var/obj/structure/particle_accelerator/part = target
	return part.anchored && part.construction_state == ENGINE_DRONE_PA_READY

/datum/engine_job/room_pa_parts/do_work(mob/living/basic/bot/engine_drone/drone, atom/target)
	if(istype(target, /obj/machinery/particle_accelerator/control_box))
		var/obj/machinery/particle_accelerator/control_box/box = target
		box.anchored = TRUE
		box.construction_state = ENGINE_DRONE_PA_READY
		box.change_power_mode(IDLE_POWER_USE)
		box.update_icon()
		box.part_scan()
		return TRUE
	var/obj/structure/particle_accelerator/part = target
	part.anchored = TRUE
	part.construction_state = ENGINE_DRONE_PA_READY
	part.update_icon()
	return TRUE

/datum/engine_job/room_pa_parts/why_not(atom/target)
	if(istype(target, /obj/machinery/particle_accelerator/control_box))
		return "can't find all its parts"
	return ..()

/datum/engine_job/emitters/singularity_room/get_emitters(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return sing_room.things_in_room(/obj/machinery/power/emitter)

/// In trouble the emitters stay on, since they keep the field up
/datum/engine_job/emitters/singularity_room/keep
	name = "Keeping the emitters on"
	risky = FALSE

/// Tesla coils bolted and on the grid, before the field can wall them in
/datum/engine_job/room_coils
	name = "Securing the tesla coils"
	work_time = 2 SECONDS

/datum/engine_job/room_coils/get_candidates(mob/living/basic/bot/engine_drone/drone)
	if(drone.engine_pick != "tesla")
		return list()
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return sing_room.things_in_room(/obj/machinery/power/tesla_coil)

/datum/engine_job/room_coils/is_done(obj/machinery/power/tesla_coil/target)
	return target.anchored && target.powernet

/datum/engine_job/room_coils/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/tesla_coil/target)
	target.anchored = TRUE
	target.connect_to_network()
	return TRUE

/// Grounding rods bolted down
/datum/engine_job/room_rods
	name = "Securing the grounding rods"
	work_time = 2 SECONDS

/datum/engine_job/room_rods/get_candidates(mob/living/basic/bot/engine_drone/drone)
	if(drone.engine_pick != "tesla")
		return list()
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return sing_room.things_in_room(/obj/machinery/power/grounding_rod)

/datum/engine_job/room_rods/is_done(obj/machinery/power/grounding_rod/target)
	return target.anchored

/datum/engine_job/room_rods/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/power/grounding_rod/target)
	target.anchored = TRUE
	return TRUE

/datum/engine_job/collectors/singularity_room/get_collectors(mob/living/basic/bot/engine_drone/drone)
	if(drone.engine_pick != "singularity")
		return list()
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return sing_room.things_in_room(/obj/machinery/power/rad_collector)

/datum/engine_job/collectors/singularity_room/get_dispensers(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return sing_room.things_in_room(/obj/structure/dispenser)

/// Field generators welded down and switched on; the emitters charge them
/datum/engine_job/room_field_generators
	name = "Switching on the field generators"
	work_time = 4 SECONDS

/datum/engine_job/room_field_generators/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return sing_room.things_in_room(/obj/machinery/field/generator)

/// Warming up counts: the fields come up on their own a few seconds later
/datum/engine_job/room_field_generators/is_done(obj/machinery/field/generator/target)
	return target.active != 0

/datum/engine_job/room_field_generators/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/field/generator/target)
	target.state = ENGINE_DRONE_FG_WELDED
	target.anchored = TRUE
	target.turn_on()
	return TRUE

/// The accelerator on at its lowest setting, once the field has held steadily
/datum/engine_job/room_pa_on
	name = "Switching on the particle accelerator"
	risky = TRUE
	work_time = 2 SECONDS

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
	target.strength = 0
	target.active = TRUE
	target.change_power_mode(ACTIVE_POWER_USE)
	for(var/obj/structure/particle_accelerator/part as anything in target.connected_parts)
		part.strength = target.strength
		part.powered = TRUE
		part.update_icon()
	target.investigate_log("turned <font color='red'>ON</font> by [drone]", INVESTIGATE_SINGULO)
	return TRUE

/// Radiation shutters around the room shut, from their button
/datum/engine_job/room_shutters
	name = "Shutting the radiation shutters"
	work_time = 1 SECONDS

/// The room's shutters that share the button's id
/datum/engine_job/room_shutters/proc/shutters_for(obj/machinery/door_control/button)
	. = list()
	for(var/obj/machinery/door/poddoor/shutters/radiation/shutter in GLOB.airlocks)
		if(shutter.id_tag == button.id && shutter.z == button.z)
			. += shutter

/// Only once the accelerator is on, so the drone isn't shut out of the room first
/// The room's buttons that work radiation shutters
/datum/engine_job/room_shutters/proc/buttons()
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	. = list()
	for(var/obj/machinery/door_control/button as anything in sing_room.things_in_room(/obj/machinery/door_control))
		if(length(shutters_for(button)))
			. += button

/datum/engine_job/room_shutters/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	if(!sing_room.control_box?.active)
		return list()
	return buttons()

/datum/engine_job/room_shutters/is_done(obj/machinery/door_control/target)
	for(var/obj/machinery/door/poddoor/shutter as anything in shutters_for(target))
		if(!shutter.density && !shutter.operating)
			return FALSE
	return TRUE

/datum/engine_job/room_shutters/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/door_control/target)
	for(var/obj/machinery/door/poddoor/shutter as anything in shutters_for(target))
		if(!shutter.density)
			INVOKE_ASYNC(shutter, TYPE_PROC_REF(/obj/machinery/door/poddoor, close))
	return TRUE

/// Shut shutters opened again, before any other job in the room
/datum/engine_job/room_shutters/open
	name = "Opening the radiation shutters"

/datum/engine_job/room_shutters/open/get_candidates(mob/living/basic/bot/engine_drone/drone)
	return buttons()

/datum/engine_job/room_shutters/open/is_done(obj/machinery/door_control/target)
	for(var/obj/machinery/door/poddoor/shutter as anything in shutters_for(target))
		if(shutter.density && !shutter.operating)
			return FALSE
	return TRUE

/datum/engine_job/room_shutters/open/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/door_control/target)
	for(var/obj/machinery/door/poddoor/shutter as anything in shutters_for(target))
		if(shutter.density)
			INVOKE_ASYNC(shutter, TYPE_PROC_REF(/obj/machinery/door/poddoor, open))
	return TRUE

/// In trouble: the accelerator off
/datum/engine_job/room_pa_off
	name = "Switching off the particle accelerator"
	work_time = 1 SECONDS

/datum/engine_job/room_pa_off/get_candidates(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return sing_room.control_box ? list(sing_room.control_box) : list()

/datum/engine_job/room_pa_off/is_done(obj/machinery/particle_accelerator/control_box/target)
	return !target.active

/datum/engine_job/room_pa_off/do_work(mob/living/basic/bot/engine_drone/drone, obj/machinery/particle_accelerator/control_box/target)
	target.active = FALSE
	target.change_power_mode(IDLE_POWER_USE)
	for(var/obj/structure/particle_accelerator/part as anything in target.connected_parts)
		part.strength = null
		part.powered = FALSE
		part.update_icon()
	target.investigate_log("turned <font color='green'>OFF</font> by [drone]", INVESTIGATE_SINGULO)
	drone.report("Singularity room in trouble ([checklist.in_trouble() || "settling"]): accelerator off.")
	return TRUE

/datum/engine_job/emitters_off/singularity_room/get_emitters(mob/living/basic/bot/engine_drone/drone)
	var/datum/engine_checklist/singularity_room/sing_room = checklist
	return sing_room.things_in_room(/obj/machinery/power/emitter)

/// Sabotage: the accelerator turned all the way up
/datum/engine_job/room_pa_max
	name = "Turning up the particle accelerator"
	work_time = 2 SECONDS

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

#undef ENGINE_DRONE_FG_ONLINE
#undef ENGINE_DRONE_FG_WELDED
#undef ENGINE_DRONE_PA_READY
#undef ENGINE_DRONE_FG_LOW
#undef ENGINE_DRONE_FG_STEADY_ENERGY
#undef ENGINE_DRONE_STEADY_TIME
