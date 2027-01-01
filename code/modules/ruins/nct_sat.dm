/obj/effect/mob_spawn/human/alive/nct
	name = "Nanotrasen Career Trainer spawner"
	role_name = "Nanotrasen Career Trainer"
	mob_name = "Nanotrasen Career Trainer"
	outfit = /datum/outfit/job/nct
	permanent = TRUE
	uses = -1
	assignedrole = "Nanotrasen Career Trainer"
	important_info = "You are a Nanotrasen Career Trainer. Assist and train crew across departments. You are not command, nor are you an antagonist. This role is only available to Mentors and above."
	description = "A Nanotrasen Career Trainer spawn point, only available to Mentors."
	flavour_text = "You are a Nanotrasen Career Trainer. Your job is to assist and train crew members who may need it. Swipe your mentee's ID card on your NCT Trainee Access Chip to gain their access!"

/obj/effect/mob_spawn/human/alive/nct/valid_to_spawn(mob/user)
	if(!check_rights(R_MENTOR, FALSE, user))
		to_chat(user, SPAN_WARNING("You must be a Mentor to spawn as a Nanotrasen Career Trainer!"))
		return FALSE
	return ..()

/obj/effect/mob_spawn/human/alive/nct/create(ckey, flavour = TRUE, name, mob/user = usr)
	var/datum/character_save/save_to_load
	if(tgui_alert(user, "Would you like to use one of your saved characters? Do not use a character that is a station regular!", "Nanotrasen Career Trainer", list("Yes", "No")) == "Yes")
		var/list/our_characters_names = list()
		var/list/our_character_saves = list()
		for(var/index in 1 to length(user.client.prefs.character_saves))
			var/datum/character_save/saves = user.client.prefs.character_saves[index]
			var/slot_name = "[saves.real_name] (Slot #[index])"
			our_characters_names += slot_name
			our_character_saves += list("[slot_name]" = saves)

		var/character_name = tgui_input_list(user, "Select a character", "Character selection", our_characters_names)
		if(!character_name || QDELETED(user))
			return
		save_to_load = our_character_saves[character_name]
	else
		if(QDELETED(user))
			return
		save_to_load = new
		save_to_load.randomise()

	var/mob/living/carbon/human/human = new(get_turf(src))
	human.mind_initialize()
	save_to_load.copy_to(human)
	human.dna.species.before_equip_job(/datum/job/nanotrasentrainer, human)
	human.job = assignedrole
	if(outfit)
		human.equipOutfit(outfit)
	human.dna.ready_dna(human)
	human.mind.assigned_role = assignedrole
	human.mind.special_role = assignedrole
	human.mind.offstation_role = offstation_role
	human.dna.species.after_equip_job(/datum/job/nanotrasentrainer, human)
	human.key = ckey
	log_game("[ckey] became [mob_name]")
	return human
