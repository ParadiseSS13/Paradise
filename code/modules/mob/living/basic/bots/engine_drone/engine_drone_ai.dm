#define ENGINE_DRONE_WATCH_INTERVAL (5 SECONDS)

/datum/ai_controller/basic_controller/bot/engine_drone
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_UNREACHABLE_LIST_COOLDOWN = 60 SECONDS,
	)
	ai_movement = /datum/ai_movement/jps/bot/travel_to_beacon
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

/// Picks the drone's next engine job, or parks it near the engine when everything is done
/datum/ai_planning_subtree/engine_drone_work

/datum/ai_planning_subtree/engine_drone_work/select_behaviors(datum/ai_controller/basic_controller/bot/controller, seconds_per_tick)
	var/mob/living/basic/bot/engine_drone/drone = controller.pawn
	if(drone.bot_access_flags & BOT_COVER_EMAGGED)
		return plan_sabotage(controller, drone)
	if(!drone.building)
		return
	if(!length(drone.checklists))
		drone.update_bot_mode(BOT_ENGINE_NO_ENGINE)
		drone.report("No engine found to build.")
		return
	if(controller.blackboard[BB_ENGINE_NEXT_CHECK] > world.time)
		return
	var/datum/engine_job/job
	for(var/datum/engine_checklist/checklist as anything in drone.checklists)
		if(checklist.is_engine && !checklist.running_reported && checklist.running())
			checklist.running_reported = TRUE
			drone.report("The [checklist.name] is running.")
		var/trouble = checklist.in_trouble()
		if(!trouble)
			checklist.trouble_reported = FALSE
			continue
		if(!checklist.trouble_reported)
			checklist.trouble_reported = TRUE
			drone.report("[capitalize(checklist.name)] in trouble: [trouble].")
		job = checklist.next_job(drone, checklist.trouble_job_types)
		if(job)
			break
	if(!job)
		for(var/datum/engine_checklist/checklist as anything in drone.checklists)
			job = checklist.next_job(drone, checklist.job_types)
			if(job)
				break
	if(job)
		var/atom/target = job.find_target(drone)
		var/turf/spot = engine_drone_work_spot(drone, target, job)
		drone.update_bot_mode(job.name)
		if(!spot)
			controller.add_to_blacklist(target)
			drone.report("[job.name]: no room to reach [target] in [get_area_name(target, TRUE)].", once = TRUE)
			return SUBTREE_RETURN_FINISH_PLANNING
		controller.set_blackboard_key(BB_ENGINE_JOB, job)
		controller.set_blackboard_key(BB_ENGINE_JOB_TARGET, target)
		controller.set_blackboard_key(BB_ENGINE_JOB_SPOT, spot)
		controller.queue_behavior(/datum/ai_behavior/engine_drone_work, BB_ENGINE_JOB, BB_ENGINE_JOB_TARGET, BB_ENGINE_JOB_SPOT)
		return SUBTREE_RETURN_FINISH_PLANNING
	controller.set_blackboard_key(BB_ENGINE_NEXT_CHECK, world.time + ENGINE_DRONE_WATCH_INTERVAL)
	for(var/datum/engine_checklist/checklist as anything in drone.checklists)
		if(checklist.has_work(drone, checklist.job_types))
			return
	drone.update_bot_mode(BOT_ENGINE_WATCHING)
	drone.settled = TRUE
	var/datum/engine_checklist/first = drone.checklists[1]
	var/atom/spot = first.watch_spot()
	if(spot && get_dist(drone, spot) > 3)
		controller.set_blackboard_key(BB_ENGINE_PARK_TARGET, spot)
		controller.queue_behavior(/datum/ai_behavior/engine_drone_park, BB_ENGINE_PARK_TARGET)
		return SUBTREE_RETURN_FINISH_PLANNING

/// Free floor beside the target that it can be reached from, nearest the drone and away from any crystal
/proc/engine_drone_work_spot(mob/living/drone, atom/target, datum/engine_job/job)
	var/turf/best
	var/best_score
	for(var/turf/spot in (isturf(target) ? orange(1, target) : range(1, target)))
		if(spot.density || spot.is_blocked_turf(exclude_mobs = TRUE) || !spot.Adjacent(target))
			continue
		if(job && !job.checklist.spot_allowed(spot, job))
			continue
		var/score = get_dist(drone, spot)
		if(locate(/obj/machinery/atmospherics/supermatter_crystal) in range(1, spot))
			score += 100
		if(!best || score < best_score)
			best = spot
			best_score = score
	return best

/// Emagged: sabotages every running engine and keeps undoing repairs; waits while none is running
/datum/ai_planning_subtree/engine_drone_work/proc/plan_sabotage(datum/ai_controller/basic_controller/bot/controller, mob/living/basic/bot/engine_drone/drone)
	if(controller.blackboard[BB_ENGINE_NEXT_CHECK] > world.time)
		return
	for(var/datum/engine_checklist/checklist as anything in drone.checklists)
		if(!checklist.running())
			continue
		var/datum/engine_job/job = checklist.next_job(drone, checklist.sabotage_job_types)
		if(!job)
			continue
		var/atom/target = job.find_target(drone)
		var/turf/spot = engine_drone_work_spot(drone, target, job)
		if(!spot)
			controller.add_to_blacklist(target)
			continue
		drone.update_bot_mode(job.name)
		controller.set_blackboard_key(BB_ENGINE_JOB, job)
		controller.set_blackboard_key(BB_ENGINE_JOB_TARGET, target)
		controller.set_blackboard_key(BB_ENGINE_JOB_SPOT, spot)
		controller.queue_behavior(/datum/ai_behavior/engine_drone_work, BB_ENGINE_JOB, BB_ENGINE_JOB_TARGET, BB_ENGINE_JOB_SPOT)
		return SUBTREE_RETURN_FINISH_PLANNING
	drone.update_bot_mode(BOT_ENGINE_LURKING)
	controller.set_blackboard_key(BB_ENGINE_NEXT_CHECK, world.time + ENGINE_DRONE_WATCH_INTERVAL)

/// Flies to a spot beside the job's target and does the job there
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
	var/datum/engine_job/job = controller.blackboard[job_key]
	var/atom/target = controller.blackboard[target_key]
	if(QDELETED(job) || QDELETED(target))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED
	if(job.is_done(target))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
	if(!do_after(drone, job.get_work_time(), target = target) || QDELETED(target))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED
	if(!job.do_work(drone, target) || !job.work_done(drone, target))
		controller.set_blackboard_key(BB_ENGINE_JOB_PROBLEM, job.why_not(target))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED
	if(drone.settled && job.is_done(target))
		drone.report("[job.name]: put [target] in [get_area_name(target, TRUE)] back.")
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED

/datum/ai_behavior/engine_drone_work/finish_action(datum/ai_controller/basic_controller/bot/controller, succeeded, job_key, target_key, spot_key)
	var/mob/living/basic/bot/engine_drone/drone = controller.pawn
	var/datum/engine_job/job = controller.blackboard[job_key]
	var/atom/target = controller.blackboard[target_key]
	var/problem = controller.blackboard[BB_ENGINE_JOB_PROBLEM]
	if(!succeeded && !QDELETED(drone))
		drone.stop_towing()
	if(!succeeded && !QDELETED(target) && !QDELETED(drone))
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
