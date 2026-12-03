/// How often the machines around an engine are looked up again
#define ENGINE_DRONE_SCOPE_REFRESH (30 SECONDS)

/// One kind of engine work, like switching on the emitters: finds its next undone target and does it
/datum/engine_job
	/// Status text while the drone does this job
	var/name = "Working"
	/// Whether this job can release or overheat an engine, so it waits for every job before it
	var/risky = FALSE
	/// How long one target takes, in deciseconds
	var/work_time = 2 SECONDS
	/// The checklist this job belongs to
	var/datum/engine_checklist/checklist

/datum/engine_job/New(datum/engine_checklist/owner)
	checklist = owner

/datum/engine_job/Destroy()
	checklist = null
	return ..()

/// Every atom this job works on, done or not
/datum/engine_job/proc/get_candidates(mob/living/basic/bot/engine_drone/drone)
	return list()

/// The next undone target the drone may work on now, or null
/datum/engine_job/proc/find_target(mob/living/basic/bot/engine_drone/drone)
	var/list/ignored = drone.ai_controller?.blackboard[BB_TEMPORARY_IGNORE_LIST]
	for(var/atom/candidate as anything in get_candidates(drone))
		if(QDELETED(candidate) || LAZYACCESS(ignored, candidate) || is_done(candidate) || near_singularity(candidate))
			continue
		return candidate

/// Whether any target is still undone, even ones the drone can't reach right now
/datum/engine_job/proc/has_work(mob/living/basic/bot/engine_drone/drone)
	for(var/atom/candidate as anything in get_candidates(drone))
		if(!QDELETED(candidate) && !is_done(candidate))
			return TRUE
	return FALSE

/// Whether the target's live state is already right
/datum/engine_job/proc/is_done(atom/target)
	return TRUE

/// Does the job on the target once the drone has worked on it; returns TRUE on success
/datum/engine_job/proc/do_work(mob/living/basic/bot/engine_drone/drone, atom/target)
	return FALSE

/// Whether the work took, checked right after do_work
/datum/engine_job/proc/work_done(mob/living/basic/bot/engine_drone/drone, atom/target)
	return is_done(target)

/// Why the work on a target didn't take, for the radio
/datum/engine_job/proc/why_not(atom/target)
	if(ismachinery(target))
		var/obj/machinery/machine = target
		if(machine.stat & NOPOWER)
			return "has no power"
		if(machine.stat & BROKEN)
			return "is broken"
	return "didn't respond"

/datum/engine_job/proc/get_work_time()
	return work_time

/// Whether a live singularity or energy ball is within 3 tiles of the target
/datum/engine_job/proc/near_singularity(atom/target)
	var/turf/target_turf = get_turf(target)
	for(var/obj/singularity/singulo as anything in GLOB.singularities)
		if(singulo.z == target_turf.z && get_dist(singulo, target_turf) <= 3)
			return TRUE
	return FALSE

/// One engine's jobs in order, plus its jobs for when it is in trouble and for when the drone is emagged
/datum/engine_checklist
	var/name = "engine"
	/// Checklists run lowest first
	var/order = 100
	/// Whether this is an engine; with none on the level the drone does nothing else either
	var/is_engine = TRUE
	var/list/job_types = list()
	var/list/trouble_job_types = list()
	var/list/sabotage_job_types = list()
	/// Jobs the checklist hands out itself, like reopening shutters
	var/list/extra_job_types = list()
	/// Job type to job
	var/list/jobs = list()
	/// Whether the drone has said this engine is in trouble since it last wasn't
	var/trouble_reported = FALSE
	/// Whether the drone has said this engine is running
	var/running_reported = FALSE
	/// How far from the engine its machines go
	var/reach = 15
	/// Thing type to the things of that type in the engine's rooms, looked up every ENGINE_DRONE_SCOPE_REFRESH
	var/list/scope_cache = list()
	/// When scope_cache was filled
	var/scope_time = 0

/datum/engine_checklist/New()
	for(var/job_type in job_types | trouble_job_types | sabotage_job_types | extra_job_types)
		jobs[job_type] = new job_type(src)

/datum/engine_checklist/Destroy()
	QDEL_LIST_ASSOC_VAL(jobs)
	scope_cache.Cut()
	return ..()

/// The engine itself, which its machines are found around
/datum/engine_checklist/proc/scope_center()
	return null

/// Whether a thing is one of this engine's, within reach of it
/datum/engine_checklist/proc/in_engine_room(atom/thing)
	var/atom/center = scope_center()
	return center && thing.z == center.z && get_dist(thing, center) <= reach

/// Things of a type in the engine's rooms, nearest the engine first
/datum/engine_checklist/proc/in_reach(thing_type)
	if(world.time > scope_time + ENGINE_DRONE_SCOPE_REFRESH)
		scope_cache.Cut()
		scope_time = world.time
	if(scope_cache[thing_type])
		return scope_cache[thing_type]
	var/atom/center = scope_center()
	var/list/found = list()
	if(center)
		var/list/candidates = ispath(thing_type, /obj/machinery) ? SSmachines.get_by_type(thing_type) : range(reach, center)
		for(var/atom/thing as anything in candidates)
			if(istype(thing, thing_type) && in_engine_room(thing))
				found += thing
		found = engine_drone_nearest_first(found, center)
	scope_cache[thing_type] = found
	return found

/// Whether this engine is on the drone's level
/datum/engine_checklist/proc/present(mob/living/basic/bot/engine_drone/drone)
	return FALSE

/// Whether the engine is making power
/datum/engine_checklist/proc/running()
	return FALSE

/// Why the engine is in trouble, or null
/datum/engine_checklist/proc/in_trouble()
	return null

/// Where the drone parks while it watches this engine
/datum/engine_checklist/proc/watch_spot()
	return null

/// Whether the drone may stand on a spot to do one of this checklist's jobs
/datum/engine_checklist/proc/spot_allowed(turf/spot, datum/engine_job/job)
	return TRUE

/// First job in job_type_list with a target; a risky job waits for every job before it and never runs in trouble
/datum/engine_checklist/proc/next_job(mob/living/basic/bot/engine_drone/drone, list/job_type_list)
	var/blocked = FALSE
	var/trouble = in_trouble()
	for(var/job_type in job_type_list)
		var/datum/engine_job/job = jobs[job_type]
		if(!job.risky || !(blocked || trouble))
			if(job.find_target(drone))
				return job
		if(!blocked && job.has_work(drone))
			blocked = TRUE
	return null

/// Whether any job in job_type_list has undone targets
/datum/engine_checklist/proc/has_work(mob/living/basic/bot/engine_drone/drone, list/job_type_list)
	for(var/job_type in job_type_list)
		var/datum/engine_job/job = jobs[job_type]
		if(job.has_work(drone))
			return TRUE
	return FALSE

/proc/cmp_engine_checklist_order(datum/engine_checklist/a, datum/engine_checklist/b)
	return a.order - b.order

#undef ENGINE_DRONE_SCOPE_REFRESH
