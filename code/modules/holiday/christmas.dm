/datum/holiday/xmas/celebrate()
	for(var/obj/structure/flora/tree/pine/xmas in world)
		if(!is_station_level(xmas.z))	continue
		for(var/turf/simulated/floor/T in orange(1,xmas))
			for(var/i=1,i<=rand(1,5),i++)
				new /obj/item/small_delivery/gift/random(T)
	for(var/mob/living/simple_animal/pet/dog/corgi/ian/Ian in GLOB.mob_list)
		Ian.place_on_head(new /obj/item/clothing/head/helmet/space/santahat)
	for(var/datum/crafting_recipe/snowman/S in GLOB.crafting_recipes)
		S.always_available = TRUE
		break
	//The following spawn is necessary as both the timer and the shuttle systems initialise after the events system does, so we can't add stuff to the shuttle system as it doesn't exist yet and we can't use a timer
	spawn(60 SECONDS)
		var/datum/supply_packs/misc/snow_machine/xmas = SSeconomy.supply_packs["[/datum/supply_packs/misc/snow_machine]"]
		xmas.special = FALSE

/datum/holiday/xmas/handle_event()
	spawnTree()

/datum/holiday/xmas/proc/spawnTree()
	for(var/obj/structure/flora/tree/pine/xmas in world)
		var/mob/living/basic/tree/evil_tree = new /mob/living/basic/tree(xmas.loc)
		evil_tree.icon_state = xmas.icon_state
		evil_tree.icon_living = evil_tree.icon_state
		evil_tree.icon_dead = evil_tree.icon_state
		evil_tree.icon_gib = evil_tree.icon_state
		qdel(xmas)

/obj/item/toy/xmas_cracker
	name = "xmas cracker"
	icon = 'icons/obj/christmas.dmi'
	icon_state = "cracker"
	desc = "Directions for use: Requires two people, one to pull each end."
	var/cracked = 0
	new_attack_chain = TRUE

/obj/item/toy/xmas_cracker/attack(mob/living/target, mob/living/carbon/human/user)
	if(..())
		return FINISH_ATTACK
	if(!cracked && ishuman(target) && (target.stat == CONSCIOUS))
		target.visible_message(SPAN_NOTICE("[user] and [target] pop \an [src]! *pop*"), SPAN_NOTICE("You pull \an [src] with [target]! *pop*"), SPAN_NOTICE("You hear a *pop*."))
		var/obj/item/paper/Joke = new /obj/item/paper(user.loc)
		Joke.name = "[pick("awful","terrible","unfunny")] joke"
		Joke.info = pick("What did one snowman say to the other?\n\n<i>'Is it me or can you smell carrots?'</i>",
			"Why couldn't the snowman get laid?\n\n<i>He was frigid!</i>",
			"Where are santa's helpers educated?\n\n<i>Nowhere, they're ELF-taught.</i>",
			"What happened to the man who stole advent calanders?\n\n<i>He got 25 days.</i>",
			"What does Santa get when he gets stuck in a chimney?\n\n<i>Claus-trophobia.</i>",
			"Where do you find chili beans?\n\n<i>The north pole.</i>",
			"What do you get from eating tree decorations?\n\n<i>Tinsilitis!</i>",
			"What do snowmen wear on their heads?\n\n<i>Ice caps!</i>",
			"Why is Christmas just like life on SS13?\n\n<i>You do all the work and the fat guy gets all the credit.</i>",
			"What do you call an elf who sings?\n\n\<i>A wrapper.</i>",
			"Why was the snowman looking through the carrots?\n\n<i>He was picking his nose.</i>",
			"What do you call Santa when he takes a break?\n\n<i>Santa Pause.</i>",
			"What do you get if you cross a snowman and a Vulp?\n\n<i>Frost-bite.</i>",
			"Why is everyone thirsty at the North Pole?\n\n<i>No well.</i>",
			"What is a vegan's favorite Christmas song?\n\n<i>Soy to the World!</i>",
			"What happened to the man who stole an Advent Calendar?\n\n<i>He got 25 days!</i>",
		)
		new /obj/item/clothing/head/festive(target.loc)
		user.update_icons()
		cracked = 1
		icon_state = "cracker1"
		var/obj/item/toy/xmas_cracker/other_half = new /obj/item/toy/xmas_cracker(target)
		other_half.cracked = 1
		other_half.icon_state = "cracker2"
		if(target.get_active_hand())
			target.drop_item()
		target.put_in_active_hand(other_half)
		playsound(user, 'sound/effects/snap.ogg', 50, 1)
		return 1
	return ..()

/obj/item/clothing/head/festive
	name = "festive paper hat"
	icon_state = "xmashat"
	desc = "A crappy paper hat that you are REQUIRED to wear."
	flags_inv = 0

/obj/item/clothing/head/festive/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/clothing_adjustment/monitor_headgear, 0, 1)
