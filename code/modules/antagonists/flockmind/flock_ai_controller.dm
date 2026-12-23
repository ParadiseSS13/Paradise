/datum/ai_controller/flock
	planning_subtrees = list(
		/datum/ai_planning_subtree/generic_resist,
		/datum/ai_planning_subtree/flock_stare,
		/datum/ai_planning_subtree/flock_convert,
	)
	idle_behavior =/datum/idle_behavior/flock_wander
	ai_movement = /datum/ai_movement/jps

/datum/ai_controller/flock/drone
	planning_subtrees = list(
		/datum/ai_behavior/flock/resist,
		/datum/ai_behavior/flock/find_capture_target,
		/datum/ai_behavior/flock/attack_target,
		/datum/ai_behavior/flock/find_deposit_target,
		/datum/ai_behavior/flock/find_deconstruct_target,
		/datum/ai_behavior/flock/find_conversion_target/nest,
		/datum/ai_behavior/flock/find_existing_nest,
		/datum/ai_behavior/flock/find_heal_target,
		/datum/ai_behavior/flock/find_closed_container,
		/datum/ai_behavior/flock/find_storage_item,
		/datum/ai_behavior/flock/find_harvest_target,
		/datum/ai_behavior/flock/find_conversion_target,
		/datum/ai_behavior/flock/wander,
		/datum/ai_behavior/flock/stare,
	)
