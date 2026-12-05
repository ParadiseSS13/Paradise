/datum/admin_smite
	/// text show in the smite menu
	var/display_name
	/// whether or not we can be used against non-carbons
	var/human_only = FALSE

/datum/admin_smite/proc/apply(mob/living/M)
	return null

/datum/admin_smite/lightning_bolt
	display_name = "Lightning bolt"

/datum/admin_smite/lightning_bolt/apply(mob/living/M)
	M.electrocute_act(50, "Lightning Bolt", flags = SHOCK_NOGLOVES)
	playsound(get_turf(M), 'sound/magic/lightningshock.ogg', 50, TRUE, -1)
	var/turf/simulated/T = get_turf(M)
	new /obj/effect/temp_visual/thunderbolt(T)
	M.adjustFireLoss(30)
	to_chat(M, SPAN_USERDANGER("The gods have punished you for your sins!"))
	return "a lightning bolt."

/datum/admin_smite/fire_death
	display_name = "Fire Death"

/datum/admin_smite/fire_death/apply(mob/living/M)
	to_chat(M, SPAN_USERDANGER("You feel hotter than usual. Maybe you should lowe-wait, is that your hand melting?"))
	var/turf/simulated/T = get_turf(M)
	var/obj/effect/hotspot/hotspot = new /obj/effect/hotspot/fake(T)
	hotspot.temperature = 1000
	hotspot.recolor()
	M.adjustFireLoss(150)
	return "a firey death."

/datum/admin_smite/gib
	display_name = "Gib"

/datum/admin_smite/gib/apply(mob/living/M)
	M.gib(FALSE)
	return "gibbed."

/datum/admin_smite/dust
	display_name = "Dust"

/datum/admin_smite/dust/apply(mob/living/M)
	M.dust()
	return "dust"

/datum/admin_smite/plusify_permanent
	display_name = "Plusify (Permanent)"

/datum/admin_smite/plusify_permanent/apply(mob/living/M)
	M.plushify(curse_time = -1)
	return "permanently plushified"

/datum/admin_smite/plusify_temporary
	display_name = "Plusify (Temporary)"

/datum/admin_smite/plusify_temporary/apply(mob/living/M)
	M.plushify(curse_time = 10)
	return "temporarily plushified"

/datum/admin_smite/brain_damage
	display_name = "Brain Damage"
	human_only = TRUE

/datum/admin_smite/brain_damage/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	H.adjustBrainLoss(75)
	return "75 brain damage"

/datum/admin_smite/honk_tumor
	display_name = "Honk Tumor"
	human_only = TRUE

/datum/admin_smite/honk_tumor/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	if(!H.get_int_organ(/obj/item/organ/internal/honktumor))
		var/obj/item/organ/internal/organ = new /obj/item/organ/internal/honktumor
		to_chat(H, SPAN_USERDANGER("Life seems funnier, somehow."))
		organ.insert(H)
	return "a honk tumor"

/datum/admin_smite/hallucinate
	display_name = "Hallucinate"
	human_only = TRUE

/datum/admin_smite/hallucinate/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	H.Hallucinate(1000 SECONDS)
	return "hallucinations"

/datum/admin_smite/cold
	display_name = "Cold"
	human_only = TRUE

/datum/admin_smite/cold/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	H.reagents.add_reagent("frostoil", 40)
	H.reagents.add_reagent("ice", 40)
	return "cold"

/datum/admin_smite/hunger
	display_name = "Hunger"
	human_only = TRUE

/datum/admin_smite/hunger/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	H.set_nutrition(NUTRITION_LEVEL_CURSED)
	return "starvation"

/datum/admin_smite/cluwne
	display_name = "Cluwne"
	human_only = TRUE

/datum/admin_smite/cluwne/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	H.makeCluwne()
	ADD_TRAIT(H, TRAIT_BADDNA, "smiting")
	return "cluwned"

/datum/admin_smite/mutagen_cookie
	display_name = "Mutagen Cookie"
	human_only = TRUE

/datum/admin_smite/mutagen_cookie/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	var/obj/item/food/cookie/evilcookie = new /obj/item/food/cookie
	evilcookie.reagents.add_reagent("mutagen", 10)
	evilcookie.desc = "It has a faint green glow."
	evilcookie.bitesize = 100
	evilcookie.flags = NODROP | DROPDEL
	H.drop_l_hand()
	H.equip_to_slot_or_del(evilcookie, ITEM_SLOT_LEFT_HAND)
	return "a mutagen cookie"

/datum/admin_smite/hellwater_cookie
	display_name = "Hellwater Cookie"
	human_only = TRUE

/datum/admin_smite/hellwater_cookie/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	var/obj/item/food/cookie/evilcookie = new /obj/item/food/cookie
	evilcookie.reagents.add_reagent("hell_water", 25)
	evilcookie.desc = "Sulphur-flavored."
	evilcookie.bitesize = 100
	evilcookie.flags = NODROP | DROPDEL
	H.drop_l_hand()
	H.equip_to_slot_or_del(evilcookie, ITEM_SLOT_LEFT_HAND)
	return "a hellwater cookie"

/datum/admin_smite/hunter
	display_name = "Hunter"
	human_only = TRUE

/datum/admin_smite/hunter/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	ADD_TRAIT(H, TRAIT_BADDNA, "smiting")
	usr.client.create_eventmob_for(H, 1)
	return "hunter"

/datum/admin_smite/crew_traitor
	display_name = "Crew Traitor"
	human_only = TRUE

/datum/admin_smite/crew_traitor/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	if(!H.mind)
		to_chat(usr, SPAN_WARNING("ERROR: This mob ([H]) has no mind!"))
		return null
	var/list/possible_traitors = list()
	for(var/mob/living/player in GLOB.alive_mob_list)
		if(player.client && player.mind && player.stat != DEAD && player != H)
			if(ishuman(player) && !player.mind.special_role)
				if(player.client && (ROLE_TRAITOR in player.client.prefs.be_special) && !jobban_isbanned(player, ROLE_TRAITOR) && !jobban_isbanned(player, "Syndicate"))
					possible_traitors += player.mind
	for(var/datum/mind/player in possible_traitors)
		if(player.current)
			if(ismindshielded(player.current))
				possible_traitors -= player
	if(length(possible_traitors))
		var/datum/mind/new_traitor_mind = pick(possible_traitors)

		var/datum/objective/assassinate/kill_objective = new()
		kill_objective.target = H.mind
		kill_objective.explanation_text = "Assassinate [H.mind.name], the [H.mind.assigned_role]"
		new_traitor_mind.add_mind_objective(kill_objective)

		var/datum/antagonist/traitor/T = new()
		T.give_objectives = FALSE
		to_chat(new_traitor_mind.current, "[SPAN_DANGER("ATTENTION:")] It is time to pay your debt to the Syndicate...")
		to_chat(new_traitor_mind.current, "<b>Goal: [SPAN_DANGER("KILL [H.real_name]")], currently in [get_area(H.loc)]</b>")
		new_traitor_mind.add_antag_datum(T)
		message_admins("[key_name_admin(new_traitor_mind)] was chosen to be the traitor for a smite!")
		log_admin("[key_name(new_traitor_mind)] was made into a traitor to hunt [key_name(H)] for 'Crew Traitor' smite.")
	else
		to_chat(usr, SPAN_WARNING("ERROR: Unable to find any valid candidate to send after [H]."))
		return null
	return "crew traitor"

/datum/admin_smite/floor_cluwne
	display_name = "Floor Cluwne"
	human_only = TRUE

/datum/admin_smite/floor_cluwne/apply(mob/living/M)
	var/turf/T = get_turf(M)
	var/mob/living/simple_animal/hostile/floor_cluwne/FC = new /mob/living/simple_animal/hostile/floor_cluwne(T)
	FC.smiting = TRUE
	FC.Acquire_Victim(M)
	return "floor cluwne"

/datum/admin_smite/shamebrero
	display_name = "Shamebrero"
	human_only = TRUE

/datum/admin_smite/shamebrero/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	if(H.head)
		H.drop_item_to_ground(H.head, force = TRUE)
	var/obj/item/clothing/head/sombrero/shamebrero/S = new(H.loc)
	H.equip_to_slot_or_del(S, ITEM_SLOT_HEAD)
	return "shamebrero"

/datum/admin_smite/nugget
	display_name = "Nugget"
	human_only = TRUE

/datum/admin_smite/nugget/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	H.Weaken(12 SECONDS, TRUE)
	H.AdjustJitter(40 SECONDS)
	to_chat(H, SPAN_DANGER("You feel as if your limbs are being ripped from your body!"))
	addtimer(CALLBACK(H, TYPE_PROC_REF(/mob/living/carbon/human, make_nugget)), 6 SECONDS)
	return "nugget"

/datum/admin_smite/bread
	display_name = "Bread"
	human_only = TRUE

/datum/admin_smite/bread/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	var/mob/living/simple_animal/shade/sword/generic_item/breadshade = new(H.loc)
	var/bready = pick(/obj/item/food/customizable/cook/bread, /obj/item/food/sliceable/meatbread, /obj/item/food/sliceable/xenomeatbread, /obj/item/food/sliceable/spidermeatbread, /obj/item/food/sliceable/bananabread, /obj/item/food/sliceable/tofubread, /obj/item/food/sliceable/bread, /obj/item/food/sliceable/creamcheesebread, /obj/item/food/sliceable/banarnarbread, /obj/item/food/flatbread, /obj/item/food/baguette)
	var/obj/item/bread = new bready(get_turf(H))
	breadshade.forceMove(bread)
	breadshade.key = H.key
	breadshade.name = "Bread spirit"
	breadshade.RegisterSignal(bread, COMSIG_PARENT_QDELETING, TYPE_PROC_REF(/mob/living/simple_animal/shade/sword/generic_item, handle_item_deletion))
	qdel(H)
	to_chat(breadshade, SPAN_WARNING("Get bready for combat, you've been baked into a piece of bread! Before you break down and rye thinking that your life is over, people are after you waiting for a snack! If you'd rather not be toast, lunge away from any hungry crew else you bite the crust. At the yeast you may survive a little longer..."))
	return "baked"

/datum/admin_smite/rod
	display_name = "Rod"
	human_only = TRUE

/datum/admin_smite/rod/apply(mob/living/M)
	var/starting_turf_x = M.x + rand(10, 15) * pick(1, -1)
	var/starting_turf_y = M.y + rand(10, 15) * pick(1, -1)
	var/turf/start = locate(starting_turf_x, starting_turf_y, M.z)
	new /obj/effect/immovablerod/smite(start, M)
	return "a rod"

/datum/admin_smite/dock_pay
	display_name = "Dock Pay"
	human_only = TRUE

/datum/admin_smite/dock_pay/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	var/obj/item/card/id/card = H.get_idcard(TRUE)
	if (!card)
		to_chat(usr, SPAN_WARNING("[H] does not have an ID card on!"))
		return null
	var/datum/money_account/account = card.get_card_account()
	if (!account)
		to_chat(usr, SPAN_WARNING("[H]'s ID card has no linked bank account!"))
		return null
	if (account.credit_balance == 0)
		to_chat(usr, SPAN_WARNING("ID Card lacks any funds. No pay to dock."))
		return null
	var/new_cost = input(usr, "How much pay are we docking? Current balance: [account.credit_balance] credits.", "BUDGET CUTS") as num|null
	if (!new_cost)
		return null
	if (!(GLOB.station_money_database.charge_account(account, new_cost, "Docked Pay", usr)))
		GLOB.station_money_database.charge_account(account, account.credit_balance, "Docked Pay", usr, allow_overdraft = TRUE)
		to_chat(usr, SPAN_WARNING("ID Card lacked funds. Account emptied."))
	else
		to_chat(usr, SPAN_NOTICE("[new_cost] credits docked from [H]'s ID card."))
	SEND_SOUND(M, sound('sound/machines/buzz-two.ogg'))
	return "docked pay from [H]"

/datum/admin_smite/fake_bwoink
	display_name = "Fake bwoink"

/datum/admin_smite/fake_bwoink/apply(mob/living/M)
	SEND_SOUND(M, 'sound/effects/adminhelp.ogg')
	return "a fake adminhelp sound"

/datum/admin_smite/fat
	display_name = "Fatten up"

/datum/admin_smite/fat/apply(mob/living/M)
	M.set_nutrition(NUTRITION_LEVEL_FAT * 2)
	return "fattened up"

/datum/admin_smite/fireball
	display_name = "Fireball"

/datum/admin_smite/fireball/apply(mob/living/M)
	var/obj/projectile/homing/magic/homing_fireball/fb = new /obj/projectile/homing/magic/homing_fireball(get_turf(M))
	fb.original = M
	fb.starting = get_turf(M)
	fb.fire()
	return "a fireball"

/datum/admin_smite/supply_pod
	display_name = "Supply Pod"

/datum/admin_smite/supply_pod/apply(mob/living/M)
	var/list/choices = list()
	for(var/pack_name in SSeconomy.supply_packs)
		var/datum/supply_packs/pack = SSeconomy.supply_packs[pack_name]
		if(istype(pack, /datum/supply_packs/abstract))
			continue
		if(!length(pack.contains))
			continue
		choices += pack.name
	var/pack_choice = tgui_input_list(usr, "Select what to put in the supply pod", "Supply Pod", choices)
	if(!pack_choice)
		return null
	var/datum/supply_packs/pack = null
	for(var/pack_name in SSeconomy.supply_packs)
		var/datum/supply_packs/candidate = SSeconomy.supply_packs[pack_name]
		if(candidate.name == pack_choice)
			pack = candidate
			break
	if(!pack)
		return null
	var/turf/T = get_turf(M)
	explosion(T, 0, 2, 4, 6, cause = "Cargo Pod smite", breach = FALSE)
	sleep(1)
	new /obj/effect/temp_visual/cargo_drop_pod(T)
	var/obj/structure/closet/crate/cargo_pod/pod = new /obj/structure/closet/crate/cargo_pod(T)
	for(var/I in pack.contains)
		new I(pod)
	return "supply pod dropped on [M]"

/datum/admin_smite/polymorph
	display_name = "Polymorph"
	human_only = TRUE

/datum/admin_smite/polymorph/apply(mob/living/M)
	var/H_name = M.name
	if(!wabbajack(M))
		return null
	return "polymorphed [H_name]"

/datum/admin_smite/strip
	display_name = "Strip"
	human_only = TRUE

/datum/admin_smite/strip/apply(mob/living/M)
	var/mob/living/carbon/human/H = M
	for(var/obj/item/I in H)
		// replacing mindshields would be annoying, we also don't want to accidentally out a syndie
		if(istype(I, /obj/item/bio_chip))
			continue
		H.drop_item_to_ground(I, force = TRUE)
	return "stripped [H]"

// we're adding all the smites to a global list so somewhere like Player Panel (topic.dm) can pull from it
// these are in alphabetical order, please keep it that way
/proc/populate_admin_smites()
	if(length(GLOB.admin_smites))
		return
	GLOB.admin_smites += new /datum/admin_smite/brain_damage()
	GLOB.admin_smites += new /datum/admin_smite/bread()
	GLOB.admin_smites += new /datum/admin_smite/cold()
	GLOB.admin_smites += new /datum/admin_smite/crew_traitor()
	GLOB.admin_smites += new /datum/admin_smite/dust()
	GLOB.admin_smites += new /datum/admin_smite/fake_bwoink()
	GLOB.admin_smites += new /datum/admin_smite/fat()
	GLOB.admin_smites += new /datum/admin_smite/fire_death()
	GLOB.admin_smites += new /datum/admin_smite/fireball()
	GLOB.admin_smites += new /datum/admin_smite/floor_cluwne()
	GLOB.admin_smites += new /datum/admin_smite/gib()
	GLOB.admin_smites += new /datum/admin_smite/hallucinate()
	GLOB.admin_smites += new /datum/admin_smite/hellwater_cookie()
	GLOB.admin_smites += new /datum/admin_smite/honk_tumor()
	GLOB.admin_smites += new /datum/admin_smite/hunger()
	GLOB.admin_smites += new /datum/admin_smite/hunter()
	GLOB.admin_smites += new /datum/admin_smite/lightning_bolt()
	GLOB.admin_smites += new /datum/admin_smite/mutagen_cookie()
	GLOB.admin_smites += new /datum/admin_smite/nugget()
	GLOB.admin_smites += new /datum/admin_smite/plusify_permanent()
	GLOB.admin_smites += new /datum/admin_smite/plusify_temporary()
	GLOB.admin_smites += new /datum/admin_smite/polymorph()
	GLOB.admin_smites += new /datum/admin_smite/rod()
	GLOB.admin_smites += new /datum/admin_smite/shamebrero()
	GLOB.admin_smites += new /datum/admin_smite/strip()
	GLOB.admin_smites += new /datum/admin_smite/supply_pod()
