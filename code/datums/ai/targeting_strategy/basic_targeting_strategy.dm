// TODO: /tg/ has factions defined at the atom level and faction_check_atom
// which allows this sort of strategy to work more broadly. A refactor here
// would be necessary to take advantage of that, but unsurprisingly it is a
// pain in the ass because there are snowflake faction checks in many spots
/datum/targeting_strategy/basic
	/// When we do our basic faction check, do we look for exact faction matches?
	var/check_factions_exactly = FALSE
	/// Whether we care for seeing the target or not
	var/ignore_sight = FALSE
	/// Blackboard key containing the minimum stat of a living mob to target
	var/minimum_stat_key = BB_TARGET_MINIMUM_STAT
	/// Blackboard key for the maximum aggro range of the mob
	var/aggro_range_key = BB_AGGRO_RANGE
	/// If this blackboard key is TRUE, makes us only target wounded mobs
	var/target_wounded_key

/datum/targeting_strategy/basic/can_attack(mob/living/living_mob, atom/the_target, vision_range)
	var/datum/ai_controller/basic_controller/our_controller = living_mob.ai_controller

	if(isnull(our_controller))
		return FALSE

	if(isturf(the_target) || isnull(the_target)) // bail out on invalids
		return FALSE

	if(isobj(the_target.loc))
		var/obj/container = the_target.loc
		if(container.resistance_flags & INDESTRUCTIBLE)
			return FALSE

	var/mob/mob_target = the_target
	if(istype(mob_target)) //Target is in godmode, ignore it.
		if(living_mob.loc == the_target)
			return FALSE // We've either been eaten or are shapeshifted, let's assume the latter because we're still alive
		if(mob_target.status_flags & GODMODE)
			return FALSE

	if(vision_range && get_dist(living_mob, the_target) > vision_range)
		return FALSE

	var/aggro_range = our_controller.blackboard[aggro_range_key]
	if(aggro_range && get_dist(living_mob, the_target) > aggro_range)
		return FALSE

	if(living_mob.see_invisible < the_target.invisibility) //Target's invisible to us, forget it
		return FALSE

	if(!isturf(living_mob.loc))
		return FALSE
	if(isturf(the_target.loc) && living_mob.z != the_target.z || iseffect(the_target.loc)) // z check will always fail if target is in a mech or pawn is shapeshifted or jaunting
		return FALSE

	// can_see() walks every tile to the target. It runs after the cheap checks.
	if(isliving(the_target)) //Targeting vs living mobs
		var/mob/living/living_target = the_target
		if(faction_check(our_controller, living_mob, living_target))
			return FALSE
		if(living_target.stat > our_controller.blackboard[minimum_stat_key])
			return FALSE
		if(target_wounded_key && our_controller.blackboard[target_wounded_key] && living_target.health == living_target.maxHealth)
			return FALSE
		if(!ignore_sight && !can_see(living_mob, the_target, vision_range)) //Target has moved behind cover and we have lost line of sight to it
			return FALSE

		return TRUE

	if(!ignore_sight && !can_see(living_mob, the_target, vision_range))
		return FALSE

	if(ismecha(the_target)) //Targeting vs mechas
		var/obj/mecha/M = the_target
		if(can_attack(living_mob, M.occupant)) //Can we attack any of the occupants?
			return TRUE

	if(istype(the_target, /obj/machinery/porta_turret)) //Cringe turret! kill it!
		var/obj/machinery/porta_turret/P = the_target
		if(P.in_faction(living_mob)) //Don't attack if the turret is in the same faction
			return FALSE
		if(P.has_cover && !P.raised) //Don't attack invincible turrets
			return FALSE
		if(P.stat & BROKEN) //Or turrets that are already broken
			return FALSE
		return TRUE

	if(istype(the_target, /obj/machinery/power/emitter)) // Targetting emitters
		var/obj/machinery/power/emitter/E = the_target
		if(!E.active) // Don't attack if the emitter isn't active
			return FALSE
		return TRUE

	if(istype(the_target, /obj/tgvehicle/sealed/vectorcraft/spacepod))
		var/obj/tgvehicle/sealed/vectorcraft/spacepod/pod = the_target
		if(!pod.driver)
			return FALSE
		return !faction_check(our_controller, living_mob, pod.driver)

	return FALSE

/// Returns true if the mob and target share factions
/datum/targeting_strategy/basic/proc/faction_check(datum/ai_controller/controller, mob/living/living_mob, mob/living/the_target)
	if(controller.blackboard[BB_ALWAYS_IGNORE_FACTION] || controller.blackboard[BB_TEMPORARILY_IGNORE_FACTION])
		return FALSE
	return living_mob.faction_check_mob(the_target, exact_match = check_factions_exactly)

/datum/targeting_strategy/basic/always_check_factions
	check_factions_exactly = TRUE

/// Subtype which searches for mobs of a size relative to ours
/datum/targeting_strategy/basic/of_size
	/// If true, we will return mobs which are smaller than us. If false, larger.
	var/find_smaller = TRUE
	/// If true, we will return mobs which are the same size as us.
	var/inclusive = TRUE

/datum/targeting_strategy/basic/of_size/can_attack(mob/living/owner, atom/target, vision_range)
	if(!isliving(target))
		return FALSE
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/mob_target = target
	if(inclusive && owner.mob_size == mob_target.mob_size)
		return TRUE
	if(owner.mob_size > mob_target.mob_size)
		return find_smaller
	return !find_smaller

// This is just using the default values but the subtype makes it clearer
/datum/targeting_strategy/basic/of_size/ours_or_smaller

/datum/targeting_strategy/basic/of_size/larger
	find_smaller = FALSE
	inclusive = FALSE

/datum/targeting_strategy/basic/of_size/smaller
	inclusive = FALSE

/// Subtype more forgiving for items.
/// Careful, this can go wrong and keep a mob hyper-focused on an item it can't lose aggro on
/datum/targeting_strategy/basic/allow_items

/datum/targeting_strategy/basic/allow_items/can_attack(mob/living/living_mob, atom/the_target, vision_range)
	. = ..()
	if(isitem(the_target))
		// trust fall exercise
		return TRUE

/datum/targeting_strategy/basic/allow_turfs

/datum/targeting_strategy/basic/allow_turfs/can_attack(mob/living/living_mob, atom/the_target, vision_range)
	if(isturf(the_target))
		return TRUE
	return ..()
