/datum/ai_controller/flock
	planning_subtrees = list(
		/datum/ai_planning_subtree/generic_resist,
		/datum/ai_planning_subtree/flock_stare,
		/datum/ai_planning_subtree/flock_convert,
		/datum/ai_planning_subtree/flock_wander,
	)
	ai_traits = AI_FLAG_PAUSE_DURING_DO_AFTER
	idle_behavior =/datum/idle_behavior/flock_wander
	ai_movement = /datum/ai_movement/jps

/datum/ai_controller/flock/drone
	planning_subtrees = list(
		/datum/ai_planning_subtree/generic_resist,
		/datum/ai_planning_subtree/flock_capture,
		/datum/ai_planning_subtree/flock_attack,
		/datum/ai_planning_subtree/flock_deposit,
		/datum/ai_planning_subtree/flock_deconstruct,
		/datum/ai_planning_subtree/flock_nest,
		/datum/ai_planning_subtree/flock_reproduce,
		/datum/ai_planning_subtree/flock_heal_target,
		/datum/ai_planning_subtree/flock_open_container,
		/datum/ai_planning_subtree/flock_rummage,
		/datum/ai_planning_subtree/flock_harvest,
		/datum/ai_planning_subtree/flock_stare,
		/datum/ai_planning_subtree/flock_convert,
		/datum/ai_planning_subtree/flock_wander,
	)
