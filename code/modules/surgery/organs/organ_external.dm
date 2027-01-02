/****************************************************
				EXTERNAL ORGANS
****************************************************/
/obj/item/organ/external
	name = "external"
	max_damage = 0
	organ_tag = "limb"

	blocks_emissive = FALSE

	var/brute_mod = 1
	var/burn_mod = 1

	var/icon_name = null
	var/body_part = null
	var/icon_position = 0

	var/model
	var/force_icon

	var/icobase = 'icons/mob/human_races/r_human.dmi'		// Normal icon set.

	var/damage_state = "00"
	var/brute_dam = 0
	var/burn_dam = 0
	var/max_size = 0
	var/icon/mob_icon
	var/gendered_icon = FALSE
	var/limb_name
	var/limb_flags
	var/s_tone = null
	var/s_col = null // If this is instantiated, it should be a hex value.
	var/list/child_icons = list()
	var/perma_injury = 0
	var/dismember_at_max_damage = FALSE
	/// If the organ has been properly attached or not. Limbs on mobs and robotic ones
	var/properly_attached = FALSE

	var/obj/item/organ/external/parent
	var/list/obj/item/organ/external/children
	var/list/convertable_children = list()

	// Does the organ take reduce damage from EMPs? IPC limbs get this by default
	var/emp_resistant = FALSE

	// Internal organs of this body part
	var/list/internal_organs = list()

	var/damage_msg = SPAN_WARNING("You feel an intense pain")

	var/open = 0  // If the body part has an open incision from surgery. Can have values > 1.
	var/sabotaged = FALSE //If a prosthetic limb is emagged, it will detonate when it fails.
	var/encased       // Needs to be opened with a saw to access the organs.

	var/obj/item/hidden = null
	var/list/embedded_objects = list()
	var/amputation_point // Descriptive string used in amputation.
	var/can_grasp
	var/can_stand
	var/malfdamage

	var/splinted_count = 0 //Time when this organ was last splinted
	///If this organ's max HP is reduced by the IPC magnetic joints implant or by the Frail Trait for IPCs
	var/fragile = FALSE
	///The level of false skin used to cover robotic organs on the limb. Updated when too damaged, when installed, or when an organ with it is installed.
	var/augmented_skin_cover_level = 0
	/// Whether this robotic limb has synthetic skin applied
	var/has_synthetic_skin = FALSE
	/// Stored facial identity for synthetic skin (head only)
	var/synthetic_skin_identity = null
	/// Stored skin color for synthetic skin
	var/synthetic_skin_colour = null
	/// Stored tone for IPC synthetic skin (because they're so special)
	var/synthetic_skin_robot_tone = 'icons/mob/human_races/r_human.dmi'

// When the limb is not on a person, make sure it faces south so it's always visible.
/obj/item/organ/external/setDir()
	dir = SOUTH

/obj/item/organ/external/necrotize(update_sprite=TRUE, ignore_vital_death = FALSE)
	if(status & (ORGAN_ROBOT|ORGAN_DEAD))
		return
	status |= ORGAN_DEAD
	if(dead_icon)
		icon_state = dead_icon
	if(owner)
		to_chat(owner, SPAN_NOTICE("You can't feel your [name] anymore..."))
		owner.update_body()
		if(vital && !ignore_vital_death)
			owner.death()

/obj/item/organ/external/Destroy()
	if(parent && parent.children)
		parent.children -= src

	parent = null

	if(internal_organs)
		for(var/obj/item/organ/internal/O in internal_organs)
			internal_organs -= O
			O.remove(owner,special = 1)
			qdel(O)

	if(owner)
		owner.bodyparts_by_name[limb_name] = null
		owner.splinted_limbs -= src

	QDEL_LIST_CONTENTS(children)

	QDEL_LIST_CONTENTS(embedded_objects)

	QDEL_NULL(hidden)

	return ..()

/obj/item/organ/external/examine(mob/user)
	. = ..()

	var/list/embedded_names = list()
	for(var/obj/item/I in embedded_objects)
		embedded_names += "[I]"
	if(length(embedded_names))
		. += SPAN_WARNING("You can see [english_list(embedded_names)] embedded.")

/obj/item/organ/external/update_health()
	damage = min(max_damage, (brute_dam + burn_dam))
	return


/obj/item/organ/external/Initialize(mapload, mob/living/carbon/holder)
	. = ..()
	if(ishuman(holder))
		var/mob/living/carbon/human/H = holder
		icobase = H.dna.species.icobase
		replaced(H)
		sync_colour_to_human(H)
		properly_attached = TRUE

	if(is_robotic())
		// These can just be slapped on.
		properly_attached = TRUE

	get_icon()

	// so you can just smack the limb onto a guy to start the "surgery"
	var/application_surgery
	if(!is_robotic())
		application_surgery = /datum/surgery/reattach
	else
		application_surgery = /datum/surgery/reattach_synth

	AddComponent(/datum/component/surgery_initiator/limb, forced_surgery = application_surgery)


/obj/item/organ/external/proc/add_limb_flags()
	if(HAS_TRAIT(owner, TRAIT_NO_BONES))
		limb_flags |= CANNOT_BREAK
		encased = null // no bones to saw

	if(HAS_TRAIT(owner, TRAIT_STURDY_LIMBS))
		limb_flags |= CANNOT_DISMEMBER

	if(HAS_TRAIT(owner, TRAIT_BURN_WOUND_IMMUNE))
		limb_flags |= CANNOT_BURN
	if(HAS_TRAIT(owner, TRAIT_IB_IMMUNE))
		limb_flags |= CANNOT_INT_BLEED

/obj/item/organ/external/proc/remove_limb_flags()
	if(!HAS_TRAIT(owner, TRAIT_NO_BONES))
		limb_flags &= ~CANNOT_BREAK
		encased = initial(encased)

	if(!HAS_TRAIT(owner, TRAIT_STURDY_LIMBS))
		limb_flags &= ~CANNOT_DISMEMBER

	if(!HAS_TRAIT(owner, TRAIT_BURN_WOUND_IMMUNE))
		limb_flags &= ~CANNOT_BURN
	if(!HAS_TRAIT(owner, TRAIT_IB_IMMUNE))
		limb_flags &= ~CANNOT_INT_BLEED

/obj/item/organ/external/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(!ishuman(target))
		return ..()
	var/mob/living/carbon/human/patient = target
	if(is_robotic() && HAS_TRAIT(patient, TRAIT_IPC_JOINTS_MAG) && isnull(patient.bodyparts_by_name[limb_name]))
		user.drop_item_to_ground(src)
		replaced(patient)
		patient.update_body()
		patient.updatehealth()
		patient.UpdateDamageIcon()
		user.visible_message(
			SPAN_NOTICE("[user] has attached [patient]'s [src] to the [amputation_point]."),
			SPAN_NOTICE("You have attached [patient]'s [src] to the [amputation_point]."))
		return ITEM_INTERACT_COMPLETE
	return ..()

/obj/item/organ/external/replaced(mob/living/carbon/human/target)
	owner = target
	loc = null
	if(iscarbon(owner))
		SEND_SIGNAL(owner, COMSIG_CARBON_GAIN_ORGAN, src)
	if(istype(owner))
		if(!isnull(owner.bodyparts_by_name[limb_name]))
			log_debug("Duplicate organ in slot \"[limb_name]\", mob '[target]'")
		owner.bodyparts_by_name[limb_name] = src
		owner.bodyparts |= src
		for(var/atom/movable/stuff in src)
			stuff.attempt_become_organ(src, owner)

	if(parent_organ)
		parent = owner.bodyparts_by_name[src.parent_organ]
		if(parent)
			if(!parent.children)
				parent.children = list()
			parent.children.Add(src)

	if(owner.has_embedded_objects())
		owner.throw_alert("embeddedobject", /atom/movable/screen/alert/embeddedobject)

/obj/item/organ/external/attempt_become_organ(obj/item/organ/external/parent,mob/living/carbon/human/H)
	if(parent_organ != parent.limb_name)
		return FALSE
	replaced(H)
	return TRUE

/****************************************************
			DAMAGE PROCS
****************************************************/

/obj/item/organ/external/receive_damage(brute, burn, sharp, used_weapon = null, list/forbidden_limbs = list(), ignore_resists = FALSE, updating_health = TRUE)
	var/max_limb_damage = max_damage
	if(owner && fragile)
		max_limb_damage -= (HAS_TRAIT(owner, TRAIT_IPC_JOINTS_MAG) ? max_damage * 0.25 : 0)
	if(owner && HAS_TRAIT(owner, TRAIT_FRAIL))
		if(ismachineperson(owner) && !fragile) //check for the upper and lower body when it's an IPC
			max_limb_damage = max_damage //keep upper and lower body health the same to prevent immortality
		else
			max_limb_damage /= 2
	if(tough && !ignore_resists)
		brute = max(0, brute - 5)
		burn = max(0, burn - 4)

	if((brute <= 0) && (burn <= 0))
		return 0

	if(!ignore_resists && !ismachineperson(owner)) //Machine people can't have augmented limbs, and this lets us give them no strange damage issues from countering the 33% resist
		brute *= brute_mod
		burn *= burn_mod

	//I would move the delimb check below fractures and burn wounds, but it would cause issues. As such we save the incoming damage here.
	var/original_brute = brute
	var/original_burn = burn
	var/limb_brute = brute_dam
	var/limb_burn = burn_dam

	// See if bones need to break
	check_fracture(brute)
	// check if we need to inflict internal bleeding
	check_for_internal_bleeding(brute)
	// See if we need to inflict severe burns
	check_for_burn_wound(burn)
	// See what happens to the skin covers.
	check_skin_covers(brute, burn)
	// Threshold needed to have a chance of hurting internal bits with something sharp
#define LIMB_SHARP_THRESH_INT_DMG 5
	// Threshold needed to have a chance of hurting internal bits
#define LIMB_THRESH_INT_DMG 10
	// Probability of taking internal damage from sufficient force, while otherwise healthy
#define LIMB_DMG_PROB 5
	// High brute damage or sharp objects may damage internal organs
	if(internal_organs && (brute_dam >= max_limb_damage || (((sharp && brute >= LIMB_SHARP_THRESH_INT_DMG) || brute >= LIMB_THRESH_INT_DMG) && prob(LIMB_DMG_PROB))))
		// Damage an internal organ
		if(internal_organs && length(internal_organs))
			var/obj/item/organ/internal/I = pick(internal_organs)
			I.receive_damage(brute * 0.5)

	if(status & ORGAN_BROKEN && prob(40) && brute && !owner.stat)
		owner.emote("scream")	//getting hit on broken hand hurts
	if(status & ORGAN_SPLINTED && prob((brute + burn) * 4)) //taking damage to splinted limbs removes the splints
		status &= ~ORGAN_SPLINTED
		owner.visible_message(SPAN_DANGER("The splint on [owner]'s left arm unravels from [owner.p_their()] [name]!"),SPAN_USERDANGER("The splint on your [name] unravels!"))
		owner.handle_splints()
	if(used_weapon)
		add_autopsy_data("[used_weapon]", brute + burn)
	else
		add_autopsy_data(null, brute + burn)

	// Make sure we don't exceed the maximum damage a limb can take before dismembering
	if((brute_dam + burn_dam + brute + burn) < max_limb_damage)
		brute_dam += brute
		burn_dam += burn
	else
		//If we can't inflict the full amount of damage, spread the damage in other ways
		//How much damage can we actually cause?
		var/can_inflict = max_limb_damage - (brute_dam + burn_dam)
		if(can_inflict)
			if(brute > 0)
				//Inflict all burte damage we can
				brute_dam = min(brute_dam + brute, brute_dam + can_inflict)
				var/temp = can_inflict
				//How much mroe damage can we inflict
				can_inflict = max(0, can_inflict - brute)
				//How much brute damage is left to inflict
				brute = max(0, brute - temp)

			if(burn > 0 && can_inflict)
				//Inflict all burn damage we can
				burn_dam = min(burn_dam + burn, burn_dam + can_inflict)
				//How much burn damage is left to inflict
				burn = max(0, burn - can_inflict)
		//If there are still hurties to dispense
		if(burn || brute)
			//List organs we can pass it to
			var/list/obj/item/organ/external/possible_points = list()
			if(parent)
				possible_points += parent
			if(children)
				for(var/organ in children)
					if(organ)
						possible_points += organ
			if(length(forbidden_limbs))
				possible_points -= forbidden_limbs
			if(length(possible_points))
				//And pass the pain around
				var/obj/item/organ/external/target = pick(possible_points)
				target.receive_damage(brute, burn, sharp, used_weapon, forbidden_limbs + src, ignore_resists = TRUE) //If the damage was reduced before, don't reduce it again
			if(owner && dismember_at_max_damage && body_part != UPPER_TORSO && body_part != LOWER_TORSO && !HAS_TRAIT(owner, TRAIT_IPC_JOINTS_SEALED)) // We've ensured all damage to the mob is retained, now let's drop it, if necessary.
				droplimb(1) //Clean loss, just drop the limb and be done

	var/mob/living/carbon/owner_old = owner //Need to update health, but need a reference in case the below check cuts off a limb.

	// Check if synthetic skin should be removed from damage
	check_synthetic_skin_damage()

	//If limb took enough damage, try to cut or tear it off
	if(owner)
		if(sharp && !(limb_flags & CANNOT_DISMEMBER))
			if(limb_brute + limb_burn >= max_limb_damage && prob(original_brute / 2))
				droplimb(0, DROPLIMB_SHARP)
			if(limb_brute + limb_burn >= max_limb_damage && prob(original_burn / 2))
				droplimb(0, DROPLIMB_BURN)

	if(owner_old && updating_health)
		owner_old.updatehealth("limb receive damage")
	brute_dam = round_health(brute_dam)
	burn_dam = round_health(burn_dam)
	return update_state()

#undef LIMB_SHARP_THRESH_INT_DMG
#undef LIMB_THRESH_INT_DMG
#undef LIMB_DMG_PROB

/obj/item/organ/external/proc/heal_damage(brute, burn, internal = 0, robo_repair = 0, updating_health = TRUE)
	if(is_robotic() && !robo_repair)
		return

	brute_dam = max(brute_dam - brute, 0)
	burn_dam  = max(burn_dam - burn, 0)

	var/datum/wound/fracture = get_wound(/datum/wound/fracture)
	if(internal && fracture)
		status &= ~ORGAN_BROKEN
		fracture.cure_wound()
		perma_injury = 0

	if(updating_health)
		owner.updatehealth("limb heal damage")

	brute_dam = round_health(brute_dam)
	burn_dam = round_health(burn_dam)
	return update_state()

/obj/item/organ/external/emp_act(severity)
	if(!is_robotic() || emp_proof)
		return
	if(tough) // Augmented limbs (remember they take -5 brute/-4 burn damage flat so any value below is compensated)
		switch(severity)
			if(EMP_HEAVY)
				// 44 total burn damage with 11 augmented limbs
				receive_damage(0, 8)
			if(EMP_LIGHT)
				// 22 total burn damage with 11 augmented limbs
				receive_damage(0, 6)
			if(EMP_WEAKENED)
				// 11 total burn damage with 11 augmented limbs
				receive_damage(0, 5)
	else if(emp_resistant) // IPC limbs
		switch(severity)
			if(EMP_HEAVY)
				if(owner && HAS_TRAIT(owner, TRAIT_EMP_WEAK))
					// 5.9 burn damage, 64.9 damage with 11 limbs.
					receive_damage(0, 5.9)
				else
					// 2.3 burn damage, 25.3 damage with 11 limbs.
					receive_damage(0, 2.3)
			if(EMP_LIGHT)
				if(owner && HAS_TRAIT(owner, TRAIT_EMP_WEAK))
					// 3.63 burn damage, 39.93 damage with 11 limbs.
					receive_damage(0, 3.63)
				else
					// 1.1 burn damage, 12.1 damage with 11 limbs.
					receive_damage(0, 1.1)
			if(EMP_RESIST_BODY)
				if(owner && HAS_TRAIT(owner, TRAIT_EMP_WEAK))
					// 1.9 burn damage, 20.9 damage with 11 limbs.
					receive_damage(0, 1.9)
				else
					// 0.9 burn damage, 9.9 damage with 11 limbs.
					receive_damage(0, 0.9)
			if(EMP_WEAKENED)
				if(owner && HAS_TRAIT(owner, TRAIT_EMP_WEAK))
					// 1.32 (2 * .66 burn mod) burn damage, 14.52 damage with 11 limbs.
					receive_damage(0, 2)
				else
					// 0.6 burn damage, 6.6 damage with 11 limbs.
					receive_damage(0, 0.6)
	else // Basic prosthetic limbs
		switch(severity)
			if(EMP_HEAVY)
				receive_damage(0, 20)
			if(EMP_LIGHT)
				receive_damage(0, 7)
			if(EMP_WEAKENED)
				receive_damage(0, 3)

/*
This function completely restores a damaged organ to perfect condition.
*/
/obj/item/organ/external/rejuvenate()
	damage_state = "00"
	surgeryize()
	if(is_robotic())	//Robotic organs stay robotic.
		status = ORGAN_ROBOT
	else if(HAS_TRAIT(src, TRAIT_I_WANT_BRAINS_ORGAN))
		status = ORGAN_DEAD
	else
		status = 0
	germ_level = 0
	perma_injury = 0
	brute_dam = 0
	burn_dam = 0
	if(!HAS_TRAIT(src, TRAIT_I_WANT_BRAINS_ORGAN)) // zombies's wounds don't close. Because thats cool.
		open = ORGAN_CLOSED //Closing all wounds.

	// handle internal organs
	for(var/obj/item/organ/internal/current_organ in internal_organs)
		current_organ.rejuvenate()

	for(var/datum/wound/wound as anything in wound_list)
		wound.cure_wound()

	for(var/obj/item/organ/external/EO in contents)
		EO.rejuvenate()

	if(owner)
		owner.updatehealth("limb rejuvenate")
	update_state()
	if(!owner)
		START_PROCESSING(SSobj, src)

/****************************************************
			PROCESSING & UPDATING
****************************************************/

//Determines if we even need to process this organ.

/obj/item/organ/external/process()
	if(owner)
		//Chem traces slowly vanish
		if(owner.life_tick % 10 == 0)
			for(var/chemID in trace_chemicals)
				trace_chemicals[chemID] = trace_chemicals[chemID] - 1
				if(trace_chemicals[chemID] <= 0)
					trace_chemicals.Remove(chemID)

	if(..())
		if(owner.germ_level > germ_level && infection_check())
			//Open wounds can become infected
			germ_level++

//Updating germ levels. Handles organ germ levels and necrosis.
/*
The INFECTION_LEVEL values defined in setup.dm control the time it takes to reach the different
infection levels. Since infection growth is exponential, you can adjust the time it takes to get
from one germ_level to another using the rough formula:

desired_germ_level = initial_germ_level*e^(desired_time_in_seconds/1000)

So if I wanted it to take an average of 15 minutes to get from level one (100) to level two
I would set INFECTION_LEVEL_TWO to 100*e^(15*60/1000) = 245. Note that this is the average time,
the actual time is dependent on RNG.

INFECTION_LEVEL_ONE		below this germ level nothing happens, and the infection doesn't grow
INFECTION_LEVEL_TWO		above this germ level the infection will start to spread to internal and adjacent organs
INFECTION_LEVEL_THREE	above this germ level the player will take additional toxin damage per second, and will die in minutes without
						antitox..

Note that amputating the affected organ does in fact remove the infection from the player's body.
*/

/obj/item/organ/external/handle_germs()

	if(germ_level < INFECTION_LEVEL_TWO)
		return ..()

	if(germ_level >= INFECTION_LEVEL_TWO)
		//spread the infection to internal organs
		var/obj/item/organ/internal/target_organ = null	//make internal organs become infected one at a time instead of all at once
		for(var/obj/item/organ/internal/I in internal_organs)
			if(I.germ_level > 0 && I.germ_level < min(germ_level, INFECTION_LEVEL_TWO))	//once the organ reaches whatever we can give it, or level two, switch to a different one
				if(!target_organ || I.germ_level > target_organ.germ_level)	//choose the organ with the highest germ_level
					target_organ = I

		if(!target_organ)
			//figure out which organs we can spread germs to and pick one at random
			var/list/candidate_organs = list()
			for(var/obj/item/organ/internal/I in internal_organs)
				if(I.germ_level < germ_level)
					candidate_organs |= I
			if(length(candidate_organs))
				target_organ = pick(candidate_organs)

		if(target_organ)
			target_organ.germ_level++

		//spread the infection to child and parent organs
		if(children)
			for(var/obj/item/organ/external/child in children)
				if(child.germ_level < germ_level && !child.is_robotic())
					if(child.germ_level < INFECTION_LEVEL_ONE * 2 || prob(30))
						child.germ_level++

		if(parent)
			if(parent.germ_level < germ_level && !parent.is_robotic())
				if(parent.germ_level < INFECTION_LEVEL_ONE * 2 || prob(30))
					parent.germ_level++

		if(prob(5))
			var/list/messages = list(
				"You feel something uncomfortable in your [name].",
				"A sharp pain seems to spread out from your [name].",
				"Your [name] feels like it's burning from the inside out!",
				"Your [name] seems to be turning a nasty color.",
			)
			to_chat(owner, SPAN_DANGER("[pick(messages)]"))

	if(germ_level >= INFECTION_LEVEL_THREE)
		if(vital)
			var/list/messages = list(
				"Your [name] oozes with pus!",
				"Your [name] starts to go numb.",
				"Your [name] feels dreadful, it feels like you're dying!"
			)
			// kill them fast, but don't drop them dead.
			if(prob(5))
				to_chat(owner, SPAN_USERDANGER("[pick(messages)]"))
			owner.adjustToxLoss(5)
		else
			necrotize()
			owner.adjustToxLoss(1)

		germ_level++

	if(germ_level >= INFECTION_LEVEL_FOUR)
		// we warned you
		necrotize()
		germ_level++
		owner.adjustToxLoss(1)

//Updates brute_damn and burn_damn from wound damages. Updates BLEEDING status.
/obj/item/organ/external/proc/check_fracture(damage_inflicted)
	var/frail_multiplier = 1
	var/brittle_bones_multiplier = 1
	if(owner)
		frail_multiplier = HAS_TRAIT(owner, TRAIT_FRAIL) ? 2 : 1
		brittle_bones_multiplier = HAS_TRAIT(owner, TRAIT_BRITTLE_BONES) ? 1.2 : 1
	var/adjusted_broken_damage = min_broken_damage / frail_multiplier
	if(GLOB.configuration.general.breakable_bones && brute_dam > adjusted_broken_damage && !is_robotic())
		if(prob(damage_inflicted * (frail_multiplier + brittle_bones_multiplier)))
			fracture()

/obj/item/organ/external/proc/check_for_internal_bleeding(damage)
	var/frail_multiplier = 1
	if(owner && (NO_BLOOD in owner.dna.species.species_traits))
		return
	if(owner)
		frail_multiplier = HAS_TRAIT(owner, TRAIT_FRAIL) ? 2 : 1
	var/adjusted_broken_damage = min_broken_damage / frail_multiplier
	var/local_damage = brute_dam + damage
	if(damage > 15 && local_damage > adjusted_broken_damage && prob(damage * frail_multiplier))
		cause_internal_bleeding()

/obj/item/organ/external/proc/check_for_burn_wound(damage, update_health = TRUE)
	var/frail_multiplier = 1
	if(is_robotic())
		return
	if(owner)
		frail_multiplier = HAS_TRAIT(owner, TRAIT_FRAIL) ? 2 : 1
	var/adjusted_broken_damage = min_broken_damage / frail_multiplier
	if(burn_dam >= adjusted_broken_damage && prob(damage * frail_multiplier * max(owner.bodytemperature / BODYTEMP_HEAT_DAMAGE_LIMIT, 1)))
		cause_burn_wound(update_health)

/obj/item/organ/external/proc/check_skin_covers(brute, burn)
	if(!augmented_skin_cover_level || augmented_skin_cover_level == 4) // No need to run it if they don't have it, or if it is unbreakable.
		return
	if(((brute_dam >= min_broken_damage && brute) || (burn_dam >= min_broken_damage && burn)) && augmented_skin_cover_level == 1) // We want this at 50% for arms / feet which have low max hp, 35% for head / chest
		break_augmented_skin()
		return
	if((brute_dam >= max_damage * (augmented_skin_cover_level / 3) && brute) || (burn_dam >= max_damage * (augmented_skin_cover_level / 3) && burn)) // 66% for level 2, 100% for level 3
		break_augmented_skin()

/obj/item/organ/external/proc/check_synthetic_skin_damage()
	if(!has_synthetic_skin || !is_robotic())
		return

	var/damage_percentage = (brute_dam + burn_dam) / max_damage
	if(damage_percentage >= 0.8)
		remove_synthetic_skin()

	// Upper body and lower body are tied together
	check_connected_limb_skin_damage()

// Chest and lower body are tied together with synthetic skin.
/obj/item/organ/external/proc/check_connected_limb_skin_damage()
	if(!owner || !has_synthetic_skin)
		return

	if(limb_name == "chest")
		var/damage_percentage = (brute_dam + burn_dam) / max_damage
		if(damage_percentage >= 0.8)
			var/obj/item/organ/external/groin_limb = owner.bodyparts_by_name["groin"]
			if(groin_limb?.has_synthetic_skin)
				groin_limb.remove_synthetic_skin()

	if(limb_name == "groin")
		var/damage_percentage = (brute_dam + burn_dam) / max_damage
		if(damage_percentage >= 0.8)
			var/obj/item/organ/external/chest_limb = owner.bodyparts_by_name["chest"]
			if(chest_limb?.has_synthetic_skin)
				chest_limb.remove_synthetic_skin()

/obj/item/organ/external/proc/remove_synthetic_skin(silent = FALSE)
	if(!has_synthetic_skin)
		return

	has_synthetic_skin = FALSE

	// Restore original identity if this is a head
	if(limb_name == "head" && owner && ishuman(owner))
		var/mob/living/carbon/human/H = owner
		synthetic_skin_identity = null
		H.real_name = H.dna.real_name

	// Restore original robotic appearance
	if(model)
		var/datum/robolimb/R = GLOB.all_robolimbs[model]
		if(R)
			force_icon = R.icon

	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		if(!silent)
			to_chat(H, SPAN_WARNING("The synthetic skin on your [name] is destroyed!"))
		// Force the sprite to update
		mob_icon = null
		compile_icon()
		H.update_body(rebuild_base = TRUE)
		H.UpdateDamageIcon()

		var/obj/item/organ/internal/cyberimp/chest/skinmonger/regen = H.get_int_organ(/obj/item/organ/internal/cyberimp/chest/skinmonger)
		if(regen)
			regen.start_regeneration()

// returns just the brute/burn damage code
/obj/item/organ/external/proc/damage_state_text()
	var/tburn = 0
	var/tbrute = 0

	if(burn_dam == 0)
		tburn = 0
	else if(burn_dam < (max_damage * 0.25 / 2))
		tburn = 1
	else if(burn_dam < (max_damage * 0.75 / 2))
		tburn = 2
	else
		tburn = 3

	if(brute_dam == 0)
		tbrute = 0
	else if(brute_dam < (max_damage * 0.25 / 2))
		tbrute = 1
	else if(brute_dam < (max_damage * 0.75 / 2))
		tbrute = 2
	else
		tbrute = 3
	return "[tbrute][tburn]"

/obj/item/organ/external/proc/update_splints()
	if(!(status & ORGAN_SPLINTED))
		owner.splinted_limbs -= src
		return
	if(owner.step_count >= splinted_count + SPLINT_LIFE)
		status &= ~ORGAN_SPLINTED // Oh no, we actually need surgery now!
		owner.handle_splints()
		if(!(status & ORGAN_BROKEN))
			to_chat(owner, SPAN_NOTICE("Your splint harmlessly pops off your [name].")) // If we fixed our bones, a splint popping off shouldn't be painful and stun us.
			return
		owner.visible_message(SPAN_DANGER("[owner] screams in pain as [owner.p_their()] splint pops off [owner.p_their()] [name]!"),SPAN_USERDANGER("You scream in pain as your splint pops off your [name]!"))
		owner.emote("scream")
		owner.Weaken(4 SECONDS) // Better feedback compared to stun() - We won't be just standing there menancingly

/****************************************************
			DISMEMBERMENT
****************************************************/

//Handles dismemberment
/obj/item/organ/external/proc/droplimb(clean, disintegrate, ignore_children, nodamage)

	if(limb_flags & CANNOT_DISMEMBER || !owner)
		return

	// Loose limbs should not have any synthetic skin
	if(has_synthetic_skin)
		remove_synthetic_skin()
	if(children)
		for(var/obj/item/organ/external/child in children)
			if(child.has_synthetic_skin)
				child.remove_synthetic_skin()

	if(HAS_TRAIT(owner, TRAIT_I_WANT_BRAINS) && !clean)
		fracture()
		return

	if(!disintegrate)
		disintegrate = DROPLIMB_SHARP

	switch(disintegrate)
		if(DROPLIMB_SHARP)
			if(!clean)
				var/gore_sound = "[is_robotic() ? "tortured metal" : "ripping tendons and flesh"]"
				owner.visible_message(
					SPAN_DANGER("\The [owner]'s [name] flies off in an arc!"),\
					SPAN_MODERATE("<b>Your [name] goes flying off!</b>"),\
					SPAN_DANGER("You hear a terrible sound of [gore_sound]."))
		if(DROPLIMB_BURN)
			var/gore = "[is_robotic() ? "" : " of burning flesh"]"
			owner.visible_message(
				SPAN_DANGER("\The [owner]'s [name] flashes away into ashes!"),\
				SPAN_MODERATE("<b>Your [name] flashes away into ashes!</b>"),\
				SPAN_DANGER("You hear a crackling sound[gore]."))
		if(DROPLIMB_BLUNT)
			var/gore = "[is_robotic() ? "": " in shower of gore"]"
			var/gore_sound = "[is_robotic() ? "rending sound of tortured metal" : "sickening splatter of gore"]"
			owner.visible_message(
				SPAN_DANGER("\The [owner]'s [name] explodes[gore]!"),\
				SPAN_MODERATE("<b>Your [name] explodes[gore]!</b>"),\
				SPAN_DANGER("You hear the [gore_sound]."))
			disembowel(limb_name)

	var/mob/living/carbon/human/victim = owner //Keep a reference for post-removed().
	// Let people make limbs become fun things when removed
	var/atom/movable/dropped_part = remove(null, ignore_children)

	if(parent)
		parent.children -= src
		if(!nodamage)
			var/total_brute = brute_dam
			var/total_burn = burn_dam
			for(var/obj/item/organ/external/E in children) //Factor in the children's brute and burn into how much will transfer
				total_brute += E.brute_dam
				total_burn += E.burn_dam
			parent.receive_damage(total_brute, total_burn, ignore_resists = TRUE) //Transfer the full damage to the parent, bypass limb damage reduction.
		parent = null

		dir = SOUTH

	if(victim)
		victim.updatehealth("droplimb")
		victim.UpdateDamageIcon()
		victim.regenerate_icons()

	switch(disintegrate)
		if(DROPLIMB_SHARP)
			compile_icon()
			add_blood(victim.blood_DNA, victim.dna.species.blood_color)
			var/matrix/M = matrix()
			M.Turn(rand(180))
			src.transform = M
			if(!clean)
				// Throw limb around.
				if(src && isturf(loc))
					dropped_part.throw_at(get_edge_target_turf(src,pick(GLOB.alldirs)),rand(1,3),30)
				dir = SOUTH
			brute_dam = 0
			burn_dam = 0  //Reset the damage on the limb; the damage should have transferred to the parent; we don't want extra damage being re-applied when then limb is re-attached
			return dropped_part
		else
			qdel(src) // If you flashed away to ashes, YOU FLASHED AWAY TO ASHES
			return null

/obj/item/organ/external/proc/disembowel(spillage_zone = "chest")
	if(!owner)
		return

	var/mob/living/carbon/C = owner

	if(!iscarbon(C))
		return

	// these vars track what we dropped, for the sake of adding better messaging after we've handled all the removals.
	// if we dropped an organ.
	var/organ_spilled = FALSE
	// If we dropped an item.
	var/something_else = FALSE

	var/turf/T = get_turf(C)
	C.add_splatter_floor(T)
	playsound(get_turf(C), 'sound/effects/splat.ogg', 25, TRUE)
	for(var/X in C.internal_organs)
		var/obj/item/organ/O = X
		var/org_zone = check_zone(O.parent_organ)
		if(org_zone == spillage_zone)
			O.remove(C)
			O.forceMove(T)
			organ_spilled = TRUE

	var/obj/item/organ/external/org = C.get_organ(spillage_zone)
	if(istype(org))
		for(var/obj/item/content in org)
			content.forceMove(T)
			content.dropped(owner, TRUE)
			something_else = TRUE

	if(organ_spilled)
		C.visible_message(SPAN_DANGER("<b>[C]'s internal organs spill out onto the floor!</b>"))
	if(something_else)
		C.visible_message(SPAN_DANGER("Some things fall out of [C]!"))
	return TRUE

/obj/item/organ/external/chest/droplimb()
	if(disembowel())
		return TRUE

/obj/item/organ/external/groin/droplimb()
	if(disembowel("groin"))
		return TRUE

/obj/item/organ/external/item_interaction(mob/living/user, obj/item/used, list/modifiers)
	if(!used.sharp)
		return ..()
	add_fingerprint(user)
	if(!length(contents))
		to_chat(user, SPAN_WARNING("There is nothing left inside [src]!"))
		return ITEM_INTERACT_COMPLETE
	playsound(loc, 'sound/weapons/slice.ogg', 50, TRUE, -1)
	user.visible_message(SPAN_WARNING("[user] begins to cut open [src]."),\
		SPAN_NOTICE("You begin to cut open [src]..."))
	if(do_after(user, 5.4 SECONDS, target = src))
		drop_organs(user)
		drop_embedded_objects()
		open = ORGAN_ORGANIC_VIOLENT_OPEN
	return ITEM_INTERACT_COMPLETE

//empties the bodypart from its organs and other things inside it
/obj/item/organ/external/proc/drop_organs(mob/user)
	var/turf/T = get_turf(src)
	if(!is_robotic())
		playsound(T, 'sound/effects/splat.ogg', 25, 1)
	for(var/obj/item/I in src)
		I.forceMove(T)

/****************************************************
			HELPERS
****************************************************/
/obj/item/organ/external/proc/release_restraints(mob/living/carbon/human/holder)
	if(!holder)
		holder = owner
	if(!holder)
		return
	if(holder.handcuffed && (body_part in list(ARM_LEFT, ARM_RIGHT, HAND_LEFT, HAND_RIGHT)))
		holder.visible_message(\
			"\The [holder.handcuffed.name] falls off of [holder.name].",\
			"\The [holder.handcuffed.name] falls off you.")
		holder.drop_item_to_ground(holder.handcuffed)
	if(holder.legcuffed && (body_part in list(FOOT_LEFT, FOOT_RIGHT, LEG_LEFT, LEG_RIGHT)))
		holder.visible_message(\
			"\The [holder.legcuffed.name] falls off of [holder.name].",\
			"\The [holder.legcuffed.name] falls off you.")
		holder.drop_item_to_ground(holder.legcuffed)

/obj/item/organ/external/proc/fracture(silent = FALSE, fracture_name_override)
	if(is_robotic())
		return	//ORGAN_BROKEN doesn't have the same meaning for robot limbs

	if((status & ORGAN_BROKEN) || (limb_flags & CANNOT_BREAK))
		return
	if(owner && !silent)
		owner.audible_message(
			SPAN_WARNING("You hear a sickening crack coming from \the [owner]."),
			deaf_message = SPAN_DANGER("[owner]'s [name] appears to buckle unnaturally!")
		)
		to_chat(owner, SPAN_USERDANGER("Something feels like it shattered in your [name]!"))
		playsound(owner, "bonebreak", 150, 1)
		if(owner.can_feel_pain())
			owner.emote("scream")

	status |= ORGAN_BROKEN
	create_fracture_wound(fracture_name_override)

	// Fractures have a chance of getting you out of restraints
	if(prob(25))
		release_restraints()

/obj/item/organ/external/proc/create_fracture_wound(fracture_name_override)
	var/datum/wound/fracture = add_wound(pick(typesof(/datum/wound/fracture)))

	if(fracture_name_override)
		fracture.name = fracture_name_override

/obj/item/organ/external/proc/mend_fracture()
	if(is_robotic())
		return FALSE	// ORGAN_BROKEN doesn't have the same meaning for robot limbs

	if(!(status & ORGAN_BROKEN))
		return FALSE

	status &= ~ORGAN_BROKEN
	status &= ~ORGAN_SPLINTED
	var/datum/wound/fracture = get_wound(/datum/wound/fracture)
	if(fracture) // Not sure how we got here but it happens
		fracture.cure_wound()

	if(owner)
		owner.handle_splints()
	return TRUE

/obj/item/organ/external/proc/cause_internal_bleeding()
	if(is_robotic())
		return
	if(NO_BLOOD in owner.dna.species.species_traits)
		return
	if(limb_flags & CANNOT_INT_BLEED)
		return
	status |= ORGAN_INT_BLEEDING
	custom_pain("You feel something rip in your [name]!")
	playsound(owner, 'sound/effects/blood1.ogg', 170, TRUE)

/obj/item/organ/external/proc/fix_internal_bleeding()
	if(is_robotic())
		return
	status &= ~ORGAN_INT_BLEEDING

/obj/item/organ/external/proc/cause_burn_wound(update_health = TRUE)
	if(is_robotic() || (limb_flags & CANNOT_BURN) || (status & ORGAN_BURNT))
		return
	status |= ORGAN_BURNT
	perma_injury = min_broken_damage
	if(update_health)
		owner.updatehealth("burn wound inflicted")

/obj/item/organ/external/proc/fix_burn_wound(update_health = TRUE)
	status &= ~ORGAN_BURNT
	perma_injury = max(perma_injury - min_broken_damage, 0)
	if(update_health)
		owner.updatehealth("burn wound fixed")

/obj/item/organ/external/proc/break_augmented_skin(intentional = FALSE)
	augmented_skin_cover_level = 0
	if(!owner)
		return
	playsound(owner.loc, 'sound/items/poster_ripped.ogg', 50, TRUE)
	if(!intentional)
		owner.visible_message(SPAN_WARNING("Synthetic skin shatters and flakes off [owner]'s [name]!"),
		SPAN_USERDANGER("Your synthetic skin fails on your [name]!"))
	else
		owner.visible_message(SPAN_WARNING("[owner] tears their synthetic skin off their [name], exposing the cybernetics beneath!"),
		SPAN_DANGER("You peel your synthetic skin off your cybernetics on your [name]."))
	if(ishuman(owner))
		var/mob/living/carbon/human/refreshing = owner
		refreshing.update_int_organs()

/obj/item/organ/external/proc/apply_augmented_skin(applied_level)
	if(applied_level + is_robotic() <= augmented_skin_cover_level) // Don't do anything if the application matches or is below the current level.
		return FALSE
	augmented_skin_cover_level = (applied_level + is_robotic()) // Robotic limbs get an extra level of protection.
	if(!owner || !ishuman(owner))
		return TRUE
	var/mob/living/carbon/human/refreshing = owner
	refreshing.update_int_organs()
	return TRUE

/obj/item/organ/external/robotize(company, make_tough = FALSE, convert_all = TRUE)
	..()
	//robot limbs take reduced damage
	if(!make_tough)
		dismember_at_max_damage = TRUE
	else
		tough = TRUE
	if(augmented_skin_cover_level)
		apply_augmented_skin(augmented_skin_cover_level) // Raises it a level
	// Robot parts also lack bones
	// This is so surgery isn't kaput, let's see how this does
	encased = null

	// override the existing initiator
	AddComponent(/datum/component/surgery_initiator/limb, forced_surgery = /datum/surgery/reattach_synth)

	if(company && istext(company))
		if(owner)
			set_company(company, owner.dna.species.sprite_sheet_name)
		else
			set_company(company, "Human")

	limb_flags |= CANNOT_BREAK
	get_icon()
	for(var/obj/item/organ/external/T in children)
		if((convert_all) || (T.type in convertable_children))
			T.robotize(company, make_tough, convert_all)



/obj/item/organ/external/proc/set_company(company, species_sheet_name)
	model = company
	var/datum/robolimb/R = GLOB.all_robolimbs[company]
	if(R)
		if(length(R.sprite_sheets) && R.sprite_sheets[species_sheet_name]) // Species specific augmented limbs
			force_icon = R.sprite_sheets[species_sheet_name]
		else
			force_icon = R.icon
		name = "[R.company] [initial(name)]"
		desc = "[R.desc]"

/obj/item/organ/external/proc/mutate()
	status |= ORGAN_MUTATED

/obj/item/organ/external/proc/unmutate()
	status &= ~ORGAN_MUTATED

/obj/item/organ/external/proc/get_damage()	//returns total damage
	return max(brute_dam + burn_dam, perma_injury)

/obj/item/organ/external/proc/has_infected_wound()
	if(germ_level > INFECTION_LEVEL_ONE)
		return TRUE
	return FALSE

/obj/item/organ/external/proc/is_usable()
	if((is_robotic() && get_damage() >= max_damage) && !tough) //robot limbs just become inoperable at max damage
		return
	if(owner && HAS_TRAIT(owner, TRAIT_I_WANT_BRAINS))
		return TRUE
	return !(status & (ORGAN_MUTATED|ORGAN_DEAD))

/obj/item/organ/external/proc/is_malfunctioning()
	return (is_robotic() && (brute_dam + burn_dam) >= malfdamage && prob(brute_dam + burn_dam) && !tough)

/obj/item/organ/external/remove(mob/living/user, ignore_children)

	if(!owner)
		return

	SEND_SIGNAL(owner, COMSIG_CARBON_LOSE_ORGAN, src)
	SEND_SIGNAL(src, COMSIG_ORGAN_REMOVED, owner)
	var/mob/living/carbon/human/victim = owner

	if(status & ORGAN_SPLINTED)
		victim.splinted_limbs -= src

	for(var/obj/item/I in embedded_objects)
		UnregisterSignal(I, COMSIG_MOVABLE_MOVED) // Else it gets removed from the embedded list
		I.forceMove(src)
		RegisterSignal(I, COMSIG_MOVABLE_MOVED, PROC_REF(remove_embedded_object))

	. = ..()

	if(!victim.has_embedded_objects())
		victim.clear_alert("embeddedobject")

	// Attached organs also fly off.
	if(!ignore_children)
		for(var/obj/item/organ/external/O in children)
			var/atom/movable/thing = O.remove(victim)
			if(thing)
				thing.forceMove(src)
		victim.updatehealth("limb remove")

	// Grab all the internal giblets too.
	for(var/obj/item/organ/internal/organ in internal_organs)
		var/atom/movable/thing = organ.remove(victim)
		if(thing) // Nodrop organs exist
			thing.forceMove(src)

	release_restraints(victim)
	victim.bodyparts -= src
	if(is_primary_organ(victim))
		victim.bodyparts_by_name[limb_name] = null	// Remove from owner's vars.

	//Robotic limbs explode if sabotaged.
	if(is_robotic() && sabotaged)
		victim.visible_message(
			SPAN_DANGER("\The [victim]'s [name] explodes violently!"),\
			SPAN_USERDANGER("Your [name] explodes!"),\
			SPAN_DANGER("You hear an explosion!"))
		explosion(get_turf(victim), -1, -1, 2, 3, cause = "Sabotaged robotic limb")
		do_sparks(5, 0, victim)
		qdel(src)

/obj/item/organ/external/proc/disfigure()
	if(status & ORGAN_DISFIGURED)
		return
	if(owner)
		owner.visible_message(SPAN_WARNING("\The [owner]'s [name] turns into a mangled mess!"),	\
							SPAN_USERDANGER("Your [name] becomes a mangled mess!"),	\
							SPAN_WARNING("You hear a sickening sound."))

	status |= ORGAN_DISFIGURED

/obj/item/organ/external/is_primary_organ(mob/living/carbon/human/O = null)
	if(isnull(O))
		O = owner
	if(!istype(O)) // You're not the primary organ of ANYTHING, bucko
		return FALSE
	return src == O.bodyparts_by_name[limb_name]

/obj/item/organ/external/proc/infection_check()
	var/total_damage = brute_dam + burn_dam
	if(total_damage)
		if(total_damage < 10) //small amounts of damage aren't infectable
			return FALSE

		if(owner && owner.bleedsuppress && total_damage < 25)
			return FALSE

		var/dam_coef = round(total_damage / 10)
		return prob(dam_coef * 10)
	return FALSE

/obj/item/organ/external/serialize()
	var/list/data = ..()
	if(is_robotic())
		data["company"] = model
	// If we wanted to store wound information, here is where it would go
	return data

/obj/item/organ/external/deserialize(list/data)
	var/company = data["company"]
	if(company && istext(company))
		set_company(company)
	..() // Parent call loads in the DNA
	if(data["dna"])
		sync_colour_to_dna()

/obj/item/organ/external/proc/remove_embedded_object(obj/item/I)
	embedded_objects -= I
	UnregisterSignal(I, COMSIG_MOVABLE_MOVED)

/obj/item/organ/external/proc/drop_embedded_objects()
	var/turf/T = get_turf(src)
	for(var/obj/item/I in embedded_objects)
		remove_embedded_object(I)
		forceMove(T)

/obj/item/organ/external/proc/add_embedded_object(obj/item/I)
	owner.throw_alert("embeddedobject", /atom/movable/screen/alert/embeddedobject)
	embedded_objects += I
	I.forceMove(owner)
	RegisterSignal(I, COMSIG_MOVABLE_MOVED, PROC_REF(remove_embedded_object))

//Remove all embedded objects from all limbs on the carbon mob
/mob/living/carbon/human/proc/remove_all_embedded_objects()
	var/turf/T = get_turf(src)

	for(var/X in bodyparts)
		var/obj/item/organ/external/L = X
		for(var/obj/item/I in L.embedded_objects)
			L.remove_embedded_object(I)
			I.forceMove(T)

	clear_alert("embeddedobject")

/mob/living/carbon/human/proc/has_embedded_objects()
	. = 0
	for(var/X in bodyparts)
		var/obj/item/organ/external/L = X
		for(var/obj/item/I in L.embedded_objects)
			return 1
