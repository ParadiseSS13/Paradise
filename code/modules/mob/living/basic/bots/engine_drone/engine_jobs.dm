// The engine drone's jobs. Each engine has a checklist of jobs that get done in order.
// The drone works on the first job that still has something to do.
// get_candidates() finds a job's machines, is_done() checks them and do_work() sets them up.
// Jobs that need something brought over first, like a plasma tank for a collector, use needs_fetch() and fetch().
// Checklists also have jobs for when the engine is in trouble, and for an emagged drone to wreck it.

/// How often a checklist looks up the machines in its engine room again
#define ENGINE_DRONE_SCOPE_REFRESH (30 SECONDS)

/// One step of setting up an engine, like switching on the emitters
/datum/engine_job
	/// Shown as the drone's status while doing this job
	var/name = "Working"
	/// Can this job start the engine or heat it up? Risky jobs wait for every job before them
	var/risky = FALSE
	/// How long the drone works on each machine for this job
	var/work_time = 2 SECONDS
	/// If the engine can't run without this job's machines, what to call them when none are found
	var/required_machines
	/// Is doing this job again our own upkeep, like refuelling? Then the radio doesn't say something was put back
	var/upkeep = FALSE
	/// The checklist this job belongs to
	var/datum/engine_checklist/checklist

/datum/engine_job/New(datum/engine_checklist/owner)
	checklist = owner

/datum/engine_job/Destroy()
	checklist = null
	return ..()

/// Returns everything this job works on, done or not
/datum/engine_job/proc/get_candidates(mob/living/basic/bot/engine_drone/drone)
	return list()

/// Returns TRUE if this machine is already set up the way this job wants it
/datum/engine_job/proc/is_done(atom/target)
	return TRUE

/// Called before the work_time wait starts. Used for warnings
/datum/engine_job/proc/start_work(mob/living/basic/bot/engine_drone/drone, atom/target)
	return

/// Sets the machine up after the work_time wait. Returns TRUE if it worked
/datum/engine_job/proc/do_work(mob/living/basic/bot/engine_drone/drone, atom/target)
	return FALSE

/// Returns TRUE if the work really took. Checked right after do_work()
/datum/engine_job/proc/work_done(mob/living/basic/bot/engine_drone/drone, atom/target)
	return is_done(target)

/// Returns TRUE if redoing this job is our own upkeep. The radio only reports other redos as putting something back
/datum/engine_job/proc/own_redo(atom/target)
	return upkeep

/// Returns TRUE if the drone has to bring something to this machine first
/datum/engine_job/proc/needs_fetch(mob/living/basic/bot/engine_drone/drone, atom/target)
	return FALSE

/// Returns where to get what this machine needs, like a tank dispenser. Null if there's nowhere
/datum/engine_job/proc/find_source(mob/living/basic/bot/engine_drone/drone, atom/target)
	return null

/// Returns TRUE if this is somewhere the drone picks things up from
/datum/engine_job/proc/is_source(atom/thing)
	return FALSE

/// Picks up what the drone needs from the source. Returns TRUE if it got it
/datum/engine_job/proc/fetch(mob/living/basic/bot/engine_drone/drone, atom/source)
	return FALSE

/// Returns TRUE if this job would use the item the drone is carrying
/datum/engine_job/proc/wants(mob/living/basic/bot/engine_drone/drone, obj/item/item)
	return FALSE

/// Returns TRUE if the drone may stand on this tile while doing this job
/datum/engine_job/proc/spot_allowed(turf/spot)
	return TRUE

/// Returns why the work on a machine didn't take, for the radio
/datum/engine_job/proc/why_not(atom/target)
	if(ismachinery(target))
		var/obj/machinery/machine = target
		if(machine.stat & NOPOWER)
			return "has no power"
		if(machine.stat & BROKEN)
			return "is broken"
	return "didn't respond"

/// Returns the next thing to go to for this job. Can be a pickup spot if the machine needs something first
/datum/engine_job/proc/find_target(mob/living/basic/bot/engine_drone/drone)
	var/atom/first_needing_fetch
	for(var/atom/candidate as anything in get_candidates(drone))
		if(QDELETED(candidate) || drone.ignores(candidate) || is_done(candidate) || near_singularity(candidate))
			continue
		// Do machines that don't need anything fetched first
		if(!needs_fetch(drone, candidate))
			return candidate
		if(!first_needing_fetch)
			first_needing_fetch = candidate
	if(first_needing_fetch)
		return find_source(drone, first_needing_fetch)
	return null

/// Returns TRUE if any machine still needs this job, even one the drone can't reach right now
/datum/engine_job/proc/has_work(mob/living/basic/bot/engine_drone/drone)
	for(var/atom/candidate as anything in get_candidates(drone))
		if(!QDELETED(candidate) && !is_done(candidate))
			return TRUE
	return FALSE

/// Returns TRUE if a singularity or energy ball is within 3 tiles of the target
/datum/engine_job/proc/near_singularity(atom/target)
	var/turf/target_turf = get_turf(target)
	for(var/obj/singularity/singulo as anything in GLOB.singularities)
		if(singulo.z == target_turf.z && get_dist(singulo, target_turf) <= 3)
			return TRUE
	return FALSE

/// One kind of engine and the jobs that set it up, in order
/datum/engine_checklist
	/// What the radio calls this engine
	var/name = "engine"
	/// Checklists with a lower number are worked on first
	var/order = 100
	/// FALSE for side work like the SMES and solars, which only gets done alongside a real engine
	var/is_engine = TRUE
	/// Jobs that set the engine up, in the order the drone does them
	var/list/job_types = list()
	/// Jobs the drone does while the engine is in trouble, like switching the emitters off
	var/list/trouble_job_types = list()
	/// Jobs an emagged drone does to wreck the engine
	var/list/sabotage_job_types = list()
	/// Other jobs the checklist starts by itself, like opening the shutters again
	var/list/extra_job_types = list()
	/// Assoc list of job type to job
	var/list/jobs = list()
	/// Have we reported this engine's trouble yet? Resets once the trouble is over
	var/trouble_reported = FALSE
	/// Have we reported this engine running yet?
	var/running_reported = FALSE
	/// How many tiles from the engine its machines can be
	var/reach = 15
	/// Assoc list of machine type to the machines of that type in the engine room. Cleared every 30 seconds
	var/list/scope_cache = list()
	/// When scope_cache was last cleared
	var/scope_time = 0
	/// The free tile picked for a spare PACMAN
	var/turf/spare_spot
	/// Tiles for a new cable from the emitters' grid to spare_spot, if the PACMAN needs one
	var/list/spare_route

/datum/engine_checklist/New()
	for(var/job_type in job_types | trouble_job_types | sabotage_job_types | extra_job_types)
		jobs[job_type] = new job_type(src)

/datum/engine_checklist/Destroy()
	QDEL_LIST_ASSOC_VAL(jobs)
	scope_cache.Cut()
	spare_spot = null
	spare_route = null
	return ..()

/// Returns TRUE if this engine is on the drone's z-level, and stores the engine for later
/datum/engine_checklist/proc/present(mob/living/basic/bot/engine_drone/drone)
	return FALSE

/// Returns the engine object, like the supermatter crystal. Machines get searched for around it
/datum/engine_checklist/proc/scope_center()
	return null

/// Drops our references when the engine object gets deleted
/datum/engine_checklist/proc/track_center(atom/center)
	RegisterSignal(center, COMSIG_PARENT_QDELETING, PROC_REF(on_center_deleted), override = TRUE)

/datum/engine_checklist/proc/on_center_deleted(datum/source)
	SIGNAL_HANDLER
	scope_cache.Cut()
	forget_center()

/// Clears the reference to the engine object
/datum/engine_checklist/proc/forget_center()
	return

/// Returns TRUE if a thing belongs to this engine's rooms
/datum/engine_checklist/proc/in_engine_room(atom/thing)
	var/atom/center = scope_center()
	return center && thing.z == center.z && get_dist(thing, center) <= reach

/// Returns the things of a type in this engine's rooms, nearest the engine first
/datum/engine_checklist/proc/in_reach(thing_type)
	if(world.time > scope_time + ENGINE_DRONE_SCOPE_REFRESH)
		scope_cache.Cut()
		scope_time = world.time
	if(scope_cache[thing_type])
		return scope_cache[thing_type]
	var/atom/center = scope_center()
	var/list/found = list()
	if(center)
		// Machines can come from SSmachines, everything else needs a range() search
		var/list/candidates = ispath(thing_type, /obj/machinery) ? SSmachines.get_by_type(thing_type) : range(reach, center)
		for(var/atom/thing as anything in candidates)
			if(istype(thing, thing_type) && in_engine_room(thing))
				found += thing
		found = engine_drone_nearest_first(found, center)
	scope_cache[thing_type] = found
	return found

/// Returns TRUE if the engine is making power
/datum/engine_checklist/proc/running()
	return FALSE

/// Returns why the engine is in trouble, like "the crystal is too hot", or null if it is fine
/datum/engine_checklist/proc/in_trouble()
	return null

/// Returns where the drone waits while it watches this engine
/datum/engine_checklist/proc/watch_spot()
	return null

/// Returns TRUE if the drone may stand on this floor tile to do one of this checklist's jobs
/datum/engine_checklist/proc/spot_allowed(turf/spot, datum/engine_job/job)
	return TRUE

/// Returns the first job in the list with something to do right now
/datum/engine_checklist/proc/next_job(mob/living/basic/bot/engine_drone/drone, list/job_type_list)
	var/earlier_job_unfinished = FALSE
	var/trouble = in_trouble()
	for(var/job_type in job_type_list)
		var/datum/engine_job/job = jobs[job_type]
		// A risky job never runs while the engine is in trouble or an earlier job still has work left
		if(!job.risky || !(earlier_job_unfinished || trouble))
			if(job.find_target(drone))
				return job
		if(!earlier_job_unfinished && job.has_work(drone))
			earlier_job_unfinished = TRUE
	return null

/// Returns TRUE if any job in the list still has a machine to set up
/datum/engine_checklist/proc/has_work(mob/living/basic/bot/engine_drone/drone, list/job_type_list)
	for(var/job_type in job_type_list)
		var/datum/engine_job/job = jobs[job_type]
		if(job.has_work(drone))
			return TRUE
	return FALSE

/// Called when no setup job can go ahead. Reports what the engine is waiting on, if anything
/datum/engine_checklist/proc/report_stall(mob/living/basic/bot/engine_drone/drone)
	return

/// Returns the names of required machines missing from the engine room
/datum/engine_checklist/proc/missing_machines(mob/living/basic/bot/engine_drone/drone)
	. = list()
	for(var/job_type in job_types)
		var/datum/engine_job/job = jobs[job_type]
		if(job.required_machines && !length(job.get_candidates(drone)))
			. += job.required_machines

/// Sorts checklists so the lowest order comes first
/proc/cmp_engine_checklist_order(datum/engine_checklist/a, datum/engine_checklist/b)
	return a.order - b.order

/// Returns the things sorted nearest the center first
/proc/engine_drone_nearest_first(list/things, atom/center)
	var/list/by_distance = list()
	for(var/atom/thing as anything in things)
		by_distance[thing] = get_dist(thing, center)
	sortTim(by_distance, GLOBAL_PROC_REF(cmp_numeric_asc), TRUE)
	. = list()
	for(var/atom/thing as anything in by_distance)
		. += thing

#undef ENGINE_DRONE_SCOPE_REFRESH
