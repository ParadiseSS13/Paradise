/datum/quirk/alcohol_tolerance
	var/alcohol_modifier = 1

/datum/quirk/alcohol_tolerance/apply_quirk_effects(mob/living/quirky)
	..()
	owner.physiology.alcohol_mod *= alcohol_modifier

/datum/quirk/alcohol_tolerance/remove_quirk_effects()
	..()
	owner.physiology.alcohol_mod /= alcohol_modifier

/datum/quirk/alcohol_tolerance/lightweight
	name = "Lightweight"
	desc = "You can't handle liquor very well, and get drunker quicker."
	cost = -1
	alcohol_modifier = 1.5

/datum/quirk/foreigner
	name = "Foreigner"
	desc = "You just recently joined the greater galactic community, and don't understand the common tongue yet. You cannot sign up for a command or security position."
	cost = -3
	item_to_give = /obj/item/taperecorder
	blacklisted = TRUE
	trait_to_apply = TRAIT_FOREIGNER
	species_flags = QUIRK_PLASMAMAN_INCOMPATIBLE
	conflicting_quirks = list(/datum/quirk/culturaldisconnect) // Characters should speak languages.

/datum/quirk/foreigner/apply_quirk_effects(mob/living/quirky)
	..()
	owner.remove_language("Galactic Common")
	if(!length(owner.languages))
		log_admin("[owner] set up a character with no known languages.") // It's possible to do this but I have no idea how to prevent it without just giving them back galcom for free, so admins can ask them to not do that
		return
	owner.set_default_language(quirky.languages[1]) // set_default_language needs to be passed a direct reference to the user's language list

/datum/quirk/foreigner/remove_quirk_effects()
	owner.add_language("Galactic Common")
	..()

/datum/quirk/deaf
	name = "Deafness"
	desc = "You are incurably deaf, and cannot take a command or security position."
	cost = -4
	trait_to_apply = TRAIT_DEAF
	blacklisted = TRUE

/datum/quirk/blind
	name = "Blind"
	desc = "You are incurably blind, and cannot take a command or security position."
	cost = -4
	trait_to_apply = TRAIT_BLIND
	blacklisted = TRUE
	item_to_give = /obj/item/blindcane

/datum/quirk/mute
	name = "Mute"
	desc = "You are incurably mute, and cannot take a command or security position."
	cost = -3
	blacklisted = TRUE
	trait_to_apply = TRAIT_MUTE

/datum/quirk/frail
	name = "Frail"
	desc = "You get major injuries much easier than most people."
	cost = -3
	trait_to_apply = TRAIT_FRAIL

#define ASTHMA_ATTACK_THRESHOLD 50

/datum/quirk/asthma
	name = "Asthma"
	desc = "You have trouble catching your breath, and can have violent coughing fits when exerting yourself. IPCs cannot take this."
	cost = -3
	species_flags = QUIRK_MACHINE_INCOMPATIBLE
	trait_to_apply = TRAIT_ASTHMATIC
	processes = TRUE
	item_to_give = /obj/item/reagent_containers/pill/salbutamol // If an inhaler ever gets made put it here

/datum/quirk/asthma/process()
	if(!..())
		return
	var/ease_of_breathing = owner.getOxyLoss() + owner.getStaminaLoss() / 2
	if(ease_of_breathing < ASTHMA_ATTACK_THRESHOLD)
		return
	owner.emote("cough")
	if(prob(ease_of_breathing / 4))
		trigger_asthma_symptom(ease_of_breathing)

/* Causes an asthmatic flareup, which gets worse depending on how much oxygen and stamina damage the owner already has.
*  If a bad attack isn't treated, it can easily feed into itself and kill the user.
*/
/datum/quirk/asthma/proc/trigger_asthma_symptom(current_severity)
	owner.visible_message(SPAN_NOTICE("[owner] violently coughs!"), SPAN_WARNING("Your asthma flares up!"))
	switch(current_severity)
		if(50 to 75)
			owner.adjustOxyLoss(5)
		if(76 to 100)
			owner.adjustOxyLoss(7)
		if(101 to 150) // By now you're doubled over coughing
			owner.adjustOxyLoss(5)
			owner.AdjustLoseBreath(4 SECONDS)
			owner.KnockDown(4 SECONDS)
		if(151 to INFINITY)
			owner.adjustOxyLoss(15)

#undef ASTHMA_ATTACK_THRESHOLD

/datum/quirk/no_apc_charging
	name = "High Internal Resistance"
	desc = "The station's outlets operate at a higher voltage than your chassis can handle, so you can only safely charge from recharging stations. Only IPCs can take this."
	cost = -2
	species_flags = QUIRK_ORGANIC_INCOMPATIBLE
	trait_to_apply = TRAIT_NO_APC_CHARGING
	organ_slot_to_remove = "r_arm_device" // This feels like such a dumb way to do this but I can't think of a smarter solution

/datum/quirk/pacifism
	name = "Pacifist"
	desc = "You can't bring yourself to hurt others, and cannot take a command or security position."
	cost = -3
	blacklisted = TRUE
	trait_to_apply = TRAIT_PACIFISM

/datum/quirk/hungry
	name = "Hungry"
	desc = "You get hungry faster."
	cost = -1

/datum/quirk/hungry/apply_quirk_effects()
	..()
	owner.dna.species.hunger_drain += 0.03

/datum/quirk/hungry/remove_quirk_effects()
	..()
	owner.dna.species.hunger_drain += 0.03

/datum/quirk/hungrier
	name = "Hungrier"
	desc = "You get hungry WAY faster."
	cost = -1

/datum/quirk/hungrier/apply_quirk_effects(mob/living/carbon/human/quirky)
	. = ..()
	owner.dna.species.hunger_drain += 0.06

/datum/quirk/hungrier/remove_quirk_effects()
	. = ..()
	owner.dna.species.hunger_drain -= 0.06

/datum/quirk/colorblind
	name = "Monochromacy"
	desc = "You can't see any color."
	cost = -2
	trait_to_apply = TRAIT_COLORBLIND
	species_flags = QUIRK_SLIME_INCOMPATIBLE

/datum/quirk/loudmouthed
	name = "Loudmouthed"
	desc = "You can't seem to lower your volume to a whisper."
	cost = -1
	trait_to_apply = TRAIT_NO_WHISPERING

/datum/quirk/nearsighted
	name = "Nearsighted"
	desc = "You can't see well without prescription glasses."
	cost = -1
	trait_to_apply = TRAIT_NEARSIGHT
	species_flags = QUIRK_SLIME_INCOMPATIBLE

/datum/quirk/unclonable
	name = "Unclonable"
	desc = "You have a genetic condition that prevents you from being cloned. This does not prevent revival by other methods."
	cost = -2
	trait_to_apply = TRAIT_UNCLONABLE
	species_flags = QUIRK_MACHINE_INCOMPATIBLE | QUIRK_SLIME_INCOMPATIBLE | QUIRK_VOX_INCOMPATIBLE

/datum/quirk/work_hard_party_harder
	name = "Work Hard, Party Harder"
	desc = "You party like there's no tomorrow every day, the consequences are a problem for future you! When the shift starts, you will always wake up in a random part of the station, drunk."
	cost = -1
	trait_to_apply = TRAIT_WORK_HARD_PARTY_HARDER
	conflicting_quirks = list(/datum/quirk/temperate_partier)

/datum/quirk/noscreaming
	name = "Quiet Zone"
	desc = "You're incapable of screaming, for whatever miraculous reason."
	cost = -1
	trait_to_apply = TRAIT_QUIET_ZONE

/datum/quirk/emp_weakness
	name = "EMP Weakness"
	desc = "Your assembly is especially vulnerable to electromagnetic pulses."
	cost = -2
	trait_to_apply = TRAIT_EMP_WEAK
	species_flags = QUIRK_ORGANIC_INCOMPATIBLE

/datum/quirk/culturaldisconnect
	name = "Culturally Disconnected"
	desc = "For whatever reason, you do not know your species language. Grey, Plasmamen, and Slime People cannot take this."
	cost = -1
	trait_to_apply = TRAIT_NO_SPECIES_LANGUAGE
	species_flags = QUIRK_SLIME_INCOMPATIBLE | QUIRK_PLASMAMAN_INCOMPATIBLE | QUIRK_GREY_INCOMPATIBLE
	conflicting_quirks = list(/datum/quirk/foreigner) // Characters should speak languages.

/datum/quirk/culturaldisconnect/apply_quirk_effects(mob/living/quirky)
	..()
	owner.remove_language(owner.dna.species.language)
	if(!length(owner.languages))
		log_admin("[owner] set up a character with no known languages.")
		return
	owner.set_default_language(quirky.languages[1]) // Set_default_language needs to be passed a direct reference to the user's language list.

/datum/quirk/culturaldisconnect/remove_quirk_effects()
	owner.add_language(owner.dna.species.language)
	..()

/datum/quirk/coolantblood
	name = "Coolant Is Fuel"
	desc = "You've adopted the timeliest and most acceptable of liquid cooling systems. You can bleed coolant. Only IPCs can take this."
	cost = -3

/datum/quirk/coolantblood/apply_quirk_effects(mob/living/carbon/human/quirky)
	. = ..()
	owner.dna.species.exotic_blood = "coolant"
	owner.dna.species.blood_color = PIPE_COLOR_GREY
	owner.dna.species.species_traits = list(NO_CLONESCAN, NO_INTORGANS) // finnicky way to bypass the NO_BLOOD check in blood.dm; find me if there's an easier way
	owner.blood_volume = BLOOD_VOLUME_STABLE

/datum/quirk/coolantblood/remove_quirk_effects(mob/living/carbon/human/quirky)
	. = ..()
	owner.dna.species.exotic_blood = null
	owner.dna.species.blood_color = COLOR_BLOOD_MACHINE
	owner.dna.species.species_traits = list(NO_BLOOD, NO_CLONESCAN, NO_INTORGANS)
