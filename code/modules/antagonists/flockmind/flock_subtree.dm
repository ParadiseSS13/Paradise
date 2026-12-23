/datum/ai_planning_subtree/goap/flockdrone
	possible_behaviors = list(
		/datum/ai_behavior/flock/stare,
		/datum/ai_behavior/flock/wander,
		/datum/ai_behavior/flock/resist,
		/datum/ai_behavior/flock/find_conversion_target,
		/datum/ai_behavior/flock/find_deconstruct_target,
		/datum/ai_behavior/flock/find_heal_target,
		/datum/ai_behavior/flock/find_existing_nest,
		/datum/ai_behavior/flock/find_harvest_target,
		/datum/ai_behavior/flock/find_closed_container,
		/datum/ai_behavior/flock/find_storage_item,
		/datum/ai_behavior/flock/find_conversion_target/nest,
		/datum/ai_behavior/flock/attack_target,
		/datum/ai_behavior/flock/find_capture_target,
		/datum/ai_behavior/flock/find_deposit_target,
	)

/datum/ai_planning_subtree/goap/flock
	possible_behaviors = list(
		/datum/ai_behavior/flock/stare,
		/datum/ai_behavior/flock/wander,
		/datum/ai_behavior/flock/resist,
		/datum/ai_behavior/flock/find_conversion_target,
	)

/datum/ai_planning_subtree/flock_capture/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/find_capture_target)
	if(controller.blackboard[BB_FLOCK_CAPTURE_TARGET])
		controller.queue_behavior(/datum/ai_behavior/flock/perform_capture)
		return SUBTREE_RETURN_FINISH_PLANNING

/datum/ai_planning_subtree/flock_attack/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/attack_target)

/datum/ai_planning_subtree/flock_deposit/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/find_deposit_target)
	if(controller.blackboard[BB_FLOCK_DEPOSIT_TARGET])
		controller.queue_behavior(/datum/ai_behavior/flock/perform_deposit)
		return SUBTREE_RETURN_FINISH_PLANNING

/datum/ai_planning_subtree/flock_deconstruct/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/find_deconstruct_target)
	if(controller.blackboard[BB_FLOCK_DECON_TARGET])
		controller.queue_behavior(/datum/ai_behavior/flock/perform_deconstruct)
		return SUBTREE_RETURN_FINISH_PLANNING

/datum/ai_planning_subtree/flock_nest/nest/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/find_conversion_target/nest)

/datum/ai_planning_subtree/flock_reproduce/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/find_existing_nest)
	if(controller.blackboard[BB_FLOCK_REPLICATE_TARGET])
		controller.queue_behavior(/datum/ai_behavior/flock/perform_replicate)
		return SUBTREE_RETURN_FINISH_PLANNING

/datum/ai_planning_subtree/flock_heal_target/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/find_heal_target)
	if(controller.blackboard[BB_FLOCK_HEAL_TARGET])
		controller.queue_behavior(/datum/ai_behavior/flock/heal)
		return SUBTREE_RETURN_FINISH_PLANNING

/datum/ai_planning_subtree/flock_open_container/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/find_closed_container)
	if(controller.blackboard[BB_FLOCK_CONTAINER_TARGET])
		controller.queue_behavior(/datum/ai_behavior/flock/perform_open_container)
		return SUBTREE_RETURN_FINISH_PLANNING

/datum/ai_planning_subtree/flock_rummage/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/find_storage_item)
	if(controller.blackboard[BB_FLOCK_RUMMAGE_TARGET])
		controller.queue_behavior(/datum/ai_behavior/flock/perform_rummage)
		return SUBTREE_RETURN_FINISH_PLANNING

/datum/ai_planning_subtree/flock_harvest/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/find_harvest_target)
	if(controller.blackboard[BB_FLOCK_HARVEST_TARGET])
		controller.queue_behavior(/datum/ai_behavior/flock/perform_harvest)
		return SUBTREE_RETURN_FINISH_PLANNING

/datum/ai_planning_subtree/flock_wander/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/wander)

/datum/ai_planning_subtree/flock_stare/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/stare)
	if(controller.blackboard[BB_FLOCK_STARE_TARGET])
		controller.queue_behavior(/datum/ai_behavior/flock/stare_at_bird)

/datum/ai_planning_subtree/flock_convert/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	controller.queue_behavior(/datum/ai_behavior/flock/find_conversion_target)
	if(controller.blackboard[BB_FLOCK_CONVERT_TARGET])
		controller.queue_behavior(/datum/ai_behavior/flock/perform_conversion)
		return SUBTREE_RETURN_FINISH_PLANNING
