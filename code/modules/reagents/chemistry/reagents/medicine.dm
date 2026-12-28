/datum/reagent/medicine
	name = "Medicine"
	id = "medicine"
	taste_description = "bitterness"
	harmless = TRUE
	goal_department = "Chemistry"

/datum/reagent/medicine/on_mob_life(mob/living/M)
	current_cycle++
	var/total_depletion_rate = metabolization_rate / M.metabolism_efficiency // Cache it

	handle_addiction(M, total_depletion_rate)
	sate_addiction(M)
	// Draining a reagent won't start a reaction. Pass safety = TRUE to skip handle_reactions().
	holder.remove_reagent(id, total_depletion_rate, safety = TRUE) //medicine reagents stay longer if you have a better metabolism
	return STATUS_UPDATE_NONE

/datum/reagent/medicine/hydrocodone
	name = "Hydrocodone"
	id = "hydrocodone"
	description = "An extremely effective painkiller."
	reagent_state = LIQUID
	color = "#C805DC"
	metabolization_rate = 0.3 // Lasts 1.5 minutes for 15 units
	shock_reduction = 200
	taste_description = "numbness"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/medicine/hydrocodone/on_mob_life(mob/living/M) //Needed so the hud updates when injested / removed from system
	var/update_flags = STATUS_UPDATE_HEALTH
	return ..() | update_flags

/datum/reagent/medicine/sterilizine
	name = "Sterilizine"
	id = "sterilizine"
	description = "Sterilizes wounds in preparation for surgery. Sterilizes liquid vessels and syringes as well."
	reagent_state = LIQUID
	color = "#C8A5DC" // rgb: 200, 165, 220
	taste_description = "antiseptic"
	yuck_description = "sterilization"
	goal_difficulty = REAGENT_GOAL_EASY

	//makes you squeaky clean
/datum/reagent/medicine/sterilizine/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	if(method == REAGENT_TOUCH)
		M.germ_level -= min(volume*20, M.germ_level)

/datum/reagent/medicine/sterilizine/reaction_obj(obj/O, volume)
	O.germ_level -= min(volume*20, O.germ_level)
	SEND_SIGNAL(O, COMSIG_ATOM_DISINFECTED)

/datum/reagent/medicine/sterilizine/reaction_turf(turf/T, volume)
	T.germ_level -= min(volume*20, T.germ_level)

/datum/reagent/medicine/sterilizine/reaction_temperature(exposed_temperature, exposed_volume)
	// Sterilize the container
	for(var/datum/reagent/to_disinfect in holder.reagent_list)
		if(to_disinfect.data && to_disinfect.data["viruses"])
			to_disinfect?.data["viruses"] = list()
	if(isobj(holder.my_atom))
		SEND_SIGNAL(holder.my_atom, COMSIG_ATOM_DISINFECTED)

/datum/reagent/medicine/synaptizine
	name = "Synaptizine"
	id = "synaptizine"
	description = "Synaptizine is used to treat neuroleptic shock. Can be used to help remove disabling symptoms such as confusion."
	reagent_state = LIQUID
	color = "#FA46FA"
	overdose_threshold = 40
	harmless = FALSE
	taste_description = "stimulant"

/datum/reagent/medicine/synaptizine/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.AdjustDrowsy(-10 SECONDS)
	M.AdjustConfused(-10 SECONDS)
	M.AdjustDizzy(-10 SECONDS)
	M.SetSleeping(0)
	if(prob(50))
		update_flags |= M.adjustBrainLoss(-1, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/synaptizine/overdose_process(mob/living/M, severity)
	var/list/overdose_info = ..()
	var/effect = overdose_info[REAGENT_OVERDOSE_EFFECT]
	var/update_flags = overdose_info[REAGENT_OVERDOSE_FLAGS]
	var/is_robot = (process_flags & SYNTHETIC) > 0
	if(severity == 1)
		if(!is_robot)
			if(effect <= 1)
				M.visible_message(SPAN_WARNING("[M] suddenly and violently vomits!"))
				M.fakevomit(no_text = TRUE)
			else if(effect <= 3)
				M.emote(pick("groan", "moan"))
			if(effect <= 8)
				update_flags |= M.adjustToxLoss(1, FALSE)
		else
			if(effect <= 1)
				M.visible_message(SPAN_WARNING("[M] suddenly jitters for a moment."))
				M.AdjustJitter(2 SECONDS)
			else if(effect <= 3)
				M.emote("shudder")
			if(effect <= 8)
				update_flags |= M.adjustFireLoss(1, FALSE)
				to_chat(M, SPAN_WARNING("Your internals start to overheat!"))
		return list(effect, update_flags)

	if(severity == 2)
		if(!is_robot)
			if(effect <= 2)
				M.visible_message(SPAN_WARNING("[M] suddenly and violently vomits!"))
				M.fakevomit(no_text = TRUE)
			else if(effect <= 5)
				M.visible_message(SPAN_WARNING("[M] staggers and drools, [M.p_their()] eyes bloodshot!"))
				M.Dizzy(16 SECONDS)
				M.Weaken(8 SECONDS)
			if(effect <= 15)
				update_flags |= M.adjustToxLoss(1, FALSE)
		else
			if(effect <= 2)
				M.visible_message(SPAN_WARNING("[M] suddenly jitters for a moment."))
				M.AdjustJitter(2 SECONDS)
			else if(effect <= 5)
				M.visible_message(SPAN_WARNING("[M] staggers and seizes up!"))
				M.Dizzy(16 SECONDS)
				M.Weaken(8 SECONDS)
			if(effect <= 15)
				update_flags |= M.adjustFireLoss(1, FALSE)
				to_chat(M, SPAN_WARNING("Your internals start to overheat!"))
	return list(effect, update_flags)

/datum/reagent/medicine/synaptizine/recal
	name = "Recal"
	id = "recal"
	description = "An oily insulating liquid that passively regulates electrical activity on sensitive electronic components, allowing them to recover from decalibrating events faster. \
	Overdosing will cause under-voltage errors and hamper component heat dissipation, potentially causing heat damage."
	color = "#85845d"
	taste_description = "mineral oil and toothpaste"
	process_flags = SYNTHETIC

/datum/reagent/medicine/mitocholide
	name = "Mitocholide"
	id = "mitocholide"
	description = "A specialized drug that stimulates the mitochondria of cells to encourage healing of internal organs. Ineffective against internal bleeding."
	reagent_state = LIQUID
	color = "#8523be"
	taste_description = "nurturing"
	goal_difficulty = REAGENT_GOAL_NORMAL
	max_kidney_damage = 0

/datum/reagent/medicine/mitocholide/on_mob_life(mob/living/M)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		var/heal_modifier = 0.4
		if(M.reagents.has_reagent("mephedrone"))
			heal_modifier -= 0.3 //This lowers the healing to 0.1. As such, you need time off the drug to heal heart damage, but can be on the drug endlessly when not oding IF you keep your supply going.

		//Mitocholide is hard enough to get, it's probably fair to make this all internal organs
		for(var/obj/item/organ/internal/I in H.internal_organs)
			I.heal_internal_damage(heal_modifier)
	return ..()

/datum/reagent/medicine/mitocholide/reaction_obj(obj/O, volume)
	if(istype(O, /obj/item/organ))
		var/obj/item/organ/Org = O
		if(!Org.is_robotic())
			Org.rejuvenate()

/datum/reagent/medicine/cryoxadone
	name = "Cryoxadone"
	id = "cryoxadone"
	description = "A plasma mixture with almost magical healing powers. Its main limitation is that the targets body temperature must be under 265K for it to metabolise correctly."
	reagent_state = LIQUID
	color = "#0000C8" // rgb: 200, 165, 220
	heart_rate_decrease = 1
	taste_description = "a safe refuge"
	goal_difficulty = REAGENT_GOAL_NORMAL
	data = list()

/datum/reagent/medicine/cryoxadone/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume, show_message = TRUE)
	if(iscarbon(M))
		data["method"] = method
		if(method == REAGENT_INGEST && M.bodytemperature < TCRYO)
			if(show_message)
				to_chat(M, SPAN_WARNING("[src] freezes solid as it enters your body!")) //Burn damage already happens on ingesting
	..()

/datum/reagent/medicine/cryoxadone/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(M.bodytemperature < TCRYO && data["method"] == REAGENT_TOUCH)
		update_flags |= M.adjustCloneLoss(-4, FALSE)
		update_flags |= M.adjustOxyLoss(-10, FALSE)
		update_flags |= M.adjustToxLoss(-3, FALSE)
		update_flags |= M.adjustBruteLoss(-12, FALSE)
		update_flags |= M.adjustFireLoss(-12, FALSE)
		M.Stun(4 SECONDS) //You freeze up, but get good healing. Stops use as a combat drug, or for meming on blobs in space.
		if(M.stat == CONSCIOUS && prob(25)) //So people know what is going on outside cryo tubes, in the event someone weaponises this.
			to_chat(M, SPAN_WARNING("Your veins and muscles are freezing!"))
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			var/obj/item/organ/external/head/head = H.get_organ("head")
			if(head)
				head.status &= ~ORGAN_DISFIGURED

	return ..() | update_flags

/datum/reagent/medicine/rezadone
	name = "Rezadone"
	id = "rezadone"
	description = "A powder derived from fish toxin, Rezadone can effectively treat genetic damage as well as restoring minor wounds. Overdose will cause intense nausea and minor toxin damage."
	color = "#669900" // rgb: 102, 153, 0
	overdose_threshold = 30
	harmless = FALSE
	taste_description = "reformation"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/medicine/rezadone/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.setCloneLoss(0, FALSE) // Rezadone is almost never used in favor of cryoxadone. Hopefully this will change that.
	update_flags |= M.adjustBruteLoss(-1, FALSE)
	update_flags |= M.adjustFireLoss(-1, FALSE)

	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		var/obj/item/organ/external/head/head = H.get_organ("head")
		if(head)
			head.status &= ~ORGAN_DISFIGURED
	return ..() | update_flags

/datum/reagent/medicine/rezadone/overdose_process(mob/living/M, severity)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustToxLoss(1, FALSE)
	M.Dizzy(10 SECONDS)
	M.Jitter(10 SECONDS)
	return list(0, update_flags)

/datum/reagent/medicine/spaceacillin
	name = "Spaceacillin"
	id = "spaceacillin"
	description = "An all-purpose antibiotic agent extracted from space fungus."
	reagent_state = LIQUID
	color = "#0AB478"
	metabolization_rate = 0.2
	taste_description = "antibiotics"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/medicine/spaceacillin/on_mob_life(mob/living/M)
	var/list/organs_list = list()
	if(iscarbon(M))
		var/mob/living/carbon/C = M
		organs_list += C.internal_organs

	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		organs_list += H.bodyparts

	for(var/X in organs_list)
		var/obj/item/organ/O = X
		if(O.germ_level < INFECTION_LEVEL_ONE - 50)
			O.germ_level = 0	//cure instantly
		else if(O.germ_level < INFECTION_LEVEL_TWO)
			O.germ_level = max(M.germ_level - 15, 0)	//at germ_level == 500, this should cure the infection in 60 seconds
		else
			O.germ_level = max(M.germ_level - 5, 0)	// at germ_level == 1000, this will cure the infection in 4 minutes 20 seconds

	organs_list.Cut()
	M.germ_level = max(M.germ_level - 20, 0) // Reduces the mobs germ level, too
	return ..()

/datum/reagent/medicine/salglu_solution
	name = "Saline-Glucose Solution"
	id = "salglu_solution"
	description = "This saline and glucose solution can help stabilize critically injured patients and those in shock. It can also be used as a fluid replacement to treat minor blood loss."
	reagent_state = LIQUID
	color = "#cbc6ce"
	penetrates_skin = TRUE
	metabolization_rate = 0.15
	taste_description = "salt"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/medicine/salglu_solution/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(33))
		update_flags |= M.adjustBruteLoss(-2*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustFireLoss(-2*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	if(ishuman(M) && prob(33))
		var/mob/living/carbon/human/H = M
		if(!(NO_BLOOD in H.dna.species.species_traits))//do not restore blood on things with no blood by nature.
			if(H.blood_volume < BLOOD_VOLUME_NORMAL)
				H.blood_volume += 1
	return ..() | update_flags

/datum/reagent/medicine/heal_on_apply
	data = list()

/datum/reagent/medicine/heal_on_apply/proc/heal_external_limb(obj/item/organ/external/organ, volume)
	return

/datum/reagent/medicine/heal_on_apply/proc/heal_overall_damage(mob/living/M, volume)
	return

/datum/reagent/medicine/heal_on_apply/proc/splash_human(mob/living/carbon/human/H, volume)
	var/turf_volume = max(0, (volume - 100) / 3)
	volume = volume - turf_volume

	var/volume_per_bodypart = volume / length(H.bodyparts)

	for(var/obj/item/organ/external/organ in H.bodyparts)
		if(!get_location_accessible(H, organ.limb_name))
			turf_volume += volume_per_bodypart
			continue

		heal_external_limb(organ, volume_per_bodypart)

	H.updatehealth(reason = "[id] splashed")
	H.UpdateDamageIcon()

	if(turf_volume > 0)
		reaction_turf(get_turf(H), turf_volume)

	return volume

/datum/reagent/medicine/heal_on_apply/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume, show_message = 1)
	if(!iscarbon(M))
		return ..()

	data["method"] = method
	if(ishuman(M) && volume > 20 && method == REAGENT_TOUCH)
		heal_overall_damage(M, 20)
		var/applied_volume = splash_human(M, volume - 20)
		return ..(M, method, applied_volume, show_message)

	if(method == REAGENT_TOUCH)
		heal_overall_damage(M, volume)

	return ..()

/datum/reagent/medicine/heal_on_apply/synthflesh
	name = "Synthflesh"
	id = "synthflesh"
	description = "A resorbable microfibrillar collagen and protein mixture that can rapidly heal injuries when applied topically. At sufficient saturation, reverses husking from burns."
	reagent_state = LIQUID
	color = "#FFEBEB"
	penetrates_skin = TRUE
	taste_description = "blood"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/medicine/heal_on_apply/synthflesh/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(data["method"] == REAGENT_TOUCH || volume > 1)
		update_flags |= M.adjustBruteLoss(-1.25 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustFireLoss(-1.25 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/heal_on_apply/synthflesh/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume, show_message = 1)
	var/mob/living/carbon/human/H = M
	if(ishuman(H) && HAS_TRAIT_FROM(H, TRAIT_HUSK, BURN) && H.getFireLoss() <= UNHUSK_DAMAGE_THRESHOLD && H.reagents.get_reagent_amount("synthflesh") + volume >= SYNTHFLESH_UNHUSK_AMOUNT)
		H.cure_husk(BURN)
		// Could be a skeleton or a golem or sth, avoid phrases like "burnt flesh" and "burnt skin"
		H.visible_message(SPAN_NICEGREEN("The squishy liquid coats [H]'s burns. [H] looks a lot healthier!"))

	if(show_message)
		to_chat(M, SPAN_NOTICE("The synthetic flesh integrates itself into your wounds, healing you."))

	return ..()

/datum/reagent/medicine/heal_on_apply/synthflesh/heal_external_limb(obj/item/organ/external/organ, volume)
	organ.heal_damage(1.5 * volume, 1.5 * volume, updating_health = FALSE)

/datum/reagent/medicine/heal_on_apply/synthflesh/heal_overall_damage(mob/living/M, volume)
	M.adjustBruteLoss(-1.5 * volume)
	M.adjustFireLoss(-1.5 * volume)

/datum/reagent/medicine/heal_on_apply/synthflesh/reaction_turf(turf/T, volume) //let's make a mess!
	if(volume >= 5 && !isspaceturf(T))
		new /obj/effect/decal/cleanable/blood/gibs/cleangibs(T)
		playsound(T, 'sound/effects/splat.ogg', 50, TRUE, -3)

/datum/reagent/medicine/heal_on_apply/styptic_powder
	name = "Styptic Powder"
	id = "styptic_powder"
	description = "Styptic (aluminum sulfate) powder helps to control bleeding and heal physical wounds."
	reagent_state = LIQUID
	color = "#FF9696"
	metabolization_rate = 3
	harmless = FALSE
	taste_description = "wound cream"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/medicine/heal_on_apply/styptic_powder/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(data["method"] == REAGENT_TOUCH || volume > 1)
		update_flags |= M.adjustBruteLoss(-2 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/heal_on_apply/styptic_powder/heal_external_limb(obj/item/organ/external/organ, volume)
	organ.heal_damage(volume, 0, updating_health = FALSE)

/datum/reagent/medicine/heal_on_apply/styptic_powder/heal_overall_damage(mob/living/M, volume)
	M.adjustBruteLoss(-volume)

/datum/reagent/medicine/heal_on_apply/styptic_powder/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume, show_message = 1)
	if(show_message)
		to_chat(M, SPAN_NOTICE("The styptic powder stings like hell as it closes some of your wounds!"))
		M.emote("scream")

	if(method == REAGENT_INGEST)
		M.adjustToxLoss(0.5 * volume)
		if(show_message)
			to_chat(M, SPAN_WARNING("You feel gross!"))

	return ..()

/datum/reagent/medicine/heal_on_apply/silver_sulfadiazine
	name = "Silver Sulfadiazine"
	id = "silver_sulfadiazine"
	description = "This antibacterial compound is used to treat burn victims."
	reagent_state = LIQUID
	color = "#F0DC00"
	metabolization_rate = 3
	harmless = FALSE	//toxic if ingested, and I am NOT going to account for the difference
	taste_description = "burn cream"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/medicine/heal_on_apply/silver_sulfadiazine/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(data["method"] == REAGENT_TOUCH || volume > 1)
		update_flags |= M.adjustFireLoss(-2 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/heal_on_apply/silver_sulfadiazine/heal_external_limb(obj/item/organ/external/organ, volume)
	organ.heal_damage(0, volume, updating_health = FALSE)

/datum/reagent/medicine/heal_on_apply/silver_sulfadiazine/heal_overall_damage(mob/living/M, volume)
	M.adjustFireLoss(-volume)

/datum/reagent/medicine/heal_on_apply/silver_sulfadiazine/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume, show_message = 1)
	if(show_message)
		to_chat(M, SPAN_NOTICE("The silver sulfadiazine soothes your burns."))

	if(method == REAGENT_INGEST)
		M.adjustToxLoss(0.5 * volume)
		if(show_message)
			to_chat(M, SPAN_WARNING("You feel sick..."))

	return ..()

/datum/reagent/medicine/charcoal
	name = "Charcoal"
	id = "charcoal"
	description = "Activated charcoal slowly absorbs toxins in the body."
	reagent_state = LIQUID
	taste_description = "dust"
	taste_flag = ORGANIC | SYNTHETIC
	goal_difficulty = REAGENT_GOAL_EASY
	max_kidney_damage = 0

/datum/reagent/medicine/charcoal/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustToxLoss(-1.5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	if(prob(50))
		for(var/datum/reagent/R in M.reagents.reagent_list)
			if(R != src)
				M.reagents.remove_reagent(R.id, 1, safety = TRUE)
	return ..() | update_flags

/datum/reagent/medicine/omnizine
	name = "Omnizine"
	id = "omnizine"
	description = "Omnizine is a highly potent healing medication that can be used to treat a wide range of injuries. May be habit forming. Overdose may cause dizziness, tremors, confusion, and sudden loss of muscle strength."
	reagent_state = LIQUID
	color = "#d6047f"
	metabolization_rate = 0.2
	overdose_threshold = 30
	addiction_chance = 1
	addiction_chance_additional = 20
	addiction_threshold = 5
	harmless = FALSE
	taste_description = "health"
	max_kidney_damage = 0

/datum/reagent/medicine/omnizine/on_mob_life(mob/living/carbon/human/H)
	var/update_flags = STATUS_UPDATE_NONE
	var/is_robot = ((process_flags & SYNTHETIC) > 0)
	update_flags |= H.adjustToxLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= H.adjustOxyLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= H.adjustBruteLoss(-2 * REAGENTS_EFFECT_MULTIPLIER, FALSE, robotic = is_robot)
	update_flags |= H.adjustFireLoss(-2 * REAGENTS_EFFECT_MULTIPLIER, FALSE, robotic = is_robot)
	if(prob(50))
		H.AdjustLoseBreath(-2 SECONDS)
	return ..() | update_flags

/datum/reagent/medicine/omnizine/overdose_process(mob/living/M, severity)
	if(HAS_TRAIT(M, TRAIT_BADASS))
		return list(0, STATUS_UPDATE_NONE)

	var/list/overdose_info = ..()
	var/effect = overdose_info[REAGENT_OVERDOSE_EFFECT]
	var/update_flags = overdose_info[REAGENT_OVERDOSE_FLAGS]
	if(severity == 1) //lesser
		M.AdjustStuttering(2 SECONDS)
		if(effect <= 1)
			M.visible_message(SPAN_WARNING("[M] suddenly clutches [M.p_their()] gut!"))
			M.emote("scream")
			M.Weaken(8 SECONDS)
		else if(effect <= 3)
			M.visible_message(SPAN_WARNING("[M] completely spaces out for a moment."))
			M.AdjustConfused(30 SECONDS)
		else if(effect <= 5)
			M.visible_message(SPAN_WARNING("[M] stumbles and staggers."))
			M.Dizzy(10 SECONDS)
			M.Weaken(6 SECONDS)
		else if(effect <= 7)
			M.visible_message(SPAN_WARNING("[M] shakes uncontrollably."))
			M.Jitter(60 SECONDS)
	else if(severity == 2) // greater
		if(effect <= 2)
			M.visible_message(SPAN_WARNING("[M] suddenly clutches [M.p_their()] gut!"))
			M.emote("scream")
			M.Weaken(14 SECONDS)
		else if(effect <= 5)
			M.visible_message(SPAN_WARNING("[M] jerks bolt upright, then collapses!"))
			M.Paralyse(10 SECONDS)
			M.Weaken(8 SECONDS)
		else if(effect <= 8)
			M.visible_message(SPAN_WARNING("[M] stumbles and staggers."))
			M.Dizzy(10 SECONDS)
			M.Weaken(6 SECONDS)
	return list(effect, update_flags)

/datum/reagent/medicine/omnizine/no_addict
	id = "omnizine_no_addiction"
	overdose_threshold = 0
	addiction_chance = 0
	addiction_chance_additional = 0
	addiction_threshold = 0

/datum/reagent/medicine/omnizine/synthetic
	name = "Smart Metal"
	id = "synthetic_omnizine"
	description = "An exotic liquid metal alloy that flows into cracks, fractures, and other surface imperfections before solidifying to patch up damaged components."
	process_flags = SYNTHETIC

// Used in the IPC supercharge implant - because IPCs deserve the little bit of healing too.
/datum/reagent/medicine/omnizine/synthetic/no_addict
	id = "synthetic_omnizine_no_addiction"
	overdose_threshold = 0
	addiction_chance = 0
	addiction_chance_additional = 0
	addiction_threshold = 0

/datum/reagent/medicine/calomel
	name = "Calomel"
	id = "calomel"
	description = "This potent purgative rids the body of impurities. It is highly toxic however and close supervision is required."
	reagent_state = LIQUID
	color = "#22AB35"
	metabolization_rate = 0.8
	harmless = FALSE
	taste_description = "a painful cleansing"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/medicine/calomel/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	for(var/datum/reagent/R in M.reagents.reagent_list)
		if(R != src)
			M.reagents.remove_reagent(R.id, 5, safety = TRUE)
	if(M.health > 20)
		update_flags |= M.adjustToxLoss(5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	if(prob(6))
		M.fakevomit()
	return ..() | update_flags

/datum/reagent/medicine/potass_iodide
	name = "Potassium Iodide"
	id = "potass_iodide"
	description = "Potassium iodide is a medicinal drug used to counter the effects of radiation poisoning. Works slowly, but is very well-tolerated in clinical trials."
	reagent_state = LIQUID
	color = "#B4DCBE"
	taste_description = "cleansing"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/medicine/potass_iodide/on_mob_life(mob/living/M)
	M.radiation = max(0, M.radiation - 25)
	return ..()

/datum/reagent/medicine/pen_acid
	name = "Pentetic Acid"
	id = "pen_acid"
	description = "Pentetic Acid is an aggressive chelation agent. May cause tissue damage. Use with caution."
	reagent_state = LIQUID
	color = "#058605"
	harmless = FALSE
	taste_description = "a purge"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/medicine/pen_acid/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	for(var/datum/reagent/R in M.reagents.reagent_list)
		if(R != src)
			M.reagents.remove_reagent(R.id, 4, safety = TRUE)
	M.radiation = max(0, M.radiation-70)
	if(prob(75))
		update_flags |= M.adjustToxLoss(-4*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	if(prob(33))
		update_flags |= M.adjustBruteLoss(1*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustFireLoss(1*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/sal_acid
	name = "Acetylsalicylic Acid"
	id = "sal_acid"
	description = "This is a standard salicylate pain reliever and fever reducer."
	reagent_state = LIQUID
	color = "#B54848"
	metabolization_rate = 0.1
	shock_reduction = 25
	overdose_threshold = 25
	harmless = FALSE
	taste_description = "relief"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/medicine/sal_acid/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(55))
		update_flags |= M.adjustBruteLoss(-2 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	if(M.bodytemperature > 310.15)
		M.bodytemperature = max(310.15, M.bodytemperature - 10)
	return ..() | update_flags

/datum/reagent/medicine/menthol
	name = "Menthol"
	id = "menthol"
	description = "Menthol relieves burns and aches while providing a cooling sensation."
	reagent_state = LIQUID
	color = "#F0F9CA"
	metabolization_rate = 0.1
	taste_description = "soothing"

/datum/reagent/medicine/menthol/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(55))
		update_flags |= M.adjustFireLoss(-2 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	if(M.bodytemperature > 280)
		M.bodytemperature = max(280, M.bodytemperature - 10)
	return ..() | update_flags

/datum/reagent/medicine/salbutamol
	name = "Salbutamol"
	id = "salbutamol"
	description = "Salbutamol is a common bronchodilation medication for asthmatics. It may help with other breathing problems as well."
	reagent_state = LIQUID
	color = "#00FFFF"
	metabolization_rate = 0.2
	taste_description = "safety"
	goal_difficulty = REAGENT_GOAL_NORMAL
	max_kidney_damage = 0

/datum/reagent/medicine/salbutamol/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustOxyLoss(-6*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	M.AdjustLoseBreath(-8 SECONDS)
	return ..() | update_flags

/datum/reagent/medicine/perfluorodecalin
	name = "Perfluorodecalin"
	id = "perfluorodecalin"
	description = "This experimental perfluoronated solvent has applications in liquid breathing and tissue oxygenation. Use with caution."
	reagent_state = LIQUID
	color = "#54abfc"
	metabolization_rate = 0.2
	overdose_threshold = 4
	allowed_overdose_process = TRUE
	addiction_chance = 1
	addiction_chance_additional = 20
	addiction_threshold = 10
	harmless = FALSE
	taste_description = "oxygenation"
	goal_difficulty = REAGENT_GOAL_NORMAL
	max_kidney_damage = 0

/datum/reagent/medicine/perfluorodecalin/on_mob_life(mob/living/carbon/human/M)
	var/update_flags = STATUS_UPDATE_NONE

	update_flags |= M.adjustOxyLoss(-25*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	if(prob(33))
		update_flags |= M.adjustBruteLoss(-1*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustFireLoss(-1*REAGENTS_EFFECT_MULTIPLIER, FALSE)

	return ..() | update_flags

/datum/reagent/medicine/perfluorodecalin/overdose_process(mob/living/M)
	M.LoseBreath(12 SECONDS)
	return list(0, STATUS_UPDATE_NONE)

/datum/reagent/medicine/ephedrine
	name = "Ephedrine"
	id = "ephedrine"
	description = "Ephedrine is a plant-derived stimulant that can also assist the stabilisation of critical patients (in combination with other treatments). May cause vomiting, dizziness, and muscle weakness in excessive doses."
	reagent_state = LIQUID
	color = "#a185b1"
	metabolization_rate = 0.3
	overdose_threshold = 35
	harmless = FALSE
	taste_description = "stimulation"
	goal_difficulty = REAGENT_GOAL_HARD

//super weak antistun chem, barely any downside
/datum/reagent/medicine/ephedrine/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.AdjustDrowsy(-10 SECONDS)
	M.AdjustParalysis(-2 SECONDS)
	M.AdjustStunned(-2 SECONDS)
	M.AdjustWeakened(-2 SECONDS)
	M.AdjustKnockDown(-2 SECONDS)
	update_flags |= M.adjustStaminaLoss(-1*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	M.AdjustLoseBreath(-2 SECONDS, bound_lower = 10 SECONDS)
	if(M.getOxyLoss() > 75)
		update_flags |= M.adjustOxyLoss(-1, FALSE)
	if(M.health < 0 || M.health > 0 && prob(33))
		update_flags |= M.adjustToxLoss(-1, FALSE)
		update_flags |= M.adjustBruteLoss(-1, FALSE)
		update_flags |= M.adjustFireLoss(-1, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/ephedrine/overdose_process(mob/living/M, severity)
	var/list/overdose_info = ..()
	var/effect = overdose_info[REAGENT_OVERDOSE_EFFECT]
	var/update_flags = overdose_info[REAGENT_OVERDOSE_FLAGS]
	if(severity == 1)
		if(effect <= 1)
			M.visible_message(SPAN_WARNING("[M] suddenly and violently vomits!"))
			M.fakevomit(no_text = 1)
		else if(effect <= 3)
			M.emote(pick("groan","moan"))
		if(effect <= 8)
			M.emote("collapse")
	else if(severity == 2)
		if(effect <= 2)
			M.visible_message(SPAN_WARNING("[M] suddenly and violently vomits!"))
			M.fakevomit(no_text = 1)
		else if(effect <= 5)
			M.visible_message(SPAN_WARNING("[M.name] staggers and drools, [M.p_their()] eyes bloodshot!"))
			M.Dizzy(4 SECONDS)
			M.Weaken(6 SECONDS)
		if(effect <= 15)
			M.emote("collapse")
	return list(effect, update_flags)

/datum/reagent/medicine/diphenhydramine
	name = "Diphenhydramine"
	id = "diphenhydramine"
	description = "Anti-allergy medication. May cause drowsiness. Do not operate heavy machinery while using this. Higher doses may cause hallucinations."
	reagent_state = LIQUID
	color = "#5BCBE1"
	addiction_chance = 1
	addiction_threshold = 10
	allowed_overdose_process = TRUE
	overdose_threshold = 35
	harmless = FALSE
	taste_description = "antihistamine"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/medicine/diphenhydramine/on_mob_life(mob/living/M)
	M.AdjustJitter(-40 SECONDS)
	M.reagents.remove_reagent("histamine",3)
	M.reagents.remove_reagent("itching_powder",3)
	if(prob(7))
		M.emote("yawn")
	if(prob(3))

		M.AdjustDrowsy(2 SECONDS)
		M.visible_message(SPAN_NOTICE("[M] looks a bit dazed."))
	return ..()

/datum/reagent/medicine/diphenhydramine/overdose_process(mob/living/M, severity)
	var/list/overdose_info = ..()
	var/effect = overdose_info[REAGENT_OVERDOSE_EFFECT]
	var/update_flags = overdose_info[REAGENT_OVERDOSE_FLAGS]
	if(severity == 1)
		if(effect <= 2)
			to_chat(M, SPAN_WARNING("You feel parched."))
		else if(effect <= 3)
			to_chat(M, SPAN_WARNING("You feel a little off."))
			M.Dizzy(10 SECONDS)
		else if(effect <= 5)
			to_chat(M, SPAN_WARNING("You feel a sudden head rush."))
			M.emote("faint")
		else if(effect <= 8)
			M.Druggy(30 SECONDS)

	else if(severity == 2)
		if(effect <= 15)
			M.AdjustHallucinate(30 SECONDS)
		if(effect <= 4)
			M.visible_message(SPAN_WARNING("[M] suddenly and violently vomits!"))
			if(ishuman(M))
				var/mob/living/carbon/human/H = M
				H.vomit(20)
		else if(effect <= 10)
			M.visible_message(
				SPAN_WARNING("[M] seems to be itching themselves incessantly!"),
				SPAN_DANGER("You feel bugs crawling under your skin!")
			)
			M.emote("scream")
		else if(effect <= 15)
			to_chat(M, SPAN_WARNING("You feel a wave of drowsiness wash over you."))
			M.SetSleeping(5 SECONDS)
		else if(effect <= 20)
			to_chat(M, SPAN_WARNING("Something doesn't feel quite right!"))
			M.Druggy(30 SECONDS)
	return list(effect, update_flags)

/datum/reagent/medicine/morphine
	name = "Morphine"
	id = "morphine"
	description = "An analgesic opioid used for treating severe acute and chronic pain. Common side effects include diziness, drowsiness, confusion, and euphoria. \
	In serious cases, may cause dangerous respiritory depression. It has a high risk of addiction and abuse."
	reagent_state = LIQUID
	color = "#700258"
	overdose_threshold = 20
	addiction_chance = 10
	addiction_threshold = 10
	metabolization_rate = 0.25 // 30u lasts for 120 seconds.
	shock_reduction = 300
	harmless = FALSE
	taste_description = "a delightful numbing"
	allowed_overdose_process = TRUE

/datum/reagent/medicine/morphine/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.AdjustJitter(-50 SECONDS)
	switch(current_cycle)
		if(1 to 15)
			if(prob(7))
				M.emote("yawn")
			if(prob(10))
				to_chat(M, SPAN_NOTICE("[pick("You feel a comforting warmth come over you...", "You begin to feel more cozy...", "You begin to relax...", "Everything feels a little bit better.")]"))
		if(16 to 35)
			M.Drowsy(20 SECONDS)
			if(prob(20))
				M.AdjustConfused(2 SECONDS)
			if(prob(15))
				to_chat(M, SPAN_NOTICE("[pick("You feel wonderful.", "Everything feels so much better.", "All your unhappy thoughts begin to melt away...", "All pain feels so far away...")]"))
		if(36 to INFINITY)
			M.Drowsy(40 SECONDS)
			if(prob(40))
				M.AdjustConfused(5 SECONDS)
			if(prob(10))
				to_chat(M, SPAN_NOTICE("[pick("You feel absolutely incredible!", "The world feels perfect.", "You are awash in a sea of bliss.", "You've never felt so good in your life!", "Nothing will ever beat this.")]"))
	return ..() | update_flags

/datum/reagent/medicine/morphine/overdose_process(mob/living/M, severity)
	var/update_flags = STATUS_UPDATE_NONE
	if(current_cycle < 5)
		return update_flags

	if(prob(20))
		M.AdjustLoseBreath(10 SECONDS, bound_upper = 60 SECONDS) // Respiritory depression.
	if(M.get_drunkenness())
		M.AdjustLoseBreath(10 SECONDS, bound_upper = 60 SECONDS) // Alcohol and opioids are a bad mix.

	if(prob(10) && !M.stat == UNCONSCIOUS)
		M.AdjustStunned(4 SECONDS)
		to_chat(M, SPAN_WARNING("You stare off into space and let the world fade away..."))

	if(prob(5) && !M.stat == UNCONSCIOUS)
		to_chat(M, SPAN_WARNING("You feel so warm and cozy... You could just nap for a while..."))
		M.AdjustSleeping(10 SECONDS, bound_upper = 2 MINUTES)
		if(prob(50))
			M.AdjustLoseBreath(10 SECONDS, bound_upper = 60 SECONDS) // MORE respiritory depression.

	return update_flags

/datum/reagent/medicine/oculine
	name = "Oculine"
	id = "oculine"
	description = "Oculine is a saline eye medication with mydriatic and antibiotic effects. Well-tolerated in clinical trials."
	reagent_state = LIQUID
	color = "#757377"
	taste_description = "clarity"
	goal_difficulty = REAGENT_GOAL_HARD
	max_kidney_damage = 0

/datum/reagent/medicine/oculine/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(80))
		if(iscarbon(M))
			var/mob/living/carbon/C = M
			var/obj/item/organ/internal/eyes/E = C.get_int_organ(/obj/item/organ/internal/eyes)
			if(istype(E))
				E.heal_internal_damage(1)
			var/obj/item/organ/internal/ears/ears = C.get_int_organ(/obj/item/organ/internal/ears)
			if(istype(ears))
				ears.heal_internal_damage(1)
				if(ears.damage < 25 && prob(30))
					C.SetDeaf(0)
		M.AdjustEyeBlurry(-2 SECONDS)
	if(prob(50))
		update_flags |= M.cure_nearsighted(EYE_DAMAGE, FALSE)
	if(prob(30))
		update_flags |= M.cure_blind(EYE_DAMAGE, FALSE)
		M.SetEyeBlind(0)
	return ..() | update_flags

/datum/reagent/medicine/atropine
	name = "Atropine"
	id = "atropine"
	description = "Atropine is a potent cardiac resuscitant. May cause confusion, dizziness and hyperthermia."
	reagent_state = LIQUID
	metabolization_rate = 0.2
	overdose_threshold = 25
	harmless = FALSE
	taste_description = "a moment of respite"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/medicine/atropine/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.AdjustDizzy(2 SECONDS)
	M.Confused(10 SECONDS)
	if(prob(4))
		M.emote("collapse")
	M.AdjustLoseBreath(-10 SECONDS, bound_lower = 10 SECONDS)
	if(M.getOxyLoss() > 65)
		update_flags |= M.adjustOxyLoss(-10*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	if(M.health < -25)
		update_flags |= M.adjustToxLoss(-1, FALSE)
		update_flags |= M.adjustBruteLoss(-3*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustFireLoss(-3*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	else if(M.health > -60)
		update_flags |= M.adjustToxLoss(1, FALSE)
	M.reagents.remove_reagent("sarin", 20)
	return ..() | update_flags

/datum/reagent/medicine/epinephrine
	name = "Epinephrine"
	id = "epinephrine"
	description = "Epinephrine is a potent neurotransmitter, used in medical emergencies to halt anaphylactic shock and prevent cardiac arrest. Overdose may cause weakness, vomiting, and dizziness."
	reagent_state = LIQUID
	color = "#96B1AE"

	metabolization_rate = 0.2
	overdose_threshold = 20
	harmless = FALSE
	taste_description = "borrowed time"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/medicine/epinephrine/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.AdjustDrowsy(-10 SECONDS)
	if(prob(5))
		M.SetSleeping(0)
	if(prob(5))
		update_flags |= M.adjustBrainLoss(-1, FALSE)
	holder.remove_reagent("histamine", 15)
	M.AdjustLoseBreath(-2 SECONDS, bound_lower = 6 SECONDS)
	if(M.getOxyLoss() > 35)
		update_flags |= M.adjustOxyLoss(-10*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	if(M.health < -10 && M.health > -65)
		update_flags |= M.adjustToxLoss(-1*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustBruteLoss(-1*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustFireLoss(-1*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/epinephrine/overdose_process(mob/living/M, severity)
	var/list/overdose_info = ..()
	var/effect = overdose_info[REAGENT_OVERDOSE_EFFECT]
	var/update_flags = overdose_info[REAGENT_OVERDOSE_FLAGS]
	if(severity == 1)
		if(effect <= 1)
			M.visible_message(SPAN_WARNING("[M] suddenly and violently vomits!"))
			M.fakevomit(no_text = 1)
		else if(effect <= 3)
			M.emote(pick("groan","moan"))
		if(effect <= 8)
			M.emote("collapse")
	else if(severity == 2)
		if(effect <= 2)
			M.visible_message(SPAN_WARNING("[M] suddenly and violently vomits!"))
			M.fakevomit(no_text = 1)
		else if(effect <= 5)
			M.visible_message(SPAN_WARNING("[M] staggers and drools, [M.p_their()] eyes bloodshot!"))
			M.Dizzy(4 SECONDS)
			M.Weaken(6 SECONDS)
		if(effect <= 15)
			M.emote("collapse")
	return list(effect, update_flags)

/datum/reagent/medicine/emr_microbots
	name = "EMR microbots"
	id = "emr_microbots"
	description = "Emergency Mechanical Repair microbots, designed for use in synthetics. These are cheap microscopic repair machines that lack the capabilities of contemporary nanomachines, \
	but make up for it in economics and ease of mass production. They autonomously migrate to critical systems and attempt to stabilize them before irreparable damage occurs. \
	Due to their limited capabilities, they cannot affect full repairs on their own, and will instead attempt to sustain the user and restore enough locomotive function to allow them to seek further repair. \
	WARNING: Buildup of significant amounts of active EMR microbots on cogngnition components may cause temporary malfunctions in cognitive processing due to interference from intra-swarm communication."
	color = "#48545a"
	process_flags = SYNTHETIC
	taste_flag = SYNTHETIC
	metabolization_rate = 0.2
	overdose_threshold = 20
	harmless = FALSE
	taste_description = "borrowed time"
	yuck_description = "iron filings"

/datum/reagent/medicine/emr_microbots/on_mob_add(mob/living/L)
	. = ..()
	if(!ismachineperson(L))
		return

	var/mob/living/carbon/human/machine/H = L
	if(H.health <= HEALTH_THRESHOLD_CRIT)
		to_chat(H, SPAN_USERDANGER("You feel a jolt across your actuators as they regain some function!"))

/datum/reagent/medicine/emr_microbots/on_mob_delete(mob/living/M)
	. = ..()
	if(!ismachineperson(M))
		return

	var/mob/living/carbon/human/machine/H = M
	if(H.health <= HEALTH_THRESHOLD_CRIT)
		to_chat(H, SPAN_USERDANGER("Your actuators suddenly give out!"))

/datum/reagent/medicine/emr_microbots/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	var/mob/living/carbon/human/H = M
	H.AdjustDrowsy(-10 SECONDS)
	if(prob(5))
		H.SetSleeping(0)
	if(prob(5))
		update_flags |= H.adjustBrainLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	holder.remove_reagent("surge", 15)
	if(M.health <= HEALTH_THRESHOLD_CRIT)
		update_flags |= H.adjustBruteLoss(-2 * REAGENTS_EFFECT_MULTIPLIER, FALSE, robotic = TRUE) // Heals 2 because oldcrit damage.
		update_flags |= H.adjustFireLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE, robotic = TRUE)
	return ..() | update_flags

/datum/reagent/medicine/emr_microbots/overdose_process(mob/living/M, severity)
	var/list/overdose_info = ..()
	var/effect = overdose_info[REAGENT_OVERDOSE_EFFECT]
	var/update_flags = overdose_info[REAGENT_OVERDOSE_FLAGS]
	if(severity == 1)
		if(effect <= 3)
			M.emote(pick("groan", "moan"))
		if(effect <= 8)
			M.emote("collapse")
	else if(severity == 2)
		if(effect <= 5)
			M.visible_message(SPAN_WARNING("[M] staggers and unpleasently whirrs, unable to keep their focus on a single point!"))
			M.Dizzy(4 SECONDS)
			M.Weaken(6 SECONDS)
		if(effect <= 15)
			M.emote("collapse")
	return list(effect, update_flags)

/datum/reagent/medicine/lazarus_reagent
	name = "Lazarus Reagent"
	id = "lazarus_reagent"
	description = "A bioluminescent green fluid that seems to move on its own."
	reagent_state = LIQUID
	color = "#A0E85E"
	metabolization_rate = 0.2
	taste_description = "life"
	harmless = FALSE
	var/revive_type = SENTIENCE_ORGANIC //So you can't revive boss monsters or robots with it
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/medicine/lazarus_reagent/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(10))
		update_flags |= M.adjustBruteLoss(2*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustToxLoss(2*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/lazarus_reagent/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume)
	if(volume < 1)
		// gotta pay to play
		return ..()
	if(isanimal(M) && method == REAGENT_TOUCH)
		var/mob/living/simple_animal/SM = M
		if(SM.sentience_type != revive_type) // No reviving Ash Drakes for you
			return
		if(SM.stat == DEAD)
			SM.revive()
			SM.loot.Cut() //no abusing Lazarus Reagent for farming unlimited resources
			SM.visible_message(SPAN_WARNING("[SM] seems to rise from the dead!"))

	if(isbasicmob(M) && method == REAGENT_TOUCH)
		var/mob/living/basic/BM = M
		if(BM.sentience_type != revive_type) // No reviving Ash Drakes for you
			return
		if(BM.stat == DEAD)
			BM.revive()
			BM.loot.Cut() //no abusing Lazarus Reagent for farming unlimited resources
			BM.visible_message(SPAN_WARNING("[BM] seems to rise from the dead!"))

	if(iscarbon(M))
		if(method == REAGENT_INGEST || (method == REAGENT_TOUCH && prob(25)))
			if(M.stat == DEAD)
				if(M.suiciding) // Feedback if the player suicided.
					M.visible_message(SPAN_WARNING("[M] twitches slightly, but appears to have no will to live!"))
					return
				if(HAS_TRAIT(M, TRAIT_HUSK) || HAS_TRAIT(M, TRAIT_BADDNA)) // Feedback if the body is husked or has bad DNA.
					M.visible_message(SPAN_WARNING("[M] twitches slightly, but is otherwise unresponsive!"))
					return
				if(M.getBruteLoss() + M.getFireLoss() + M.getCloneLoss() >= 150)
					if(IS_CHANGELING(M) || HAS_TRAIT(M, TRAIT_I_WANT_BRAINS) || !M.ghost_can_reenter())
						M.visible_message(SPAN_WARNING("[M] twitches slightly, but nothing happens."))
						return
					M.delayed_gib(TRUE)
					return
				M.visible_message(SPAN_NOTICE("[M]'s body begins to twitch as the Lazarus Reagent takes effect!"))
				M.do_jitter_animation(300) // Visual feedback of lazarus working.
				var/mob/dead/observer/G = M.get_ghost()
				if(G)
					to_chat(G, "[SPAN_GHOSTALERT("Lazarus Reagent is attempting to revive your body. Re-enter your body to be revived!")] (Verbs -> Ghost -> Re-enter corpse)")
					window_flash(G.client)
					SEND_SOUND(G, sound('sound/effects/genetics.ogg'))
				addtimer(CALLBACK(M, TYPE_PROC_REF(/mob/living/carbon, lazrevival), M), 5 SECONDS) // same time as the defib to keep things consistant.

	..()

/datum/reagent/medicine/sanguine_reagent
	name = "Sanguine Reagent"
	id = "sanguine_reagent"
	description = "A deeply crimson almost-gel that can mimic blood, regardless of type. Overdose may cause shortness of breath and blood vomiting."
	color = "#770101"
	taste_description = "coppery fuel"
	harmless = FALSE
	overdose_threshold = 15
	goal_difficulty = REAGENT_GOAL_HARD
	max_kidney_damage = 4

/datum/reagent/medicine/sanguine_reagent/on_mob_life(mob/living/M)
	if(!ishuman(M))
		return

	var/mob/living/carbon/human/H = M

	if(NO_BLOOD in H.dna.species.species_traits)
		return ..()

	if(H.blood_volume < BLOOD_VOLUME_NORMAL)
		switch(current_cycle)
			if(1)
				H.blood_volume += 1
			if(2 to 25)
				H.blood_volume += 3
			else
				H.blood_volume += 5

	return ..()

/datum/reagent/medicine/sanguine_reagent/overdose_process(mob/living/M, severity)
	var/update_flags = STATUS_UPDATE_NONE
	if(!ishuman(M))
		return
	var/mob/living/carbon/human/H = M
	if(volume < 20)
		if(prob(10))
			to_chat(H, SPAN_WARNING("You cough up some congealed blood."))
			H.vomit(blood = TRUE, should_confuse = FALSE) //mostly visual
		else if(prob(10))
			var/overdose_message = pick("Your vision is tinted red for a moment.", "You can hear your heart beating.")
			to_chat(H, SPAN_WARNING("[overdose_message]"))
	else
		if(prob(10))
			to_chat(H, SPAN_DANGER("You choke on congealed blood!"))
			H.AdjustLoseBreath(2 SECONDS)
			H.vomit(blood = TRUE, should_confuse = FALSE)
		else if(prob(10))
			var/overdose_message = pick("You're seeing red!", "Your heartbeat thunders in your ears!", "Your veins writhe under your skin!")
			to_chat(H, SPAN_DANGER("[overdose_message]"))
			H.adjustBruteLoss(6)
			if(H.client?.prefs.colourblind_mode == COLOURBLIND_MODE_NONE)
				H.client.color = "red"
				addtimer(VARSET_CALLBACK(H.client, color, ""), 6 SECONDS)
	return list(0, update_flags)

/datum/reagent/medicine/osseous_reagent
	name = "Osseous Reagent"
	id = "osseous_reagent"
	description = "A solution of pinkish gel with white shards floating in it, which is supposedly able to be processed into bone gel. Toxic and may cause bone tumors when applied directly to patients."
	color = "#c9abab"
	taste_description = "chunky marrow"
	harmless = FALSE
	overdose_threshold = 30 //so a single shotgun dart can't cause the tumor effect
	goal_difficulty = REAGENT_GOAL_HARD
	max_kidney_damage = 4 // So much calcium

/datum/reagent/medicine/osseous_reagent/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustToxLoss(1, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/osseous_reagent/overdose_process(mob/living/M, severity)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustToxLoss(1, FALSE)

	if(ishuman(M) && prob(5))
		var/mob/living/carbon/human/H = M
		if(!H.get_int_organ(/obj/item/organ/internal/bone_tumor))
			if(isslimeperson(H))
				new /obj/item/organ/internal/bone_tumor/slime_tumor(H, H)
			else
				new /obj/item/organ/internal/bone_tumor(H, H)

	return ..()

/datum/reagent/medicine/mannitol
	name = "Mannitol"
	id = "mannitol"
	description = "Mannitol is a sugar alcohol that can help alleviate cranial swelling. Well-tolerated in clinical trials."
	color = "#D1D1F1"
	taste_description = "sweetness"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY
	max_kidney_damage = 0

/datum/reagent/medicine/mannitol/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustBrainLoss(-3, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/mutadone
	name = "Mutadone"
	id = "mutadone"
	description = "Mutadone is an experimental bromide that can cure genetic abnormalities."
	color = "#5096C8"
	taste_description = "cleanliness"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/medicine/mutadone/on_mob_life(mob/living/carbon/human/M)
	if(M.mind && M.mind.assigned_role == "Cluwne") // HUNKE
		..()
		return
	M.SetJitter(0)
	var/needs_update = length(M.active_mutations)

	if(needs_update)
		for(var/block = 1; block<=DNA_SE_LENGTH; block++)
			if(!(block in M.dna.default_blocks))
				M.dna.SetSEState(block, FALSE, TRUE)
				singlemutcheck(M, block, MUTCHK_FORCED)
		M.dna.UpdateSE()

		M.dna.struc_enzymes = M.dna.struc_enzymes_original

		// Might need to update appearance for hulk etc.
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			H.update_mutations()
	return ..()

/datum/reagent/medicine/antihol
	name = "Antihol"
	id = "antihol"
	description = "Antihol is a substance that was developed centuries ago by the Skrell. It aggressively binds with and chemically inactivates alcohol in the body through enzyme-driven reactions, \
	removing it from the bloodstream and stripping it away from any chemical receptors it has bound to. Administration will rapidly reverse the effects of alcohol intoxication. \
	In addition, it can bolster the body's ability to heal from damage caused by toxins, provided that the damage is not too extensive."
	color = "#009CA8"
	taste_description = "sobriety"
	drink_name = "Glass of Antihol"
	drink_desc = "Be very careful, this glass contains the concentrated essence of pure sobriety! It'll kill your buzz faster than a pay cut, and leave you with the same empty feeling in your gut."
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/medicine/antihol/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.SetSlur(0)
	M.AdjustDrunk(-8 SECONDS)
	M.reagents.remove_all_type(/datum/reagent/consumable/ethanol, 8)
	if(M.getToxLoss() <= 25)
		update_flags |= M.adjustToxLoss(-2.0, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/stimulants
	name = "Stimulants"
	id = "stimulants"
	description = "An illegal compound that dramatically enhances the body's performance and healing capabilities."
	color = "#a12c3c"
	harmless = FALSE
	taste_description = SPAN_USERDANGER("an unstoppable force")

/datum/reagent/medicine/stimulants/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(volume > 5)
		update_flags |= M.adjustOxyLoss(-5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustToxLoss(-5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustBruteLoss(-10*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustFireLoss(-10*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.setStaminaLoss(0, FALSE)
		M.SetSlowed(0)
		M.AdjustDizzy(-20 SECONDS)
		M.AdjustDrowsy(-20 SECONDS)
		M.SetConfused(0)
		M.SetSleeping(0)
		M.add_stun_absorption("stimulants", INFINITY, 5)
		M.status_flags &= ~CANPARALYSE
	else
		M.status_flags |= CANPARALYSE
		if(islist(M.stun_absorption) && M.stun_absorption["stimulants"])
			M.remove_stun_absorption("stimulants")
		update_flags |= M.adjustToxLoss(2, FALSE)
		update_flags |= M.adjustBruteLoss(1, FALSE)
		if(prob(10))
			to_chat(M, SPAN_USERDANGER("It feels like every single one of your muscles is cramping at once!"))
			M.emote("scream")
			M.Weaken(6 SECONDS)

	return ..() | update_flags

/datum/reagent/medicine/stimulants/on_mob_delete(mob/living/M)
	M.status_flags |= CANPARALYSE
	if(islist(M.stun_absorption) && M.stun_absorption["stimulants"])
		M.remove_stun_absorption("stimulants")
	..()

//the highest end antistun chem, removes stun and stamina rapidly.
/datum/reagent/medicine/stimulative_agent
	name = "Stimulative Agent"
	id = "stimulative_agent"
	description = "A military-grade psychostimulant that dramatically improves muscular performance, eliminates lactic acid buildup, sharpens reaction times, and promotes the regeneration of damaged tissues. Above the teraputic dose, positive effects are reduced and cytotoxic effects are known to occur."
	color = "#96210de3"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	overdose_threshold = 60
	harmless = FALSE

/datum/reagent/medicine/stimulative_agent/on_mob_add(mob/living/L)
	ADD_TRAIT(L, TRAIT_GOTTAGOFAST, id)

/datum/reagent/medicine/stimulative_agent/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.AdjustParalysis(-6 SECONDS)
	M.AdjustStunned(-6 SECONDS)
	M.AdjustWeakened(-6 SECONDS)
	M.AdjustKnockDown(-6 SECONDS)
	update_flags |= M.adjustStaminaLoss(-40 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/stimulative_agent/on_mob_delete(mob/living/M)
	REMOVE_TRAIT(M, TRAIT_GOTTAGOFAST, id)
	..()

/datum/reagent/medicine/stimulative_agent/overdose_process(mob/living/M, severity)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(33))
		update_flags |= M.adjustStaminaLoss(2.5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustToxLoss(1*REAGENTS_EFFECT_MULTIPLIER, FALSE)
		M.AdjustLoseBreath(2 SECONDS)
	return list(0, update_flags)

/datum/reagent/medicine/stimulative_agent/changeling
	id = "stimulative_cling"

/datum/reagent/medicine/stimulative_agent/changeling/on_mob_add(mob/living/L)
	return

/datum/reagent/medicine/stimulative_agent/changeling/on_mob_delete(mob/living/L)
	return

// IPC Stimulative Agent, for the Supercharge Biochip.
/datum/reagent/medicine/stimulative_agent/surge_plus
	name = "Surge Plus"
	id = "surge_plus"
	description = "A high quality, low-viscocity gel that both supercharges processors and massively increases the efficiency of synthetic locomotive systems, allowing the user to run faster and increasing component processing speed. \
	If overdosed, it will cause short-circuits that will inflict damage and reduce locomotive efficiency gains."
	reagent_state = LIQUID
	color = "#28b581"
	process_flags = SYNTHETIC
	taste_flag = SYNTHETIC
	taste_description = "incredible connectivity"
	yuck_description = "silicon"

/datum/reagent/medicine/stimulative_agent/surge_plus/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= ..()
	if(prob(5))
		var/high_message = pick("You feel calm.", "You feel collected.", "You feel like the world is moving in slow motion.")
		if(prob(10))
			high_message = "0100011101001111010101000101010001000001010001110100111101000110010000010101001101010100!" // "GOTTAGOFAST" in binary.
		to_chat(M, SPAN_NOTICE("[high_message]"))
	return ..() | update_flags

/datum/reagent/medicine/stimulative_agent/surge_plus/overdose_process(mob/living/M, severity)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(33))
		M.Stuttering(5 SECONDS)
		to_chat(M, pick(SPAN_WARNING("Your circuits overheat!"), SPAN_WARNING("Electrical arcs discharge inside you!")))
		update_flags |= M.adjustStaminaLoss(2.5 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustFireLoss(5 * REAGENTS_EFFECT_MULTIPLIER, FALSE) // 5 to compensate for no breathloss. Not like anyone will ever OD on this anyway.
	return list(0, update_flags)

/datum/reagent/medicine/insulin
	name = "Insulin"
	id = "insulin"
	description = "A hormone generated by the pancreas responsible for metabolizing carbohydrates and fat in the bloodstream."
	reagent_state = LIQUID
	color = "#e6d5f0"
	taste_description = "tiredness"

/datum/reagent/medicine/insulin/on_mob_life(mob/living/M)
	M.reagents.remove_reagent("sugar", 5)
	return ..()

/datum/reagent/heparin
	name = "Heparin"
	id = "heparin"
	description = "An anticoagulant used in heart surgeries, and in the treatment of heart attacks and blood clots."
	reagent_state = LIQUID
	color = "#eee6da"
	overdose_threshold = 20
	taste_description = "bitterness"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/heparin/on_mob_life(mob/living/M)
	M.reagents.remove_reagent("cholesterol", 2)
	return ..()

/datum/reagent/heparin/overdose_process(mob/living/carbon/M, severity)
	var/list/overdose_info = ..()
	var/effect = overdose_info[REAGENT_OVERDOSE_EFFECT]
	var/update_flags = overdose_info[REAGENT_OVERDOSE_FLAGS]
	if(severity == 1)
		if(effect <= 2)
			M.vomit(0, TRUE, FALSE)
			M.blood_volume = max(M.blood_volume - rand(5, 10), 0)
		else if(effect <= 4)
			M.vomit(0, TRUE, FALSE)
			M.blood_volume = max(M.blood_volume - rand(1, 2), 0)
	else if(severity == 2)
		if(effect <= 2)
			M.visible_message(SPAN_WARNING("[M] is bleeding from [M.p_their()] very pores!"))
			M.bleed(rand(10, 20))
		else if(effect <= 4)
			M.vomit(0, TRUE, FALSE)
			M.blood_volume = max(M.blood_volume - rand(5, 10), 0)
		else if(effect <= 8)
			M.vomit(0, TRUE, FALSE)
			M.blood_volume = max(M.blood_volume - rand(1, 2), 0)
	return list(effect, update_flags)


/datum/reagent/medicine/teporone
	name = "Teporone"
	id = "teporone"
	description = "This experimental plasma-based compound seems to regulate body temperature."
	reagent_state = LIQUID
	color = "#D782E6"
	addiction_chance = 1
	addiction_chance_additional = 10
	addiction_threshold = 10
	overdose_threshold = 50
	taste_description = "warmth and stability"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/medicine/teporone/on_mob_life(mob/living/M)
	if(M.bodytemperature > 310)
		M.bodytemperature = max(310, M.bodytemperature - (40 * TEMPERATURE_DAMAGE_COEFFICIENT))
	else if(M.bodytemperature < 311)
		M.bodytemperature = min(310, M.bodytemperature + (40 * TEMPERATURE_DAMAGE_COEFFICIENT))
	return ..()

/datum/reagent/medicine/haloperidol
	name = "Haloperidol"
	id = "haloperidol"
	description = "Haloperidol is a powerful antipsychotic and sedative. Will help control psychiatric problems, but may cause brain damage."
	reagent_state = LIQUID
	color = "#FFDCFF"
	taste_description = "stability"
	harmless = FALSE
	var/list/drug_list = list("crank", "methamphetamine", "space_drugs", "synaptizine", "psilocybin", "ephedrine", "epinephrine", "stimulants", "stimulative_agent", "bath_salts", "lsd", "thc", "mephedrone", "pump_up")
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/medicine/haloperidol/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	for(var/I in M.reagents.reagent_list)
		var/datum/reagent/R = I
		if(drug_list.Find(R.id))
			M.reagents.remove_reagent(R.id, 5, safety = TRUE)
	M.AdjustDruggy(-10 SECONDS)
	M.AdjustHallucinate(-5 SECONDS)
	M.AdjustJitter(-10 SECONDS)
	if(prob(40))
		M.EyeBlurry(10 SECONDS)
	if(prob(75))
		M.Confused(6 SECONDS)
	if(prob(10))
		M.emote("drool")
	if(prob(20))
		update_flags |= M.adjustBrainLoss(1, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/ether
	name = "Ether"
	id = "ether"
	description = "A strong anesthetic and sedative."
	reagent_state = LIQUID
	color = "#96DEDE"
	metabolization_rate = 0.1
	harmless = FALSE
	taste_description = "sleepiness"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/medicine/ether/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.AdjustJitter(-50 SECONDS)
	switch(current_cycle)
		if(1 to 30)
			if(prob(7))
				M.emote("yawn")
		if(31 to 40)
			M.Drowsy(40 SECONDS)
		if(41 to INFINITY)
			M.Paralyse(30 SECONDS)
			M.Drowsy(40 SECONDS)
	return ..() | update_flags

/// Used exclusively by Syndicate medical cyborgs
/datum/reagent/medicine/syndicate_nanites
	name = "Restorative Nanites"
	id = "syndicate_nanites"
	description = "Miniature medical robots that swiftly restore bodily damage. May begin to attack their host's cells in high amounts."
	color = "#555555"
	taste_description = "bodily perfection"

/datum/reagent/medicine/syndicate_nanites/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustBruteLoss(-5*REAGENTS_EFFECT_MULTIPLIER, FALSE) //A ton of healing - this is a 50 telecrystal investment.
	update_flags |= M.adjustFireLoss(-5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustOxyLoss(-15*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustToxLoss(-5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustBrainLoss(-15*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustCloneLoss(-3*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/omnizine_diluted
	name = "Diluted Omnizine"
	id = "weak_omnizine"
	description = "A stereoisomer of omnizine. It has the same range of medical applications, but structural differences make it bind less effectively to therapeutic targets. It is, however, known to be far less addictive."
	reagent_state = LIQUID
	color = "#c173c4"
	overdose_threshold = 30
	metabolization_rate = 0.1
	harmless = FALSE
	taste_description = "faint hope"

/datum/reagent/medicine/omnizine_diluted/godblood
	name = "Godblood"
	id = "godblood"
	description = "A strange ichor that glows with mysterious power. It miracuously heals a wide range of injuries through unknown mechanisms, albeit slowly."
	overdose_threshold = 150

/datum/reagent/medicine/omnizine_diluted/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustToxLoss(-0.5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustOxyLoss(-0.5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustBruteLoss(-0.5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustFireLoss(-0.5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/omnizine_diluted/overdose_process(mob/living/M, severity)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustToxLoss(1.5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustOxyLoss(1.5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustBruteLoss(1.5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustFireLoss(1.5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return list(0, update_flags)

//////////////////////////////
//		Synth-Meds			//
//////////////////////////////

//Degreaser: Mild Purgative / Lube Remover
/datum/reagent/medicine/degreaser
	name = "Degreaser"
	id = "degreaser"
	description = "An industrial degreaser which can be used to clean residual build-up from machinery and surfaces."
	reagent_state = LIQUID
	color = "#CC7A00"
	process_flags = SYNTHETIC
	taste_flag = SYNTHETIC
	taste_description = "overclocking"
	yuck_description = "nail polish remover"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/medicine/degreaser/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(50))
		M.AdjustConfused(-10 SECONDS)
	for(var/datum/reagent/R in M.reagents.reagent_list)
		if(R != src)
			if(R.id == "ultralube" || R.id == "lube")
				// Flushes lube and ultra-lube even faster than other chems
				M.reagents.remove_reagent(R.id, 5, safety = TRUE)
			else
				M.reagents.remove_reagent(R.id, 1, safety = TRUE)
	return ..() | update_flags

/datum/reagent/medicine/degreaser/reaction_turf(turf/simulated/T, volume)
	if(volume >= 1 && istype(T))
		if(T.wet)
			T.MakeDry(TURF_WET_LUBE)

//Liquid Solder: Mannitol
/datum/reagent/medicine/liquid_solder
	name = "Liquid Solder"
	id = "liquid_solder"
	description = "A solution formulated to clean and repair damaged connections in positronic brains while in use."
	reagent_state = LIQUID
	color = "#D7B395"
	process_flags = SYNTHETIC
	taste_flag = SYNTHETIC
	taste_description = "smooth processing"
	yuck_description = "heavy metals"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/medicine/liquid_solder/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustBrainLoss(-3, FALSE)
	return ..() | update_flags



//Trek-Chems. DO NOT USE THES OUTSIDE OF BOTANY OR FOR VERY SPECIFIC PURPOSES. NEVER GIVE A RECIPE UNDER ANY CIRCUMSTANCES//
/datum/reagent/medicine/bicaridine
	name = "Bicaridine"
	id = "bicaridine"
	description = "A plant-derived drug that promotes tissue repair and wound healing. High concentrations will cause harmful inflammation and lesions."
	reagent_state = LIQUID
	color = "#bb3805"
	overdose_threshold = 30
	harmless = FALSE
	taste_description = "knitting wounds"

/datum/reagent/medicine/bicaridine/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustBruteLoss(-2*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/bicaridine/overdose_process(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustBruteLoss(4*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return list(0, update_flags)

/datum/reagent/medicine/kelotane
	name = "Kelotane"
	id = "kelotane"
	description = "A plant-derived drug that promotes the regrowth of tissues damaged or destroyed by burns. High concentrations are corrosive and will cause chemical burns."
	reagent_state = LIQUID
	color = "#dae907"
	overdose_threshold = 30
	harmless = FALSE
	taste_description = "soothed burns"

/datum/reagent/medicine/kelotane/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustFireLoss(-2*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/kelotane/overdose_process(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustFireLoss(4*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags


/// Created by ambrosia gaia plants
/datum/reagent/medicine/earthsblood
	name = "Earthsblood"
	id = "earthsblood"
	description = "A strange ichor derived from <i>Ambrosia gaia</i>. It can treat an extremely broad range of injuries through unknown mechanisms, but is known to cause harmful changes in brain chemistry, which incidentally also inhibit violent impulses."
	color = "#FFAF00"
	overdose_threshold = 25
	addiction_threshold = 50
	addiction_chance = 5
	harmless = FALSE
	taste_description = "a gift from nature"

/datum/reagent/medicine/earthsblood/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(current_cycle <= 25) //10u has to be processed before u get into THE FUN ZONE
		update_flags |= M.adjustBruteLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustFireLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustOxyLoss(-0.5 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustToxLoss(-0.5 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustCloneLoss(-0.1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustBrainLoss(1 * REAGENTS_EFFECT_MULTIPLIER, FALSE) //This does, after all, come from ambrosia, and the most powerful ambrosia in existence, at that!
	else
		update_flags |= M.adjustBruteLoss(-5 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustFireLoss(-5 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustOxyLoss(-3 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustToxLoss(-3 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustCloneLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		M.AdjustJitter(6 SECONDS, 0, 60 SECONDS)
		update_flags |= M.adjustBrainLoss(2 * REAGENTS_EFFECT_MULTIPLIER, FALSE) //See above
	M.AdjustDruggy(10 SECONDS, 0, 15 SECONDS)
	return ..() | update_flags

/datum/reagent/medicine/earthsblood/on_mob_add(mob/living/M)
	..()
	ADD_TRAIT(M, TRAIT_PACIFISM, type)

/datum/reagent/medicine/earthsblood/on_mob_delete(mob/living/M)
	REMOVE_TRAIT(M, TRAIT_PACIFISM, type)
	..()

/datum/reagent/medicine/earthsblood/overdose_process(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.AdjustHallucinate(5 SECONDS, 0, 60 SECONDS)
	if(current_cycle > 25)
		update_flags |= M.adjustToxLoss(4 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		if(current_cycle > 100) //podpeople get out reeeeeeeeeeeeeeeeeeeee
			update_flags |= M.adjustToxLoss(6 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return list(0, update_flags)

/datum/reagent/medicine/corazone
	name = "Corazone"
	id = "corazone"
	description = "A medication used to treat pain, fever, and inflammation, along with heart attacks."
	color = "#F5F5F5"
	taste_description = "a brief respite"

// This reagent's effects are handled in heart attack handling code

/datum/reagent/medicine/nanocalcium
	name = "Nano-Calcium"
	id = "nanocalcium"
	description = "Highly advanced nanites equipped with an unknown payload designed to repair a body. Nanomachines son."
	color = "#9b3401"
	metabolization_rate = 0.5
	harmless = FALSE
	taste_description = "2 minutes of suffering"
	process_flags = ORGANIC | SYNTHETIC
	var/list/stimulant_list = list("methamphetamine", "crank", "bath_salts", "stimulative_agent", "stimulants", "mephedrone", "ultralube", "surge", "surge_plus", "combatlube", "pump_up")

/datum/reagent/medicine/nanocalcium/on_mob_life(mob/living/carbon/human/M)
	var/update_flags = STATUS_UPDATE_NONE
	var/has_stimulant = FALSE
	for(var/I in M.reagents.reagent_list)
		var/datum/reagent/R = I
		if(stimulant_list.Find(R.id))
			has_stimulant = TRUE
	switch(current_cycle)
		if(1 to 19)
			M.AdjustJitter(8 SECONDS)
			if(prob(10))
				to_chat(M, SPAN_WARNING("You feel great pain from the nanomachines inside you!"))
				update_flags |= M.adjustFireLoss(1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
			for(var/datum/reagent/R in M.reagents.reagent_list)
				if(stimulant_list.Find(R.id))
					M.reagents.remove_reagent(R.id, 0.5, safety = TRUE) //We will be generous (for nukies really) and purge out the chemicals during this phase, so they don't fucking die during the next phase. Of course, if they try to use adrenals in the next phase, well...
		if(20 to 43)
			//If they have stimulants or stimulant drugs then just apply toxin damage instead.
			if(has_stimulant)
				update_flags |= M.adjustToxLoss(10, FALSE)
			else //apply debilitating effects
				if(prob(75))
					M.AdjustConfused(4 SECONDS)
				else
					M.AdjustKnockDown(10 SECONDS) //You can still crawl around a bit for now, but soon suffering kicks in.
		if(44)
			to_chat(M, SPAN_WARNING("Your body goes rigid, you cannot move at all!"))
			M.AdjustWeakened(15 SECONDS)
		if(45 to INFINITY) // Start fixing bones | If they have stimulants or stimulant drugs in their system then the nanites won't work.
			if(has_stimulant)
				return ..()
			else
				for(var/obj/item/organ/external/E in M.bodyparts)
					if(E.status & (ORGAN_INT_BLEEDING | ORGAN_BROKEN | ORGAN_SPLINTED | ORGAN_BURNT)) //I can't just check for !E.status
						to_chat(M, SPAN_NOTICE("You feel a burning sensation in your [E.name] as it straightens involuntarily!"))
						E.rejuvenate() //Repair it completely.
				if(ishuman(M))
					var/mob/living/carbon/human/H = M
					for(var/obj/item/organ/internal/I in M.internal_organs) // 60 healing to all internal organs.
						I.heal_internal_damage(4, TRUE)
						if(istype(I, /obj/item/organ/internal/liver))
							var/obj/item/organ/internal/liver/liver = I
							liver.damaged_ticks = 0

						if(istype(I, /obj/item/organ/internal/cyberimp)) // Fix disabled implants like the ipc charging implant
							var/obj/item/organ/internal/cyberimp/crit = I
							crit.crit_fail = FALSE
					if(H.blood_volume < BLOOD_VOLUME_NORMAL * 0.7)// If below 70% blood, regenerate 150 units total
						H.blood_volume += 10
					for(var/datum/disease/critical/heart_failure/HF in H.viruses)
						HF.cure() //Won't fix a stopped heart, but it will sure fix a critical one. Shock is not fixed as healing will fix it
					for(var/datum/disease/zombie/zomb in H.viruses)
						zomb.cure() // experimental B). Won't save you from the dead organs.
					for(var/obj/item/organ/O as anything in (H.internal_organs + H.bodyparts))
						O.germ_level = 0
					update_flags |= M.adjustCloneLoss(-4 * REAGENTS_EFFECT_MULTIPLIER, FALSE) // 60 clone one-use heal for 10 TC seems fair
				if(M.health < 40)
					update_flags |= M.adjustOxyLoss(-5 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
					update_flags |= M.adjustToxLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
					update_flags |= M.adjustBruteLoss(-3 * REAGENTS_EFFECT_MULTIPLIER, FALSE, robotic = TRUE)
					update_flags |= M.adjustFireLoss(-3 * REAGENTS_EFFECT_MULTIPLIER, FALSE, robotic = TRUE)
				else
					if(prob(25))
						to_chat(M, SPAN_WARNING("Your skin feels like it is ripping apart and your veins are on fire!")) //It is experimental and does cause scars, after all.
						update_flags |= M.adjustBruteLoss(1.5 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
						update_flags |= M.adjustFireLoss(1.5 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/lavaland_extract
	name = "Lavaland Extract"
	id = "lavaland_extract"
	description = "An extremely potent drug that supercharges the body's natural healing mechanisms. It is highly toxic outside of its recommended dosage. Nanotrasen continues to strongly assert that it is purified from natural minerials and trace atmospheric gasses found on Lavaland. Any statements you make to the contrary during your gainful employment are grounds for demotion, reassignment, or termination at the discretion of Nanotrasen."
	color = "#5a2323"
	overdose_threshold = 3 //To prevent people stacking massive amounts of a very strong healing reagent
	harmless = FALSE

/datum/reagent/medicine/lavaland_extract/on_mob_life(mob/living/carbon/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustBruteLoss(-5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustFireLoss(-5*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/medicine/lavaland_extract/overdose_process(mob/living/M) // This WILL be brutal
	var/update_flags = STATUS_UPDATE_NONE
	M.AdjustConfused(10 SECONDS)
	update_flags |= M.adjustBruteLoss(3*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustFireLoss(3*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= M.adjustToxLoss(3*REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

// First level, prevents scratches from infecting you and cures stage 1 zombie infections.
/datum/reagent/zombie_cure
	name = "Anti-Plague Sequence Alpha"
	id = "zombiecure1"
	description = "The first step towards a cure for zombies. Prevents simple infections from scratches."
	reagent_state = LIQUID
	metabolization_rate = 0.1
	color = "#003602"
	var/cure_level = 1

// Weakens a zombie's claws when in their system. Cures stage 1-3 infections.
/datum/reagent/zombie_cure/second
	name = "Anti-Plague Sequence Beta"
	id = "zombiecure2"
	description = "Cures low-level infections. Weakens zombies when in their system."
	color = "#006238"
	cure_level = 2

// Significantly weakens a zombie's healing ability. Cures 1-5 infections and significantly slows the advance of the stage 6 infection
/datum/reagent/zombie_cure/third
	name = "Anti-Plague Sequence Gamma"
	id = "zombiecure3"
	description = "Prevents zombies from reviving, but not from healing. Removes moderate infections."
	color = "#029779"
	cure_level = 3

// Final cure, completely cures being a zombie. Revives all rotten limbs.
/datum/reagent/zombie_cure/fourth
	name = "Anti-Plague Sequence Omega"
	id = "zombiecure4"
	description = "Cures all cases of the Necrotizing Plague. Stops zombies from reviving."
	color = "#001d4d"
	cure_level = 4

/datum/reagent/zombie_cure/fourth/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	var/mob/living/carbon/human/H = M
	if(istype(H) && prob(20))
		for(var/obj/item/organ/limb as anything in H.bodyparts)
			if(limb.status & ORGAN_DEAD && !limb.is_robotic())
				limb.status &= ~ORGAN_DEAD
				H.update_body()
				break
	return ..() | update_flags
