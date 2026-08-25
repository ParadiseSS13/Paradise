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
		/datum/ai_planning_subtree/goap/flockdrone
	)
