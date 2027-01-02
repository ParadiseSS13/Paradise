#define BOT_FRUSTRATION_LIMIT 35
#define BOT_ANGER_THRESHOLD 30

/datum/ai_controller/basic_controller/bot/hygienebot
	blackboard = list(
		BB_SALUTE_MESSAGES = list(
			"salutes",
			"nods in appreciation towards",
		),
		BB_WASH_FRUSTRATION = 0,
	)
	reset_keys = list(
		BB_WASH_TARGET,
		BB_BEACON_TARGET,
		BB_PREVIOUS_BEACON_TARGET,
		BB_BOT_SUMMON_TARGET,
	)
	planning_subtrees = list(
		/datum/ai_planning_subtree/generic_resist,
		/datum/ai_planning_subtree/respond_to_summon,
		/datum/ai_planning_subtree/handle_hygienebot_speech,
		/datum/ai_planning_subtree/handle_hygienebot_frustration,
		/datum/ai_planning_subtree/wash_people,
		/datum/ai_planning_subtree/salute_authority,
		/datum/ai_planning_subtree/find_patrol_beacon/hygienebot,
	)
	ai_movement = /datum/ai_movement/jps/bot/hygienebot

/datum/ai_movement/jps/bot/hygienebot
	maximum_length = 20
	max_pathing_attempts = 15

// Idle speech
/datum/ai_planning_subtree/handle_hygienebot_speech
	var/speech_chance = 5

/datum/ai_planning_subtree/handle_hygienebot_speech/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	var/mob/living/basic/bot/hygienebot/bot_pawn = controller.pawn
	// we cant speak!
	if(!(bot_pawn.hygiene_mode_flags & HYGIENEBOT_SPEAK_MODE))
		return

	speech_chance = (bot_pawn.bot_access_flags & BOT_COVER_EMAGGED) ? 15 : initial(speech_chance)

	if(!SPT_PROB(speech_chance, seconds_per_tick))
		return

	controller.queue_behavior(/datum/ai_behavior/handle_hygienebot_speech, BB_ANNOUNCE_ABILITY, bot_pawn.mode, bot_pawn.bot_access_flags)

/datum/ai_behavior/handle_hygienebot_speech
	action_cooldown = 100 SECONDS
	behavior_flags = AI_BEHAVIOR_CAN_PLAN_DURING_EXECUTION

/datum/ai_behavior/handle_hygienebot_speech/perform(seconds_per_tick, datum/ai_controller/controller, announce_key, mode, cover_flags)
	. = ..()
	var/datum/action/cooldown/bot_announcement/announcement = controller.blackboard[announce_key]
	var/list/speech_to_pick_from

	if(mode == BOT_IDLE)
		speech_to_pick_from = controller.blackboard[BB_IDLE_SPEECH]

	if(!length(speech_to_pick_from))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED

	announcement.announce(pick(speech_to_pick_from))
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED

// Frustration
/datum/ai_planning_subtree/handle_hygienebot_frustration

/datum/ai_planning_subtree/handle_hygienebot_frustration/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	if(!controller.blackboard_key_exists(BB_WASH_TARGET))
		return
	var/frustration_count = controller.blackboard[BB_WASH_FRUSTRATION]
	controller.set_blackboard_key(BB_WASH_FRUSTRATION, min(frustration_count + 1, BOT_FRUSTRATION_LIMIT))
	if(controller.blackboard[BB_WASH_FRUSTRATION] < BOT_ANGER_THRESHOLD)
		return
	var/mob/living/basic/bot/hygienebot/bot_pawn = controller.pawn
	// we cant speak!
	if(!(bot_pawn.hygiene_mode_flags & HYGIENEBOT_SPEAK_MODE))
		return

	controller.queue_behavior(/datum/ai_behavior/handle_hygienebot_frustration, BB_ANNOUNCE_ABILITY, bot_pawn.mode, bot_pawn.bot_access_flags)
	return SUBTREE_RETURN_FINISH_PLANNING

/datum/ai_behavior/handle_hygienebot_frustration
	action_cooldown = 40 SECONDS
	behavior_flags = AI_BEHAVIOR_CAN_PLAN_DURING_EXECUTION

/datum/ai_behavior/handle_hygienebot_frustration/perform(seconds_per_tick, datum/ai_controller/basic_controller/bot/controller, announce_key, mode, cover_flags)
	. = ..()
	var/mob/living/basic/bot/bot_pawn = controller.pawn
	controller.add_to_blacklist(controller.blackboard[BB_WASH_TARGET], 45 SECONDS)
	controller.clear_blackboard_key(BB_WASH_TARGET)
	controller.set_blackboard_key(BB_WASH_FRUSTRATION, 0)
	var/datum/action/cooldown/bot_announcement/announcement = controller.blackboard[announce_key]

	if(bot_pawn.bot_access_flags & BOT_COVER_EMAGGED)
		announcement.announce(pick(controller.blackboard[BB_HYGIENEBOT_CHASED_EMAGGED_SPEECH]))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
	announcement.announce(pick(controller.blackboard[BB_HYGIENEBOT_CHASED_SPEECH]))
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED

// Subtree to wash people
/datum/ai_planning_subtree/wash_people

/datum/ai_planning_subtree/wash_people/select_behaviors(datum/ai_controller/basic_controller/bot/controller, seconds_per_tick)
	var/mob/living/basic/bot/bot_pawn = controller.pawn

	var/atom/wash_target = controller.blackboard[BB_WASH_TARGET]
	if(QDELETED(wash_target))
		controller.queue_behavior(/datum/ai_behavior/find_valid_wash_targets, BB_WASH_TARGET, bot_pawn.bot_access_flags)
		return

	if(get_dist(bot_pawn, wash_target) < 9)
		controller.queue_behavior(/datum/ai_behavior/wash_target, BB_WASH_TARGET)
		return SUBTREE_RETURN_FINISH_PLANNING

	controller.clear_blackboard_key(BB_WASH_TARGET) // delete if too far
	controller.queue_behavior(/datum/ai_behavior/handle_hygienebot_frustration, BB_ANNOUNCE_ABILITY, bot_pawn.mode, bot_pawn.bot_access_flags)

/datum/ai_behavior/find_valid_wash_targets
	action_cooldown = 5 SECONDS

/datum/ai_behavior/find_valid_wash_targets/perform(seconds_per_tick, datum/ai_controller/basic_controller/bot/controller, target_key, our_access_flags)
	. = ..()
	var/list/ignore_list = controller.blackboard[BB_TEMPORARY_IGNORE_LIST]
	var/atom/found_target
	for(var/mob/living/carbon/human/wash_potential in oview(5, controller.pawn))
		if(found_target)
			break

		if(wash_potential.stat != CONSCIOUS)
			continue

		if(LAZYACCESS(ignore_list, wash_potential))
			continue

		if(our_access_flags & BOT_COVER_EMAGGED)
			found_target = wash_potential
			break

		if(isgrey(wash_potential))
			continue

		if(wash_potential.blood_DNA)
			found_target = wash_potential
			break

		for(var/atom/clothing in wash_potential.get_equipped_items())
			if(clothing.blood_DNA)
				found_target = wash_potential
				break

	if(isnull(found_target))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED

	controller.set_blackboard_key(target_key, found_target)
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED

/datum/ai_behavior/find_valid_wash_targets/finish_action(datum/ai_controller/controller, succeeded, target_key)
	. = ..()
	if(!succeeded)
		return
	var/datum/action/cooldown/bot_announcement/announcement = controller.blackboard[BB_ANNOUNCE_ABILITY]
	var/mob/living/basic/bot/hygienebot/bot_pawn = controller.pawn
	if(bot_pawn.bot_access_flags & BOT_COVER_EMAGGED)
		announcement.announce(pick(controller.blackboard[BB_HYGIENEBOT_FOUND_EMAGGED]))
		return
	announcement.announce(pick(controller.blackboard[BB_HYGIENEBOT_FOUND]))

/datum/ai_behavior/wash_target
	behavior_flags = AI_BEHAVIOR_REQUIRE_MOVEMENT | AI_BEHAVIOR_CAN_PLAN_DURING_EXECUTION
	required_distance = 0

/datum/ai_behavior/wash_target/setup(datum/ai_controller/controller, target_key)
	. = ..()
	var/atom/target = controller.blackboard[target_key]
	if(QDELETED(target))
		return FALSE
	set_movement_target(controller, target)

/datum/ai_behavior/wash_target/perform(seconds_per_tick, datum/ai_controller/basic_controller/bot/controller, target_key)
	. = ..()
	var/mob/living/carbon/human/unclean_target = controller.blackboard[target_key]
	var/mob/living/basic/living_pawn = controller.pawn
	if(QDELETED(unclean_target))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED
	if(get_dist(living_pawn, unclean_target) > 0)
		return AI_BEHAVIOR_INSTANT
	living_pawn.melee_attack(unclean_target)
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED

/datum/ai_behavior/wash_target/finish_action(datum/ai_controller/basic_controller/bot/controller, succeeded, target_key)
	. = ..()
	controller.clear_blackboard_key(target_key)
	var/wash_frustration = controller.blackboard[BB_WASH_FRUSTRATION]
	var/mob/living/basic/bot/bot_pawn = controller.pawn

	if(!succeeded && wash_frustration <= BOT_ANGER_THRESHOLD)
		controller.set_blackboard_key(BB_WASH_FRUSTRATION, min(wash_frustration + 1, BOT_FRUSTRATION_LIMIT))
		return
	else if(!succeeded && wash_frustration > BOT_ANGER_THRESHOLD)
		controller.queue_behavior(/datum/ai_behavior/handle_hygienebot_frustration, BB_ANNOUNCE_ABILITY, bot_pawn.mode, bot_pawn.bot_access_flags)
		return

	controller.set_blackboard_key(BB_WASH_FRUSTRATION, 0)
	controller.add_to_blacklist(controller.blackboard[BB_WASH_TARGET], 30 SECONDS)
	controller.clear_blackboard_key(BB_WASH_TARGET)
	var/datum/action/cooldown/bot_announcement/announcement = controller.blackboard[BB_ANNOUNCE_ABILITY]
	if(bot_pawn.bot_access_flags & BOT_COVER_EMAGGED)
		announcement.announce(pick(controller.blackboard[BB_EMAGGED_SPEECH]))
		return
	announcement.announce(pick(controller.blackboard[BB_HYGIENEBOT_WASHED]))

/datum/ai_planning_subtree/find_patrol_beacon/hygienebot/select_behaviors(datum/ai_controller/controller, seconds_per_tick)
	var/mob/living/basic/bot/hygienebot/bot_pawn = controller.pawn
	if(bot_pawn.hygiene_mode_flags & HYGIENEBOT_STATIONARY_MODE)
		return
	return ..()

/datum/ai_behavior/travel_towards/beacon/hygienebot
	new_movement_type = /datum/ai_movement/jps/bot/hygienebot/travel_to_beacon

/datum/ai_movement/jps/bot/hygienebot/travel_to_beacon
	maximum_length = AI_BOT_PATH_LENGTH

#undef BOT_ANGER_THRESHOLD
#undef BOT_FRUSTRATION_LIMIT
