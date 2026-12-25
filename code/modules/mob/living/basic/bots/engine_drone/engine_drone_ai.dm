/// How long we wait before looking for work again when there's nothing to do
#define ENGINE_DRONE_WATCH_INTERVAL (5 SECONDS)
/// Problem text for work that got cut short. These retry soon and stay off the radio
#define ENGINE_DRONE_INTERRUPTED "interrupted"

/datum/ai_controller/basic_controller/bot/engine_drone
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_UNREACHABLE_LIST_COOLDOWN = 60 SECONDS,
	)
	ai_movement = /datum/ai_movement/jps/bot/engine_drone
	// Other bots give up at 120 tiles. Solar arrays can be a whole station apart
	max_target_distance = 255
	planning_subtrees = list(
		/datum/ai_planning_subtree/generic_resist,
		/datum/ai_planning_subtree/respond_to_summon,
		/datum/ai_planning_subtree/engine_drone_work,
	)
	reset_keys = list(
		BB_ENGINE_JOB,
		BB_ENGINE_JOB_TARGET,
		BB_ENGINE_JOB_SPOT,
		BB_ENGINE_PARK_TARGET,
		BB_BOT_SUMMON_TARGET,
	)

/// Getting from one solar array to the next can take around 400 steps
/datum/ai_movement/jps/bot/engine_drone
	maximum_length = 500
	max_pathing_attempts = 10

/// Picks our next engine job, or parks us near the engine when everything is done
/datum/ai_planning_subtree/engine_drone_work

/datum/ai_planning_subtree/engine_drone_work/select_behaviors(datum/ai_controller/basic_controller/bot/controller, seconds_per_tick)
	var/mob/living/basic/bot/engine_drone/drone = controller.pawn
	if(drone.bot_access_flags & BOT_COVER_EMAGGED)
		return plan_sabotage(controller, drone)
	if(!drone.building)
		return
	if(!length(drone.checklists))
		if(drone.mode != BOT_ENGINE_NO_ENGINE)
			drone.update_bot_mode(BOT_ENGINE_NO_ENGINE)
		drone.report("There's nothing here for me to set up.", once = TRUE)
		return
	if(controller.blackboard[BB_ENGINE_NEXT_CHECK] > world.time)
		return
	drone.drop_unwanted()
	// Engines in trouble come first
	var/datum/engine_job/job = find_trouble_job(drone) || find_build_job(drone)
	if(job)
		queue_job(controller, drone, job)
		return SUBTREE_RETURN_FINISH_PLANNING
	controller.set_blackboard_key(BB_ENGINE_NEXT_CHECK, world.time + ENGINE_DRONE_WATCH_INTERVAL)
	return watch_engines(controller, drone)

/// Reports engines that start running or get into trouble. Returns a job that fixes the trouble, if any
/datum/ai_planning_subtree/engine_drone_work/proc/find_trouble_job(mob/living/basic/bot/engine_drone/drone)
	for(var/datum/engine_checklist/checklist as anything in drone.checklists)
		if(checklist.is_engine && !checklist.running_reported && checklist.running())
			checklist.running_reported = TRUE
			drone.report("The [checklist.name] is running.")
		var/trouble = checklist.in_trouble()
		if(!trouble)
			if(checklist.trouble_reported && drone.build_finished)
				// Note down what we switched off while the trouble still keeps it off the radio
				checklist.report_undone(drone)
				drone.report("The [checklist.name] is out of trouble. I'll leave it to you to start it back up.")
			checklist.trouble_reported = FALSE
			continue
		if(!checklist.trouble_reported)
			checklist.trouble_reported = TRUE
			drone.report("[capitalize(checklist.name)] in trouble: [trouble].")
		var/datum/engine_job/job = checklist.next_job(drone, checklist.trouble_job_types)
		if(job)
			return job

/// Returns the next setup job, going through the engines in order
/datum/ai_planning_subtree/engine_drone_work/proc/find_build_job(mob/living/basic/bot/engine_drone/drone)
	for(var/datum/engine_checklist/checklist as anything in drone.checklists)
		var/datum/engine_job/job
		// Once the build is done we only report problems. Fixing them is up to engineering
		if(drone.build_finished)
			checklist.report_undone(drone)
			job = checklist.next_upkeep_job(drone)
		else
			job = checklist.next_job(drone, checklist.job_types)
		if(job)
			return job
		checklist.report_stall(drone)

/// Queues up a job. Returns FALSE and blacklists the target if there's no free tile next to it
/datum/ai_planning_subtree/engine_drone_work/proc/queue_job(datum/ai_controller/basic_controller/bot/controller, mob/living/basic/bot/engine_drone/drone, datum/engine_job/job)
	var/atom/target = job.find_target(drone)
	var/turf/spot = engine_drone_work_spot(drone, target, job)
	if(!spot)
		controller.add_to_blacklist(target)
		drone.report("[job.name]: no room to reach [target] in [get_area_name(target, TRUE)].", once = TRUE)
		return FALSE
	drone.update_bot_mode(job.name)
	controller.set_blackboard_key(BB_ENGINE_JOB, job)
	controller.set_blackboard_key(BB_ENGINE_JOB_TARGET, target)
	controller.set_blackboard_key(BB_ENGINE_JOB_SPOT, spot)
	controller.queue_behavior(/datum/ai_behavior/engine_drone_work, BB_ENGINE_JOB, BB_ENGINE_JOB_TARGET, BB_ENGINE_JOB_SPOT)
	return TRUE

/// Parks near the engine to watch it once there's nothing left to do
/datum/ai_planning_subtree/engine_drone_work/proc/watch_engines(datum/ai_controller/basic_controller/bot/controller, mob/living/basic/bot/engine_drone/drone)
	var/has_engine = FALSE
	// Don't call the build finished while an engine is still warming up
	var/all_running = TRUE
	for(var/datum/engine_checklist/checklist as anything in drone.checklists)
		// Jobs stuck waiting, like collectors with no plasma tanks left, still count as work
		if(!drone.build_finished && checklist.has_work(drone, checklist.job_types))
			return
		if(checklist.is_engine)
			has_engine = TRUE
			if(!checklist.running())
				all_running = FALSE
	drone.update_bot_mode(has_engine ? BOT_ENGINE_WATCHING : BOT_ENGINE_DONE)
	if(all_running && !drone.build_finished)
		drone.build_finished = TRUE
		drone.report("Setup finished.[has_engine ? " I'll keep watch and call out any problems." : ""]")
	var/atom/spot = has_engine ? null : drone.build_spot
	for(var/datum/engine_checklist/checklist as anything in drone.checklists)
		if(checklist.is_engine)
			spot = checklist.watch_spot()
			if(spot)
				break
	if(spot && get_dist(drone, spot) > 3)
		controller.set_blackboard_key(BB_ENGINE_PARK_TARGET, spot)
		controller.queue_behavior(/datum/ai_behavior/engine_drone_park, BB_ENGINE_PARK_TARGET)
		return SUBTREE_RETURN_FINISH_PLANNING

/// Emagged drones wreck every running engine and undo any repairs
/datum/ai_planning_subtree/engine_drone_work/proc/plan_sabotage(datum/ai_controller/basic_controller/bot/controller, mob/living/basic/bot/engine_drone/drone)
	if(controller.blackboard[BB_ENGINE_NEXT_CHECK] > world.time)
		return
	for(var/datum/engine_checklist/checklist as anything in drone.checklists)
		if(!checklist.running())
			continue
		var/datum/engine_job/job = checklist.next_job(drone, checklist.sabotage_job_types)
		if(job && queue_job(controller, drone, job))
			return SUBTREE_RETURN_FINISH_PLANNING
	drone.update_bot_mode(BOT_ENGINE_LURKING)
	controller.set_blackboard_key(BB_ENGINE_NEXT_CHECK, world.time + ENGINE_DRONE_WATCH_INTERVAL)

/// Returns the free tile next to the target that's closest to the drone, avoiding the supermatter if it can
/proc/engine_drone_work_spot(mob/living/drone, atom/target, datum/engine_job/job)
	var/turf/best
	var/best_score
	for(var/turf/spot in (isturf(target) ? orange(1, target) : range(1, target)))
		if(spot.density || spot.is_blocked_turf(exclude_mobs = TRUE) || !spot.Adjacent(target))
			continue
		if(job && (!job.spot_allowed(spot) || !job.checklist.spot_allowed(spot, job)))
			continue
		// Lower is better. Tiles next to the crystal are a last resort
		var/score = get_dist(drone, spot)
		if(locate(/obj/machinery/atmospherics/supermatter_crystal) in range(1, spot))
			score += 100
		if(!best || score < best_score)
			best = spot
			best_score = score
	return best

/// Flies to a tile next to the job's target and does the job there
/datum/ai_behavior/engine_drone_work
	behavior_flags = AI_BEHAVIOR_REQUIRE_MOVEMENT
	required_distance = 0
	action_cooldown = 0.5 SECONDS

/datum/ai_behavior/engine_drone_work/setup(datum/ai_controller/controller, job_key, target_key, spot_key)
	. = ..()
	var/atom/target = controller.blackboard[target_key]
	var/turf/spot = controller.blackboard[spot_key]
	if(QDELETED(target) || isnull(spot) || isnull(controller.blackboard[job_key]))
		return FALSE
	set_movement_target(controller, spot)

/datum/ai_behavior/engine_drone_work/perform(seconds_per_tick, datum/ai_controller/controller, job_key, target_key, spot_key)
	. = ..()
	var/mob/living/basic/bot/engine_drone/drone = controller.pawn
	// perform() keeps getting called while an earlier call waits on do_after(). Let that one finish
	if(LAZYACCESS(drone.do_afters, "engine_drone_work"))
		return
	var/datum/engine_job/job = controller.blackboard[job_key]
	var/atom/target = controller.blackboard[target_key]
	if(QDELETED(job) || QDELETED(target))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED
	// Is this a pickup, like grabbing a tank from a dispenser?
	var/fetching = job.is_source(target)
	if(!fetching && job.is_done(target))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
	controller.ai_movement.stop_moving_towards(controller)
	if(!fetching)
		job.start_work(drone, target)
	// The interaction key adds this to do_afters. That pauses the bot's AI until it's done
	var/worked = do_after(drone, job.work_time, target = target, interaction_key = "engine_drone_work")
	// A stand down, reset or emag during the wait has already ended this behavior
	if(QDELETED(job) || QDELETED(target) || controller.blackboard[job_key] != job)
		return AI_BEHAVIOR_INSTANT
	if(!drone.building && !(drone.bot_access_flags & BOT_COVER_EMAGGED))
		return AI_BEHAVIOR_INSTANT
	// A risky job is dropped if the engine got into trouble during the wait
	if(job.risky && job.checklist.in_trouble())
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
	if(!worked)
		controller.set_blackboard_key(BB_ENGINE_JOB_PROBLEM, ENGINE_DRONE_INTERRUPTED)
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED
	var/success
	if(fetching)
		success = job.fetch(drone, target)
	else
		success = job.do_work(drone, target) && job.work_done(drone, target)
	if(!success)
		controller.set_blackboard_key(BB_ENGINE_JOB_PROBLEM, job.why_not(target))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED

/datum/ai_behavior/engine_drone_work/finish_action(datum/ai_controller/basic_controller/bot/controller, succeeded, job_key, target_key, spot_key)
	var/mob/living/basic/bot/engine_drone/drone = controller.pawn
	var/datum/engine_job/job = controller.blackboard[job_key]
	var/atom/target = controller.blackboard[target_key]
	var/problem = controller.blackboard[BB_ENGINE_JOB_PROBLEM]
	if(!succeeded && !QDELETED(drone))
		drone.stop_towing()
	// Skip failed targets for a while and work on something else. Stand downs aren't failures
	if(!succeeded && !QDELETED(target) && !QDELETED(drone) && !drone.cancelling)
		if(problem == ENGINE_DRONE_INTERRUPTED)
			controller.add_to_blacklist(target, 10 SECONDS)
		else
			controller.add_to_blacklist(target)
			if(problem)
				drone.report("[job?.name]: [target] in [get_area_name(target, TRUE)] [problem].", once = TRUE)
			else
				drone.report("[job?.name]: can't reach [target] in [get_area_name(target, TRUE)].", once = TRUE)
	controller.clear_blackboard_key(job_key)
	controller.clear_blackboard_key(target_key)
	controller.clear_blackboard_key(spot_key)
	controller.clear_blackboard_key(BB_ENGINE_JOB_PROBLEM)
	return ..()

/// Flies within 3 tiles of the engine to wait
/datum/ai_behavior/engine_drone_park
	behavior_flags = AI_BEHAVIOR_REQUIRE_MOVEMENT
	required_distance = 3

/datum/ai_behavior/engine_drone_park/setup(datum/ai_controller/controller, target_key)
	. = ..()
	var/atom/spot = controller.blackboard[target_key]
	if(QDELETED(spot))
		return FALSE
	set_movement_target(controller, spot)

/datum/ai_behavior/engine_drone_park/perform(seconds_per_tick, datum/ai_controller/controller, target_key)
	. = ..()
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/datum/ai_behavior/engine_drone_park/finish_action(datum/ai_controller/controller, succeeded, target_key)
	controller.clear_blackboard_key(target_key)
	return ..()

#undef ENGINE_DRONE_WATCH_INTERVAL
#undef ENGINE_DRONE_INTERRUPTED
